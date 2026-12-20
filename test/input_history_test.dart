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

  test('默认没有历史', () async {
    final st = await fresh();
    expect(st.linkOrchestrator.packetSearchHistory, isEmpty);
    expect(st.linkOrchestrator.serverHistory, isEmpty);
  });

  test('记一条就排在最前，空白值不记', () async {
    final st = await fresh();
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'BG7');
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, '  BG5  ');
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, '   ');
    expect(st.linkOrchestrator.packetSearchHistory, ['BG5', 'BG7']);
  });

  test('同一条再记一次只提前，不重复', () async {
    final st = await fresh();
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'A');
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'B');
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'A');
    expect(st.linkOrchestrator.packetSearchHistory, ['A', 'B']);
  });

  test('超过上限就丢掉最旧的一条', () async {
    final st = await fresh();
    for (var i = 0; i < AppContainer.historyLimit + 3; i++) {
      st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'q$i');
    }
    expect(st.linkOrchestrator.packetSearchHistory.length, AppContainer.historyLimit);
    expect(st.linkOrchestrator.packetSearchHistory.first,
        'q${AppContainer.historyLimit + 2}');
    expect(st.linkOrchestrator.packetSearchHistory.contains('q0'), isFalse);
  });

  test('两个输入框的历史互不串', () async {
    final st = await fresh();
    st.linkOrchestrator.rememberInput(InputHistory.server, 'rotate.aprs2.net');
    st.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'BG7');
    expect(st.linkOrchestrator.serverHistory, ['rotate.aprs2.net']);
    expect(st.linkOrchestrator.packetSearchHistory, ['BG7']);
  });

  test('删一条 / 清空', () async {
    final st = await fresh();
    st.linkOrchestrator.rememberInput(InputHistory.server, 'a.example');
    st.linkOrchestrator.rememberInput(InputHistory.server, 'b.example');
    st.linkOrchestrator.forgetInput(InputHistory.server, 'a.example');
    expect(st.linkOrchestrator.serverHistory, ['b.example']);
    st.linkOrchestrator.clearInputHistory(InputHistory.server);
    expect(st.linkOrchestrator.serverHistory, isEmpty);
  });

  test('落盘：新实例能读回来，清空也真的存下去', () async {
    final a = await fresh();
    a.linkOrchestrator.rememberInput(InputHistory.server, 'rotate.aprs2.net');
    a.linkOrchestrator.rememberInput(InputHistory.packetSearch, 'BG7LZQ');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.linkOrchestrator.serverHistory, ['rotate.aprs2.net']);
    expect(b.linkOrchestrator.packetSearchHistory, ['BG7LZQ']);

    b.linkOrchestrator.clearInputHistory(InputHistory.server);
    await b.preferencesCoordinator.persistNow();
    final c = await fresh();
    expect(c.linkOrchestrator.serverHistory, isEmpty, reason: '清空之后不该又冒出来');
    expect(c.linkOrchestrator.packetSearchHistory, ['BG7LZQ']);
  });
}
