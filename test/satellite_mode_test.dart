import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aprslocus/app/app_container.dart';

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
    await Future<void>.delayed(const Duration(milliseconds: 40));
    return st;
  }

  test('卫星模式下射频路径改用卫星路径，关掉后恢复', () async {
    final st = await fresh();
    final beforeTnc = st.pathFor(AppContainer.srcTnc);
    final beforeAudio = st.pathFor(AppContainer.srcAudio);

    st.setSatelliteMode(true);
    expect(st.pathFor(AppContainer.srcTnc), 'APALOC,ARISS');
    expect(st.pathFor(AppContainer.srcAudio), 'APALOC,ARISS');
    expect(st.pathFor(AppContainer.srcAprsIs), 'APALOC,TCPIP*');

    st.setSatPath('wide1-1');
    expect(st.pathFor(AppContainer.srcTnc), 'APALOC,WIDE1-1');

    st.setSatelliteMode(false);
    expect(st.pathFor(AppContainer.srcTnc), beforeTnc);
    expect(st.pathFor(AppContainer.srcAudio), beforeAudio);
    st.dispose();
  });

  test('卫星模式、路径与频率会落盘', () async {
    final st = await fresh();
    st.setSatelliteMode(true);
    st.setSatPath('ariss');
    st.setSatFreqs(up: 145.850, down: 145.825);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final st2 = await fresh();
    expect(st2.satelliteMode, isTrue);
    expect(st2.satPath, 'ARISS');
    expect(st2.satUpMhz, closeTo(145.850, 1e-9));
    expect(st2.satDownMhz, closeTo(145.825, 1e-9));
    st.dispose();
    st2.dispose();
  });

  test('非法频率被忽略，不会把默认值写坏', () async {
    final st = await fresh();
    st.setSatFreqs(up: 0, down: 99999);
    expect(st.satUpMhz, closeTo(145.825, 1e-9));
    expect(st.satDownMhz, closeTo(145.825, 1e-9));
    st.dispose();
  });

  test('收藏与自动多普勒会落盘', () async {
    final st = await fresh();
    expect(st.isSatFavorite('ISS (ZARYA)'), isFalse);
    st.toggleSatFavorite('ISS (ZARYA)');
    st.toggleSatFavorite('so-50');
    expect(st.isSatFavorite('ISS (ZARYA)'), isTrue);
    expect(st.isSatFavorite('SO-50'), isTrue);
    expect(st.satFavorites.length, 2);
    st.setSatAutoDoppler(true);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final st2 = await fresh();
    expect(st2.isSatFavorite('ISS (ZARYA)'), isTrue);
    expect(st2.isSatFavorite('SO-50'), isTrue);
    expect(st2.satAutoDoppler, isTrue);

    st2.toggleSatFavorite('SO-50');
    expect(st2.isSatFavorite('SO-50'), isFalse);
    expect(st2.satFavorites.length, 1);
    st.dispose();
    st2.dispose();
  });

  test('模式互斥：卫星 / 精简 / 2.0 / 1.0 一次只选一个', () async {
    final st = await fresh();
    st.setAppMode(AppMode.satellite);
    expect(st.appMode, AppMode.satellite);
    expect(st.liteMode, isFalse);

    st.setAppMode(AppMode.lite);
    expect(st.appMode, AppMode.lite);
    expect(st.satelliteMode, isFalse);
    expect(st.lightMode, isFalse);

    st.setAppMode(AppMode.light);
    expect(st.appMode, AppMode.light);
    expect(st.liteMode, isFalse);
    expect(st.satelliteMode, isFalse);
    expect(st.featureOn('rank'), isFalse);

    st.setAppMode(AppMode.classic);
    expect(st.appMode, AppMode.classic);
    expect(st.liteMode, isFalse);
    expect(st.satelliteMode, isFalse);

    st.setAppMode(AppMode.sheet);
    expect(st.appMode, AppMode.sheet);
    st.dispose();
  });
}
