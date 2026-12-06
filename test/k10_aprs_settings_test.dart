import 'dart:typed_data';

import 'package:aprslocus/k10.dart';
import 'package:aprslocus/k10_aprs_cps.dart';
import 'package:aprslocus/k10_aprs_settings.dart';
import 'package:aprslocus/k10_aprs_settings_page.dart';
import 'package:aprslocus/k10_aprs_symbols.dart';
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
  int session = 0;
  bool dropWrites = false;
  bool sendBeacon = false;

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
  String? deviceBoundBy(String? deviceId) => null;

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
    final save = find.text(strings.k10AprsWrite).first;
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _pumpRadio(tester);
    expect(radio.data[6], 28);
    expect(radio.writes, [K10AprsConfig.address]);
    expect(picker, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await link.disconnect();
    state.dispose();
  });

  testWidgets('只读固件的未知图标编号原样显示，不开放修改', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(version: '8.02.16')..data[6] = 255;
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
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
