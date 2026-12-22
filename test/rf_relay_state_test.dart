import 'dart:async';
import 'dart:typed_data';

import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/model/device/audio_config.dart';


import 'package:aprslocus/ui/scenes/devices/device_page.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/model/device/k10_config.dart';
import 'package:aprslocus/model/device/k10_aprs_config.dart';
import 'package:aprslocus/ui/scenes/devices/k10_history_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_usage_page.dart';

import 'package:aprslocus/ui/scenes/messages/messages_page.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart' show TncDevice;

import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/link_test_repository.dart';
import 'package:aprslocus/domain/repositories/k10_repository.dart';
import 'package:aprslocus/domain/repositories/k10_usage_repository.dart';
import 'package:aprslocus/domain/repositories/acn_repository.dart';
import 'package:aprslocus/domain/repositories/audio_device_repository.dart';
import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:aprslocus/domain/repositories/device_links_repository.dart';
import 'package:aprslocus/domain/repositories/group_repository.dart';
import 'package:aprslocus/domain/repositories/health_repository.dart';
import 'package:aprslocus/domain/repositories/ic705_device_repository.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:aprslocus/domain/repositories/link_source_repository.dart';
import 'package:aprslocus/domain/repositories/location_repository.dart';
import 'package:aprslocus/domain/repositories/message_repository.dart';
import 'package:aprslocus/domain/repositories/on_air_repository.dart';
import 'package:aprslocus/domain/repositories/rig_repository.dart';
import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/domain/repositories/system_ui_repository.dart';
import 'package:aprslocus/domain/repositories/ui_intent_repository.dart';
import 'package:aprslocus/ui/scenes/devices/device_overview_view_model.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/repositories/satellite_settings_repository.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:provider/provider.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/model/device/tnc_config.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

import 'support/k10_transport.dart';
import 'package:aprslocus/domain/radio/afsk_codec.dart';
import 'package:aprslocus/model/consent.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';
import 'package:aprslocus/domain/radio/rf_relay_controller.dart';

class _Radio extends K10TestTransport {
  _Radio({this.version = '8.01.49'}) {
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
        response = Uint8List(56)..setAll(4, version.codeUnits);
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
          if (dropTxReply) return;
        }
      }
      ByteData.sublistView(response)
        ..setUint16(0, command + 1, Endian.little)
        ..setUint16(2, response.length - 4, Endian.little);
      onBytes!(wrapK10TestFrame(response));
      if (command == 0x02BC) afterHello?.call();
    };
  }

  final String version;
  bool dropTxReply = false;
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

class _State extends AppContainer {
  _State._(
    this.k10,
    this.tnc,
    this.audio, {
    required super.packetRepository,
    required super.preferencesDao,
    required super.satelliteSettings,
  }) : super(k10Link: k10, tncLink: tnc, audioLink: audio, skipTimers: true);

  factory _State(K10Link k10, _Tnc tnc, _Audio audio) {
    final prefs = PreferencesDao(FakeKeyValueStore());
    return _State._(
      k10,
      tnc,
      audio,
      packetRepository: InMemoryPacketRepository(),
      preferencesDao: prefs,
      satelliteSettings: SatelliteSettingsRepository(prefs),
    );
  }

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
    state.identityRepository.myCall = 'N0CALL';
    state.identityRepository.mySsid = '7';
    if (consent) state.gateRepository.debugGrantConsent();
    state.wiring.debugFeedLine('# logresp ${state.identityRepository.myFullCall} verified');
    addTearDown(state.dispose);
    return (state, radio);
  }

  testWidgets('公共设备页提供折叠中继入口，并可选择所有射频适配器', (tester) async {
    final (state, _) = (await tester.runAsync(() => fresh()))!;
    final vm = DeviceOverviewViewModel(
      rfRelay: state.rfRelayAndIgateCoordinator,
      igate: state.rfRelayAndIgateCoordinator,
      linkSource: state.linkOrchestrator,
      links: state.linkOrchestrator,
      aprsIs: state.linkOrchestrator,
      acn: state.linkOrchestrator,
      k10Tx: state.rfRelayAndIgateCoordinator,
      log: state.logStore,
      stats: state.stationCoordinator,
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<GuideRepository>.value(
              value: state.guideRepository),
          ListenableProvider<LinkTestRepository>.value(
              value: state.linkTestRepository),
          ListenableProvider<LinkSourceRepository>.value(
              value: state.linkOrchestrator),
          ListenableProvider<AcnRepository>.value(
              value: state.linkOrchestrator),
          ListenableProvider<DeviceLinksRepository>.value(
              value: state.linkOrchestrator),
          ListenableProvider<AudioDeviceRepository>.value(
              value: state.linkOrchestrator),
          ListenableProvider<Ic705DeviceRepository>.value(
              value: state.linkOrchestrator),
          ListenableProvider<K10TxRepository>.value(
              value: state.rfRelayAndIgateCoordinator),
          ListenableProvider<HealthRepository>.value(
              value: state.healthCoordinator),
          ListenableProvider<LocationRepository>.value(
              value: state.locationRepository),
          ListenableProvider<RigRepository>.value(value: state.rigController),
        ],
        child: MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          locale: const Locale('en'),
          home: DeviceOverviewPage(viewModel: vm),
        ),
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
          widget.items?.any((item) => item.value == AppContainer.srcK10) == true &&
          widget.items?.any((item) => item.value == AppContainer.srcAudio) == true,
    );
    expect(selector, findsOneWidget);
    await tester.ensureVisible(selector);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('公共中继在 TNC 与音频使用同一规则，保留原始信息字节', () async {
    for (final source in [AppContainer.srcTnc, AppContainer.srcAudio]) {
      final (state, _) = await fresh();
      state.linkOrchestrator.enabledSources.add(source);
      state.tnc.connected = state.audio.connected = true;
      state.linkOrchestrator.debugSetLinkUp(source, true);
      state.rfRelayAndIgateCoordinator.setRfRelaySource(source);
      state.rfRelayAndIgateCoordinator.setRfOptions(digi: true);
      final frame = Ax25.encodeUi(
        source: 'N1ABC',
        dest: 'APRS',
        digis: ['WIDE1-1'],
        info: '!test',
      )..addAll([0xff, 0x81]);
      if (source == AppContainer.srcTnc) {
        state.tnc.debugEmitRawAprsFrame(frame);
      } else {
        state.audio.debugEmitRawAprsFrame(frame);
      }
      await Future<void>.delayed(Duration.zero);
      final frames = source == AppContainer.srcTnc
          ? state.tnc.frames
          : state.audio.frames;
      expect(frames, hasLength(1));
      expect(frames.single.sublist(21), frame.sublist(21));
      expect(Ax25.readAddress(frames.single, 14), ('N0CALL', 7, true));
      state.tnc.debugEmitRawAprsFrame(frame);
      state.audio.debugEmitRawAprsFrame(frame);
      expect(frames, hasLength(1));
      state.linkOrchestrator.adoptDeviceLink(source, false);
      expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    }
  });

  test('没有转发授权不启用公共中继', () async {
    final (state, _) = await fresh(consent: false);
    state.rfRelayAndIgateCoordinator.setRfOptions(digi: true);
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    expect(
      state.gateRepository.pendingConsent,
      containsAll([ConsentScope.rf, ConsentScope.igate]),
    );
  });

  test('待同意时切换链路或断开，旧回调不能重新开启中继', () async {
    final (state, _) = await fresh(consent: false);
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcTnc);
    state.rfRelayAndIgateCoordinator.setRfOptions(digi: true);
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcAudio);
    await state.gateRepository.acceptConsent({ConsentScope.rf, ConsentScope.igate});
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
  });

  test('本链路断开和撤回授权清除中继与排队状态', () async {
    final (state, _) = await fresh();
    state.linkOrchestrator.enabledSources.add(AppContainer.srcTnc);
    state.tnc.connected = true;
    state.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcTnc);
    state.rfRelayAndIgateCoordinator.setRfOptions(digi: true, feedback: true);
    await state.gateRepository.revokeConsent(ConsentScope.igate);
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    expect(state.rfRelayAndIgateCoordinator.rfFeedbackEnabled, isFalse);
    expect(state.rfRelayAndIgateCoordinator.rfForwardCalls, isEmpty);
  });

  test('K10 缓存成功读回，手动断开清除授权且重连不恢复', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    final snapshot = await state.k10.aprsSettings.read();
    expect(state.k10.aprsSettings.lastSnapshot, same(snapshot));
    state.rfRelayAndIgateCoordinator.setK10Mode('app');
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcK10);
    state.rfRelayAndIgateCoordinator.armK10Forwarding(true);
    state.rfRelayAndIgateCoordinator.setRfOptions(digi: true, ack: true);
    state.k10.debugEmitRawAprsFrame(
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
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    expect(state.rfRelayAndIgateCoordinator.k10ForwardArmed, isFalse);
    expect(state.rfRelayAndIgateCoordinator.rfAutoAck, isFalse);
    expect(state.k10.aprsSettings.lastSnapshot, isNull);
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.rfRelayAndIgateCoordinator.k10ForwardArmed, isFalse);
  });

  Future<void> armK10(_State state) async {
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.rfRelayAndIgateCoordinator.setK10Mode('app');
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcK10);
    state.rfRelayAndIgateCoordinator.armK10Forwarding(true);
    state.rfRelayAndIgateCoordinator.setRfOptions(digi: true, ack: true);
    expect(state.rfRelayAndIgateCoordinator.k10ForwardArmed, isTrue);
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
    expect(state.rfRelayAndIgateCoordinator.rfRelayCounts['tx-accepted'], 1);
    expect(state.rfRelayAndIgateCoordinator.rfRelayStatus, RfStatus.txAccepted);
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
    expect(state.rfRelayAndIgateCoordinator.rfRelayCounts['tx-accepted'], 1);
    expect(state.k10.aprsSettings.pendingTxCount, 0);
  });

  test('K10 等待收发切换的 ACK 不挡住手动短信', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.rfRelayAndIgateCoordinator.applyK10WorkMode(K10WorkMode.bluetoothTnc), isTrue);
    state.rfRelayAndIgateCoordinator.setRfOptions(ack: true);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC',
      dest: 'APRS',
      info: ':N0CALL-7 :hello{12345',
    ));
    await Future<void>.delayed(Duration.zero);
    expect(state.k10.aprsSettings.pendingAckCount, 1);
    state.messagingCoordinator.sendMessage('N2ABC', 'manual message');
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        startsWith('N0CALL-7>APALOC::N2ABC    :manual message'));
    expect(state.k10.aprsSettings.pendingAckCount, 1);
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
    expect(state.k10.aprsSettings.pendingTxCount, 0);
    expect(state.rfRelayAndIgateCoordinator.rfRelayCounts['tx-accepted'], 1);
  });

  test('K10 本机短信先发 ACK，不被同一帧数字中继抢占', () async {
    final (state, radio) = await fresh();
    state.identityRepository.mySsid = '5';
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        digis: ['WIDE1-1'], info: ':N0CALL-7 :hello{12345'));
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Hdlc.checkFcs(wire), isTrue);
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        'N0CALL-7>APALOC::N1ABC    :ack12345');
    expect(state.rfRelayAndIgateCoordinator.rfRelayCounts['ack-accepted'], 1);
  });

  test('K10 限频时暂存尚未发送的 ACK，断开即取消', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        digis: ['WIDE1-1'], info: '>DIGI test'));
    await radio.waitForTransmission();
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :hello{12345'));
    await Future<void>.delayed(Duration.zero);
    expect(state.k10.aprsSettings.pendingAckCount, 1);
    await state.k10.disconnect();
    expect(state.k10.aprsSettings.pendingAckCount, 0);
    expect(radio.transmitted, hasLength(1));
  });

  test('K10 预设只在确认后应用，不自动发射，断开即停止全局路由', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    expect(state.rfRelayAndIgateCoordinator.applyK10WorkMode(K10WorkMode.bluetoothTnc), isFalse);
    await state.k10.aprsSettings.read();
    expect(state.rfRelayAndIgateCoordinator.applyK10WorkMode(K10WorkMode.bluetoothTnc), isTrue);
    expect(state.linkOrchestrator.dataSource, AppContainer.srcK10);
    expect(state.linkOrchestrator.dataSourceMsg, AppContainer.srcK10);
    expect(state.linkOrchestrator.posTxTargets, [AppContainer.srcK10]);
    expect(state.beaconCoordinator.beaconEnabled, isFalse);
    expect(radio.transmitted, isEmpty);
    state.messagingCoordinator.sendMessage('N1ABC', 'hello');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final frame = radio.transmitted.single;
    expect(Hdlc.checkFcs(frame), isTrue);
    expect(Ax25.decodeToTnc2(frame.sublist(0, frame.length - 2)),
        startsWith('N0CALL-7>APALOC::N1ABC    :hello'));
    expect(state.rfRelayAndIgateCoordinator.k10GlobalTxReady, isTrue);
    await state.k10.disconnect();
    expect(state.rfRelayAndIgateCoordinator.k10GlobalTxReady, isFalse);
    expect(state.linkOrchestrator.dataSourceMsg, AppContainer.srcK10);
    expect(state.linkOrchestrator.msgLinkUp, isFalse);
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.rfRelayAndIgateCoordinator.k10GlobalTxReady, isFalse);
  });

  test('K10 短信向导只接管消息，显示排队、设备接受和对方回执', () async {
    final (state, radio) = await fresh();
    state.linkOrchestrator.enabledSources.clear();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    expect(state.rfRelayAndIgateCoordinator.useK10ForMessages(), isFalse);
    await state.k10.aprsSettings.read();

    final positionSource = state.linkOrchestrator.dataSource;
    expect(state.rfRelayAndIgateCoordinator.useK10ForMessages(), isTrue);
    expect(state.linkOrchestrator.dataSource, positionSource);
    expect(state.linkOrchestrator.connected, isFalse);
    expect(state.linkOrchestrator.msgLinkUp, isTrue);
    expect(state.messagingCoordinator.sendMessage('N1ABC', List.filled(23, '你').join()), 'too-long');
    expect(state.messagingCoordinator.sendMessage('invalid address', 'hello'), 'bad-format');
    expect(state.messagingCoordinator.messages, isEmpty);
    final beforePackets = state.stationCoordinator.packets.length;
    expect(state.messagingCoordinator.sendMessage(' n1abc ', 'hello'), isNull);
    final message = state.messagingCoordinator.messages.single;
    expect(message.k10Tx, K10MessageTx.queued);
    expect(state.stationCoordinator.packets.length, beforePackets);
    expect(message.id, matches(r'^\d{5}$'));
    expect(state.messagingCoordinator.sendMessage('N1ABC', 'next in queue'), isNull);
    final following = state.messagingCoordinator.messages.first;
    expect(following.id, isNot(message.id));
    expect(state.stationCoordinator.packets.length, beforePackets);
    await radio.waitForTransmission();
    expect(state.k10.aprsSettings.txAcceptedCount, 1);
    expect(state.stationCoordinator.packets.length, beforePackets + 1);
    expect(message.k10Tx, K10MessageTx.accepted);
    expect(message.acked, isFalse);
    final reply = ':N0CALL-7 :ack${message.id}';
    radio.receiveRf(Ax25.encodeUi(source: 'N2ABC', dest: 'APRS', info: reply));
    expect(message.acked, isFalse);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS', info: reply));
    await Future<void>.delayed(Duration.zero);
    expect(message.acked, isTrue);
    expect(following.acked, isFalse);
  });

  test('K10 短信和回执使用电台身份，APRS-IS 保留 App 身份', () async {
    final (state, radio) = await fresh();
    state.identityRepository.myCall = 'N3ABC';
    state.identityRepository.mySsid = '5';
    state.messagingCoordinator.acceptOtherSsidMsgs = false;
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    expect(state.rfRelayAndIgateCoordinator.k10RadioCall, 'N0CALL-7');
    expect(state.rfRelayAndIgateCoordinator.useK10ForMessages(), isTrue);
    expect(state.messagingCoordinator.msgSendCall, 'N0CALL-7');
    expect(state.linkOrchestrator.lineForLink(AppContainer.srcK10, 'N3ABC-5>APRS:>fixture'),
        'N0CALL-7>APALOC:>fixture');
    expect(state.linkOrchestrator.lineForLink(AppContainer.srcAprsIs, 'N3ABC-5>APRS:>fixture'),
        'N3ABC-5>APALOC,TCPIP*:>fixture');

    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-8 :different ssid'));
    await Future<void>.delayed(Duration.zero);
    expect(state.messagingCoordinator.messages, isEmpty);
    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :to the radio'));
    await Future<void>.delayed(Duration.zero);
    expect(state.messagingCoordinator.messages.single.to, 'N0CALL-7');
    expect(state.messagingCoordinator.messages.single.text, 'to the radio');

    expect(state.messagingCoordinator.sendMessage('N1ABC', 'hello'), isNull);
    final sent = state.messagingCoordinator.messages.first;
    expect(sent.from, 'N0CALL-7');
    await radio.waitForTransmission();
    final wire = radio.transmitted.single;
    expect(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2)),
        startsWith('N0CALL-7>APALOC::N1ABC    :hello'));
    state.wiring.debugFeedLine('N1ABC>APRS::N3ABC-5  :ack${sent.id}');
    expect(sent.acked, isFalse);
    final rfCount = state.rfRelayAndIgateCoordinator.igateRfSeen;
    for (final wrong in [
      'N2ABC>APRS::N0CALL-7 :ack${sent.id}',
      'N1ABC>APRS::N0CALL-8 :ack${sent.id}',
      'N1ABC>APRS::N0CALL-7 :ackWRONG',
    ]) {
      radio.onBytes!(wrapK10TestFrame(wrong.codeUnits));
    }
    await Future<void>.delayed(Duration.zero);
    expect(sent.acked, isFalse);
    radio.onBytes!(wrapK10TestFrame(
      'N1ABC>APRS::N0CALL-7 :ACK${sent.id}}'.codeUnits,
    ));
    await Future<void>.delayed(Duration.zero);
    expect(sent.acked, isTrue);
    expect(sent.k10Tx, K10MessageTx.accepted);
    expect(state.rfRelayAndIgateCoordinator.igateRfSeen, rfCount);
    expect(state.rfRelayAndIgateCoordinator.rfMessageFeedback, RfStatus.ack);
    state.rfRelayAndIgateCoordinator.noteRfTx(
      'N0CALL-7>APALOC::N2ABC    :next{NEXT',
    );
    radio.onBytes!(wrapK10TestFrame(
      'N1ABC>APRS::N0CALL-7 :ack${sent.id}'.codeUnits,
    ));
    await Future<void>.delayed(Duration.zero);
    expect(
      state.rfRelayAndIgateCoordinator.rfMessageFeedback,
      RfStatus.waitingAck,
    );
    final networkMessage = AprsMsg(
      'N3ABC-5', 'N1ABC', 'network fixture', DateTime.now(),
      sent: true, id: 'IN001',
    );
    state.messagingCoordinator.messages.add(networkMessage);
    const networkAck = 'N1ABC>APRS::N3ABC-5  :ackIN001';
    radio.onBytes!(wrapK10TestFrame(networkAck.codeUnits));
    await Future<void>.delayed(Duration.zero);
    expect(networkMessage.acked, isFalse);
    state.wiring.debugFeedLine(networkAck);
    expect(networkMessage.acked, isTrue);
  });

  test('K10 短信排队重发时收到回执，取消还未发送的重发', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    final relay = state.rfRelayAndIgateCoordinator;
    final messaging = state.messagingCoordinator;
    expect(relay.useK10ForMessages(), isTrue);
    expect(messaging.sendMessage('N1ABC', 'fixture'), isNull);
    final sent = messaging.messages.single;
    await radio.waitForTransmission();
    expect(messaging.resendMessage(sent), isTrue);
    expect(state.k10.aprsSettings.pendingTxCount, 1);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC', dest: 'APRS', info: ':N0CALL-7 :ack${sent.id}',
    ));
    for (var attempt = 0;
        attempt < 20 && state.k10.aprsSettings.pendingTxCount != 0;
        attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(sent.acked, isTrue);
    expect(sent.k10Tx, K10MessageTx.accepted);
    expect(state.k10.aprsSettings.pendingTxCount, 0);
    expect(radio.transmitted, hasLength(1));
    expect(relay.rfRelayCounts['tx-error'], isNull);
  });

  for (final version in ['8.01.49', '8.01.53']) {
    testWidgets('K10 $version 空口 ACK 先到且蓝牙应答丢失，保留确认并恢复发射', (tester) async {
      final radio = _Radio(version: version)..dropTxReply = true;
      final state = _State(K10Link(transport: radio), _Tnc(), _Audio());
      try {
        await tester.pump();
        state.identityRepository.myCall = 'N3ABC';
        state.identityRepository.mySsid = '5';
        state.gateRepository.debugGrantConsent();
        state.k10.config.enabled = true;
        await state.k10.connect(k10TestRadio);
        final reading = state.k10.aprsSettings.read();
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        final snapshot = await reading;
        final rf = state.rfRelayAndIgateCoordinator;
        expect(rf.useK10ForMessages(), isTrue);
        expect(state.messagingCoordinator.sendMessage('N1ABC', 'fixture'), isNull);
        final sent = state.messagingCoordinator.messages.single;
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 150));
          if (radio.transmitted.isNotEmpty) break;
        }
        expect(radio.transmitted, hasLength(1));
        radio.receiveRf(Ax25.encodeUi(
          source: 'N1ABC', dest: 'APRS', info: ':N0CALL-7 :ack${sent.id}',
        ));
        await tester.pump();
        expect(sent.acked, isTrue);
        expect(sent.k10Tx, K10MessageTx.accepted);
        await tester.pump(const Duration(seconds: 10));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 150));
        }
        expect(sent.k10Tx, K10MessageTx.accepted);
        expect(rf.rfMessageFeedback, RfStatus.ack);
        expect(rf.k10GlobalTxReady, isTrue);
        expect(state.k10.aprsSettings.lastSnapshot, same(snapshot));
        expect(rf.rfRelayCounts['tx-accepted'], 1);
        expect(rf.rfRelayCounts['tx-error'], isNull);
        expect(radio.connectionAttempts, 1);
        expect(radio.transmitted, hasLength(1));
      } finally {
        state.dispose();
      }
    });
  }

  test('发给独立电台呼号的邀请文本不会创建 App 群组', () async {
    final (state, radio) = await fresh();
    state.identityRepository.myCall = 'N3ABC';
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();

    radio.receiveRf(Ax25.encodeUi(source: 'N1ABC', dest: 'APRS',
        info: ':N0CALL-7 :INVITE N1ABC-G1 Fixture'));
    await Future<void>.delayed(Duration.zero);
    expect(state.groupChatCoordinator.chatGroups, isEmpty);
    expect(state.messagingCoordinator.messages.single.text,
        'INVITE N1ABC-G1 Fixture');
  });

  for (final useGroup in [false, true]) {
    test('K10 ${useGroup ? '群发文本' : '私聊位置'}使用电台呼号', () async {
      final (state, radio) = await fresh();
      state.identityRepository.myCall = 'N3ABC';
      state.k10.config.enabled = true;
      await state.k10.connect(k10TestRadio);
      await state.k10.aprsSettings.read();
      expect(state.rfRelayAndIgateCoordinator.useK10ForMessages(), isTrue);
      if (useGroup) {
        expect(state.groupChatCoordinator.sendGroupMessage('N2ABC-G1', 'fixture', groupId: 'fixture'), 1);
      } else {
        expect(state.messagingCoordinator.sendLocation('N1ABC', 1.25, 2.5), isTrue);
      }
      await radio.waitForTransmission();
      final frame = radio.transmitted.single;
      expect(Ax25.decodeToTnc2(frame.sublist(0, frame.length - 2)), startsWith('N0CALL-7>'));
      expect(state.messagingCoordinator.messages.single.from, 'N0CALL-7');
      expect(state.messagingCoordinator.messages.single.k10Tx, K10MessageTx.accepted);
    });
  }

  testWidgets('K10 向导展示分开的身份并按用途导航', (tester) async {
    const shareEvents = MethodChannel('com.aprslocus/share_in_events');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(shareEvents, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(shareEvents, null));
    final (state, _) = (await tester.runAsync(() async {
      final (state, radio) = await fresh();
      state.identityRepository.mySsid = '5';
      state.k10.config.enabled = true;
      await state.k10.connect(k10TestRadio);
      await state.k10.aprsSettings.read();
      return (state, radio);
    }))!;
    await tester.pumpWidget(MultiProvider(
      providers: [
        ListenableProvider<K10UsageRepository>.value(
            value: state.rfRelayAndIgateCoordinator),
        ListenableProvider<K10Repository>.value(
            value: state.rfRelayAndIgateCoordinator),
        ListenableProvider<K10TxRepository>.value(
            value: state.rfRelayAndIgateCoordinator),
      ],
      child: MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: const K10GuidePage(),
      ),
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
    await tester.pumpWidget(ListenableProvider<K10UsageRepository>.value(
      value: state.rfRelayAndIgateCoordinator,
      child: MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        locale: const Locale('en'),
        home: const K10TopologyPage(),
      ),
    ));
    expect(find.text('K10 Pro link topology'), findsOneWidget);
    expect(find.text('Bluetooth connected'), findsNothing);

    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    state.linkOrchestrator.adoptK10Link(true);
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth connected'), findsOneWidget);
    radio.receiveRf(Ax25.encodeUi(
      source: 'N1ABC', dest: 'APRS', info: '>topology test',
    ));
    state.uiSettingsRepository.reloadUi();
    await tester.pumpAndSettle();
    expect(find.text('Native packets received'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await state.k10.disconnect();
    state.linkOrchestrator.adoptK10Link(false);
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth connected'), findsNothing);

    state.rfRelayAndIgateCoordinator.igateEnabled = true;
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcK10);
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
      state.identityRepository.myCall = 'N0CALL';
      state.identityRepository.mySsid = '7';
      state.gateRepository.debugGrantConsent();
      state.linkOrchestrator.enabledSources.clear();
      link.config.enabled = true;
      state.messagingCoordinator.messages.add(AprsMsg('N1ABC', state.identityRepository.myFullCall, 'Hi', DateTime.now()));
      await tester.runAsync(() async {
        await link.connect(k10TestRadio);
        await link.aprsSettings.read();
      });
      expect(state.rfRelayAndIgateCoordinator.useK10ForMessages(), isTrue);
      expect(state.linkOrchestrator.connected, isFalse);

      await tester.pumpWidget(MultiProvider(
        providers: [
          ListenableProvider<GuideRepository>.value(value: state.guideRepository),
          ListenableProvider<MessageRepository>.value(
            value: state.messagingCoordinator,
          ),
          ListenableProvider<GroupRepository>.value(
            value: state.groupChatCoordinator,
          ),
          ListenableProvider<StationStatsRepository>.value(
            value: state.stationCoordinator,
          ),
          ListenableProvider<StationDetailRepository>.value(
            value: state.stationCoordinator,
          ),
          ListenableProvider<IdentityRepository>.value(
            value: state.identityRepository,
          ),
          ListenableProvider<LocationRepository>.value(
            value: state.locationRepository,
          ),
          ListenableProvider<BeaconRepository>.value(
            value: state.beaconCoordinator,
          ),
          ListenableProvider<K10UsageRepository>.value(
            value: state.rfRelayAndIgateCoordinator,
          ),
          ListenableProvider<K10TxRepository>.value(
            value: state.rfRelayAndIgateCoordinator,
          ),
          ListenableProvider<OnAirRepository>.value(
            value: state.beaconCoordinator,
          ),
          InheritedProvider<UiIntentRepository>.value(
            value: state.uiIntent,
          ),
          InheritedProvider<SystemUiRepository>.value(
            value: state.uiSettingsRepository,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: MessagesPage()),
        ),
      ));
      await tester.pumpAndSettle();
      state.rfRelayAndIgateCoordinator.useK10ForMessages();
      await tester.pump();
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
      expect(state.messagingCoordinator.messages.where((m) => m.sent), isEmpty);
      ScaffoldMessenger.of(tester.element(composer)).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.enterText(composer, 'hello');
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      expect(tester.widget<TextField>(composer).controller!.text, isEmpty);
      expect(state.messagingCoordinator.messages.first.text, 'hello');
      expect(state.messagingCoordinator.messages.first.k10Tx,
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
    state.linkOrchestrator.enabledSources.clear();
    state.k10.config.enabled = true;
    const usb = TncDevice(id: '36b7:0001:fixture', kind: 'usb');

    await state.k10.connect(usb);
    state.linkOrchestrator.adoptK10Link(true);
    expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isTrue);
    expect(state.linkOrchestrator.rxActive, isFalse);
    expect(state.rfRelayAndIgateCoordinator.igateRfUp, isFalse);
    expect(state.linkOrchestrator.rxSourceLabel, '—');

    await state.k10.disconnect();
    await state.k10.connect(k10TestRadio);
    state.linkOrchestrator.adoptK10Link(true);
    expect(state.linkOrchestrator.rxActive, isTrue);
    expect(state.rfRelayAndIgateCoordinator.igateRfUp, isTrue);
  });

  testWidgets('K10 自动重连会继续重试，恢复后可接收且退避重置', (tester) async {
    final radio = _Radio();
    final link = K10Link(transport: radio);
    final state = _State(link, _Tnc(), _Audio());
    try {
      await tester.pump();
      state.linkOrchestrator.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.linkOrchestrator.adoptK10Link(true);

      radio.available = false;
      radio.dropConnection();
      await tester.pump();
      expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isFalse);
      await tester.pump(const Duration(seconds: 7));
      expect(radio.connectionAttempts, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(radio.connectionAttempts, 2);
      expect(link.connected, isFalse);

      radio.available = true;
      await tester.pump(const Duration(seconds: 16));
      expect(radio.connectionAttempts, 3);
      expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isTrue);
      radio.receiveRf(Ax25.encodeUi(
        source: 'N1ABC',
        dest: 'APRS',
        info: '>back after reconnect',
      ));
      expect(link.rxNativeFrames, 1);
      await tester.pump();
      expect(state.stationCoordinator.packets.first.raw, 'N1ABC>APRS:>back after reconnect');

      await tester.pump(const Duration(seconds: 35));
      radio.dropConnection();
      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 4);
      expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isTrue);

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
      state.linkOrchestrator.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.linkOrchestrator.adoptK10Link(true);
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
      expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isFalse);

      await tester.pump(const Duration(seconds: 8));
      expect(radio.connectionAttempts, 3);
      expect(link.connected, isFalse);
      radio.available = true;
      await tester.pump(const Duration(seconds: 16));
      expect(radio.connectionAttempts, 4);
      expect(state.linkOrchestrator.isUp(AppContainer.srcK10), isTrue);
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
      state.linkOrchestrator.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.linkOrchestrator.adoptK10Link(true);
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
      state.linkOrchestrator.enabledSources.clear();
      link.config.enabled = true;
      expect(await link.connect(k10TestRadio), isTrue);
      state.linkOrchestrator.adoptK10Link(true);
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
      state.linkOrchestrator.adoptK10Link(true);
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
    expect(state.rfRelayAndIgateCoordinator.applyK10WorkMode(K10WorkMode.offlineDigi), isTrue);
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isTrue);
    expect(state.rfRelayAndIgateCoordinator.rfWideLimit, 1);
    expect(state.rfRelayAndIgateCoordinator.igateEnabled, isFalse);
    expect(state.rfRelayAndIgateCoordinator.igateTwoWay, isFalse);
    expect(state.rfRelayAndIgateCoordinator.k10ForwardArmed, isTrue);
    expect(state.rfRelayAndIgateCoordinator.applyK10WorkMode(K10WorkMode.twoWayGate), isTrue);
    expect(state.rfRelayAndIgateCoordinator.igateTwoWay, isTrue);
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    expect(radio.transmitted, isEmpty);
  });

  test('K10 消息下行成功后，缓存的发件人位置进入低优先级队列', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    state.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
    state.k10.debugEmitLine('N1ABC>APRS:>local RF station');
    await Future<void>.delayed(Duration.zero);
    state.wiring.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER:!4807.20N/01130.00E>');
    expect(radio.transmitted, isEmpty);
    state.wiring.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(radio.transmitted, hasLength(1));
    expect(state.k10.aprsSettings.pendingTxCount, 1);
    await state.k10.disconnect();
    expect(state.k10.aprsSettings.pendingTxCount, 0);
  });

  test('已在互联网出现的收件人不下行到 K10', () async {
    final (state, radio) = await fresh();
    await armK10(state);
    state.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
    state.k10.debugEmitLine('N1ABC>APRS:>local RF station');
    await Future<void>.delayed(Duration.zero);
    state.wiring.debugFeedLine('N1ABC>APRS,TCPIP*,qAC,SERVER:>online');
    state.wiring.debugFeedLine('N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, isEmpty);
    expect(state.rfRelayAndIgateCoordinator.igateLastReject, 'recipient-not-local-rf-only');
  });

  test('五位消息编号沿原始射频链路 ACK，不走网络或其他电台', () async {
    final (state, _) = await fresh();
    state.linkOrchestrator.enabledSources.add(AppContainer.srcTnc);
    state.tnc.connected = true;
    state.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
    state.tnc.debugEmitLine('N1ABC>APRS::N0CALL-7 :hello{12345');
    await Future<void>.delayed(Duration.zero);
    expect(
      Ax25.decodeToTnc2(state.tnc.frames.single),
      'N0CALL-7>APALOC::N1ABC    :ack12345',
    );
    expect(state.audio.frames, isEmpty);
  });

  test('第三方封装下发的消息也从原射频链路回复完整 ACK', () async {
    final (state, _) = await fresh();
    state.linkOrchestrator.enabledSources.add(AppContainer.srcTnc);
    state.tnc.connected = true;
    state.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
    state.tnc.debugEmitLine(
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
    state.rfRelayAndIgateCoordinator.setRfOptions(feedback: true);
    state.rfRelayAndIgateCoordinator.noteK10Tx('N0CALL-7>APALOC::N1ABC    :test{12345', kind: 'message');
    state.wiring.debugFeedLine(
      'N1GATE>APRS:}N1ABC>APRS,TCPIP,N1GATE*::N0CALL-7 :ack12345',
    );
    expect(state.rfRelayAndIgateCoordinator.rfMessageFeedback, RfStatus.ack);
    state.rfRelayAndIgateCoordinator.noteK10Tx('N0CALL-7>APALOC::N1ABC    :test{54321', kind: 'message');
    state.wiring.debugFeedLine(
      'N1GATE>APRS:}N1ABC>APRS,TCPIP,N1GATE*::N0CALL-7 :rej54321',
    );
    expect(state.rfRelayAndIgateCoordinator.rfMessageFeedback, RfStatus.rej);
    state.rfRelayAndIgateCoordinator.noteK10Tx('N0CALL-7>APALOC:!test');
    state.wiring.debugFeedLine('N0CALL-7>APALOC,qAr,N1GATE:!test');
    expect(state.rfRelayAndIgateCoordinator.rfFeedback, RfStatus.ingress);
  });

  test('网关下行复用全局开关并按射频链路 heard 列表隔离', () async {
    final (state, _) = await fresh();
    state.linkOrchestrator.enabledSources.addAll([AppContainer.srcTnc, AppContainer.srcAudio]);
    state.tnc.connected = state.audio.connected = true;
    state.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
    state.linkOrchestrator.debugSetLinkUp(AppContainer.srcAudio, true);
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcTnc);
    state.tnc.debugEmitLine('N1ABC>APRS:>online');
    await Future<void>.delayed(Duration.zero);
    const message = 'N2ABC>APRS,TCPIP*,qAC,SERVER::N1ABC    :hello';
    state.wiring.debugFeedLine(message);
    expect(state.tnc.frames, isEmpty);
    state.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
    state.wiring.debugFeedLine(message);
    await Future<void>.delayed(Duration.zero);
    expect(state.tnc.frames, hasLength(1));
    expect(
      Ax25.decodeToTnc2(state.tnc.frames.single),
      contains(':}N2ABC>APRS,TCPIP,N0CALL-7*:'),
    );
    expect(state.rfRelayAndIgateCoordinator.igateToRf, 1);
    expect(state.audio.frames, isEmpty);
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcAudio);
    state.wiring.debugFeedLine(message);
    expect(state.audio.frames, isEmpty);
  });

  test('远端合成台站经网络向本地 K10 附近台站发短信和信标', () async {
    final (state, radio) = await fresh();
    state.identityRepository.myCall = 'N3ABC';
    state.identityRepository.mySsid = '5';
    state.wiring.debugFeedLine('# logresp ${state.identityRepository.myFullCall} verified');
    expect(RfRelay.validCall('TOOLONG'), isFalse);
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.rfRelayAndIgateCoordinator.setK10Mode('app');
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcK10);
    state.rfRelayAndIgateCoordinator.armK10Forwarding(true);
    state.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
    const message = 'N2ABC-5>APALOC,TCPIP*,qAC,SERVER::N1ABC    :hello';
    state.wiring.debugFeedLine(message);
    expect(radio.transmitted, isEmpty);
    state.k10.debugEmitLine('N1ABC>APRS:>local RF station');
    await Future<void>.delayed(Duration.zero);
    expect(state.stationCoordinator.igateHeardCount, 1);
    state.wiring.debugFeedLine(message);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, hasLength(1));
    expect(
      Ax25.decodeToTnc2(
        radio.transmitted.single.sublist(0, radio.transmitted.single.length - 2)),
      'N0CALL-7>APALOC:}N2ABC-5>APALOC,TCPIP,N0CALL-7*::N1ABC    :hello',
    );
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
    expect(state.rfRelayAndIgateCoordinator.igateToRf, 1);
    state.wiring.debugFeedLine('N2ABC-5>APALOC,TCPIP*:!4807.20N/01130.00E>');
    expect(radio.transmitted, hasLength(1));
    state.rfRelayAndIgateCoordinator.setRfOptions(calls: {'N2ABC-5'});
    expect(state.rfRelayAndIgateCoordinator.rfForwardCalls, contains('N2ABC-5'));
    expect(state.mapSettings.filterString, contains('t/m'));
  });

  test('远端位置只在听到本地台站并添加合成测试呼号白名单后下发', () async {
    final (state, radio) = await fresh();
    state.k10.config.enabled = true;
    await state.k10.connect(k10TestRadio);
    await state.k10.aprsSettings.read();
    state.rfRelayAndIgateCoordinator.setK10Mode('app');
    state.rfRelayAndIgateCoordinator.setRfRelaySource(AppContainer.srcK10);
    state.rfRelayAndIgateCoordinator.armK10Forwarding(true);
    state.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
    const position = 'N2ABC-5>APALOC,TCPIP*:!4807.20N/01130.00E>';
    state.wiring.debugFeedLine(position);
    expect(radio.transmitted, isEmpty);
    state.k10.debugEmitLine('N1ABC>APRS:>local RF station');
    await Future<void>.delayed(Duration.zero);
    state.wiring.debugFeedLine(position);
    expect(radio.transmitted, isEmpty);
    state.rfRelayAndIgateCoordinator.setRfOptions(calls: {'N2ABC-5'});
    state.wiring.debugFeedLine(position);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(radio.transmitted, hasLength(1));
    expect(Ax25.decodeToTnc2(
        radio.transmitted.single.sublist(0, radio.transmitted.single.length - 2)),
        'N0CALL-7>APALOC:}N2ABC-5>APALOC,TCPIP,N0CALL-7*:!4807.20N/01130.00E>');
    expect(state.rfRelayAndIgateCoordinator.rfDigipeater, isFalse);
  });
}
