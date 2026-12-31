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
    final beforeTnc = st.linkOrchestrator.pathFor(AppContainer.srcTnc);
    final beforeAudio = st.linkOrchestrator.pathFor(AppContainer.srcAudio);

    st.satelliteCoordinator.setSatelliteMode(true);
    expect(st.linkOrchestrator.pathFor(AppContainer.srcTnc), 'APALOC,ARISS');
    expect(st.linkOrchestrator.pathFor(AppContainer.srcAudio), 'APALOC,ARISS');
    expect(st.linkOrchestrator.pathFor(AppContainer.srcAprsIs), 'APALOC,TCPIP*');

    st.satelliteCoordinator.setSatPath('wide1-1');
    expect(st.linkOrchestrator.pathFor(AppContainer.srcTnc), 'APALOC,WIDE1-1');

    st.satelliteCoordinator.setSatelliteMode(false);
    expect(st.linkOrchestrator.pathFor(AppContainer.srcTnc), beforeTnc);
    expect(st.linkOrchestrator.pathFor(AppContainer.srcAudio), beforeAudio);
    st.dispose();
  });

  test('卫星模式、路径与频率会落盘', () async {
    final st = await fresh();
    st.satelliteCoordinator.setSatelliteMode(true);
    st.satelliteCoordinator.setSatPath('ariss');
    st.satelliteCoordinator.setSatFreqs(up: 145.850, down: 145.825);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final st2 = await fresh();
    expect(st2.satelliteCoordinator.satelliteMode, isTrue);
    expect(st2.satelliteCoordinator.satPath, 'ARISS');
    expect(st2.satelliteCoordinator.satUpMhz, closeTo(145.850, 1e-9));
    expect(st2.satelliteCoordinator.satDownMhz, closeTo(145.825, 1e-9));
    st.dispose();
    st2.dispose();
  });

  test('切到其他模式后重启仍是该模式，不会回到卫星模式', () async {
    final st = await fresh();
    st.uiSettingsRepository.setAppMode(AppMode.satellite);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    st.dispose();

    final st2 = await fresh();
    expect(st2.uiSettingsRepository.appMode, AppMode.satellite);
    st2.uiSettingsRepository.setAppMode(AppMode.sheet);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    st2.dispose();

    final st3 = await fresh();
    expect(st3.uiSettingsRepository.appMode, AppMode.sheet);
    expect(st3.satelliteCoordinator.satelliteMode, isFalse);
    st3.dispose();
  });

  test('非法频率被忽略，不会把默认值写坏', () async {
    final st = await fresh();
    st.satelliteCoordinator.setSatFreqs(up: 0, down: 99999);
    expect(st.satelliteCoordinator.satUpMhz, closeTo(145.825, 1e-9));
    expect(st.satelliteCoordinator.satDownMhz, closeTo(145.825, 1e-9));
    st.dispose();
  });

  test('收藏与自动多普勒会落盘', () async {
    final st = await fresh();
    expect(st.satelliteCoordinator.isSatFavorite('ISS (ZARYA)'), isFalse);
    st.satelliteCoordinator.toggleSatFavorite('ISS (ZARYA)');
    st.satelliteCoordinator.toggleSatFavorite('so-50');
    expect(st.satelliteCoordinator.isSatFavorite('ISS (ZARYA)'), isTrue);
    expect(st.satelliteCoordinator.isSatFavorite('SO-50'), isTrue);
    expect(st.satelliteCoordinator.satFavorites.length, 2);
    st.satelliteCoordinator.setSatAutoDoppler(true);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    final st2 = await fresh();
    expect(st2.satelliteCoordinator.isSatFavorite('ISS (ZARYA)'), isTrue);
    expect(st2.satelliteCoordinator.isSatFavorite('SO-50'), isTrue);
    expect(st2.satelliteCoordinator.satAutoDoppler, isTrue);

    st2.satelliteCoordinator.toggleSatFavorite('SO-50');
    expect(st2.satelliteCoordinator.isSatFavorite('SO-50'), isFalse);
    expect(st2.satelliteCoordinator.satFavorites.length, 1);
    st.dispose();
    st2.dispose();
  });

  test('模式互斥：卫星 / 精简 / 2.0 / 1.0 一次只选一个', () async {
    final st = await fresh();
    st.uiSettingsRepository.setAppMode(AppMode.satellite);
    expect(st.uiSettingsRepository.appMode, AppMode.satellite);
    expect(st.uiSettingsRepository.liteMode, isFalse);

    st.uiSettingsRepository.setAppMode(AppMode.lite);
    expect(st.uiSettingsRepository.appMode, AppMode.lite);
    expect(st.satelliteCoordinator.satelliteMode, isFalse);
    expect(st.uiSettingsRepository.lightMode, isFalse);

    st.uiSettingsRepository.setAppMode(AppMode.light);
    expect(st.uiSettingsRepository.appMode, AppMode.light);
    expect(st.uiSettingsRepository.liteMode, isFalse);
    expect(st.satelliteCoordinator.satelliteMode, isFalse);
    expect(st.uiSettingsRepository.featureOn('rank'), isFalse);

    st.uiSettingsRepository.setAppMode(AppMode.classic);
    expect(st.uiSettingsRepository.appMode, AppMode.classic);
    expect(st.uiSettingsRepository.liteMode, isFalse);
    expect(st.satelliteCoordinator.satelliteMode, isFalse);

    st.uiSettingsRepository.setAppMode(AppMode.sheet);
    expect(st.uiSettingsRepository.appMode, AppMode.sheet);
    st.dispose();
  });
}
