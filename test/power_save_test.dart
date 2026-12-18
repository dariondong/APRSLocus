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

  test('默认关，采样按用户自己那一档', () async {
    final st = await fresh();
    expect(st.powerSaveRepository.powerSave, isFalse);
    expect(st.locationRepository.effectiveGpsIntervalSec, 1);
    expect(st.locationRepository.loc.samplingMs, 1000);
  });

  test('开了省电：采样压到 30 秒，并真的交给定位服务', () async {
    final st = await fresh();
    st.locationRepository.setGpsIntervalSec(5);
    st.powerSaveRepository.setPowerSave(true);
    expect(st.locationRepository.gpsIntervalSec, 5, reason: '用户自己那一档不被改掉');
    expect(st.locationRepository.effectiveGpsIntervalSec, AppContainer.powerSaveGpsSec);
    expect(st.locationRepository.loc.samplingMs, AppContainer.powerSaveGpsSec * 1000);
  });

  test('用户本来就选得比 30 秒更省：不被反向调快', () async {
    final st = await fresh();
    st.powerSaveRepository.setPowerSave(true);
    expect(st.locationRepository.effectiveGpsIntervalSec, AppContainer.powerSaveGpsSec);
    st.powerSaveRepository.setPowerSave(false);
    st.locationRepository.setGpsIntervalSec(30);
    st.powerSaveRepository.setPowerSave(true);
    expect(st.locationRepository.effectiveGpsIntervalSec, 30);
  });

  test('关掉省电：回到用户那一档', () async {
    final st = await fresh();
    st.locationRepository.setGpsIntervalSec(3);
    st.powerSaveRepository.setPowerSave(true);
    expect(st.locationRepository.loc.samplingMs, 30000);
    st.powerSaveRepository.setPowerSave(false);
    expect(st.locationRepository.gpsIntervalSec, 3);
    expect(st.locationRepository.loc.samplingMs, 3000);
  });

  test('省电状态能落盘，新实例读得回来', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.powerSaveRepository.setPowerSave(true);
    await a.preferencesCoordinator.persistNow();
    final b = await fresh(store);
    expect(b.powerSaveRepository.powerSave, isTrue);
    expect(b.locationRepository.loc.samplingMs, AppContainer.powerSaveGpsSec * 1000,
        reason: '冷启动那一刻就该按省电的间隔注册定位');
  });

  test('低电量提醒：20 / 10 / 5 各一次，不重复弹', () async {
    final st = await fresh();
    final hits = <int>[];
    st.healthCoordinator.onLowBattery = hits.add;

    st.healthCoordinator.debugBattery(19, charging: false);
    expect(hits, [19]);
    st.healthCoordinator.debugBattery(18, charging: false);
    expect(hits, [19], reason: '同一个电量档只在掉进来的那一刻提醒一次');

    st.healthCoordinator.debugBattery(9, charging: false);
    expect(hits, [19, 9]);
    st.healthCoordinator.debugBattery(4, charging: false);
    expect(hits, [19, 9, 4]);
    st.healthCoordinator.debugBattery(3, charging: false);
    expect(hits, [19, 9, 4], reason: '5% 这一档也只在掉进来时提醒一次');
  });

  test('低电量提醒：充电中 / 已开省电 / 电量回升 都不弹', () async {
    final st = await fresh();
    final hits = <int>[];
    st.healthCoordinator.onLowBattery = hits.add;

    st.healthCoordinator.debugBattery(15, charging: true);
    expect(hits, isEmpty, reason: '插着电提醒只会招烦');
    st.healthCoordinator.debugBattery(15, charging: false);
    expect(hits, [15]);

    st.powerSaveRepository.setPowerSave(true);
    st.healthCoordinator.debugBattery(8, charging: false);
    expect(hits, [15], reason: '已经开着省电模式就没什么可劝的了');

    st.powerSaveRepository.setPowerSave(false);
    st.healthCoordinator.debugBattery(30, charging: false);
    st.healthCoordinator.debugBattery(19, charging: false);
    expect(hits, [15, 19], reason: '电量回升再掉下来，应该重新提醒');
  });

  test('充电状态未知（桌面 / iOS）不挡提醒', () async {
    final st = await fresh();
    final hits = <int>[];
    st.healthCoordinator.onLowBattery = hits.add;
    st.healthCoordinator.debugBattery(12);
    expect(hits, [12]);
  });
}
