import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/stations/packets_page.dart';
import 'package:aprslocus/ui/scenes/stations/packets_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_guide_repository.dart';
import 'support/fakes/fake_k10_tx_repository.dart';
import 'support/fakes/fake_packet_tx_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_tnc_device_repository.dart';

void main() {
  testWidgets('数据包显示 K10 历史补录来源', (tester) async {
    final stats = FakeStationStatsRepository()
      ..packets = [
        Packet(
          'N1ABC>APRS:!4512.00N/12015.00E>fixture',
          'N1ABC', 'APRS', 'position',
          DateTime.now().subtract(const Duration(minutes: 3)),
          source: DeviceSources.k10History,
        ),
      ];
    final guide = FakeGuideRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats, aprsIs: aprsIs, k10Tx: k10Tx, tnc: tnc, packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      guide.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });
    await tester.pumpWidget(ListenableProvider<GuideRepository>.value(
      value: guide,
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PacketsPage(viewModel: vm)),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('K10 历史补录'), findsOneWidget);
    expect(find.text('N1ABC'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('initial sync snapshots all packet page repositories', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    addTearDown(() {
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    final packet = Packet('A>B:hi', 'A', 'B', 'message', DateTime(2026));
    stats.packets = [packet];
    stats.packetsRx = 12;
    stats.packetsTx = 3;
    stats.packetsPerMin = 4;
    aprsIs.connected = true;
    aprsIs.packetSearchHistory.addAll(['one', 'two']);
    k10Tx.usingRf = true;
    tnc.txPath = 'APALOC,WIDE1-1';
    packetTx.rfMaxFrame = 128;

    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(vm.dispose);

    expect(vm.state.packets, [packet]);
    expect(vm.state.packetsRx, 12);
    expect(vm.state.packetsTx, 3);
    expect(vm.state.packetsPerMin, 4);
    expect(vm.state.connected, isTrue);
    expect(vm.state.usingRf, isTrue);
    expect(vm.state.txPath, 'APALOC,WIDE1-1');
    expect(vm.state.rfMaxFrame, 128);
    expect(vm.state.searchHistory, ['one', 'two']);
    expect(vm.state.hasSearchHistory, isTrue);
  });

  test('repository notifications update state once and skip equal snapshots', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    var notifications = 0;
    vm.addListener(() => notifications++);

    stats.notifyListeners();
    expect(notifications, 0);

    stats.packetsRx = 5;
    stats.notifyListeners();
    expect(vm.state.packetsRx, 5);
    expect(notifications, 1);

    aprsIs.connected = true;
    aprsIs.notifyListeners();
    expect(vm.state.connected, isTrue);
    expect(notifications, 2);

    k10Tx.setUsingRf(true);
    expect(vm.state.usingRf, isTrue);
    expect(notifications, 3);

    tnc.setTxPath('APALOC,WIDE2-2');
    expect(vm.state.txPath, 'APALOC,WIDE2-2');
    expect(notifications, 4);

    packetTx.setRfMaxFrame(256);
    expect(vm.state.rfMaxFrame, 256);
    expect(notifications, 5);
  });

  test('sendPacket delegates and preserves error text', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    packetTx.sendResult = 'not-connected';
    expect(vm.sendPacket('A>B:hi'), 'not-connected');
    expect(packetTx.sent, ['A>B:hi']);

    packetTx.sendResult = null;
    expect(vm.sendPacket('A>B:ok'), isNull);
    expect(packetTx.sent, ['A>B:hi', 'A>B:ok']);
  });

  test('search history actions delegate and refresh snapshot', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    var notifications = 0;
    vm.addListener(() => notifications++);

    vm.rememberSearch('BG7LZQ');
    expect(aprsIs.remembered, ['BG7LZQ']);
    expect(vm.state.searchHistory, ['BG7LZQ']);
    expect(notifications, 1);

    vm.rememberSearch('BG7LZQ');
    expect(notifications, 1);

    vm.forgetSearch('BG7LZQ');
    expect(aprsIs.forgotten, ['BG7LZQ']);
    expect(vm.state.searchHistory, isEmpty);
    expect(vm.state.hasSearchHistory, isFalse);

    vm.rememberSearch('again');
    vm.clearSearchHistory();
    expect(aprsIs.cleared, 1);
    expect(vm.state.searchHistory, isEmpty);
  });

  test('stationFor finds matching station', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    final station = Station(
      call: 'BG7LZQ-9',
      symbol: '>',
      lat: 23,
      lng: 113,
      lastHeard: DateTime(2026),
    );
    stats.stations = [station];

    expect(vm.stationFor('BG7LZQ-9'), same(station));
    expect(vm.stationFor('N0CALL'), isNull);
  });

  test('setActive(false) defers updates until reactivated', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      vm.dispose();
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    var notifications = 0;
    vm.addListener(() => notifications++);

    vm.setActive(false);
    stats.packetsRx = 15;
    stats.notifyListeners();
    expect(notifications, 0);
    expect(vm.state.packetsRx, 0);

    vm.setActive(true, notify: false);
    expect(notifications, 0);
    expect(vm.state.packetsRx, 15);

    stats.packetsRx = 16;
    stats.notifyListeners();
    expect(notifications, 1);
    expect(vm.state.packetsRx, 16);
  });

  test('dispose removes listeners and ignores later updates', () {
    final stats = FakeStationStatsRepository();
    final aprsIs = FakeAprsIsRepository();
    final k10Tx = FakeK10TxRepository();
    final tnc = FakeTncDeviceRepository();
    final packetTx = FakePacketTxRepository();
    final vm = PacketsViewModel(
      stats: stats,
      aprsIs: aprsIs,
      k10Tx: k10Tx,
      tnc: tnc,
      packetTx: packetTx,
    );
    addTearDown(() {
      stats.dispose();
      aprsIs.dispose();
      k10Tx.dispose();
      tnc.dispose();
      packetTx.dispose();
    });

    stats.packetsRx = 1;
    stats.notifyListeners();
    expect(vm.state.packetsRx, 1);

    vm.dispose();
    stats.packetsRx = 99;
    stats.notifyListeners();
    aprsIs.connected = true;
    aprsIs.notifyListeners();
    expect(vm.state.packetsRx, 1);
    expect(vm.state.connected, isFalse);
  });

  test('state equality compares fields and collections', () {
    final a = DateTime(2026);
    final p = Packet('A>B:hi', 'A', 'B', 'message', a);
    const s1 = PacketsState(
      packets: [],
      packetsRx: 1,
      searchHistory: ['x'],
      txPath: 'APALOC',
    );
    const s2 = PacketsState(
      packets: [],
      packetsRx: 1,
      searchHistory: ['x'],
      txPath: 'APALOC',
    );
    final s3 = PacketsState(
      packets: [p],
      packetsRx: 1,
      searchHistory: const ['x'],
      txPath: 'APALOC',
    );
    expect(s1, s2);
    expect(s1.hashCode, s2.hashCode);
    expect(s1 == s3, isFalse);
  });
}
