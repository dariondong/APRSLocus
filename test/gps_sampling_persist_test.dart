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

  Future<AppContainer> fresh([Map<String, Object?>? initial]) async {
    if (initial != null) store = FakeKeyValueStore(initial);
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('默认 1 秒', () async {
    final st = await fresh();
    expect(st.locationRepository.gpsIntervalSec, 1);
    expect(st.locationRepository.loc.samplingMs, 1000);
  });

  test('选过之后落盘：新实例能读回来，并且交给了定位服务', () async {
    final a = await fresh();
    a.locationRepository.setGpsIntervalSec(10);
    expect(a.locationRepository.gpsIntervalSec, 10);
    expect(a.locationRepository.loc.samplingMs, 10000, reason: '运行中的服务要立刻按新间隔采样');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.locationRepository.gpsIntervalSec, 10, reason: '冷启动后省电那一档该还在');
    expect(b.locationRepository.loc.samplingMs, 10000, reason: '启动服务时要带上这一档');
  });

  test('档位之外的值不认，保留原来的那一档', () async {
    final st = await fresh();
    st.locationRepository.setGpsIntervalSec(5);
    st.locationRepository.setGpsIntervalSec(7);
    st.locationRepository.setGpsIntervalSec(0);
    expect(st.locationRepository.gpsIntervalSec, 5);
    expect(st.locationRepository.loc.samplingMs, 5000);
  });

  test('偏好文件里是脏值也回落到默认', () async {
    final st = await fresh({'gpsIntervalSec': 7});
    expect(st.locationRepository.gpsIntervalSec, 1);
    expect(st.locationRepository.loc.samplingMs, 1000);
  });

  test('六档都认', () async {
    final st = await fresh();
    for (final v in AppContainer.gpsSampleChoices) {
      st.locationRepository.setGpsIntervalSec(v);
      expect(st.locationRepository.gpsIntervalSec, v);
    }
  });
}
