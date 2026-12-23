import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/domain/radio/k10/k10_aprs_types.dart'
    show k10SupportsAprsTxChannelAB;
import 'package:aprslocus/model/device/k10_config.dart';
import 'package:aprslocus/data/devices/k10/k10_aprs_cps.dart';
import 'package:aprslocus/model/device/k10_history.dart';
import 'package:aprslocus/model/device/k10_aprs_config.dart';
import 'package:aprslocus/ui/scenes/devices/k10_aprs_settings_page.dart';
import 'package:aprslocus/model/device/k10_aprs_symbols.dart';
import 'package:aprslocus/data/devices/k10/k10_aprs_tx.dart';

import 'package:aprslocus/ui/widgets/k10_tx_card.dart';
import 'package:aprslocus/domain/repositories/k10_aprs_settings_repository.dart';
import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:aprslocus/domain/repositories/k10_device_repository.dart';
import 'package:aprslocus/ui/scenes/devices/k10_device_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_history_page.dart';

import 'package:aprslocus/model/aprs_symbol_meta.dart';
import 'package:aprslocus/domain/device/k10_rf_blocker.dart';
import 'package:aprslocus/domain/device/k10_work_mode.dart';
import 'package:aprslocus/domain/station/station_filter_matcher.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/ui/widgets/settings_widgets.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/model/parsed_position.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/repositories/k10_repository.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/k10_transport.dart';
import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';
import 'package:aprslocus/domain/radio/afsk_codec.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';

class _CpsRadio extends K10TestTransport implements TncFrameWriteAcks {
  _CpsRadio({
    this.version = '8.01.49',
    this.password = false,
    this.usb = false,
    this.wholeFrameWriteAcks = false,
  }) {
    onSend = _answer;
    data[0] = 0xFE;
    data[0x27] = 0x5A;
    data[0xF8] = 0xCC;
  }

  final String version;
  final bool password;
  final bool usb;
  @override
  final bool wholeFrameWriteAcks;
  final data = Uint8List(K10AprsConfig.size);
  final channelData = Uint8List(64);
  final attributes = Uint8List(128)..fillRange(0, 128, 0xff);
  final historyPages = <int, Uint8List>{};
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

  void addHistory(K10HistoryRing ring, int slot, int seconds, String line) {
    final page = Uint8List(256);
    ByteData.sublistView(page)
      ..setUint32(0, slot, Endian.little)
      ..setUint32(4, seconds, Endian.little);
    page[20] = ring == K10HistoryRing.reports ? 0 : 2;
    page.setAll(24, Ax25.encodeTnc2(line)!);
    historyPages[ring.address + slot * K10HistoryRing.slotSize] = page;
  }

  void receivePosition(String line) {
    final frame = Ax25.encodeTnc2(line)!;
    final body = Uint8List(136);
    ByteData.sublistView(body)
      ..setUint16(0, 0x02E1, Endian.little)
      ..setUint16(2, 132, Endian.little)
      ..setUint16(4, frame.length, Endian.little);
    body.setAll(8, frame);
    onBytes!(wrapK10TestFrame(body));
  }

  Uint8List _unpackUsb(Uint8List wire) {
    const key = [
      0x16, 0x6C, 0x14, 0xE6, 0x2E, 0x91, 0x0D, 0x40,
      0x21, 0x35, 0xD5, 0x40, 0x13, 0x03, 0xE9, 0x80,
    ];
    final plain = Uint8List.fromList(wire);
    for (var index = 4; index < plain.length - 2; index++) {
      plain[index] ^= key[(index - 4) % key.length];
    }
    return plain;
  }

  void _answer(Uint8List wire) {
    final plain = usb ? _unpackUsb(wire) : wire;
    final body = Uint8List.sublistView(plain, 4, plain.length - 4);
    expectSync(plain, wrapK10TestFrame(body));
    final view = ByteData.sublistView(body);
    final command = view.getUint16(0, Endian.little);
    commands.add(command);
    expectSync(view.getUint16(2, Endian.little), switch (command) {
      0x02BC when usb => 4,
      0x02C5 when usb => 12,
      _ => body.length - 4,
    });
    Uint8List result;
    if (command == 0x02BC) {
      expectSync(body.length, 28);
      session = view.getUint32(4, Endian.little);
      expectSync(session, isNot(0));
      hellos.add(Uint8List.fromList(body));
      result = Uint8List(56)
        ..setRange(4, 4 + version.length, version.codeUnits);
      result[20] = password ? 1 : 0;
    } else if (command == 0x05DD) {
      expectSync(body.length, 4);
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
      expectSync(body.length, 136);
      final length = view.getUint16(4, Endian.little);
      expectSync(length, inInclusiveRange(16, 128));
      expectSync(view.getUint16(6, Endian.little), 0);
      expectSync(body.skip(8 + length), everyElement(0));
      final wire = body.sublist(8, 8 + length);
      expectSync(Hdlc.checkFcs(wire), isTrue);
      transmitted.add(Ax25.decodeToTnc2(wire.sublist(0, wire.length - 2))!);
      if (dropTxReply) return;
      result = Uint8List(8)..[4] = txResult;
    } else {
      expectSync(command, anyOf(0x02C3, 0x02C5));
      final address = view.getUint32(4, Endian.little);
      final count = view.getUint16(8, Endian.little);
      final (target, offset) = switch (address) {
        0 when usb => (channelData, 0),
        0x11000 when usb => (attributes, 0),
        0x1E000 => (data, 0),
        0x1E080 => (data, 128),
        >= 0x22000 && < 0x2E000 when command == 0x02C3 => (
          historyPages[address & ~0xFF] ?? (Uint8List(256)..fillRange(0, 256, 0xFF)),
          address & 0xFF,
        ),
        _ => throw StateError('Unexpected CPS address: $address'),
      };
      expectSync(count, address == 0 ? 64 : 128);
      expectSync(view.getUint32(12, Endian.little), session);
      if (command == 0x02C5) {
        expectSync(body.length, 144);
        expectSync(body[10], usb ? 0 : 1);
        writes.add(address);
        expectSync(target, isNot(same(attributes)));
        if (!dropWrites) target.setRange(offset, offset + count, body, 16);
        result = Uint8List(8);
      } else {
        expectSync(body.length, 16);
        expectSync(body[10], 0);
        result = Uint8List(12 + count)..setRange(12, 12 + count, target, offset);
        ByteData.sublistView(result).setUint16(8, count, Endian.little);
      }
      ByteData.sublistView(result).setUint32(4, address, Endian.little);
    }
    ByteData.sublistView(result)
      ..setUint16(0, command + 1, Endian.little)
      ..setUint16(2, result.length - 4, Endian.little);
    var response = wrapK10TestFrame(result);
    if (usb) {
      response[response.length - 4] = 0xFF;
      response[response.length - 3] = 0xFF;
      response = _unpackUsb(response);
    }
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

class _SettingsState extends ChangeNotifier implements AppContainer, K10Repository, K10AprsSettingsRepository, K10TxRepository, K10DeviceRepository {
  _SettingsState(this.k10);

  @override
  final K10Link k10;

  @override
  double? myLat, myLng, myAlt;

  double? _beaconAltOverride;

  @override
  double? get effectiveAltM => _beaconAltOverride ?? myAlt;

  void setBeaconAltOverride(double? altitude) {
    _beaconAltOverride = altitude;
    notifyListeners();
  }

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
  String get k10Mode => 'radio';

  @override
  K10WorkMode k10WorkMode = K10WorkMode.custom;

  @override
  bool k10AutoFeed = false;

  @override
  bool k10ForwardArmed = false;

  @override
  bool igateActive = false;

  @override
  int beaconAmbiguity = 0;

  @override
  bool k10GlobalTxReady = false;

  @override
  int pendingK10AckCount = 0;

  @override
  int pendingK10TxCount = 0;

  @override
  List<K10RfBlocker> k10RfBlockers = const <K10RfBlocker>[];

  @override
  List<String> k10PresetBlockers(K10WorkMode mode) => const <String>[];

  @override
  bool applyK10WorkMode(K10WorkMode mode) => true;

  @override
  void armK10Forwarding(bool enabled) {}

  @override
  void setK10Mode(String v) {}

  @override
  void setK10AutoFeed(bool v) {}

  @override
  void reloadUi() {}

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

  for (final version in ['8.01.49', '8.01.53']) {
    test('K10 $version USB 设置写入、校验和重启', () async {
      final radio = _CpsRadio(version: version, usb: true);
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      await link.connect(const TncDevice(id: '36b7:0001:fixture', kind: 'usb'));
      expect(link.usingUsb, isTrue);
      final before = await link.aprsSettings.read();
      expect(before.supportsUsbChannels, isTrue);
      expect(before.supportsTx, isFalse);
      final saved = await link.aprsSettings.save(before, {
        K10AprsField.latitude: '-10.5',
        K10AprsField.longitude: '20.25',
        K10AprsField.source: '1',
      });
      await link.rebootAfterAprsSave(saved);
      expect(radio.commands.reversed.take(3), [0x05DD, 0x02C3, 0x02C5]);
      expect(radio.bootConfig!.value(K10AprsField.latitude), '-10.500000');
      expect(link.connected, isFalse);
    });

    testWidgets('K10 $version 蓝牙设置写入、校验和重启', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final radio = _CpsRadio(version: version, wholeFrameWriteAcks: true);
      final answer = radio.onSend!;
      radio.onSend = (wire) {
        if (ByteData.sublistView(wire, 4).getUint16(0, Endian.little) != 0x05DD) {
          radio.onTxAck!(wire.length);
        }
        answer(wire);
      };
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      expect(await link.connect(k10TestRadio), isTrue);
      final read = link.aprsSettings.read();
      await _pumpRadio(tester);
      final save = link.aprsSettings.save(await read, {K10AprsField.comment: 'fixture'});
      await _pumpRadio(tester);
      final reboot = link.rebootAfterAprsSave(await save);
      await tester.pump(const Duration(seconds: 1));
      await reboot;
      expect(radio.bootConfig!.value(K10AprsField.comment), 'fixture');
      expect(radio.commands.last, 0x05DD);
      expect(link.connected, isFalse);
    });

    testWidgets('K10 $version 等整帧写入确认后才等待协议回包', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final radio = _CpsRadio(version: version, wholeFrameWriteAcks: true);
      final answer = radio.onSend!;
      int? helloSize;
      radio.onSend = (wire) {
        final request = ByteData.sublistView(wire, 4);
        if (request.getUint16(0, Endian.little) == 0x02BC) {
          helloSize = wire.length;
          radio.onTxAck!(20);
          answer(wire);
        } else {
          radio.onTxAck!(wire.length);
          answer(wire);
        }
      };
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      expect(await link.connect(k10TestRadio), isTrue);

      final read = link.aprsSettings.read();
      await tester.pump(const Duration(milliseconds: 4500));
      expect(link.aprsSettings.busy, isTrue);
      expect(radio.commands, [0x02BC]);
      radio.onTxAck!(helloSize!);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));
      expect((await read).version, version);
      expect(radio.commands, [0x02BC, 0x02C3, 0x02C3]);
    });

    testWidgets('K10 $version 区分写入确认超时与 CPS 回包超时', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final radio = _CpsRadio(version: version, wholeFrameWriteAcks: true);
      final writes = <int>[];
      radio.onSend = (wire) => writes.add(wire.length);
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      expect(await link.connect(k10TestRadio), isTrue);

      final noReply = expectLater(link.aprsSettings.read(), throwsA(K10AprsFailure.timeout));
      await tester.pump(const Duration(milliseconds: 4500));
      radio.onTxAck!(writes.single);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3999));
      expect(link.aprsSettings.busy, isTrue);
      await tester.pump(const Duration(milliseconds: 1));
      await noReply;

      final noAck = link.syncHistory(ring: K10HistoryRing.reports);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(writes, hasLength(2));
      await tester.pump(const Duration(seconds: 20));
      await noAck;
      expect(link.historyFailure, K10AprsFailure.transport);
      expect(writes, hasLength(2));
    });

    testWidgets('K10 $version 自动补录失败后先恢复接收，手动读通后再补录', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final radio = _CpsRadio(version: version, wholeFrameWriteAcks: true)
        ..addHistory(K10HistoryRing.reports, 0, 1700000000, 'N1ABC>APRS:>fixture');
      final answer = radio.onSend!;
      var writeAttempts = 0;
      radio.onSend = (wire) => writeAttempts++;
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      link.config.historyWindow = K10HistoryWindow.hour;
      expect(await link.connect(k10TestRadio), isTrue);
      await tester.pump();
      expect(writeAttempts, 1);

      await tester.pump(const Duration(seconds: 15));
      radio.onTxFailed!('BLE 写入应答超时');
      await tester.pump();
      expect(link.historyFailure, K10AprsFailure.transport);
      expect(link.automaticHistoryPaused, isTrue);

      radio.connected = false;
      radio.onClosed!();
      expect(await link.connect(k10TestRadio), isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(writeAttempts, 1);
      expect(link.receivingAprs, isTrue);
      expect(link.automaticHistoryPaused, isTrue);

      radio.onSend = (wire) {
        radio.onTxAck!(wire.length);
        answer(wire);
      };
      final manual = link.syncHistory(ring: K10HistoryRing.reports);
      await tester.pump();
      for (var i = 0; i <= K10HistoryRing.slots; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await manual;
      expect(link.history.single.info, '>fixture');
      expect(link.automaticHistoryPaused, isFalse);

      final hellos = radio.hellos.length;
      await link.disconnect();
      expect(await link.connect(k10TestRadio), isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(radio.hellos.length, hellos + 1);
      await link.disconnect();
      await tester.pump(const Duration(milliseconds: 150));
    });
  }

  testWidgets('K10 主动断开不暂停补录，意外掉线重连后显示暂停提示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var writeAttempts = 0;
    final radio = _CpsRadio(version: '8.01.53')
      ..onSend = (_) => writeAttempts++;
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    link.config.historyWindow = K10HistoryWindow.hour;

    expect(await link.connect(k10TestRadio), isTrue);
    await tester.pump();
    expect(writeAttempts, 1);
    await link.disconnect();
    await tester.pump();
    expect(await link.connect(k10TestRadio), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(writeAttempts, 2);
    expect(link.automaticHistoryPaused, isFalse);

    radio.connected = false;
    radio.onClosed!();
    await tester.pump();
    expect(link.historyFailure, K10AprsFailure.disconnected);
    expect(await link.connect(k10TestRadio), isTrue);
    await tester.pump(const Duration(milliseconds: 150));
    expect(writeAttempts, 2);
    expect(link.automaticHistoryPaused, isTrue);

    final state = _SettingsState(link);
    addTearDown(state.dispose);
    await tester.pumpWidget(_settingsApp(
      ListenableProvider<K10Repository>.value(
        value: state,
        child: const K10HistoryPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Automatic history retrieval was paused'), findsOneWidget);
  });

  test('K10 重连补录按时间过滤，手动读取旧短信并在离线时保留', () async {
    SharedPreferences.setMockInitialValues({
      'k10ConfigJson': '{"historyMinutes":15}',
    });
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final radio = _CpsRadio()
      ..addHistory(K10HistoryRing.inbox, 0, now - 1200,
          'N1ABC>APRS::N0CALL   :older message{01')
      ..addHistory(K10HistoryRing.inbox, 1, now - 60,
          'N1ABC>APRS::N0CALL   :recent message{02')
      ..addHistory(K10HistoryRing.reports, 0, now - 70,
          'N2ABC>APRS:!4512.00N/12015.00E>fixture');
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    final replayed = <String>[];
    link.onLine = replayed.add;
    await link.load();
    expect(link.config.historyWindow, K10HistoryWindow.quarterHour);
    final synced = Completer<void>();
    var started = false;
    link.onStateChanged = () {
      if (link.historyBusy) started = true;
      if (started && !link.historyBusy && !synced.isCompleted) synced.complete();
    };
    expect(await link.connect(k10TestRadio), isTrue);
    await synced.future.timeout(const Duration(seconds: 45));
    expect(link.historyFailure, isNull);
    expect(link.history.map((entry) => entry.sequence), [0, 1]);
    expect(link.history.last.message, 'recent message');
    await link.syncHistory(ring: K10HistoryRing.inbox);
    expect(link.history.map((entry) => entry.sequence), [0, 1, 0]);
    expect(link.history.last.message, 'older message');
    expect(replayed, isEmpty);
    expect(radio.writes, isEmpty);
    expect(radio.transmitted, isEmpty);
    await link.disconnect();
    final offline = K10Link(transport: K10TestTransport());
    addTearDown(offline.dispose);
    await offline.loadHistory();
    expect(offline.history.map((entry) => entry.key),
        orderedEquals(link.history.map((entry) => entry.key)));
  }, timeout: const Timeout(Duration(minutes: 1)));

  testWidgets('K10 自动回连补全地图和数据包，实时与历史报文去重', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(version: '8.01.53');
    final link = K10Link(transport: radio);
    final packetStore = InMemoryPacketRepository();
    final state = AppContainer(
      k10Link: link,
      preferencesDao: PreferencesDao(FakeKeyValueStore()),
      packetRepository: packetStore,
      skipTimers: true,
    );
    try {
      await tester.pump(const Duration(milliseconds: 200));
      final stations = state.stationCoordinator;
      final latestLine = 'N1ABC>APRS:!4518.00N/12015.00E>live';
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      DateTime recordedAt(int seconds) =>
          DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      Iterable<String> calls() => stations.stations.map((s) => s.call);

      Future<void> finishHistory() async {
        await tester.pump();
        expect(link.historyBusy, isTrue);
        for (var cycle = 0; cycle < 260 && link.historyBusy; cycle++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(link.historyBusy, isFalse);
        expect(link.historyFailure, isNull);
      }

      link.config.enabled = true;
      await link.connect(k10TestRadio);
      state.linkOrchestrator.adoptK10Link(true);
      stations.upsertStation(
        'N1ABC',
        const ParsedPos(lat: 45.1, lng: 120.25),
        heardAt: recordedAt(now - 180),
        via: AppContainer.srcK10,
      );
      stations.upsertStation(
        'N2ABC',
        const ParsedPos(lat: 44.9, lng: 120),
        heardAt: recordedAt(now - 790),
      );
      radio.receivePosition(latestLine);
      await tester.pump();
      final live = stations.stations.singleWhere((s) => s.call == 'N1ABC');
      final liveTime = live.lastHeard;
      expect(live.lat, closeTo(45.3, .00001));
      expect(link.rxNativeFrames, 1);
      final packetsBefore = stations.packets.length;
      final livePacket = stations.packets.singleWhere((p) => p.raw == latestLine);
      final liveCount = stations.packetsRx;
      final gateBefore = state.rfRelayAndIgateCoordinator.igateRfSeen;

      radio
        ..addHistory(K10HistoryRing.reports, 0,
            liveTime.millisecondsSinceEpoch ~/ 1000, latestLine)
        ..addHistory(K10HistoryRing.reports, 1, now - 120,
            'N1ABC>APRS:!4512.00N/12015.00E>missed')
        ..addHistory(K10HistoryRing.reports, 2, now - 720,
            'N2ABC>APRS:!4500.00N/12000.00E>backfilled')
        ..addHistory(K10HistoryRing.reports, 3, now - 1200,
            'N3ABC>APRS:!4500.00N/12000.00E>outside window')
        ..addHistory(K10HistoryRing.reports, 4, now + 120,
            'N4ABC>APRS:!4500.00N/12000.00E>future')
        ..addHistory(K10HistoryRing.reports, 5, 0,
            'N5ABC>APRS:!4500.00N/12000.00E>unknown time')
        ..addHistory(K10HistoryRing.reports, 6, now - 60,
            'N6ABC>APRS:>status')
        ..addHistory(K10HistoryRing.reports, 7, now - 45,
            'N8ABC>APRS:!4524.00N/12000.00E>first position  ')
        ..addHistory(K10HistoryRing.inbox, 0, now - 60,
            'N7ABC>APRS:!4500.00N/12000.00E>not a report');
      final manual = link.syncHistory(ring: K10HistoryRing.reports);
      await finishHistory();
      await manual;
      expect(link.history, hasLength(8));
      expect(calls(), unorderedEquals(['N1ABC', 'N2ABC']));
      expect(stations.packets, hasLength(packetsBefore));

      link.config.historyWindow = K10HistoryWindow.quarterHour;
      radio.connected = false;
      radio.onClosed!();
      await tester.pump();
      expect(link.connected, isFalse);
      await tester.pump(const Duration(seconds: 8));
      expect(link.connected, isTrue);
      await finishHistory();

      expect(calls(), unorderedEquals(['N1ABC', 'N2ABC', 'N8ABC']));
      final recovered = stations.stations.singleWhere((s) => s.call == 'N2ABC');
      final added = stations.stations.singleWhere((s) => s.call == 'N8ABC');
      expect(added.lat, closeTo(45.4, .00001));
      expect(added.lastHeard, recordedAt(now - 45));
      expect(recovered.heardVia, AppContainer.srcK10);
      expect(recovered.lat, closeTo(45, .00001));
      expect(recovered.lastHeard, recordedAt(now - 720));
      expect(const StationFilter(range: '10m').matches(recovered), isFalse);
      expect(const StationFilter(range: '30m').matches(recovered), isTrue);
      expect(live.lastHeard, liveTime);
      expect(live.lat, closeTo(45.3, .00001));
      expect(live.track.map((point) => point.time), [
        recordedAt(now - 180), recordedAt(now - 120), liveTime,
      ]);
      expect(live.track[1].lat, closeTo(45.2, .00001));
      final imported = stations.packets
          .where((p) => p.source == DeviceSources.k10History)
          .toList();
      expect(imported.map((p) => p.src), ['N8ABC', 'N6ABC', 'N1ABC', 'N2ABC']);
      expect(imported.first.time, recordedAt(now - 45));
      expect(imported.first.raw, 'N8ABC>APRS:!4524.00N/12000.00E>first position  ');
      expect(imported[1].type, 'status');
      expect(stations.packets.where((p) => p.raw == latestLine), hasLength(1));
      expect(stations.packets.first, same(livePacket));
      expect(stations.packetsRx, liveCount);
      expect(await packetStore.count(), packetsBefore + 4);

      final first = imported.first;
      stations.pushPacket(Packet(
        first.raw.trimRight(), first.src, first.dest, first.type,
        first.time.add(const Duration(milliseconds: 500)),
        source: DeviceSources.k10,
      ));
      expect(stations.packets.where((p) => p.raw == first.raw), [first]);
      expect(stations.packetsRx, liveCount + 1);

      stations.packets.removeWhere((p) => p.source == DeviceSources.k10History);
      await link.disconnect();
      await link.connect();
      state.linkOrchestrator.adoptK10Link(true);
      await finishHistory();
      expect(live.track, hasLength(3));
      expect(recovered.track, hasLength(2));
      expect(added.track, hasLength(1));
      expect(link.rxNativeFrames, 1);
      expect(stations.packets, hasLength(packetsBefore));
      expect(await packetStore.count(), packetsBefore + 4);
      await stations.initPacketHistory();
      expect(stations.packets, hasLength(packetsBefore + 4));
      expect(stations.packets[1].time, first.time);
      expect(state.rfRelayAndIgateCoordinator.igateRfSeen, gateBefore);
      expect(radio.transmitted, isEmpty);
    } finally {
      state.dispose();
      await tester.pump(const Duration(seconds: 12));
    }
  });

  testWidgets('K10 历史桌面双栏可离线看短信和信标坐标', (tester) async {
    const malformedReport = 'N3ABC>APRS:!49  .12N/072  .34W>odd spacing';
    SharedPreferences.setMockInitialValues({
      'k10AprsHistoryJson': jsonEncode([
        [K10HistoryRing.inbox.index, 0, 1700000000, 2, 'N1ABC>APRS::N0CALL   :offline text{01'],
        [K10HistoryRing.reports.index, 0, 1700000000, 0, 'N2ABC>APRS:!4512.00N/12015.00E>fixture'],
        [K10HistoryRing.reports.index, 1, 1700000001, 0, malformedReport],
      ]),
    });
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final link = K10Link(transport: K10TestTransport());
    addTearDown(link.dispose);
    await tester.pumpWidget(ListenableProvider<K10Repository>.value(
      value: _SettingsState(link),
      child: _settingsApp(const K10HistoryPage()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('offline text'), findsOneWidget);
    expect(find.byType(VerticalDivider), findsOneWidget);
    await tester.tap(find.text('Beacons and reports'));
    await tester.pumpAndSettle();
    expect(find.text('45.20000, 120.25000'), findsOneWidget);
    await tester.tap(find.text('N3ABC'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(malformedReport), findsOneWidget);
    expect(find.text('45.20000, 120.25000'), findsNothing);
  });

  test('K10 长信标后半块应答丢失时重读该块并继续扫描', () async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()
      ..addHistory(K10HistoryRing.reports, 0, 1700000000,
          'N1ABC>APRS:!4512.00N/12015.00E>${'X' * 110}')
      ..addHistory(K10HistoryRing.reports, 1, 1700000001,
          'N2ABC>APRS:>next report');
    final answer = radio.onSend!;
    var tailReads = 0;
    radio.onSend = (wire) {
      final body = ByteData.sublistView(wire, 4);
      if (body.getUint16(0, Endian.little) == 0x02C3 &&
          body.getUint32(4, Endian.little) == K10HistoryRing.reports.address + 128 &&
          ++tailReads == 1) {
        return;
      }
      answer(wire);
    };
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    expect(await link.connect(k10TestRadio), isTrue);
    await link.syncHistory(ring: K10HistoryRing.reports);
    expect(tailReads, 2);
    expect(link.historyFailure, isNull);
    expect(link.history.map((entry) => entry.sender), ['N2ABC', 'N1ABC']);
  });

  test('K10 长信标读取中首块变化时跳过该条并继续扫描', () async {
    SharedPreferences.setMockInitialValues({});
    const ring = K10HistoryRing.reports;
    const seconds = 1700000000;
    final radio = _CpsRadio(version: '8.01.53')
      ..addHistory(
        ring, 0, seconds, 'N1ABC>APRS:!4512.00N/12015.00E>${'X' * 110}',
      )
      ..addHistory(ring, 1, seconds + 1, 'N2ABC>APRS:>next report');
    final answer = radio.onSend!;
    radio.onSend = (wire) {
      final request = ByteData.sublistView(wire, 4);
      if (request.getUint16(0, Endian.little) == 0x02C3 &&
          request.getUint32(4, Endian.little) == ring.address + 128) {
        radio.addHistory(
          ring, 0, seconds, 'N1ABC>APRS:!4512.00N/12015.00E>${'Y' * 110}',
        );
      }
      answer(wire);
    };
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    expect(await link.connect(k10TestRadio), isTrue);
    await link.syncHistory(ring: ring);
    expect(link.historyFailure, isNull);
    expect(link.history.single.sender, 'N2ABC');
  });

  test('K10 历史读取途中断开时，缓存已满也保留手动读取的旧短信', () async {
    SharedPreferences.setMockInitialValues({
      'k10AprsHistoryJson': jsonEncode([
        for (var index = 0; index < 256; index++)
          [
            K10HistoryRing.inbox.index,
            index,
            1700001000 - index,
            2,
            'N2ABC>APRS::N0CALL   :cached message $index',
          ],
      ]),
    });
    final radio = _CpsRadio()
      ..addHistory(K10HistoryRing.inbox, 0, 1700000000,
          'N1ABC>APRS::N0CALL   :keep after disconnect{01');
    final answer = radio.onSend!;
    radio.onSend = (wire) {
      final body = ByteData.sublistView(wire, 4);
      if (body.getUint16(0, Endian.little) == 0x02C3 &&
          body.getUint32(4, Endian.little) == K10HistoryRing.inbox.address + 256) {
        radio.connected = false;
        radio.onClosed!();
        return;
      }
      answer(wire);
    };
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    await link.connect(k10TestRadio);
    await link.syncHistory(ring: K10HistoryRing.inbox);
    expect(link.historyFailure, K10AprsFailure.disconnected);
    expect(link.history, hasLength(256));
    expect(link.history.last.message, 'keep after disconnect');
    final offline = K10Link(transport: K10TestTransport());
    addTearDown(offline.dispose);
    await offline.loadHistory();
    expect(offline.history.map((entry) => entry.key),
        orderedEquals(link.history.map((entry) => entry.key)));
  });

  testWidgets('USB 空信道有独立提示，两组草稿只允许编辑一组', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(usb: true);
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
    await link.connect(const TncDevice(id: '36b7:0001:fixture', kind: 'usb'));
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));

    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await _pumpRadio(tester);
    }

    final globalRead = find.text(strings.k10AprsRead).first;
    await tapVisible(globalRead);
    await tapVisible(find.text(strings.k10ChannelAprs));
    final channelRead = find.text(strings.k10AprsRead).last;
    await tapVisible(channelRead);
    expect(find.text(strings.k10ChannelEmpty), findsOneWidget);
    expect(radio.writes, isEmpty);

    radio.attributes[0] = 5;
    ByteData.sublistView(radio.channelData).setUint32(0, 43312500, Endian.little);
    await tapVisible(channelRead);
    expect(find.text('CH 1'), findsOneWidget);
    final selector = tester.widget<SettingsChoice<int>>(
      find.widgetWithText(SettingsChoice<int>, strings.k10ChannelTxPreset),
    );
    expect(selector.options, List<int>.generate(8, (index) => index));
    expect(selector.labelOf(1), '1 → ${strings.k10AprsPreset} 2');
    expect(selector.labelOf(7), '7 → ${strings.k10AprsPreset} 8');

    await tapVisible(find.text(strings.k10AprsBeacon));
    final latitude = find.byKey(
      const ValueKey<(K10AprsField, int, String?)>((K10AprsField.latitude, 1, null)),
    );
    final positionEditor = tester.widget<TextFormField>(latitude);
    expect(positionEditor.enabled, isTrue);
    await tester.ensureVisible(latitude);
    await tester.enterText(latitude, '12');
    await tester.pumpAndSettle();

    SettingsSwitch channelSwitch() => tester.widget<SettingsSwitch>(
      find.widgetWithText(SettingsSwitch, strings.k10ChannelRx),
    );
    expect(channelSwitch().enabled, isFalse);
    expect(find.text(strings.k10AprsFinishDraft), findsOneWidget);

    await tester.enterText(latitude, '0.000000');
    await tester.pumpAndSettle();
    expect(channelSwitch().enabled, isTrue);
    channelSwitch().onChanged(true);
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(latitude).enabled, isFalse);
    expect(find.text(strings.k10AprsFinishDraft), findsOneWidget);

    final channelSave = find.text(strings.k10AprsWriteAndReboot).at(1);
    await tapVisible(channelSave);
    expect(radio.writes, [0]);
    expect(radio.channelData[0x3d], 1);
    expect(radio.commands.last, 0x05DD);
    expect(link.connected, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  test('APRS 对应信道 A/B 按原厂中英文版本分别启用', () {
    const expected = {
      '8.01.49': false,
      '8.01.52': false,
      '8.01.53': true,
      'v8.01.54': true,
      '8.02.16': false,
      '8.02.17': false,
      '8.02.18': true,
      '8.02.19': true,
      '8.03.53': false,
      '': false,
    };
    for (final entry in expected.entries) {
      expect(k10SupportsAprsTxChannelAB(entry.key), entry.value, reason: entry.key);
    }
  });

  for (final (version, supportsAB) in [
    ('8.01.49', false),
    ('8.01.53', true),
    ('8.02.16', false),
    ('8.02.18', true),
  ]) {
    testWidgets('USB $version 校验 APRS 发射信道并只写选择字节', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final radio = _CpsRadio(version: version, usb: true)
        ..attributes[0] = 5
        ..channelData.fillRange(0, 64, 0xA5)
        ..channelData[0x08] = 0
        ..channelData[0x09] = 0
        ..channelData[0x3D] = 0;
      ByteData.sublistView(radio.channelData).setUint32(0, 43312500, Endian.little);
      final link = K10Link(transport: radio);
      addTearDown(link.dispose);
      await link.connect(const TncDevice(id: '36b7:0001:fixture', kind: 'usb'));
      final reading = link.aprsSettings.read();
      await _pumpRadio(tester);
      final snapshot = await reading;
      expect(snapshot.supportsAprsTxChannelAB, supportsAB);

      final original = Uint8List.fromList(radio.channelData);
      final readingChannel = link.aprsSettings.readUsbChannel(snapshot, 1);
      await _pumpRadio(tester);
      var channel = await readingChannel;
      for (final selection in [
        if (!supportsAB) K10AprsChannel.legacyMaxTxSelection,
        K10AprsChannel.lastFrequencyPreset,
        K10AprsChannel.txChannelA,
        K10AprsChannel.txChannelB,
      ]) {
        final save = link.aprsSettings.saveUsbChannel(
          snapshot,
          channel,
          receive: channel.receive,
          ptt: channel.ptt,
          preset: selection,
        );
        if (!supportsAB && selection > K10AprsChannel.legacyMaxTxSelection) {
          final rejected = expectLater(
            save,
            selection == K10AprsChannel.lastFrequencyPreset
                ? throwsArgumentError
                : throwsA(K10AprsFailure.unsupported),
          );
          await _pumpRadio(tester);
          await rejected;
          expect(radio.channelData[0x09], K10AprsChannel.legacyMaxTxSelection);
          expect(radio.writes, [0]);
          continue;
        }
        await _pumpRadio(tester);
        expect(await save, isTrue);
        expect(
          radio.channelData,
          Uint8List.fromList(original)..[0x09] = selection,
        );
        final verify = link.aprsSettings.readUsbChannel(snapshot, 1);
        await _pumpRadio(tester);
        channel = await verify;
        expect(channel.preset, selection);
      }
      expect(radio.writes, List<int>.filled(supportsAB ? 3 : 1, 0));
    });
  }

  testWidgets('USB 8.01.53 信道页显示 A/B 并保存后重启', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(version: '8.01.53', usb: true)
      ..attributes[0] = 5
      ..channelData[0x09] = K10AprsChannel.txChannelA;
    ByteData.sublistView(radio.channelData).setUint32(0, 43312500, Endian.little);
    final link = K10Link(transport: radio);
    final state = _SettingsState(link);
    addTearDown(state.dispose);
    await link.connect(const TncDevice(id: '36b7:0001:fixture', kind: 'usb'));
    await tester.pumpWidget(_settingsApp(
      ListenableProvider<K10AprsSettingsRepository>.value(
        value: state, child: const K10AprsSettingsPage(),
      ),
    ));
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await _pumpRadio(tester);
    }

    await tapVisible(find.text(strings.k10AprsRead).first);
    await tapVisible(find.text(strings.k10ChannelAprs));
    await tapVisible(find.text(strings.k10AprsRead).last);
    final selector = tester.widget<SettingsChoice<int>>(
      find.widgetWithText(SettingsChoice<int>, strings.k10ChannelTxPreset),
    );
    expect(selector.value, K10AprsChannel.txChannelA);
    expect(selector.options, List<int>.generate(11, (index) => index));
    expect(
      selector.labelOf(K10AprsChannel.txChannelA),
      strings.k10ChannelCorresponding('A'),
    );
    expect(
      selector.labelOf(K10AprsChannel.txChannelB),
      strings.k10ChannelCorresponding('B'),
    );
    selector.onChanged(K10AprsChannel.txChannelB);
    await tester.pumpAndSettle();
    await tapVisible(find.text(strings.k10AprsWriteAndReboot).at(1));
    expect(radio.writes, [0]);
    expect(radio.channelData[0x09], K10AprsChannel.txChannelB);
    expect(radio.commands.last, 0x05DD);
    expect(link.connected, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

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
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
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
    expect(find.text('38 m'), findsOneWidget);
    expect(find.text(strings.k10AprsPositionFieldsHint), findsOneWidget);
    final fill = find.byKey(const ValueKey('k10-fill-fixed-position'));
    await tester.ensureVisible(fill);
    await tester.pumpAndSettle();
    await tester.tap(fill);
    await tester.pumpAndSettle();
    expect(fieldValue(K10AprsField.latitude, 2), '-31.205760');
    expect(fieldValue(K10AprsField.longitude, 2), '-120.817000');
    expect(fieldValue(K10AprsField.altitude, 2), '38');

    state.myAlt = null;
    state.setBeaconAltOverride(null);
    await tester.pumpAndSettle();
    expect(find.text(strings.noData), findsOneWidget);
    await tester.tap(fill);
    await tester.pumpAndSettle();
    expect(fieldValue(K10AprsField.altitude, 3), '38');

    state.setBeaconAltOverride(57);
    await tester.pumpAndSettle();
    expect(find.text('57 m'), findsOneWidget);
    await tester.tap(fill);
    await tester.pumpAndSettle();
    expect(fieldValue(K10AprsField.altitude, 4), '57');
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
    expect(fieldValue(K10AprsField.latitude, 5), '-31.205760');
    expect(fieldValue(K10AprsField.longitude, 5), '-120.817000');
    expect(fieldValue(K10AprsField.altitude, 5), '57');
    expect(radio.commands.sublist(radio.commands.length - 3), [0x02C5, 0x02C3, 0x05DD]);
    expect(radio.bootConfig!.value(K10AprsField.source), '1');
    expect(radio.bootConfig!.value(K10AprsField.latitude), '-31.205760');
    expect(radio.bootConfig!.value(K10AprsField.altitude), '57');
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
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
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

  test('K10 心率超过帧预算时仍保留可发送的位置信标', () {
    final config = txConfig({
      K10AprsField.path: 'N1ABC,N2ABC,N3ABC,N4ABC,N5ABC,N6ABC',
      K10AprsField.comment: List.filled(48, 'X').join(),
    });
    final plain = K10AprsTx.beacon(config, 1.25, -2.5, ambiguity: 0);
    final withHeartRate = K10AprsTx.beacon(
      config, 1.25, -2.5, ambiguity: 0, heartRate: 82,
    );
    expect(plain.bytes, hasLength(K10AprsTx.maxFrameLength));
    expect(withHeartRate.bytes, plain.bytes);
    expect(withHeartRate.preview, plain.preview);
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

  test('K10 历史读请求发出前为等待中的发射让路并保留已读记录', () async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio()
      ..data.setAll(0, txConfig().copyBytes())
      ..addHistory(
        K10HistoryRing.inbox, 0, 1700000000,
        'N1ABC>APRS::N0CALL-7 :retained text{01',
      );
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final packet = K10AprsTx.raw(snapshot.config, '>test');
    final sent = Completer<void>();
    radio.commands.clear();
    final answer = radio.onSend!;
    radio.onSend = (wire) {
      answer(wire);
      final request = ByteData.sublistView(wire, 4);
      if (request.getUint16(0, Endian.little) == 0x02C3 &&
          request.getUint32(4, Endian.little) == K10HistoryRing.inbox.address) {
        Timer.run(() => sent.complete(cps.scheduleTransmit(
          snapshot, packet.bytes,
          priority: K10TxPriority.manual, allowed: () => true,
        )));
      }
    };
    await link.syncHistory(ring: K10HistoryRing.inbox);
    expect(link.historyFailure, K10AprsFailure.busy);
    expect(link.history.single.message, 'retained text');
    await sent.future.timeout(const Duration(seconds: 3));
    expect(radio.commands, [0x02BC, 0x02C3, 0x02BC, 0x02DD]);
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
    var deliverLateReply = false;
    radio.dropTxReply = true;
    radio.onSend = (bytes) {
      if (deliverLateReply) {
        deliverLateReply = false;
        final late = Uint8List(8);
        ByteData.sublistView(late)
          ..setUint16(0, 0x02DE, Endian.little)
          ..setUint16(2, 4, Endian.little);
        radio.onBytes!(wrapK10TestFrame(late));
      }
      answer(bytes);
      if (radio.commands.last == 0x02DD) {
        deliverLateReply = true;
        radio.onTxFailed!('write-failed');
      }
    };
    await expectLater(
      cps.transmit(snapshot, frame, allowed: () => true),
      throwsA(K10AprsFailure.txUncertain),
    );
    expect(radio.transmitted, hasLength(1));
    expect(cps.txUncertain, isFalse);
    expect(cps.lastSnapshot, same(snapshot));
    radio.dropTxReply = false;
    radio.onSend = answer;
    final next = K10AprsTx.message(snapshot.config, 'N1ABC', 'next').bytes;
    radio.txResult = 1;
    await expectLater(
      cps.transmit(snapshot, next, allowed: () => true),
      throwsA(K10AprsFailure.txRejected),
    );
    expect(radio.transmitted, hasLength(2));
    expect(radio.transmitted.last, endsWith(':next'));
    expect(cps.txAcceptedCount, 0);
  });

  test('同链路检查失败保持阻止发射，重新读取成功后恢复', () async {
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final frame = K10AprsTx.message(snapshot.config, 'N1ABC', 'test').bytes;
    final answer = radio.onSend!;
    var submitted = false;
    radio.dropTxReply = true;
    radio.onSend = (bytes) {
      final command = ByteData.sublistView(bytes, 4).getUint16(0, Endian.little);
      if (submitted && command == 0x02BC) {
        radio.onTxFailed!('write-failed');
        return;
      }
      answer(bytes);
      if (command == 0x02DD) {
        submitted = true;
        radio.onTxFailed!('write-failed');
      }
    };
    await expectLater(cps.transmit(snapshot, frame, allowed: () => true),
        throwsA(K10AprsFailure.txUncertain));
    expect(cps.txUncertain, isTrue);
    await expectLater(cps.transmit(snapshot, frame, allowed: () => true),
        throwsA(K10AprsFailure.txUncertain));
    expect(radio.transmitted, hasLength(1));
    expect(link.connected, isTrue);
    radio.onSend = answer;
    await cps.read();
    expect(cps.txUncertain, isFalse);
  });

  test('收到电台发射应答时，漏掉 BLE 写回调也能确认结果', () async {
    final radio = _CpsRadio(wholeFrameWriteAcks: true)
      ..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    final answer = radio.onSend!;
    radio.onSend = (bytes) {
      final command = ByteData.sublistView(bytes, 4).getUint16(0, Endian.little);
      if (command == 0x02DD) {
        answer(bytes);
        radio.onTxFailed!('missing-write-callback');
      } else {
        radio.onTxAck!(bytes.length);
        answer(bytes);
      }
    };
    await link.connect(k10TestRadio);
    final cps = link.aprsSettings;
    final snapshot = await cps.read();
    final frame = K10AprsTx.message(snapshot.config, 'N1ABC', 'fixture').bytes;
    await cps.transmit(snapshot, frame, allowed: () => true);
    expect(cps.txAcceptedCount, 1);
    expect(cps.txUncertain, isFalse);
    expect(radio.transmitted, hasLength(1));
  });

  test('自动信标同链路检查恢复后保持定时，旧信标不重发', () async {
    final radio = _CpsRadio()..data.setAll(0, txConfig().copyBytes());
    final link = K10Link(transport: radio);
    addTearDown(link.dispose);
    await link.connect(k10TestRadio);
    final snapshot = await link.aprsSettings.read();
    final originalSend = radio.onSend!;
    radio.dropTxReply = true;
    radio.onSend = (bytes) {
      originalSend(bytes);
      if (radio.commands.last == 0x02DD) radio.onTxFailed!('write-failed');
    };
    final start = DateTime(2026);
    expect(link.armAutoBeacon(snapshot, start), isTrue);
    Future<void> tick(int second) => link.tickAutoBeacon(
      start.add(Duration(seconds: second)),
      intervalSeconds: 30,
      allowed: () => true,
      positionReady: () => true,
      packet: (config) => K10AprsTx.beacon(config, 24, 118, ambiguity: 0),
    );
    await tick(60);
    expect(link.autoBeaconEnabled, isTrue);
    expect(link.autoBeaconFailure, K10AprsFailure.txUncertain);
    expect(link.aprsSettings.txUncertain, isFalse);
    await tick(61);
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
          body: SingleChildScrollView(
            child: ListenableProvider<K10TxRepository>.value(
              value: state,
              child: const K10TxCard(),
            ),
          ),
        ),
      ),
    );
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
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10AprsSettingsPage)));
    final picker = find.byKey(const ValueKey(K10AprsField.symbol));
    expect(strings.k10AprsModeHint, contains(strings.k10AprsRead));
    expect(strings.k10AprsModeHint, isNot(contains('MENU')));
    expect(find.text(strings.k10AprsModeHint), findsOneWidget);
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
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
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

  testWidgets('8.02.16 起开放修改；未知图标编号原样显示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final radio = _CpsRadio(version: '8.02.16')..data[6] = 255;
    final link = K10Link(transport: radio);
    final state = _SettingsState(link)
      ..myLat = 24
      ..myLng = 118
      ..myPositionReportable = true;
    await link.connect(k10TestRadio);
    await tester.pumpWidget(_settingsApp(ListenableProvider<K10AprsSettingsRepository>.value(value: state, child: const K10AprsSettingsPage())));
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
    expect(picker.onChanged, isNotNull);
    expect(
      tester
          .widget<SettingsActionButton>(
            find.byKey(const ValueKey('k10-fill-fixed-position')),
          )
          .onPressed,
      isNotNull,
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
    await tester.pumpWidget(ListenableProvider<K10DeviceRepository>.value(
      value: state,
      child: _settingsApp(const K10DevicePage()),
    ));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10DevicePage)));
    final entry = find.text(strings.k10AprsSettings);
    final scan = find.text(strings.linkScanAction);
    expect(entry.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(entry).dy, lessThan(tester.getTopLeft(scan).dy));
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('蓝牙连接后收起扫描结果，主动扫描时重新显示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final link = K10Link(transport: K10TestTransport());
    addTearDown(link.dispose);
    final state = _SettingsState(link);
    addTearDown(state.dispose);
    expect(await link.scan(), [k10TestRadio]);
    expect(await link.connect(const TncDevice(
      id: 'active-radio', name: 'Portable demo', kind: 'ble',
    )), isTrue);
    await tester.pumpWidget(_settingsApp(
      MultiProvider(
        providers: [
          ListenableProvider<K10DeviceRepository>.value(value: state),
          ListenableProvider<K10TxRepository>.value(value: state),
        ],
        child: const K10DevicePage(),
      ),
    ));
    await tester.pumpAndSettle();
    final strings = S.of(tester.element(find.byType(K10DevicePage)));
    final scannedDevice = find.text(k10TestRadio.label);
    expect(scannedDevice, findsNothing);
    expect(find.text(strings.linkNoPaired), findsNothing);

    final scan = find.text(strings.linkScanAction);
    await tester.ensureVisible(scan);
    await tester.tap(scan.hitTestable());
    await tester.pumpAndSettle();
    expect(scannedDevice, findsOneWidget);
    expect(link.receivingAprs, isTrue);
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

      radio.data[0xF8] = 0x42;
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
      radio.data[0x23] = 1;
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

    test('未知固件在握手时拒绝，已支持的中英文版本可重启', () async {
      final legacy = _CpsRadio(version: 'K10V7');
      final legacyLink = K10Link(transport: legacy);
      await legacyLink.connect(k10TestRadio);
      await expectLater(
        legacyLink.aprsSettings.read(),
        throwsA(K10AprsFailure.unsupported),
      );
      expect(legacy.commands, [0x02BC]);
      await legacyLink.disconnect();

      for (final version in ['8.01.49', '8.01.75', '8.02.16']) {
        final radio = _CpsRadio(version: version);
        final link = K10Link(transport: radio);
        await link.connect(k10TestRadio);
        final snapshot = await link.aprsSettings.read();
        expect(snapshot.supportsReboot, isTrue);
        expect(snapshot.writable, isTrue);
        await link.disconnect();
      }
    });

    test('固件识别限于中文 8.01.49 起和英文 8.02 系列', () {
      for (final v in ['8.01.49', '8.01.50', '8.02.00', '8.02.16', 'V8.02.25']) {
        expect(k10FirmwareSupported(v), isTrue, reason: v);
      }
      for (final v in ['8.01.48', '8.10.0', '9.0.0', '8.02', '', 'K10V7']) {
        expect(k10FirmwareSupported(v), isFalse, reason: v);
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

    test('8.02.16 及以上可读写；受保护拒绝读取、切换电台后拒绝写入旧草稿',
        () async {
      final english = _CpsRadio(version: '8.02.16');
      final englishLink = K10Link(transport: english);
      await englishLink.connect(k10TestRadio);
      final newer = await englishLink.aprsSettings.read();
      expect(newer.writable, isTrue);
      expect(newer.supportsTx, isTrue);
      await englishLink.aprsSettings.save(newer, {K10AprsField.source: '2'});
      expect(english.writes, isNotEmpty);
      await englishLink.disconnect();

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
