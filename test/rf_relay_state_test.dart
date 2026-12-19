import 'dart:async';
import 'dart:typed_data';

import 'package:aprslocus/audio.dart';
import 'package:aprslocus/afsk.dart' show Hdlc;
import 'package:aprslocus/consent.dart';
import 'package:aprslocus/device_page.dart';
import 'package:aprslocus/k10.dart';
import 'package:aprslocus/k10_aprs_settings.dart';
import 'package:aprslocus/k10_history_page.dart';
import 'package:aprslocus/k10_usage_page.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/messages_page.dart';
import 'package:aprslocus/models.dart';
import 'package:aprslocus/net/tnc.dart' show TncDevice;
import 'package:aprslocus/rf_relay.dart';
import 'package:aprslocus/state.dart';
import 'package:aprslocus/tnc.dart';
import 'package:aprslocus/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/k10_transport.dart';

class _Radio extends K10TestTransport {
  _Radio() {
    data = K10AprsConfig(Uint8List(256)).edit({
      K10AprsField.localCall: 'N0CALL',
      K10AprsField.localSsid: '7',
      K10AprsField.destination: 'APALOC',
      K10AprsField.preamble: '300',
    }).copyBytes();
    onSend = (wire) {
      final request = ByteData.sublistView(wire, 4);
      final command = request.getUint16(0, Endian.little);
      late Uint8List response;
      if (command == 0x02BC) {
        response = Uint8List(56)..setAll(4, '8.01.49'.codeUnits);
      } else if (command == 0x02C3) {
        final address = request.getUint32(4, Endian.little);
        final offset = address - K10AprsConfig.address;
        response = Uint8List(140)
          ..setAll(12, data.sublist(offset, offset + 128));
        ByteData.sublistView(response)
          ..setUint32(4, address, Endian.little)
          ..setUint16(8, 128, Endian.little);
      } else if (command == 0x02C5) {
        final address = request.getUint32(4, Endian.little);
        final offset = address - K10AprsConfig.address;
        data.setRange(offset, offset + 128, wire, 20);
        response = Uint8List(8);
        ByteData.sublistView(response).setUint32(4, address, Endian.little);
      } else if (command == 0x05DD) {
        rebootRequests++;
        available = false;
        onTxAck!(wire.length);
        return;
      } else {
        response = Uint8List(8);
        if (command == 0x02DD) {
          transmitted.add(
            Uint8List.sublistView(
              wire,
              12,
              12 + request.getUint16(4, Endian.little),
            ),
          );
          if (!_firstTransmission.isCompleted) _firstTransmission.complete();
        }
      }
      ByteData.sublistView(response)
        ..setUint16(0, command + 1, Endian.little)
        ..setUint16(2, response.length - 4, Endian.little);
      onBytes!(wrapK10TestFrame(response));
      if (command == 0x02BC) afterHello?.call();
    };
  }

  late final Uint8List data;
  final transmitted = <List<int>>[];
  final _firstTransmission = Completer<void>();
  void Function()? afterHello;
  int connectionAttempts = 0;
  int rebootRequests = 0;
  bool available = true;

  @override
  Future<String?> connect(TncDevice device) async {
    connectionAttempts++;
    if (!available) return 'connect-timeout';
    return super.connect(device);
  }

  void dropConnection() {
    connected = false;
    onClosed!();
  }

  Future<void> waitForTransmission() async {
    await _firstTransmission.future.timeout(const Duration(seconds: 8));
    await Future<void>.delayed(Duration.zero);
  }

  void receiveRf(List<int> frame) {
    final body = Uint8List(136);
    ByteData.sublistView(body)
      ..setUint16(0, 0x02E1, Endian.little)
      ..setUint16(2, 132, Endian.little)
      ..setUint16(4, frame.length, Endian.little);
    body.setRange(8, 8 + frame.length, frame);
    onBytes!(wrapK10TestFrame(body));
  }
}

class _Tnc extends TncLink {
  final frames = <List<int>>[];
  @override
  String? sendAx25(List<int> frame) {
    frames.add(List<int>.of(frame));
    return null;
  }
}

class _Audio extends AudioLink {
  final frames = <List<int>>[];
  @override
  String? sendAx25(
    List<int> frame, {
    String? preview,
    bool Function()? allowed,
  }) {
    if (allowed?.call() != false) frames.add(List<int>.of(frame));
    return null;
  }
}

class _State extends AppState {
  _State(this.k10, this.tnc, this.audio);
  @override
  final K10Link k10;
  @override
  final _Tnc tnc;
  @override
  final _Audio audio;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(_State, _Radio)> fresh({bool consent = true}) async {
    final radio = _Radio();
    final state = _State(K10Link(transport: radio), _Tnc(), _Audio());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    state.myCall = 'N0CALL';
    state.mySsid = '7';
    if (consent) state.debugGrantConsent();
    state.debugFeedLine('# logresp ${state.myFullCall} verified');
    addTearDown(state.dispose);
    return (state, radio);
  }

  testWidgets('公共设备页提供折叠中继入口，并可选择所有射频适配器', (tester) async {
    final (state, _) = (await tester.runAsync(() => fresh()))!;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: DeviceOverviewPage(state: state),
      ),
    );
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(DeviceOverviewPage)));
    final title = find.text(strings.rfRelayTitle);
    expect(title, findsOneWidget);
    expect(find.text(strings.k10RfDigi).hitTestable(), findsNothing);
    await tester.ensureVisible(title);
    await tester.tap(title);
    await tester.pumpAndSettle();
    final selector = find.byWidgetPredicate(
      (widget) =>
          widget is DropdownButton<String> &&
          widget.items?.any((item) => item.value == AppState.srcK10) == true &&
          widget.items?.any((item) => item.value == AppState.srcAudio) == true,
    );
    expect(selector, findsOneWidget);
    await tester.ensureVisible(selector);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('公共中继在 TNC 与音频使用同一规则，保留原始信息字节', () async {
    for (final source in [AppState.srcTnc, AppState.srcAudio]) {
      final (state, _) = await fresh();
      state.enabledSources.add(source);
      state.tnc.connected = state.audio.connected = true;
      state.debugSetLinkUp(source, true);
      state.setRfRelaySource(source);
      state.setRfOptions(digi: true);
      final frame = Ax25.encodeUi(
        source: 'N1ABC',
        dest: 'APRS',
        digis: ['WIDE1-1'],
        info: '!test',
      )..addAll([0xff, 0x81]);
      if (source == AppState.srcTnc) {
        state.tnc.onRawAprsFrame!(frame);
      } else {
        state.audio.onRawAprsFrame!(frame);
      }
      await Future<void>.delayed(Duration.zero);
      final frames = source == AppState.srcTnc
          ? state.tnc.frames
          : state.audio.frames;
      expect(frames, hasLength(1));
      expect(frames.single.sublist(21), frame.sublist(21));
      expect(Ax25.readAddress(frames.single, 14), ('N0CALL', 7, true));
      state.tnc.onRawAprsFrame!(frame);
      state.audio.onRawAprsFrame!(frame);
      expect(frames, hasLength(1));
      state.adoptDeviceLink(source, false);
      expect(state.rfDigipeater, isFalse);
    }
  });

  test('没有转发授权不启用公共中继', () async {
    final (state, _) = await fresh(consent: false);
    state.setRfOptions(digi: true);
    expect(state.rfDigipeater, isFalse);
    expect(
      state.pendingConsent,
      containsAll([ConsentScope.rf, ConsentScope.igate]),
    );
  });

  test('待同意时切换链路或断开，旧回调不能重新开启中继', () async {
    final (state, _) = await fresh(consent: false);
    state.setRfRelaySource(AppState.srcTnc);
    state.setRfOptions(digi: true);
    state.setRfRelaySource(AppState.srcAudio);
    await state.acceptConsent({ConsentScope.rf, ConsentScope.igate});
    expect(state.rfDigipeater, isFalse);
  });

  test('本链路断开和撤回授权清除中继与排队状态', () async {
    final (state, _) = await fresh();
    state.enabledSources.add(AppState.srcTnc);
    state.tnc.connected = true;
    state.debugSetLinkUp(AppState.srcTnc, true);
    state.setRfRelaySource(AppState.srcTnc);
    state.setRfOptions(digi: true, feedback: true);
    await state.revokeConsent(ConsentScope.igate);
    expect(state.rfDigipeater, isFalse);
    expect(state.rfFeedbackEnabled, isFalse);
    expect(state.rfForwardCalls, isEmpty);
  });

  test('K10 缓存成功读回，手动断开清除授权且重连不恢复', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    final snapshot = await state.k10.aprsSettings.read();
    expect(state.k10.aprsSettings.lastSnapshot, same(snapshot));
    state.setK10Mode('app');
    state.setRfRelaySource(AppState.srcK10);
    state.armK10Forwarding(true);
    state.setRfOptions(digi: true, ack: true);
    state.k10.onRawAprsFrame!(
      Ax25.encodeUi(
        source: 'N1ABC',
        dest: 'APRS',
        digis: ['WIDE1-1'],
        info: '!test',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, hasLength(1));
    await state.k10.disconnect();
    expect(state.rfDigipeater, isFalse);
    expect(state.k10ForwardArmed, isFalse);
    expect(state.rfAutoAck, isFalse);
    expect(state.k10.aprsSettings.lastSnapshot, isNull);
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.k10ForwardArmed, isFalse);
  });

  Future<void> armK10(_State state) async {
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.setK10Mode('app');
    state.setRfRelaySource(AppState.srcK10);
    state.armK10Forwarding(true);
    state.setRfOptions(digi: true, ack: true);
    expect(state.k10ForwardArmed, isTrue);
  }

  test('K10 中继等待最近一次原生收包，发射路径和 FCS 正确', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        digis: ['WIDE1-1'], info: '>DIGI test'));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(radio.transmitted, isEmpty);
    final sinceLastReceive = Stopwatch()..start();
    radio.receiveRf(Ax25.encodeUi(
      source: 'N2ABC',
      dest: 'APRS',
      info: '>no digipeater path',
    ));
    await radio.waitForTransmission();
    expect(sinceLastReceive.elapsedMilliseconds, greaterThanOrEqualTo(2000));
    final wire = radio.transmitted.single;
    expect(Hdlc.checkFcs(wire), isTrue);
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        'N1ABC>APRS,N0CALL-7*:>DIGI test');
    expect(state.k10.rxNativeFrames, 2);
    expect(state.rfRelayCounts['tx-accepted'], 1);
    expect(state.rfRelayStatus, RfStatus.txAccepted);
  });

  test('K10 发射命令前收到新帧会让中继继续等待', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    final sinceLastReceive = Stopwatch();
    radio.afterHello = () {
      radio.afterHello = null;
      Timer.run(() {
        sinceLastReceive.start();
        radio.receiveRf(Ax25.encodeUi(
          source: 'N2ABC',
          dest: 'APRS',
          info: '>no digipeater path',
        ));
      });
    };
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC',
      dest: 'APRS',
      digis: ['WIDE1-1'],
      info: '>DIGI test',
    ));
    await radio.waitForTransmission();
    expect(sinceLastReceive.elapsedMilliseconds, greaterThanOrEqualTo(2000));
    expect(state.rfRelayCounts['tx-accepted'], 1);
    expect(state.pendingK10TxCount, 0);
  });

  test('K10 等待收发切换的 ACK 不挡住手动短信', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.applyK10WorkMode(K10WorkMode.bluetoothTnc), isTrue);
    state.setRfOptions(ack: true);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC',
      dest: 'APRS',
      info: ':N0CALL-7 :hello{12345',
    ));
    expect(state.pendingK10AckCount, 1);
    state.sendMessage('N2ABC', 'manual message');
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        startsWith('N0CALL-7>APALOC::N2ABC    :manual message'));
    expect(state.pendingK10AckCount, 1);
  });

  test('K10 截断的原生通知只重置收发间隔', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC',
      dest: 'APRS',
      digis: ['WIDE1-1'],
      info: '>DIGI test',
    ));
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final clipped = Ax25.encodeUi(
      source: 'N2ABC',
      dest: 'APRS',
      info: '>${List.filled(111, 'A').join()}',
    );
    expect(clipped.length, 128);
    final sinceLastReceive = Stopwatch()..start();
    radio.receiveRf(clipped);
    expect(state.k10.rxTruncatedFrames, 1);
    expect(state.k10.rxFrames, 1);
    await radio.waitForTransmission();
    expect(sinceLastReceive.elapsedMilliseconds, greaterThanOrEqualTo(2000));
    expect(state.pendingK10TxCount, 0);
    expect(state.rfRelayCounts['tx-accepted'], 1);
  });

  test('K10 本机短信先发 ACK，不被同一帧数字中继抢占', () async {
    final (state, radio) = await fresh();
    state.mySsid = '5';
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        digis: ['WIDE1-1'], info: ':N0CALL-7 :hello{12345'));
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Hdlc.checkFcs(wire), isTrue);
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        'N0CALL-7>APALOC::N1ABC    :ack12345');
    expect(state.rfRelayCounts['ack-accepted'], 1);
  });

  test('K10 限频时暂存尚未发送的 ACK，断开即取消', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        digis: ['WIDE1-1'], info: '>DIGI test'));
    await radio.waitForTransmission();
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :hello{12345'));
    expect(state.pendingK10AckCount, 1);
    await state.k10.disconnect();
    expect(state.pendingK10AckCount, 0);
    expect(radio.transmitted, hasLength(1));
  });

  test('K10 预设只在确认后应用，不自动发射，断开即停止全局路由', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    expect(state.applyK10WorkMode(K10WorkMode.bluetoothTnc), isFalse);
    await state.k10.aprsSettings.read();
    expect(state.applyK10WorkMode(K10WorkMode.bluetoothTnc), isTrue);
    expect(state.dataSource, AppState.srcK10);
    expect(state.dataSourceMsg, AppState.srcK10);
    expect(state.posTxTargets, [AppState.srcK10]);
    expect(state.beaconEnabled, isFalse);
    expect(radio.transmitted, isEmpty);
    state.sendMessage('N1ABC', 'hello');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final frame = radio.transmitted.single;
    expect(Hdlc.checkFcs(frame), isTrue);
    expect(Ax25.decodeToTnc2(frame.sublist(0, frame.length - 2)),
        startsWith('N0CALL-7>APALOC::N1ABC    :hello'));
    expect(state.k10GlobalTxReady, isTrue);
    await state.k10.disconnect();
    expect(state.k10GlobalTxReady, isFalse);
    expect(state.dataSourceMsg, AppState.srcK10);
    expect(state.msgLinkUp, isFalse);
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.k10GlobalTxReady, isFalse);
  });

  test('K10 短信向导只接管消息，显示排队、设备接受和对方回执', () async {
    final (state, radio) = await fresh();
    state.enabledSources.clear();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    expect(state.useK10ForMessages(), isFalse);
    await state.k10.aprsSettings.read();

    final positionSource = state.dataSource;
    expect(state.useK10ForMessages(), isTrue);
    expect(state.dataSource, positionSource);
    expect(state.connected, isFalse);
    expect(state.msgLinkUp, isTrue);
    expect(state.sendMessage('N1ABC', List.filled(23, '你').join()), 'too-long');
    expect(state.sendMessage('invalid address', 'hello'), 'bad-format');
    expect(state.messages, isEmpty);
    final beforePackets = state.packets.length;
    expect(state.sendMessage(' n1abc ', 'hello'), isNull);
    final message = state.messages.single;
    expect(message.k10Tx, K10MessageTx.queued);
    expect(state.packets.length, beforePackets);
    expect(message.id, matches(r'^\d{5}$'));
    expect(state.sendMessage('N1ABC', 'next in queue'), isNull);
    final following = state.messages.first;
    expect(following.id, isNot(message.id));
    expect(state.packets.length, beforePackets);
    await radio.waitForTransmission();
    expect(state.k10.aprsSettings.txAcceptedCount, 1);
    expect(state.packets.length, beforePackets + 1);
    expect(message.k10Tx, K10MessageTx.accepted);
    expect(message.acked, isFalse);
    final reply = ':N0CALL-7 :ack${message.id}';
    radio.receiveRf(Ax25.encodeUi(source: 'N2ABC', dest: 'APRS', info: reply));
    expect(message.acked, isFalse);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS', info: reply));
    expect(message.acked, isTrue);
    expect(following.acked, isFalse);
  });

  test('K10 短信和回执使用电台身份，APRS-IS 保留 App 身份', () async {
    final (state, radio) = await fresh();
    state.myCall = 'N3ABC';
    state.mySsid = '5';
    state.acceptOtherSsidMsgs = false;
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.k10RadioCall, 'N0CALL-7');
    expect(state.useK10ForMessages(), isTrue);
    expect(state.msgSendCall, 'N0CALL-7');
    expect(state.lineForLink(AppState.srcK10, 'N3ABC-5>APRS:>fixture'),
        'N0CALL-7>APALOC:>fixture');
    expect(state.lineForLink(AppState.srcAprsIs, 'N3ABC-5>APRS:>fixture'),
        'N3ABC-5>APALOC,TCPIP*:>fixture');

    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-8 :different ssid'));
    expect(state.messages, isEmpty);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :to the radio'));
    expect(state.messages.single.to, 'N0CALL-7');
    expect(state.messages.single.text, 'to the radio');

    expect(state.sendMessage('N1ABC', 'hello'), isNull);
    final sent = state.messages.first;
    expect(sent.from, 'N0CALL-7');
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        startsWith('N0CALL-7>APALOC::N1ABC    :hello'));
    state.debugFeedLine('N1ABC>APRS::N3ABC-5  :ack${sent.id}');
    expect(sent.acked, isFalse);
    state.k10.onTextLine!('N1ABC>APRS::N0CALL-7 :ack${sent.id}');
    expect(sent.acked, isFalse);
    state.debugFeedLine('N1ABC>APRS::N0CALL-7 :ack${sent.id}');
    expect(sent.acked, isTrue);
    expect(state.rfMessageFeedback, RfStatus.ack);
  });

  test('发给独立电台呼号的邀请文本不会创建 App 群组', () async {
    final (state, radio) = await fresh();
    state.myCall = 'N3ABC';
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();

    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :INVITE N1ABC-G1 Fixture'));
    expect(state.chatGroups, isEmpty);
    expect(state.messages.single.text, 'INVITE N1ABC-G1 Fixture');
  });

  for (final useGroup in [false, true]) {
    test('K10 ${useGroup ? '群发文本' : '私聊位置'}使用电台呼号', () async {
      final (state, radio) = await fresh();
      state.myCall = 'N3ABC';
      state.k10.config.enabled = true;
      await state.k10.connect(k10TestRadio);
      await state.k10.aprsSettings.read();
      expect(state.useK10ForMessages(), isTrue);
      if (useGroup) {
        expect(state.sendGroupMessage('N2ABC-G1', 'fixture', groupId: 'fixture'), 1);
      } else {
        expect(state.sendLocation('N1ABC', 1.25, 2.5), isTrue);
      }
      await radio.waitForTransmission();
      final frame = radio.transmitted.single;
      expect(Ax25.decodeToTnc2(frame.sublist(0, frame.length - 2)), startsWith('N0CALL-7>'));
      expect(state.messages.single.from, 'N0CALL-7');
      expect(state.messages.single.k10Tx, K10MessageTx.accepted);
    });
  }

  testWidgets('K10 向导展示分开的身份并按用途导航', (tester) async {
    const shareEvents = MethodChannel('com.aprslocus/share_in_events');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(shareEvents, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(shareEvents, null));
    final (state, _) = (await tester.runAsync(() async {
      final (state, radio) = await fresh();
      state.mySsid = '5';
      state.k10.config.enabled = true;
      await state.k10.connect(k10TestRadio);
      await state.k10.aprsSettings.read();
      return (state, radio);
    }))!;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      locale: const Locale('en'),
      home: K10GuidePage(state: state),
    ));
    await tester.pumpAndSettle();
    final s = S.of(tester.element(find.byType(K10GuidePage)));
    expect(find.text('N0CALL-5 / N0CALL-7'), findsOneWidget);
    expect(find.text(s.k10GuideSeparateCalls), findsOneWidget);
    final enable = find.widgetWithText(FilledButton, s.k10SmsEnable);
    expect(tester.widget<FilledButton>(enable).onPressed, isNotNull);
    for (final (title, detail) in [
      (s.k10GuideBeaconTitle, s.k10GuideBeaconApp),
      (s.k10HistoryTitle, s.k10GuideHistoryHint),
      (s.rfRelayTitle, s.k10GuideGateHint),
    ]) {
      final heading = find.text(title).first;
      final instructions = find.text(detail);
      expect(instructions.hitTestable(), findsNothing);
      await tester.ensureVisible(heading);
      await tester.tap(heading.hitTestable());
      await tester.pumpAndSettle();
      await tester.ensureVisible(instructions);
      expect(instructions.hitTestable(), findsOneWidget);
    }
    final history = find.widgetWithText(OutlinedButton, s.k10HistoryTitle);
    await tester.ensureVisible(history);
    await tester.tap(history.hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(K10HistoryPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K10 链路拓扑随连接和收包更新', (tester) async {
    final (state, radio) = (await tester.runAsync(() => fresh()))!;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      locale: const Locale('en'),
      home: K10TopologyPage(state: state),
    ));
    expect(find.text('K10 Pro link topology'), findsOneWidget);
    expect(find.text('Bluetooth connected'), findsNothing);

    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    state.adoptK10Link(true);
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth connected'), findsOneWidget);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC', dest: 'APRS', info: '>topology test',
    ));
    state.reloadUi();
    await tester.pumpAndSettle();
    expect(find.text('Native packets received'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await state.k10.disconnect();
    state.adoptK10Link(false);
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth connected'), findsNothing);

    state.igateEnabled = true;
    state.setRfRelaySource(AppState.srcK10);
    await tester.binding.setSurfaceSize(const Size(390, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    final gateway = tester.getTopLeft(find.text('APRS-IS · iGate'));
    final app = tester.getTopLeft(find.text('APRSLocus'));
    final radioNode = tester.getTopLeft(find.text('UV-K10 Pro'));
    expect(gateway.dy, lessThan(app.dy));
    expect(app.dy, lessThan(radioNode.dy));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('消息页在仅 K10 在线时可发短信，超长时保留草稿', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    await tester.binding.setSurfaceSize(const Size(1100, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    try {
      await tester.pump();
      state.myCall = 'N0CALL';
      state.mySsid = '7';
      state.debugGrantConsent();
      state.enabledSources.clear();
      link.config.enabled = true;
      state.messages.add(AprsMsg('N1ABC', state.myFullCall, 'Hi', DateTime.now()));
      await tester.runAsync(() async {
        await link.connect(k10TestRadio);
        await link.aprsSettings.read();
      });
      expect(state.useK10ForMessages(), isTrue);
      expect(state.connected, isFalse);

      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: MessagesPage(state: state)),
      ));
      await tester.pumpAndSettle();
      final composer = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.textInputAction == TextInputAction.send,
      );
      final send = find.descendant(
        of: find.byTooltip(S.of(tester.element(composer)).send),
        matching: find.byIcon(Icons.send_rounded),
      );
      final draft = List.filled(23, '你').join();
      await tester.enterText(composer, draft);
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      expect(tester.widget<TextField>(composer).controller!.text, draft);
      expect(state.messages.where((m) => m.sent), isEmpty);

      await tester.enterText(composer, 'hello');
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      expect(tester.widget<TextField>(composer).controller!.text, isEmpty);
      expect(state.messages.first.text, 'hello');
      expect(state.messages.first.k10Tx,
          anyOf(K10MessageTx.queued, K10MessageTx.accepted));
      await tester.pump(const Duration(milliseconds: 450));
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
      await tester.pump(const Duration(milliseconds: 1300));
    }
  });

  test('K10 USB 写频保持已连接状态，不计入实时接收或网关', () async {
    final (state, _) = await fresh();
    state.enabledSources.clear();
    state.k10.config.enabled = true;
    const usb = TncDevice(id: '36b7:0001:fixture', kind: 'usb');

    await state.k10.connect(usb);
    state.adoptK10Link(true);
    expect(state.isUp(AppState.srcK10), isTrue);
    expect(state.rxActive, isFalse);
    expect(state.igateRfUp, isFalse);
    expect(state.rxSourceLabel, '—');

    await state.k10.disconnect();
    await state.k10.connect(k10TestRadio);
    state.adoptK10Link(true);
    expect(state.rxActive, isTrue);
    expect(state.igateRfUp, isTrue);
  });

  testWidgets('K10 自动重连会继续重试，恢复后可接收且退避重置', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    try {
      await tester.pump();
      state.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.adoptK10Link(true);

      radio.available = false;
      radio.dropConnection();
      expect(state.isUp(AppState.srcK10), isFalse);
      await tester.pump(const Duration(seconds: 7));
      expect(radio.connectionAttempts, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(radio.connectionAttempts, 2);
      expect(link.connected, isFalse);

      radio.available = true;
      await tester.pump(const Duration(seconds: 16));
      expect(radio.connectionAttempts, 3);
      expect(state.isUp(AppState.srcK10), isTrue);
      radio.receiveRf(Ax25.encodeUi(
        source: 'N1ABC',
        dest: 'APRS',
        info: '>back after reconnect',
      ));
      expect(link.rxNativeFrames, 1);
      expect(state.packets.first.raw, 'N1ABC>APRS:>back after reconnect');

      await tester.pump(const Duration(seconds: 35));
      radio.dropConnection();
      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 4);
      expect(state.isUp(AppState.srcK10), isTrue);

      radio.dropConnection();
      link.config.autoReconnect = false;
      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 4);
      expect(link.connected, isFalse);
    } finally {
      state.dispose();
    }
  });

  testWidgets('K10 保存 APRS 后重启，蓝牙恢复时自动连回', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    try {
      await tester.pump();
      state.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.adoptK10Link(true);
      radio.dropConnection();
      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 2);
      expect(link.connected, isTrue);

      final reading = link.aprsSettings.read();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      final original = await reading;
      final saving = link.aprsSettings.save(original, {
        K10AprsField.comment: 'saved before restart',
      });
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      final saved = await saving;
      expect(saved.config.value(K10AprsField.comment), 'saved before restart');
      final rebooting = link.rebootAfterAprsSave(saved);
      await tester.pump(const Duration(seconds: 1));
      await rebooting;
      expect(radio.rebootRequests, 1);
      expect(link.aprsSettings.lastSnapshot, isNull);
      expect(state.isUp(AppState.srcK10), isFalse);

      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 3);
      expect(link.connected, isFalse);
      radio.available = true;
      await tester.pump(const Duration(seconds: 16));
      expect(radio.connectionAttempts, 4);
      expect(state.isUp(AppState.srcK10), isTrue);
    } finally {
      state.dispose();
    }
  });

  testWidgets('K10 电台持续离线时，两分钟后停止发起重连', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    try {
      await tester.pump();
      state.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.adoptK10Link(true);
      radio.available = false;
      radio.dropConnection();
      for (final delay in [8, 16, 32, 32]) {
        await tester.pump(Duration(seconds: delay));
      }
      expect(radio.connectionAttempts, 5);
      await tester.pump(const Duration(minutes: 2));
      expect(radio.connectionAttempts, 5);
      expect(link.connected, isFalse);
    } finally {
      state.dispose();
    }
  });

  testWidgets('K10 多次短连共享重连窗口和退避', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    try {
      await tester.pump();
      state.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.adoptK10Link(true);
      for (final (delay, attempts) in [(8, 2), (16, 3), (32, 4)]) {
        radio.dropConnection();
        await tester.pump(Duration(seconds: delay - 1));
        expect(radio.connectionAttempts, attempts - 1);
        await tester.pump(const Duration(seconds: 1));
        expect(radio.connectionAttempts, attempts);
        expect(link.connected, isTrue);
        await tester.pump(const Duration(seconds: 30));
      }
      radio.dropConnection();
      await tester.pump(const Duration(minutes: 2));
      expect(radio.connectionAttempts, 4);
      expect(link.connected, isFalse);
      expect(await link.connect(k10TestRadio), isTrue);
      state.adoptK10Link(true);
      radio.dropConnection();
      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 6);
      expect(link.connected, isTrue);
    } finally {
      state.dispose();
    }
  });

  test('K10 离线中继预设与双向网关互斥，WIDE1-1 默认', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    expect(state.applyK10WorkMode(K10WorkMode.offlineDigi), isTrue);
    expect(state.rfDigipeater, isTrue);
    expect(state.rfWideLimit, 1);
    expect(state.igateEnabled, isFalse);
    expect(state.igateTwoWay, isFalse);
    expect(state.k10ForwardArmed, isTrue);
    expect(state.applyK10WorkMode(K10WorkMode.twoWayGate), isTrue);
    expect(state.igateTwoWay, isTrue);
    expect(state.rfDigipeater, isFalse);
    expect(radio.transmitted, isEmpty);
  });

  test('K10 消息下行成功后，缓存的发件人位置进入低优先级队列', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    state.setIgateTwoWay(true);
    state.k10.onLine!('N1ABC>APRS:>local RF station');
    state.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER:!4807.20N/01130.00E>');
    expect(radio.transmitted, isEmpty);
    state.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(radio.transmitted, hasLength(1));
    expect(state.pendingK10TxCount, 1);
    await state.k10.disconnect();
    expect(state.pendingK10TxCount, 0);
  });

  test('已在互联网出现的收件人不下行到 K10', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    state.setIgateTwoWay(true);
    state.k10.onLine!('N1ABC>APRS:>local RF station');
    state.debugFeedLine('N1ABC>APRS,TCPIP*,qAC,SERVER:>online');
    state.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, isEmpty);
    expect(state.igateLastReject, 'recipient-not-local-rf-only');
  });

  test('五位消息编号沿原始射频链路 ACK，不走网络或其他电台', () async {
    final (state, _) = await fresh();
    state.enabledSources.add(AppState.srcTnc);
    state.tnc.connected = true;
    state.debugSetLinkUp(AppState.srcTnc, true);
    state.tnc.onLine!('N1ABC>APRS::N0CALL-7 :hello{12345');
    await Future<void>.delayed(Duration.zero);
    expect(
      Ax25.decodeToTnc2(state.tnc.frames.single),
      'N0CALL-7>APALOC::N1ABC    :ack12345',
    );
    expect(state.audio.frames, isEmpty);
  });

  test('第三方封装下发的消息也从原射频链路回复完整 ACK', () async {
    final (state, _) = await fresh();
    state.enabledSources.add(AppState.srcTnc);
    state.tnc.connected = true;
    state.debugSetLinkUp(AppState.srcTnc, true);
    state.tnc.onLine!(
      'N1GATE>APRS:}N1ABC>APRS,TCPIP,N1GATE*::N0CALL-7 :hello{54321',
    );
    await Future<void>.delayed(Duration.zero);
    expect(
      Ax25.decodeToTnc2(state.tnc.frames.single),
      'N0CALL-7>APALOC::N1ABC    :ack54321',
    );
    expect(state.audio.frames, isEmpty);
  });

  test('反馈使用公共解包管线接受第三方 ACK 和单向网关 qAr', () async {
    final (state, _) = await fresh();
    state.setRfOptions(feedback: true);
    state.noteK10Tx('N0CALL-7>APALOC::N1ABC    :test{12345', kind: 'message');
    state.debugFeedLine(
      'N1GATE>APRS:}N1ABC>APRS,TCPIP,N1GATE*::N0CALL-7 :ack12345',
    );
    expect(state.rfMessageFeedback, RfStatus.ack);
    state.noteK10Tx('N0CALL-7>APALOC::N1ABC    :test{54321', kind: 'message');
    state.debugFeedLine(
      'N1GATE>APRS:}N1ABC>APRS,TCPIP,N1GATE*::N0CALL-7 :rej54321',
    );
    expect(state.rfMessageFeedback, RfStatus.rej);
    state.noteK10Tx('N0CALL-7>APALOC:!test');
    state.debugFeedLine('N0CALL-7>APALOC,qAr,N1GATE:!test');
    expect(state.rfFeedback, RfStatus.ingress);
  });

  test('网关下行复用全局开关并按射频链路 heard 列表隔离', () async {
    final (state, _) = await fresh();
    state.enabledSources.addAll([AppState.srcTnc, AppState.srcAudio]);
    state.tnc.connected = state.audio.connected = true;
    state.debugSetLinkUp(AppState.srcTnc, true);
    state.debugSetLinkUp(AppState.srcAudio, true);
    state.setRfRelaySource(AppState.srcTnc);
    state.tnc.onLine!('N1ABC>APRS:>online');
    const message = 'N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello';
    state.debugFeedLine(message);
    expect(state.tnc.frames, isEmpty);
    state.setIgateTwoWay(true);
    state.debugFeedLine(message);
    await Future<void>.delayed(Duration.zero);
    expect(state.tnc.frames, hasLength(1));
    expect(
      Ax25.decodeToTnc2(state.tnc.frames.single),
      contains(':}N2ABC>APRS,TCPIP,N0CALL-7*:'),
    );
    expect(state.igateToRf, 1);
    expect(state.audio.frames, isEmpty);
    state.setRfRelaySource(AppState.srcAudio);
    state.debugFeedLine(message);
    expect(state.audio.frames, isEmpty);
  });

  test('远端合成台站经网络向本地 K10 附近台站发短信和信标', () async {
    final (state, radio) = await fresh();
    state.myCall = 'N3ABC';
    state.mySsid = '5';
    state.debugFeedLine('# logresp ${state.myFullCall} verified');
    expect(RfRelay.validCall('TOOLONG'), isFalse);
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.setK10Mode('app');
    state.setRfRelaySource(AppState.srcK10);
    state.armK10Forwarding(true);
    state.setIgateTwoWay(true);
    const message = 'N2ABC-5>APALOC,TCPIP*,qAC,SERVER::N1ABC    :hello';
    state.debugFeedLine(message);
    expect(radio.transmitted, isEmpty);
    state.k10.onLine!('N1ABC>APRS:>local RF station');
    expect(state.igateHeardCount, 1);
    state.debugFeedLine(message);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, hasLength(1));
    expect(
      Ax25.decodeToTnc2(
        radio.transmitted.single.sublist(0, radio.transmitted.single.length - 2)),
      'N0CALL-7>APALOC:}N2ABC-5>APALOC,TCPIP,N0CALL-7*::N1ABC    :hello',
    );
    expect(state.rfDigipeater, isFalse);
    expect(state.igateToRf, 1);
    state.debugFeedLine('N2ABC-5>APALOC,TCPIP*:!4807.20N/01130.00E>');
    expect(radio.transmitted, hasLength(1));
    state.setRfOptions(calls: {'N2ABC-5'});
    expect(state.rfForwardCalls, contains('N2ABC-5'));
    expect(state.filterString, contains('t/m'));
  });

  test('远端位置只在听到本地台站并添加合成测试呼号白名单后下发', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.setK10Mode('app');
    state.setRfRelaySource(AppState.srcK10);
    state.armK10Forwarding(true);
    state.setIgateTwoWay(true);
    const position = 'N2ABC-5>APALOC,TCPIP*:!4807.20N/01130.00E>';
    state.debugFeedLine(position);
    expect(radio.transmitted, isEmpty);
    state.k10.onLine!('N1ABC>APRS:>local RF station');
    state.debugFeedLine(position);
    expect(radio.transmitted, isEmpty);
    state.setRfOptions(calls: {'N2ABC-5'});
    state.debugFeedLine(position);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, hasLength(1));
    expect(Ax25.decodeToTnc2(
        radio.transmitted.single.sublist(0, radio.transmitted.single.length - 2)),
        'N0CALL-7>APALOC:}N2ABC-5>APALOC,TCPIP,N0CALL-7*:!4807.20N/01130.00E>');
    expect(state.rfDigipeater, isFalse);
  });
}
