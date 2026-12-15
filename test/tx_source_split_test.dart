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

  test('默认两条都是 APRS-IS：只有一个来源时没有第二个选项', () async {
    final st = await fresh();
    expect(st.dataSource, AppState.srcAprsIs);
    expect(st.dataSourceMsg, AppState.srcAprsIs);
  });

  test('选消息那条不影响位置那条，反过来也一样', () async {
    final st = await fresh();
    await st.toggleSource(AppState.srcTnc, true);

    st.setTxMsgSource(AppState.srcTnc);
    expect(st.dataSourceMsg, AppState.srcTnc);
    expect(st.dataSource, AppState.srcAprsIs, reason: '位置/状态那条不该被带走');

    st.setTxSource(AppState.srcTnc);
    expect(st.dataSource, AppState.srcTnc);
    st.setTxMsgSource(AppState.srcAprsIs);
    expect(st.dataSource, AppState.srcTnc, reason: '改消息不该改位置');
    expect(st.dataSourceMsg, AppState.srcAprsIs);
  });

  test('两条可以落在同一条链路上', () async {
    final st = await fresh();
    await st.toggleSource(AppState.srcTnc, true);
    st.setTxSource(AppState.srcTnc);
    st.setTxMsgSource(AppState.srcTnc);
    expect(st.dataSource, AppState.srcTnc);
    expect(st.dataSourceMsg, AppState.srcTnc);
  });

  test('只读链路哪一条都不能当发射来源', () async {
    final st = await fresh();
    await st.toggleSource(AppState.srcPkwdwpl, true);
    st.setTxMsgSource(AppState.srcPkwdwpl);
    st.setTxSource(AppState.srcPkwdwpl);
    expect(st.dataSourceMsg, AppState.srcAprsIs);
    expect(st.dataSource, AppState.srcAprsIs);
  });

  test('关掉一条链路时，指着它的两条来源各自换走', () async {
    final st = await fresh();
    await st.toggleSource(AppState.srcTnc, true);
    st.setTxSource(AppState.srcTnc);
    st.setTxMsgSource(AppState.srcTnc);
    await st.toggleSource(AppState.srcTnc, false);
    expect(st.dataSource, AppState.srcAprsIs);
    expect(st.dataSourceMsg, AppState.srcAprsIs);
  });

  test('没启用的链路不能被选', () async {
    final st = await fresh();
    st.setTxMsgSource(AppState.srcAcn);
    expect(st.dataSourceMsg, AppState.srcAprsIs);
  });

  test('落盘：两个键各存各的，冷启动都读得回来', () async {
    final a = await fresh();
    await a.toggleSource(AppState.srcTnc, true);
    a.setTxSource(AppState.srcAprsIs);
    a.setTxMsgSource(AppState.srcTnc);
    await a.persistNow();

    final b = await fresh();
    expect(b.dataSource, AppState.srcAprsIs);
    expect(b.dataSourceMsg, AppState.srcTnc, reason: '消息那条该记得');
  });

  test('位置/状态报文可以同时发好几条：取消主链路时另一条顶上来', () async {
    final st = await fresh();
    await st.toggleSource(AppState.srcTnc, true);
    st.setAdvChannels(true);

    expect(st.posTxHas(AppState.srcTnc), isTrue,
        reason: '启用通道 = 这条通道也发位置，切到高级模式不该又变成没勾');
    expect(st.posTxTargets,
        [AppState.srcAprsIs, AppState.srcTnc],
        reason: '两条都要发');

    st.togglePosTx(AppState.srcAprsIs);
    expect(st.posTxTargets, [AppState.srcTnc]);
    st.togglePosTx(AppState.srcTnc);
    expect(st.posTxTargets, [AppState.srcTnc], reason: '不能一条都不剩');
  });

  test('同时发的那几条也落盘', () async {
    final a = await fresh();
    await a.toggleSource(AppState.srcTnc, true);
    a.setAdvChannels(true);
    await a.persistNow();

    final b = await fresh();
    expect(b.advChannels, isTrue, reason: '高级开关本身也要记得');
    expect(b.posTxHas(AppState.srcTnc), isTrue);
  });

  test('旧配置只有 dataSource：消息那条跟着它走', () async {
    SharedPreferences.setMockInitialValues({
      'dataSource': AppState.srcTnc,
      'enabledSources': <String>[AppState.srcAprsIs, AppState.srcTnc],
    });
    final st = await fresh();
    expect(st.dataSource, AppState.srcTnc);
    expect(st.dataSourceMsg, AppState.srcTnc,
        reason: '升级用户不该被悄悄改成「消息走 APRS-IS」');
  });
}
