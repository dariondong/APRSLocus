library;

import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  late FakeKeyValueStore store;
  setUp(() => store = FakeKeyValueStore());

  Future<AppContainer> fresh() async {
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('默认两条都是 APRS-IS：只有一个来源时没有第二个选项', () async {
    final st = await fresh();
    expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAprsIs);
  });

  test('选消息那条不影响位置那条，反过来也一样', () async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);

    st.linkOrchestrator.setTxMsgSource(AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs, reason: '位置/状态那条不该被带走');

    st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcAprsIs);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc, reason: '改消息不该改位置');
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAprsIs);
  });

  test('两条可以落在同一条链路上', () async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
    st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcTnc);
  });

  test('只读链路哪一条都不能当发射来源', () async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcPkwdwpl);
    st.linkOrchestrator.setTxSource(AppContainer.srcPkwdwpl);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAprsIs);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
  });

  test('关掉一条链路时，指着它的两条来源各自换走', () async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
    st.linkOrchestrator.setTxSource(AppContainer.srcTnc);
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcTnc);
    await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, false);
    expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAprsIs);
  });

  test('没启用的链路不能被选', () async {
    final st = await fresh();
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcAcn);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAprsIs);
  });

  test('落盘：两个键各存各的，冷启动都读得回来', () async {
    final a = await fresh();
    await a.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
    a.linkOrchestrator.setTxSource(AppContainer.srcAprsIs);
    a.linkOrchestrator.setTxMsgSource(AppContainer.srcTnc);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
    expect(b.linkOrchestrator.dataSourceMsg, AppContainer.srcTnc, reason: '消息那条该记得');
  });

  test('位置/状态报文可以同时发好几条：取消主链路时另一条顶上来', () async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
    st.linkOrchestrator.setAdvChannels(true);

    expect(st.linkOrchestrator.posTxHas(AppContainer.srcTnc), isTrue,
        reason: '启用通道 = 这条通道也发位置，切到高级模式不该又变成没勾');
    expect(st.linkOrchestrator.posTxTargets,
        [AppContainer.srcAprsIs, AppContainer.srcTnc],
        reason: '两条都要发');

    st.linkOrchestrator.togglePosTx(AppContainer.srcAprsIs);
    expect(st.linkOrchestrator.posTxTargets, [AppContainer.srcTnc]);
    st.linkOrchestrator.togglePosTx(AppContainer.srcTnc);
    expect(st.linkOrchestrator.posTxTargets, [AppContainer.srcTnc], reason: '不能一条都不剩');
  });

  test('同时发的那几条也落盘', () async {
    final a = await fresh();
    await a.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
    a.linkOrchestrator.setAdvChannels(true);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.linkOrchestrator.advChannels, isTrue, reason: '高级开关本身也要记得');
    expect(b.linkOrchestrator.posTxHas(AppContainer.srcTnc), isTrue);
  });

  test('旧配置只有 dataSource：消息那条跟着它走', () async {
    store = FakeKeyValueStore({
      'dataSource': AppContainer.srcTnc,
      'enabledSources': <String>[AppContainer.srcAprsIs, AppContainer.srcTnc],
    });
    final st = await fresh();
    expect(st.linkOrchestrator.dataSource, AppContainer.srcTnc);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcTnc,
        reason: '升级用户不该被悄悄改成「消息走 APRS-IS」');
  });
}
