import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> fresh() async {
    final harness = TestAppContainer();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    addTearDown(harness.dispose);
    return harness.container;
  }

  group('数据来源多选', () {
    test('默认只启用 APRS-IS，且发射走它', () async {
      final st = await fresh();
      expect(st.enabledSources, {AppContainer.srcAprsIs});
      expect(st.dataSource, AppContainer.srcAprsIs);
      expect(st.aprsIsOn, isTrue);
      expect(st.tncOn, isFalse);
      expect(st.audioOn, isFalse);
      expect(st.multiSource, isFalse);
    });

    test('可以同时启用 APRS-IS 与 TNC（网关的典型配置）', () async {
      final st = await fresh();
      await st.toggleSource(AppContainer.srcTnc, true);
      expect(st.aprsIsOn, isTrue);
      expect(st.tncOn, isTrue);
      expect(st.multiSource, isTrue);
      expect(st.dataSource, AppContainer.srcAprsIs);
    });

    test('不能把最后一条来源关掉（否则应用什么都不收）', () async {
      final st = await fresh();
      await st.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.enabledSources, {AppContainer.srcAprsIs},
          reason: '最后一条必须保留，且要有日志说明原因');
    });

    test('关掉发射来源时，发射自动改到还启用的那条', () async {
      final st = await fresh();
      await st.toggleSource(AppContainer.srcTnc, true);
      st.setTxSource(AppContainer.srcTnc);
      expect(st.dataSource, AppContainer.srcTnc);
      await st.toggleSource(AppContainer.srcTnc, false);
      expect(st.dataSource, AppContainer.srcAprsIs,
          reason: '发射来源必须始终落在已启用集合内');
      expect(st.enabledSources.contains(st.dataSource), isTrue);
    });

    test('setTxSource 拒绝未启用的来源', () async {
      final st = await fresh();
      st.setTxSource(AppContainer.srcTnc);
      expect(st.dataSource, AppContainer.srcAprsIs);
      expect(st.enabledSources.contains(st.dataSource), isTrue);
    });

    test('connected 由「发射来源」的链路状态推导，不受其它来源影响', () async {
      final st = await fresh();
      await st.toggleSource(AppContainer.srcTnc, true);
      st.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.debugSetLinkUp(AppContainer.srcTnc, true);
      st.setTxSource(AppContainer.srcTnc);
      expect(st.connected, isTrue, reason: '发射来源在线就是已连接');
      expect(st.anyLinkUp, isTrue);
      st.setTxSource(AppContainer.srcAprsIs);
      expect(st.connected, isFalse);
      expect(st.anyLinkUp, isTrue, reason: '仍有链路可用');
    });
  });

  group('网关开关', () {
    test('默认关闭；双向默认也关闭（会真实发射，必须显式同意）', () async {
      final st = await fresh();
      expect(st.igateEnabled, isFalse);
      expect(st.igateTwoWay, isFalse);
    });

    test('关掉网关时同时关掉双向（不留下「还会往射频发」的开关）', () async {
      final st = await fresh();
      st.debugGrantConsent();
      st.setIgateEnabled(true);
      st.setIgateTwoWay(true);
      expect(st.igateTwoWay, isTrue);
      st.setIgateEnabled(false);
      expect(st.igateEnabled, isFalse);
      expect(st.igateTwoWay, isFalse);
    });

    test('打开双向会自动把网关也打开（避免「开了双向但没生效」）', () async {
      final st = await fresh();
      st.debugGrantConsent();
      st.setIgateTwoWay(true);
      expect(st.igateEnabled, isTrue);
    });

    test('igateReady 只反映「有没有射频来源」', () async {
      final st = await fresh();
      expect(st.igateReady, isFalse);
      expect(st.multiSource, isFalse);
    });
  });
}
