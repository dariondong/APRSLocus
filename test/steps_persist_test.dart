library;


import 'package:aprslocus/app/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aprslocus/model/motion_sample.dart';
import 'package:aprslocus/data/platform/motion_service.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  late FakeKeyValueStore store;
  setUp(() => store = FakeKeyValueStore());

  MotionSample sample(int steps) => MotionSample(
        available: true,
        moving: true,
        hasCompass: false,
        heading: -1,
        accel: 0.8,
        steps: steps,
        hasSteps: true,
        stepsPermission: true,
      );

  Future<AppContainer> fresh() async {
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    st.locationRepository.myHasFix = true;
    st.locationRepository.myLat = 39.9075;
    st.locationRepository.myLng = 116.3972;
    st.locationRepository.debugSetFreshFix();
    return st;
  }

  test('步数变化后落盘：新实例能读回来（升级 / 冷启动不清零）', () async {
    final a = await fresh();
    MotionService.instance.sample = sample(1000);
    a.healthCoordinator.syncSteps();
    expect(a.healthCoordinator.stepsToday, 0);

    MotionService.instance.sample = sample(1123);
    a.healthCoordinator.syncSteps();
    expect(a.healthCoordinator.stepsToday, 123, reason: '走了 123 步');
    await a.preferencesCoordinator.persistNow();

    MotionService.instance.sample = MotionSample.unknown;
    final b = await fresh();
    expect(b.healthCoordinator.stepsToday, 123, reason: '升级/冷启动后今日步数不能归零');
    a.dispose();
    b.dispose();
  });
}
