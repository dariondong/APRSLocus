library;

import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  Future<AppState> bothUp() async {
    final st = await fresh();
    await st.toggleSource(AppState.srcAudio, true);
    st.debugSetLinkUp(AppState.srcAprsIs, true);
    st.debugSetLinkUp(AppState.srcAudio, true);
    return st;
  }

  test('默认关：位置发往所有已启用且连上的可发射链路', () async {
    final st = await bothUp();
    expect(st.advChannels, isFalse);
    expect(
      st.posTxTargets,
      containsAll(<String>[AppState.srcAprsIs, AppState.srcAudio]),
    );
    expect(st.posTxHas(AppState.srcAprsIs), isTrue);
    expect(st.posTxHas(AppState.srcAudio), isTrue,
        reason: '两条链路都连着，位置就该两条都发');
    expect(st.posTxHas(AppState.srcPkwdwpl), isFalse,
        reason: '只读链路永远不发射');
  });

  test('没连上的链路不进默认列表', () async {
    final st = await bothUp();
    st.debugSetLinkUp(AppState.srcAudio, false);
    expect(st.posTxTargets, <String>[AppState.srcAprsIs]);
    expect(st.posTxHas(AppState.srcAudio), isFalse);
  });

  test('一条都没连上时仍留主链路（发送路径照常报错，不静默）', () async {
    final st = await bothUp();
    st.debugSetLinkUp(AppState.srcAprsIs, false);
    st.debugSetLinkUp(AppState.srcAudio, false);
    expect(st.posTxTargets, <String>[st.dataSource]);
  });

  test('简单模式下启用通道，该通道的位置发射也跟着开', () async {
    final st = await bothUp();
    expect(st.advChannels, isFalse);
    expect(st.posTxHas(AppState.srcAudio), isTrue,
        reason: '启用通道 = 这条通道也发位置');
    st.setAdvChannels(true);
    expect(st.posTxTargets, <String>[AppState.srcAprsIs, AppState.srcAudio]);
    st.togglePosTx(AppState.srcAudio);
    expect(st.posTxTargets, <String>[AppState.srcAprsIs]);
  });

  test('关掉通道时，它的位置勾选一起删掉', () async {
    final st = await bothUp();
    st.setAdvChannels(true);
    await st.toggleSource(AppState.srcAudio, false);
    expect(st.posTxHas(AppState.srcAudio), isFalse);
    expect(st.posTxTargets, <String>[AppState.srcAprsIs]);
  });

  test('开关不动消息链路', () async {
    final st = await bothUp();
    st.setTxMsgSource(AppState.srcAudio);
    st.setAdvChannels(true);
    st.setAdvChannels(false);
    expect(st.dataSourceMsg, AppState.srcAudio,
        reason: '消息保留原来的勾选，开关只决定位置要不要逐条挑');
  });

  test('开关落盘：新实例读得回来', () async {
    final a = await bothUp();
    a.setAdvChannels(true);
    await a.persistNow();
    final b = await fresh();
    expect(b.advChannels, isTrue);
  });

  test('出厂复位回到关（位置全发）', () async {
    final st = await bothUp();
    st.setAdvChannels(true);
    await st.factoryReset();
    expect(st.advChannels, isFalse);
  });
}
