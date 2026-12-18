library;

import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeKeyValueStore store;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = FakeKeyValueStore();
  });

  Future<AppContainer> fresh() async {
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  Future<AppContainer> bothUp() async {
    final st = await fresh();
    await st.linkOrchestrator.toggleSource(AppContainer.srcAudio, true);
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAudio, true);
    return st;
  }

  test('默认关：位置发往所有已启用且连上的可发射链路', () async {
    final st = await bothUp();
    expect(st.linkOrchestrator.advChannels, isFalse);
    expect(
      st.linkOrchestrator.posTxTargets,
      containsAll(<String>[AppContainer.srcAprsIs, AppContainer.srcAudio]),
    );
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcAprsIs), isTrue);
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcAudio), isTrue,
        reason: '两条链路都连着，位置就该两条都发');
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcPkwdwpl), isFalse,
        reason: '只读链路永远不发射');
  });

  test('没连上的链路不进默认列表', () async {
    final st = await bothUp();
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAudio, false);
    expect(st.linkOrchestrator.posTxTargets, <String>[AppContainer.srcAprsIs]);
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcAudio), isFalse);
  });

  test('一条都没连上时仍留主链路（发送路径照常报错，不静默）', () async {
    final st = await bothUp();
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false);
    st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAudio, false);
    expect(st.linkOrchestrator.posTxTargets, <String>[st.linkOrchestrator.dataSource]);
  });

  test('简单模式下启用通道，该通道的位置发射也跟着开', () async {
    final st = await bothUp();
    expect(st.linkOrchestrator.advChannels, isFalse);
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcAudio), isTrue,
        reason: '启用通道 = 这条通道也发位置');
    st.linkOrchestrator.setAdvChannels(true);
    expect(st.linkOrchestrator.posTxTargets, <String>[AppContainer.srcAprsIs, AppContainer.srcAudio]);
    st.linkOrchestrator.togglePosTx(AppContainer.srcAudio);
    expect(st.linkOrchestrator.posTxTargets, <String>[AppContainer.srcAprsIs]);
  });

  test('关掉通道时，它的位置勾选一起删掉', () async {
    final st = await bothUp();
    st.linkOrchestrator.setAdvChannels(true);
    await st.linkOrchestrator.toggleSource(AppContainer.srcAudio, false);
    expect(st.linkOrchestrator.posTxHas(AppContainer.srcAudio), isFalse);
    expect(st.linkOrchestrator.posTxTargets, <String>[AppContainer.srcAprsIs]);
  });

  test('开关不动消息链路', () async {
    final st = await bothUp();
    st.linkOrchestrator.setTxMsgSource(AppContainer.srcAudio);
    st.linkOrchestrator.setAdvChannels(true);
    st.linkOrchestrator.setAdvChannels(false);
    expect(st.linkOrchestrator.dataSourceMsg, AppContainer.srcAudio,
        reason: '消息保留原来的勾选，开关只决定位置要不要逐条挑');
  });

  test('开关落盘：新实例读得回来', () async {
    final a = await bothUp();
    a.linkOrchestrator.setAdvChannels(true);
    await a.preferencesCoordinator.persistNow();
    final b = await fresh();
    expect(b.linkOrchestrator.advChannels, isTrue);
  });

  test('出厂复位回到关（位置全发）', () async {
    final st = await bothUp();
    st.linkOrchestrator.setAdvChannels(true);
    await st.maintenanceService.factoryReset();
    expect(st.linkOrchestrator.advChannels, isFalse);
  });
}
