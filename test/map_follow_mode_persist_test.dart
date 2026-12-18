library;

import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppContainer> fresh([FakeKeyValueStore? store]) async {
    final harness = TestAppContainer(store: store);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    addTearDown(harness.dispose);
    return harness.container;
  }

  test('默认不锁（0）', () async {
    final st = await fresh();
    expect(st.uiSettingsRepository.mapFollowMode, 0);
  });

  test('选过之后落盘：新实例能读回来', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.uiSettingsRepository.setMapFollowMode(2);
    expect(a.uiSettingsRepository.mapFollowMode, 2);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh(store);
    expect(b.uiSettingsRepository.mapFollowMode, 2, reason: '冷启动后航向朝上那一档该还在');
  });

  test('三档都认', () async {
    final st = await fresh();
    for (final v in [1, 2, 0]) {
      st.uiSettingsRepository.setMapFollowMode(v);
      expect(st.uiSettingsRepository.mapFollowMode, v);
    }
  });

  test('脏值夹回 0..2，不写进偏好', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.uiSettingsRepository.setMapFollowMode(7);
    expect(a.uiSettingsRepository.mapFollowMode, 2);
    a.uiSettingsRepository.setMapFollowMode(-3);
    expect(a.uiSettingsRepository.mapFollowMode, 0);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh(store);
    expect(b.uiSettingsRepository.mapFollowMode, 0);
  });

  test('偏好文件里是三档之外的值也夹回默认', () async {
    final st = await fresh(FakeKeyValueStore({'mapFollowMode': 9}));
    expect(st.uiSettingsRepository.mapFollowMode, 2);
  });
}
