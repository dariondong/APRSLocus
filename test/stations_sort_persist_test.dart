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

  test('默认按呼号排', () async {
    final st = await fresh();
    expect(st.stationCoordinator.stationSort, 'call');
  });

  test('选过之后落盘：新实例能读回来', () async {
    final a = await fresh();
    a.stationCoordinator.setStationSort('distance');
    expect(a.stationCoordinator.stationSort, 'distance');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.stationCoordinator.stationSort, 'distance', reason: '冷启动后排序该记得');
  });

  test('非法值既不生效也不写回（脏偏好只回落一次）', () async {
    final a = await fresh();
    a.stationCoordinator.setStationSort('recent');
    a.stationCoordinator.setStationSort('bogus');
    expect(a.stationCoordinator.stationSort, 'recent', reason: '认不出的值直接忽略');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.stationCoordinator.stationSort, 'recent', reason: '脏值不该被写进偏好');
  });

  test('偏好文件里是脏值时回到默认的按呼号排', () async {
    store = FakeKeyValueStore({'stationSort': 'whatever'});
    final st = await fresh();
    expect(st.stationCoordinator.stationSort, 'call');
  });

  test('菜单给出的四个选项都认', () async {
    final st = await fresh();
    for (final v in AppContainer.stationSorts) {
      st.stationCoordinator.setStationSort(v);
      expect(st.stationCoordinator.stationSort, v);
    }
    expect(AppContainer.stationSorts.first, 'call',
        reason: '默认值必须在选项里，否则一开面板就显示成 fallback');
  });
}
