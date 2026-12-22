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
      expect(st.linkOrchestrator.enabledSources, {AppContainer.srcAprsIs});
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
      expect(st.linkOrchestrator.aprsIsOn, isTrue);
      expect(st.linkOrchestrator.tncOn, isFalse);
      expect(st.linkOrchestrator.audioOn, isFalse);
      expect(st.linkOrchestrator.multiSource, isFalse);
    });

    test('可以同时启用 APRS-IS 与 TNC（网关的典型配置）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      expect(st.linkOrchestrator.aprsIsOn, isTrue);
      expect(st.linkOrchestrator.tncOn, isTrue);
      expect(st.linkOrchestrator.multiSource, isTrue);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
    });

    test('可以关掉最后一条来源，进入全离线', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.linkOrchestrator.enabledSources, isEmpty);
      expect(st.linkOrchestrator.readOnlyMode, isTrue);
      expect(st.linkOrchestrator.aprsIsOn, isFalse);
    });

    test('关掉发射来源时，发射自动改到还启用的那条', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, false);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs,
          reason: '发射来源必须始终落在已启用集合内');
      expect(st.linkOrchestrator.enabledSources.contains(st.linkOrchestrator.dataSource), isTrue);
    });

    test('setTxSource 拒绝未启用的来源', () async {
      final st = await fresh();
      st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
      expect(st.linkOrchestrator.enabledSources.contains(st.linkOrchestrator.dataSource), isTrue);
    });

    test('connected 由「发射来源」的链路状态推导，不受其它来源影响', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
      st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
      expect(st.linkOrchestrator.connected, isTrue, reason: '发射来源在线就是已连接');
      expect(st.linkOrchestrator.anyLinkUp, isTrue);
      st.linkOrchestrator.setTxSource(AppContainer.srcAprsIs);
      expect(st.linkOrchestrator.connected, isFalse);
      expect(st.linkOrchestrator.anyLinkUp, isTrue, reason: '仍有链路可用');
    });
  });

  group('手动连接设备链路', () {
    test('音频链路通过协调器连接时走真实 AudioLink（错误信息不丢）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcAudio, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      await st.linkOrchestrator.connectAll();
      expect(st.linkOrchestrator.audio.lastError, isNotEmpty);
    });

    test('TNC 链路通过协调器连接时走真实 TncLink（错误信息不丢）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      await st.linkOrchestrator.connectAll();
      expect(st.linkOrchestrator.tnc.lastError, isNotEmpty);
    });

    test('当前发射来源不在线时，手动连 TNC 自动接管发射', () async {
      final st = await fresh();
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.adoptDeviceLink(AppContainer.srcTnc, true);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
      expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcTnc);
      expect(st.linkOrchestrator.connected, isTrue);
    });

    test('TNC 断开且 APRS-IS 在线时回落到 APRS-IS', () async {
      final st = await fresh();
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.adoptDeviceLink(AppContainer.srcTnc, true);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
      st.linkOrchestrator.adoptDeviceLink(AppContainer.srcTnc, false);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
      expect(st.linkOrchestrator.connected, isTrue);
    });

    test('关闭 APRS-IS 来源会清掉它的在线状态并切到 TNC', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.tnc.connected = true;
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.linkOrchestrator.isUp(AppContainer.srcAprsIs), isFalse);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
      expect(st.linkOrchestrator.connected, isTrue);
    });
  });

  group('网关开关', () {
    test('默认关闭；双向默认也关闭（会真实发射，必须显式同意）', () async {
      final st = await fresh();
      expect(st.rfRelayAndIgateCoordinator.igateEnabled, isFalse);
      expect(st.rfRelayAndIgateCoordinator.igateTwoWay, isFalse);
    });

    test('关掉网关时同时关掉双向（不留下「还会往射频发」的开关）', () async {
      final st = await fresh();
      st.gateRepository.debugGrantConsent();
      st.rfRelayAndIgateCoordinator.setIgateEnabled(true);
      st.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
      expect(st.rfRelayAndIgateCoordinator.igateTwoWay, isTrue);
      st.rfRelayAndIgateCoordinator.setIgateEnabled(false);
      expect(st.rfRelayAndIgateCoordinator.igateEnabled, isFalse);
      expect(st.rfRelayAndIgateCoordinator.igateTwoWay, isFalse);
    });

    test('打开双向会自动把网关也打开（避免「开了双向但没生效」）', () async {
      final st = await fresh();
      st.gateRepository.debugGrantConsent();
      st.rfRelayAndIgateCoordinator.setIgateTwoWay(true);
      expect(st.rfRelayAndIgateCoordinator.igateEnabled, isTrue);
    });

    test('igateReady 只反映「有没有射频来源」', () async {
      final st = await fresh();
      expect(st.rfRelayAndIgateCoordinator.igateReady, isFalse);
      expect(st.linkOrchestrator.multiSource, isFalse);
    });
  });
}
