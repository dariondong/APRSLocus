import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/stations/packets_page.dart';
import 'package:aprslocus/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  Future<AppState> freshWidget(WidgetTester tester) async {
    final st = AppState();
    await tester.pump(const Duration(milliseconds: 50));
    return st;
  }

  Future<void> pumpPage(WidgetTester tester, AppState st) async {
    await tester.pumpWidget(ListenableProvider<GuideRepository>.value(
      value: st.guideRepository,
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PacketsPage(state: st)),
      ),
    ));
    await tester.pump();
  }

  Future<void> teardownPage(WidgetTester tester, AppState st) async {
    await tester.pumpWidget(const SizedBox.shrink());
    st.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  group('手动注入：格式校验（发送前就该拦下）', () {
    test('缺 > 或 : 都是 bad-format，且不计入发包数', () async {
      final st = await fresh();
      expect(st.validateTnc2('BG7LZQ-9>APALOC:>hello'), isNull);
      expect(st.validateTnc2('BG7LZQ-9 APALOC>hello'), 'bad-format');
      expect(st.validateTnc2('BG7LZQ-9>APALOC'), 'bad-format');
      expect(st.validateTnc2('>APALOC:>x'), 'bad-format');
      expect(st.validateTnc2('BG7LZQ-9>:>x'), 'bad-format');
      expect(st.validateTnc2('   '), 'bad-format');

      final before = st.packetsTx;
      expect(st.sendPacket('BG7LZQ-9>APALOC'), 'bad-format');
      expect(st.packetsTx, before, reason: '格式不合法不该计入发包统计');
    });

    test('未连接时不发送，但如实返回 not-connected', () async {
      final st = await fresh();
      expect(st.connected, isFalse);
      final rx = st.packetsRx;
      expect(st.sendPacket('BG7LZQ-9>APALOC:>hello'), 'not-connected');
      expect(st.packetsTx, 0);
      expect(st.packetsRx, rx);
    });
  });

  group('手动注入：界面反馈', () {
    testWidgets('格式不合法 → 弹出失败提示（而不是毫无反应）', (tester) async {
      final st = await freshWidget(tester);
      await pumpPage(tester, st);

      await tester.enterText(find.byType(TextField).last, 'BG7LZQ-9 APALOC');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('格式'), findsOneWidget);

      await teardownPage(tester, st);
    });

    testWidgets('未连接 → 提示未发送，输入保留下来供修改', (tester) async {
      final st = await freshWidget(tester);
      await pumpPage(tester, st);

      const line = 'BG7LZQ-9>APALOC:>hello';
      await tester.enterText(find.byType(TextField).last, line);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('未发送'), findsOneWidget);
      expect(find.text(line), findsOneWidget);

      await teardownPage(tester, st);
    });
  });
}
