import 'dart:typed_data';

import 'package:aprslocus/k10.dart';
import 'package:aprslocus/k10_aprs_cps.dart';
import 'package:aprslocus/k10_aprs_settings.dart';
import 'package:aprslocus/k10_aprs_settings_page.dart';
import 'package:aprslocus/k10_aprs_symbols.dart';
import 'package:aprslocus/k10_aprs_tx.dart';
import 'package:aprslocus/afsk.dart' show Hdlc;
import 'package:aprslocus/k10_tx_card.dart';
import 'package:aprslocus/k10_device_page.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/models.dart';
import 'package:aprslocus/net/tnc.dart';
import 'package:aprslocus/settings_widgets.dart';
import 'package:aprslocus/state.dart';
import 'package:aprslocus/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/k10_transport.dart';

/// 原厂 Android CPS 的应答模拟。每条请求同时核对帧 CRC、长度、会话和 NOR 范围。
class _CpsRadio extends K10TestTransport {
  _CpsRadio({this.version = '8.01.49', this.password = false}) {
    onSend = _answer;
    data[0] = 0xFE;
    data[0x27] = 0x5A;
    data[0xF8] = 0xCC;
  }

  final String version;
  final bool password;
  final data = Uint8List(K10AprsConfig.size);
  final commands = <int>[];
  final writes = <int>[];
  final hellos = <Uint8List>[];
  final transmitted = <String>[];
  int txResult = 0;
  bool dropTxReply = false;
  int session = 0;
  bool dropWrites = false;
  bool failRebootWrite = false;
  bool closeBeforeRebootAck = false;
  bool sendBeacon = false;
  K10AprsConfig? bootConfig;

  void _answer(Uint8List wire) {
    final body = Uint8List.sublistView(wire, 4, wire.length - 4);
    expect(wire, wrapK10TestFrame(body));
    final view = ByteData.sublistView(body);
    final command = view.getUint16(0, Endian.little);
    commands.add(command);
    expect(view.getUint16(2, Endian.little), body.length - 4);
    Uint8List result;
    if (command == 0x02BC) {
      expect(body.length, 28);
      session = view.getUint32(4, Endian.little);
      expect(session, isNot(0));
      hellos.add(Uint8List.fromList(body));
      result = Uint8List(56)
        ..setRange(4, 4 + version.length, version.codeUnits);
      result[20] = password ? 1 : 0;
    } else if (command == 0x05DD) {
      expect(body.length, 4);
      if (failRebootWrite) {
        onTxFailed!('write-failed');
      } else {
        bootConfig = K10AprsConfig(data);
        if (closeBeforeRebootAck) {
          connected = false;
          onClosed!();
        } else {
          onTxAck!(wire.length);
        }
      }
      return;
    } else if (command == 0x02DD) {
      expect(body.length, 136);
      final length = view.getUint16(4, Endian.little);
      expect(length, inInclusiveRange(16, 128));
      expect(view.getUint16(6, Endian.little), 0);
      expect(body.skip(8 + length), everyElement(0));
      final wire = body.sublist(8, 8 + length);
      expect(Hdlc.checkFcs(wire), isTrue);
      transmitted.add(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2))!);
      if (dropTxReply) return;
      result = Uint8List(8)..[4] = txResult;
    } else {
      expect(command, anyOf(0x02C3, 0x02C5));
      final address = view.getUint32(4, Endian.little);
      expect(address, anyOf(0x1E000, 0x1E080));
      expect(view.getUint16(8, Endian.little), 128);
      expect(view.getUint32(12, Endian.little), session);
      final offset = address - K10AprsConfig.address;
      if (command == 0x02C5) {
        expect(body.length, 144);
        expect(body[10], 1);
        writes.add(address);
        if (!dropWrites) data.setRange(offset, offset + 128, body, 16);
        result = Uint8List(8);
      } else {
        expect(body.length, 16);
        expect(body[10], 0);
        result = Uint8List(140)..setRange(12, 140, data, offset);
        ByteData.sublistView(result).setUint16(8, 128, Endian.little);
      }
      ByteData.sublistView(result).setUint32(4, address, Endian.little);
    }
    ByteData.sublistView(result)
      ..setUint16(0, command + 1, Endian.little)
      ..setUint16(2, result.length - 4, Endian.little);
    final response = wrapK10TestFrame(result);
    final packets = [
      if (sendBeacon)
        ...wrapK10TestFrame(
          Ax25.encodeTnc2('N0CALL>APRS:!2455.00N/11808.00E>')!,
        ),
      ...response,
    ];
    sendBeacon = false;
    final split = packets.length < 20 ? packets.length : 20;
    onBytes!(packets.sublist(0, split));
    if (split < packets.length) onBytes!(packets.sublist(split));
  }
}

class _SettingsState extends ChangeNotifier implements AppState {
  _SettingsState(this.k10);

  @override
  final K10Link k10;

  @override
  double? myLat, myLng, myAlt;

  @override
  bool myPositionReportable = false;

  @override
  String? deviceBoundBy(String? deviceId) => null;

  @override
  bool get canK10Transmit => true;

  @override
  bool k10AutoFollow = false;

  @override
  int k10AutoIntervalSec = 300;

  @override
  bool get beaconEnabled => true;

  @override
  bool get usingRf => false;

  @override
  bool get k10ScheduledByApp => false;

  @override
  bool get rfBeaconEnabled => false;

  @override
  void setK10AutoFollow(bool v) => k10AutoFollow = v;

  @override
  void setK10AutoIntervalSec(int v) => k10AutoIntervalSec = v;

  @override
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {}

  @override
  void adoptK10Link(bool up) => notifyListeners();

  @override
  bool ensureRfConsent([VoidCallback? then]) => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _settingsApp(Widget page) => MaterialApp(
  localizationsDelegates: S.localizationsDelegates,
  supportedLocales: S.supportedLocales,
  locale: const Locale('en'),
  home: page,
);

Future<void> _pumpRadio(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('数字半球按原厂固件回落为北纬东经，原始配置保持不变', () {
    final bytes = Uint8List(256);
    ByteData.sublistView(bytes)
      ..setUint32(0x14, 40, Endian.little)
      ..setUint32(0x18, 24550000, Endian.little)
      ..setUint32(0x1c, 118080000, Endian.little);
    for (final direction in [0, 1]) {
      bytes[0x20] = bytes[0x21] = direction;
      final config = K10AprsConfig(bytes);
      expect(config.value(K10AprsField.latitude), '24.916667');
      expect(config.value(K10AprsField.longitude), '118.133333');
      expect(config.value(K10AprsField.altitude), '40');
      expect(config.copyBytes(), bytes);
      final unrelated = config.edit({K10AprsField.symbol: '27'}).copyBytes();
      expect(unrelated[0x20], direction);
      expect(unrelated[0x21], direction);
      final edited = config.edit({
        K10AprsField.latitude: '24.916667',
        K10AprsField.longitude: '118.133333',
      });
      expect(edited.copyBytes()[0x20], 'N'.codeUnitAt(0));
      expect(edited.copyBytes()[0x21], 'E'.codeUnitAt(0));
    }
  });

  test('字母半球格式继续支持，未初始化或无效坐标仍显示为空', () {
    final bytes = Uint8List(256);
    final view = ByteData.sublistView(bytes)
      ..setUint32(0x18, 31123456, Endian.little)
      ..setUint32(0x1c, 120490200, Endian.little);
    for (final directions in ['NE', 'SW']) {
      bytes[0x20] = directions.codeUnitAt(0);
      bytes[0x21] = directions.codeUnitAt(1);
      final config = K10AprsConfig(bytes);
      final prefix = directions == 'NE' ? '' : '-';
      expect(config.value(K10AprsField.latitude), '${prefix}31.205760');
      expect(config.value(K10AprsField.longitude), '${prefix}120.817000');
    }
    bytes[0x20] = bytes[0x21] = 0xff;
    expect(K10AprsConfig(bytes).value(K10AprsField.latitude), isEmpty);
    expect(K10AprsConfig(bytes).value(K10AprsField.longitude), isEmpty);
    bytes[0x20] = bytes[0x21] = 0;
    view.setUint32(0x18, 24600000, Endian.little);
    view.setUint32(0x1c, 180000001, Endian.little);
    expect(K10AprsConfig(bytes).value(K10AprsField.latitude), isEmpty);
    expect(K10AprsConfig(bytes).value(K10AprsField.longitude), isEmpty);
  });

  testWidgets('填入固定位置只改草稿，保存校验后重启电台', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio();
    ByteData.sublistView(radio.data)
      ..setUint32(0x14, 40, Endian.little)
      ..setUint32(0x18, 24550000, Endian.little)
      ..setUint32(0x1c, 118080000, Endian.little);
    final link = K10Link(transport: radio);
    final state = _SettingsState(link)
      ..myLat = -31.20576
      ..myLng = -120.817
      ..myAlt = 38
      ..myPositionReportable = true;
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(K10AprsSettingsPage(state: state)));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    await tester.tap(find.text(strings.k10AprsRead));
    await _pumpRadio(tester);
    await tester.tap(find.text(strings.k10AprsBeacon));
    await tester.pumpAndSettle();
    String fieldValue(K10AprsField field, int revision) {
      final form = find.byKey(
        ValueKey<(K10AprsField, int, String?)>((field, revision, null)),
      );
      final editable = find.descendant(
        of: form,
        matching: find.byType(EditableText),
      );
      return tester.widget<EditableText>(editable).controller.text;
    }

    expect(fieldValue(K10AprsField.latitude, 1), '24.916667');
    expect(fieldValue(K10AprsField.longitude, 1), '118.133333');
    expect(fieldValue(K10AprsField.altitude, 1), '40');
    expect(find.text('-31.205760°, -120.817000°'), findsOneWidget);
    expect(find.text(strings.k10AprsPositionFieldsHint), findsOneWidget);
    final fill = find.byKey(const ValueKey('k10-fill-fixed-position'));
    await tester.ensureVisible(fill);
    await tester.pumpAndSettle();
    await tester.tap(fill);
    await tester.pumpAndSettle();
    expect(fieldValue(K10AprsField.latitude, 2), '-31.205760');
    expect(fieldValue(K10AprsField.longitude, 2), '-120.817000');
    expect(fieldValue(K10AprsField.altitude, 2), '38');
    expect(radio.data[5], 0);
    expect(radio.writes, isEmpty);
    expect(radio.transmitted, isEmpty);
    final source = find.widgetWithText(SettingsChoice<int>, strings.k10AprsSource);
    await tester.ensureVisible(source);
    tester.widget<SettingsChoice<int>>(source).onChanged(1);
    await tester.pumpAndSettle();
    final save = find.text(strings.k10AprsWriteAndReboot).first;
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await _pumpRadio(tester);
    expect(radio.data[0x20], 'S'.codeUnitAt(0));
    expect(radio.data[0x21], 'W'.codeUnitAt(0));
    expect(radio.data[5], 1);
    expect(fieldValue(K10AprsField.latitude, 3), '-31.205760');
    expect(fieldValue(K10AprsField.longitude, 3), '-120.817000');
    expect(radio.commands.sublist(radio.commands.length - 3), [0x02C5, 0x02C3, 0x05DD]);
    expect(radio.bootConfig!.value(K10AprsField.source), '1');
    expect(radio.bootConfig!.value(K10AprsField.latitude), '-31.205760');
    expect(link.connected, isFalse);
    expect(link.aprsSettings.lastSnapshot, isNull);
    expect(find.text(strings.k10AprsRebootSent), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  testWidgets('缓存位置和无定位不开放填写，也不伪装成电台 GPS 数据', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()..data.fillRange(0x14, 0x22, 0xff);
    final link = K10Link(transport: radio);
    final state = _SettingsState(link)
      ..myLat = 24
      ..myLng = 118;
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(K10AprsSettingsPage(state: state)));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    await tester.tap(find.text(strings.k10AprsRead));
    await _pumpRadio(tester);
    await tester.tap(find.text(strings.k10AprsBeacon));
    await tester.pumpAndSettle();
    expect(find.text(strings.k10AprsNoFix), findsOneWidget);
    final button = tester.widget<SettingsActionButton>(
      find.byKey(const ValueKey('k10-fill-fixed-position')),
    );
    expect(button.onPressed, isNull);
    expect(radio.writes, isEmpty);
    expect(radio.transmitted, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  const txFields = {
    K10AprsField.localCall: 'N0CALL',
    K10AprsField.localSsid: '7',
    K10AprsField.destination: 'APALOC',
    K10AprsField.path: 'WIDE1-1',
    K10AprsField.symbol: '49',
    K10AprsField.preamble: '300',
  };

  K10AprsConfig txConfig([Map<K10AprsField, String> changes = const {}]) =>
      K10AprsConfig(Uint8List(256)).edit({...txFields, ...changes});

  test('发射报文使用电台呼号、中继路径、符号表和位置精度', () {
    final config = txConfig();
    final beacon = K10AprsTx.beacon(config, -24.5, 118.25, ambiguity: 0);
    expect(beacon.preview, r'N0CALL-7>APALOC,WIDE1-1:!2430.00S\11815.00E>');
    expect(
      Ax25.decodeToTnc2(beacon.bytes),
      r'N0CALL-7>APALOC,WIDE1-1:!2430.00S\11815.00E>',
    );
    expect(beacon.bytes[20] & 0x80, 0);
    expect(
      K10AprsTx.message(config, 'N1ABC-2', 'test').preview,
      'N0CALL-7>APALOC,WIDE1-1::N1ABC-2  :test',
    );
    expect(() => K10AprsTx.message(config, 'A', '你好'), throwsFormatException);
    expect(
      () => K10AprsTx.beacon(config, double.nan, 0, ambiguity: 0),
      throwsFormatException,
    );
  });

  test('K10 裸帧上限126，所有CPS发射检查前导并追加一次FCS', () async {
    final radio = _CpsRadio()
      ..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    await link.connect(k10TestRadio);
    addTearDown(() => link.disconnect());
    final snapshot = await link.aprsSettings.read();
    final frame = Ax25.encodeUi(source: 'N0CALL-7', dest: 'APALOC',
        info: '>${List.filled(109, 'X').join()}');
    expect(frame.length, 126);
    await link.aprsSettings.transmit(snapshot, frame, allowed: () => true);
    expect(radio.transmitted, hasLength(1));
    await expectLater(
      link.aprsSettings.transmit(snapshot, [...frame, 0x41], allowed: () => true),
      throwsA(K10AprsFailure.txInvalid),
    );
    radio.data.setAll(0, txConfig({K10AprsField.preamble: '30'}).copyBytes());
    final short = await link.aprsSettings.read();
    await expectLater(
      link.aprsSettings.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.conflict),
    );
    await expectLater(
      link.aprsSettings.transmit(short, frame, allowed: () => true),
      throwsA(K10AprsFailure.txInvalid),
    );
    expect(radio.transmitted, hasLength(1));
  });

  test('K10 共用队列：ACK 优先、同 key 去重、断开取消未发送任务', () async {
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final beacon = K10AprsTx.raw(snapshot.config, '>LOW');
    final ack = K10AprsTx.raw(snapshot.config, ':N1ABC    :ack123');
    final low = cps.scheduleTransmit(snapshot, beacon.bytes,
        priority: K10TxPriority.beacon, key: 'low', allowed: () => true);
    final cancelled = expectLater(low, throwsA(K10AprsFailure.txCancelled));
    final high = cps.scheduleTransmit(snapshot, ack.bytes,
        priority: K10TxPriority.ack, key: 'ack', allowed: () => true);
    expect(() => cps.scheduleTransmit(snapshot, ack.bytes,
        priority: K10TxPriority.ack, key: 'ack', allowed: () => true),
        throwsA(K10AprsFailure.busy));
    await high;
    expect(radio.transmitted.single, contains(':ack123'));
    expect(cps.pendingTxCount, 1);
    await link.disconnect();
    await cancelled;
    expect(cps.pendingTxCount, 0);
    expect(radio.transmitted, hasLength(1));
  });

  test('发射使用独立应答、不写配置，且拒绝失效会话', () async {
    final radio = _CpsRadio()
      ..data.setAll(0, txConfig({K10AprsField.gap: '30'}).copyBytes());
    final link = K10Link(transport: radio);
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final frame = K10AprsTx.message(snapshot.config, 'N1ABC', 'test').bytes;
    await cps.transmit(snapshot, frame, allowed: () => true);
    expect(radio.commands, [0x02BC, 0x02C3, 0x02C3, 0x02BC, 0x02DD]);
    expect(radio.transmitted, ['N0CALL-7>APALOC,WIDE1-1::N1ABC    :test']);
    expect(radio.writes, isEmpty);
    expect(link.rxFrames, 0);
    radio.txResult = 1;
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.txRejected),
    );
    await link.disconnect();
    await link.connect(k10TestRadio);
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.conflict),
    );
    expect(radio.transmitted, hasLength(2));
  });

  test('自动发射默认关闭，按间隔发送，越权或断开后停止', () async {
    final radio = _CpsRadio()
      ..data.setAll(0, txConfig({K10AprsField.gap: '45'}).copyBytes());
    final link = K10Link(transport: radio);
    final start = DateTime(2026);
    var allowed = true;
    var positionReady = false;
    Future<void> tick(int seconds) => link.tickAutoBeacon(
      start.add(Duration(seconds: seconds)),
      intervalSeconds: 30,
      allowed: () => allowed,
      positionReady: () => positionReady,
      packet: (config) => K10AprsTx.beacon(config, 24, 118, ambiguity: 0),
    );
    await link.connect(k10TestRadio);
    final snapshot = await link.aprsSettings.read();
    await tick(60);
    expect(radio.transmitted, isEmpty);
    expect(link.armAutoBeacon(snapshot, start), isTrue);
    await tick(45);
    expect(radio.transmitted, isEmpty);
    positionReady = true;
    await tick(44);
    expect(radio.transmitted, isEmpty);
    await tick(45);
    expect(radio.transmitted, hasLength(1));
    await tick(89);
    expect(radio.transmitted, hasLength(1));
    allowed = false;
    await tick(90);
    expect(link.autoBeaconEnabled, isFalse);
    expect(radio.transmitted, hasLength(1));
    expect(link.armAutoBeacon(snapshot, start), isTrue);
    await link.disconnect();
    expect(link.autoBeaconEnabled, isFalse);
    await link.connect(k10TestRadio);
    radio.data[K10AprsField.interval.offset] = 60;
    expect(link.armAutoBeacon(await link.aprsSettings.read(), start), isFalse);
  });

  test('跟随发射：授权取消不发，成功才返回 true', () async {
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    await link.connect(k10TestRadio);
    final snapshot = await link.aprsSettings.read();
    final packet = K10AprsTx.beacon(snapshot.config, 24, 118, ambiguity: 0);
    expect(link.armAutoBeacon(snapshot, DateTime(2026)), isTrue);
    expect(
      await link.followBeacon(snapshot, packet, allowed: () => true),
      isTrue,
    );
    expect(radio.transmitted, hasLength(1));
    expect(
      await link.followBeacon(snapshot, packet, allowed: () => false),
      isFalse,
    );
    expect(radio.transmitted, hasLength(1));
    await link.disconnect();
    expect(link.autoBeaconEnabled, isFalse);
    expect(
      await link.followBeacon(snapshot, packet, allowed: () => true),
      isFalse,
    );
  });

  test('发射握手后再检查开关，不重发不确定结果', () async {
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final frame = K10AprsTx.message(snapshot.config, 'N1ABC', 'test').bytes;
    expect(cps.lastSnapshot, same(snapshot));
    var checks = 0;
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => checks++ == 0),
      throwsA(K10AprsFailure.txCancelled),
    );
    expect(radio.transmitted, isEmpty);
    final answer = radio.onSend!;
    radio.dropTxReply = true;
    radio.onSend = (bytes) {
      answer(bytes);
      if (radio.commands.last == 0x02DD) radio.onTxFailed!('write-failed');
    };
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.txUncertain),
    );
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.txUncertain),
    );
    expect(radio.transmitted, hasLength(1));
  });

  testWidgets('K10 主页发射卡：读取配置后出现手动与自动入口', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
    await link.connect(k10TestRadio);
    await tester.pumpWidget(
      _settingsApp(
        Scaffold(
          body: SingleChildScrollView(child: K10TxCard(state: state)),
        ),
      ),
    );
    // 卡片进入时异步读取电台配置；给它几拍把结果画出来。
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(Switch).evaluate().isNotEmpty) break;
    }
    final strings = S.of(tester.element(find.byType(K10TxCard)));
    expect(find.text(strings.k10TxTitle), findsOneWidget);
    expect(find.text(strings.k10TxAuto), findsOneWidget);
    expect(find.text(strings.sendBeacon), findsOneWidget);
    expect(find.text(strings.k10AprsSyncPosition), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  test('原厂 148 项图标按电台编号保留，所有符号码都有图片', () async {
    final entries = K10AprsSymbols.entries;
    expect(entries, hasLength(148));
    expect(entries[0], ('/!', 'Police'));
    expect(entries[1], ('/#', 'Digi'));
    expect(entries[10], ('/-', 'House QTH (VHF)'));
    expect(entries[27], ('/>', 'Car'));
    expect(entries[49], (r'\>', 'Car'));
    expect(entries[5].$1, entries[78].$1);
    expect(entries[37].$1, entries[106].$1);
    expect(entries[147], (r'\q', 'QuanSheng'));
    expect(K10AprsSymbols.at(-1), isNull);
    expect(K10AprsSymbols.at(148), isNull);
    expect(K10AprsSymbols.at(255), isNull);
    for (final (code, _) in entries) {
      expect(code, hasLength(2));
      final asset = AprsSym.iconAsset(code[0], code[1]);
      expect(asset, isNotNull);
      expect((await rootBundle.load(asset!)).lengthInBytes, greaterThan(0));
    }
  });

  testWidgets('APRS 分组默认折叠，图标草稿在折叠后保留并按编号保存', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()..data[6] = 27;
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(K10AprsSettingsPage(state: state)));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    final picker = find.byKey(const ValueKey(K10AprsField.symbol));
    await tester.tap(find.text(strings.k10AprsRead));
    await _pumpRadio(tester);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(DropdownButton<int>), findsNothing);
    expect(find.byType(SettingsSwitch), findsNothing);
    final beacon = find.text(strings.k10AprsBeacon);
    await tester.tap(beacon);
    await tester.pumpAndSettle();
    await tester.ensureVisible(picker);
    await tester.pumpAndSettle();
    expect(tester.widget<DropdownButton<int>>(picker).value, 27);
    expect(tester.widget<DropdownButton<int>>(picker).items, hasLength(148));
    final preview = find.descendant(
      of: picker,
      matching: find.byType(AprsSymbolImage),
    );
    expect(tester.widget<AprsSymbolImage>(preview).symbol, '>');
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('File Server').hitTestable());
    await tester.pumpAndSettle();
    expect(tester.widget<DropdownButton<int>>(picker).value, 28);
    expect(radio.writes, isEmpty);
    await tester.ensureVisible(beacon);
    await tester.tap(beacon);
    await tester.pumpAndSettle();
    expect(picker, findsNothing);
    await tester.tap(beacon);
    await tester.pumpAndSettle();
    expect(tester.widget<DropdownButton<int>>(picker).value, 28);
    await tester.ensureVisible(beacon);
    await tester.tap(beacon);
    await tester.pumpAndSettle();
    final save = find.text(strings.k10AprsWriteAndReboot).first;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _pumpRadio(tester);
    expect(radio.data[6], 28);
    expect(radio.writes, [K10AprsConfig.address]);
    expect(radio.commands.last, 0x05DD);
    expect(picker, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  testWidgets('读回不一致时不发送重启命令，保存失败提示保留', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()..dropWrites = true;
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(K10AprsSettingsPage(state: state)));
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    await tester.tap(find.text(strings.k10AprsRead));
    await _pumpRadio(tester);
    await tester.tap(find.text(strings.k10AprsBeacon));
    await tester.pumpAndSettle();
    final source = find.widgetWithText(SettingsChoice<int>, strings.k10AprsSource);
    tester.widget<SettingsChoice<int>>(source).onChanged(1);
    await tester.pumpAndSettle();
    final save = find.text(strings.k10AprsWriteAndReboot).first;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _pumpRadio(tester);
    expect(radio.writes, [K10AprsConfig.address]);
    expect(radio.commands, isNot(contains(0x05DD)));
    expect(find.text(strings.k10AprsUncertain), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  testWidgets('只读固件的未知图标编号原样显示，不开放修改', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(version: '8.02.16')..data[6] = 255;
    final link = K10Link(transport: radio);
    final state = _SettingsState(link)
      ..myLat = 24
      ..myLng = 118
      ..myPositionReportable = true;
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(K10AprsSettingsPage(state: state)));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    await tester.tap(find.text(strings.k10AprsRead));
    await _pumpRadio(tester);
    await tester.tap(find.text(strings.k10AprsBeacon));
    await tester.pumpAndSettle();
    final picker = tester.widget<DropdownButton<int>>(
      find.byKey(const ValueKey(K10AprsField.symbol)),
    );
    expect(picker.value, 255);
    expect(picker.onChanged, isNull);
    expect(
      tester
          .widget<SettingsActionButton>(
            find.byKey(const ValueKey('k10-fill-fixed-position')),
          )
          .onPressed,
      isNull,
    );
    expect(radio.writes, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  testWidgets('扫描结果很多时 APRS 设置入口仍在扫描卡片上方', (tester) async {
    final link = K10Link(transport: K10TestTransport());
    final state = _SettingsState(link);
    link.devices = [
      for (var i = 0; i < 30; i++)
        TncDevice(id: 'test-$i', name: 'BLE $i', kind: 'ble'),
    ];
    await tester.pumpWidget(_settingsApp(K10DevicePage(state: state)));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10DevicePage)));
    final entry = find.text(strings.k10AprsSettings);
    final scan = find.text(strings.linkScanAction);
    expect(entry.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(entry).dy, lessThan(tester.getTopLeft(scan).dy));
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  group('K10 APRS configuration', () {
    test('写入两个 APRS 块并读回，CPS 应答与实时 APRS 共用 BLE', () async {
      final radio = _CpsRadio()..sendBeacon = true;
      final link = K10Link(transport: radio);
      final beacons = <String>[];
      link.onLine = beacons.add;
      await link.connect(k10TestRadio);
      expect(radio.commands, isEmpty);
      final before = await link.aprsSettings.read();
      expect(beacons, ['N0CALL>APRS:!2455.00N/11808.00E>']);
      expect(link.rxFrames, 1);
      expect(radio.writes, isEmpty);

      radio.data[0xF8] = 0x42; // 读取后由机身更改的保留字节。
      final after = await link.aprsSettings.save(before, {
        K10AprsField.format: '1',
        K10AprsField.source: '1',
        K10AprsField.altitude: '57',
        K10AprsField.latitude: '-31.205760',
        K10AprsField.longitude: '-120.817',
        K10AprsField.localCall: 'AB1CD',
        K10AprsField.path: 'wide1-1, wide2-1',
        K10AprsField.comment: '长信标备注长信标备注长信标备注',
        K10AprsField.filter: '7',
        K10AprsField.frequency1: '144.64000',
        K10AprsField.replyText: '你好',
      });
      expect(link.aprsSettings.lastSnapshot, same(after));
      expect(after.config.copyBytes(), radio.data);
      expect(radio.writes, [0x1E080, 0x1E000]);
      expect(radio.commands, [
        0x02BC,
        0x02C3,
        0x02C3,
        0x02BC,
        0x02C3,
        0x02C3,
        0x02C5,
        0x02C3,
        0x02C5,
        0x02C3,
      ]);
      expect(radio.data[0], 0xFE);
      expect(radio.data[0x27], 0x5A);
      expect(radio.data[0xF8], 0x42);
      expect(after.config.value(K10AprsField.latitude), '-31.205760');
      expect(after.config.value(K10AprsField.longitude), '-120.817000');
      expect(after.config.value(K10AprsField.comment), '长信标备注长信标备注长信标备注');
      expect(after.config.value(K10AprsField.path), 'WIDE1-1,WIDE2-1');
      expect(after.config.value(K10AprsField.frequency1), '144.64000');
    });

    test('多字节字段冲突和未落盘 ACK 都能被发现', () async {
      final radio = _CpsRadio();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final before = await link.aprsSettings.read();
      radio.data[0x23] = 1; // 机身修改周期高字节，App 草稿修改低字节。
      await expectLater(
        link.aprsSettings.save(before, {K10AprsField.interval: '30'}),
        throwsA(K10AprsFailure.conflict),
      );
      expect(radio.writes, isEmpty);
      radio.dropWrites = true;
      await expectLater(
        link.aprsSettings.save(before, {K10AprsField.format: '1'}),
        throwsA(K10AprsFailure.uncertain),
      );
      expect(radio.writes, [0x1E000]);
      expect(radio.data[0x24], 0);
    });

    test('重启发送失败或蓝牙先断开时，保留已校验的配置', () async {
      for (final closesFirst in [false, true]) {
        final radio = _CpsRadio()
          ..failRebootWrite = !closesFirst
          ..closeBeforeRebootAck = closesFirst;
        final link = K10Link(transport: radio);
        await link.connect(k10TestRadio);
        final original = await link.aprsSettings.read();
        final saved = await link.aprsSettings.save(original, {
          K10AprsField.source: '1',
        });
        await expectLater(
          link.rebootAfterAprsSave(saved),
          throwsA(closesFirst ? K10AprsFailure.disconnected : K10AprsFailure.transport),
        );
        expect(radio.commands.where((command) => command == 0x05DD), hasLength(1));
        expect(radio.data[5], 1);
        expect(link.connected, !closesFirst);
        expect(link.aprsSettings.busy, isFalse);
        await link.disconnect();
      }
    });

    test('重启等待期间更换连接时，不向任何电台发送重启', () async {
      final radio = _CpsRadio();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final original = await link.aprsSettings.read();
      final saved = await link.aprsSettings.save(original, {
        K10AprsField.source: '1',
      });
      final result = expectLater(
        link.rebootAfterAprsSave(saved),
        throwsA(K10AprsFailure.disconnected),
      );
      await link.disconnect();
      await link.connect(k10TestRadio);
      await result;
      expect(radio.commands, isNot(contains(0x05DD)));
      expect(link.connected, isTrue);
      await link.disconnect();
    });

    test('仅验证过的原厂固件支持重启命令', () async {
      for (final version in ['K10V7', '8.02.16']) {
        final radio = _CpsRadio(version: version);
        final link = K10Link(transport: radio);
        await link.connect(k10TestRadio);
        final snapshot = await link.aprsSettings.read();
        await expectLater(
          link.rebootAfterAprsSave(snapshot),
          throwsA(K10AprsFailure.unsupported),
        );
        expect(radio.commands, isNot(contains(0x05DD)));
        await link.disconnect();
      }
    });

    test('手机度分坐标只随明确同步动作发送', () async {
      final radio = _CpsRadio()..data[5] = 2;
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final before = await link.aprsSettings.read();
      await link.aprsSettings.syncPosition(
        before,
        K10AprsPhoneFix(-31.20576, -120.817, 38),
      );
      expect(radio.hellos.map((hello) => hello[12]), [0, 0, 1]);
      final fix = ByteData.sublistView(radio.hellos.last);
      expect(fix.getUint8(13), 'S'.codeUnitAt(0));
      expect(fix.getUint8(14), 'W'.codeUnitAt(0));
      expect(fix.getUint32(16, Endian.little), 31123456);
      expect(fix.getUint32(20, Endian.little), 120490200);
      expect(fix.getUint32(24, Endian.little), 38);
      expect(radio.writes, isEmpty);
    });

    test('英文只读、受保护拒绝读取、切换电台后拒绝写入旧草稿', () async {
      final english = _CpsRadio(version: '8.02.16');
      final englishLink = K10Link(transport: english);
      await englishLink.connect(k10TestRadio);
      final readOnly = await englishLink.aprsSettings.read();
      expect(readOnly.writable, isFalse);
      await expectLater(
        englishLink.aprsSettings.save(readOnly, {K10AprsField.source: '2'}),
        throwsA(K10AprsFailure.unsupported),
      );
      expect(english.writes, isEmpty);

      final protected = _CpsRadio(password: true);
      final protectedLink = K10Link(transport: protected);
      await protectedLink.connect(k10TestRadio);
      await expectLater(
        protectedLink.aprsSettings.read(),
        throwsA(K10AprsFailure.protected),
      );
      expect(protected.commands, [0x02BC]);

      final radio = _CpsRadio();
      final link = K10Link(transport: radio);
      await link.connect(k10TestRadio);
      final first = await link.aprsSettings.read();
      const other = TncDevice(id: 'AA:BB:CC:DD:EE:11', kind: 'ble');
      link.bind(other);
      expect(link.device, k10TestRadio);
      await link.disconnect();
      await link.connect(other);
      await expectLater(
        link.aprsSettings.save(first, {K10AprsField.source: '2'}),
        throwsA(K10AprsFailure.conflict),
      );
      expect(radio.writes, isEmpty);
    });

    test('字段校验拒绝非法地址、字符、坐标及预设频率', () {
      final raw = K10AprsConfig(Uint8List(256));
      for (final edit in {
        K10AprsField.path: 'WIDE1-16',
        K10AprsField.replyText: '😊',
        K10AprsField.latitude: '91',
        K10AprsField.frequency1: '88.50000',
        K10AprsField.localCall: 'TEST-1',
      }.entries) {
        expect(
          () => raw.edit({edit.key: edit.value}),
          throwsA(
            isA<K10AprsInputError>().having(
              (error) => error.field,
              'field',
              edit.key,
            ),
          ),
        );
      }
    });
  });
}
