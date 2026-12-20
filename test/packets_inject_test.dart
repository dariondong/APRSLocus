import 'package:aprslocus/domain/repositories/aprs_is_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:aprslocus/domain/repositories/packet_tx_repository.dart';
import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/domain/repositories/tnc_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/stations/packets_page.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_guide_repository.dart';
import 'support/fakes/fake_k10_tx_repository.dart';
import 'support/fakes/fake_packet_tx_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_tnc_device_repository.dart';

class _PacketsHarness {
  final stats = FakeStationStatsRepository();
  final aprsIs = FakeAprsIsRepository();
  final k10Tx = FakeK10TxRepository();
  final tnc = FakeTncDeviceRepository();
  final packetTx = FakePacketTxRepository();
  final guide = FakeGuideRepository();

  Widget build() {
    return MultiProvider(
      providers: [
        ListenableProvider<StationStatsRepository>.value(value: stats),
        ListenableProvider<AprsIsRepository>.value(value: aprsIs),
        ListenableProvider<K10TxRepository>.value(value: k10Tx),
        ListenableProvider<TncDeviceRepository>.value(value: tnc),
        ListenableProvider<PacketTxRepository>.value(value: packetTx),
        ListenableProvider<GuideRepository>.value(value: guide),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: PacketsPage()),
      ),
    );
  }

  void dispose() {
    stats.dispose();
    aprsIs.dispose();
    k10Tx.dispose();
    tnc.dispose();
    packetTx.dispose();
    guide.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> fresh() async {
    final harness = TestAppContainer();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    addTearDown(harness.dispose);
    return harness.container;
  }

  Future<void> pumpPage(WidgetTester tester, _PacketsHarness harness) async {
    await tester.pumpWidget(harness.build());
    await tester.pump();
  }

  Future<void> teardownPage(WidgetTester tester, _PacketsHarness harness) async {
    await tester.pumpWidget(const SizedBox.shrink());
    harness.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  group('手动注入：格式校验（发送前就该拦下）', () {
    test('缺 > 或 : 都是 bad-format，且不计入发包数', () async {
      final st = await fresh();
      expect(st.linkOrchestrator.validateTnc2('BG7LZQ-9>APALOC:>hello'), isNull);
      expect(st.linkOrchestrator.validateTnc2('BG7LZQ-9 APALOC>hello'), 'bad-format');
      expect(st.linkOrchestrator.validateTnc2('BG7LZQ-9>APALOC'), 'bad-format');
      expect(st.linkOrchestrator.validateTnc2('>APALOC:>x'), 'bad-format');
      expect(st.linkOrchestrator.validateTnc2('BG7LZQ-9>:>x'), 'bad-format');
      expect(st.linkOrchestrator.validateTnc2('   '), 'bad-format');

      final before = st.stationCoordinator.packetsTx;
      expect(st.linkOrchestrator.sendPacket('BG7LZQ-9>APALOC'), 'bad-format');
      expect(st.stationCoordinator.packetsTx, before, reason: '格式不合法不该计入发包统计');
    });

    test('未连接时不发送，但如实返回 not-connected', () async {
      final st = await fresh();
      expect(st.linkOrchestrator.connected, isFalse);
      final rx = st.stationCoordinator.packetsRx;
      expect(st.linkOrchestrator.sendPacket('BG7LZQ-9>APALOC:>hello'), 'not-connected');
      expect(st.stationCoordinator.packetsTx, 0);
      expect(st.stationCoordinator.packetsRx, rx);
    });
  });

  group('手动注入：界面反馈', () {
    testWidgets('格式不合法 → 弹出失败提示（而不是毫无反应）', (tester) async {
      final harness = _PacketsHarness();
      harness.packetTx.sendResult = 'bad-format';
      await pumpPage(tester, harness);

      await tester.enterText(find.byType(TextField).last, 'BG7LZQ-9 APALOC');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      expect(harness.packetTx.sent, ['BG7LZQ-9 APALOC']);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('格式'), findsOneWidget);

      await teardownPage(tester, harness);
    });

    testWidgets('未连接 → 提示未发送，输入保留下来供修改', (tester) async {
      final harness = _PacketsHarness();
      harness.packetTx.sendResult = 'not-connected';
      await pumpPage(tester, harness);

      const line = 'BG7LZQ-9>APALOC:>hello';
      await tester.enterText(find.byType(TextField).last, line);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      expect(harness.packetTx.sent, [line]);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('未发送'), findsOneWidget);
      expect(find.text(line), findsOneWidget);

      await teardownPage(tester, harness);
    });
  });
}
