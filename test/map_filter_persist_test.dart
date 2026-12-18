library;

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/station.dart';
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

  test('默认不隐藏任何类型，也不套用台站面板筛选', () async {
    final st = await fresh();
    expect(st.stationCoordinator.mapHiddenTypes, isEmpty);
    expect(st.stationCoordinator.applyFilterToMap, isFalse);
  });

  test('关掉两个类型后落盘：新实例能读回来（按名字、不分顺序）', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.stationCoordinator.toggleMapHiddenType(TypeGroup.wx);
    a.stationCoordinator.toggleMapHiddenType(TypeGroup.fmo);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh(store);
    expect(b.stationCoordinator.mapHiddenTypes, {TypeGroup.wx, TypeGroup.fmo});
  });

  test('再点一下同一个类型就是打开它', () async {
    final a = await fresh();
    a.stationCoordinator.toggleMapHiddenType(TypeGroup.mobile);
    expect(a.stationCoordinator.mapHiddenTypes.contains(TypeGroup.mobile), isTrue);
    a.stationCoordinator.toggleMapHiddenType(TypeGroup.mobile);
    expect(a.stationCoordinator.mapHiddenTypes.contains(TypeGroup.mobile), isFalse);
  });

  test('清空筛选也落盘', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.stationCoordinator.toggleMapHiddenType(TypeGroup.infra);
    await a.preferencesCoordinator.persistNow();
    a.stationCoordinator.clearMapHiddenTypes();
    await a.preferencesCoordinator.persistNow();

    final b = await fresh(store);
    expect(b.stationCoordinator.mapHiddenTypes, isEmpty, reason: '清掉的筛选不该在重启后回来');
  });

  test('「套用台站面板筛选」也落盘', () async {
    final store = FakeKeyValueStore();
    final a = await fresh(store);
    a.stationCoordinator.setApplyFilterToMap(true);
    await a.preferencesCoordinator.persistNow();

    final b = await fresh(store);
    expect(b.stationCoordinator.applyFilterToMap, isTrue);
  });

  test('偏好里的类型名认不出时丢掉，不影响其它项', () async {
    final st = await fresh(FakeKeyValueStore({
      'mapHiddenTypes': ['wx', 'bogus', 'fmo'],
    }));
    expect(st.stationCoordinator.mapHiddenTypes, {TypeGroup.wx, TypeGroup.fmo});
  });
}
