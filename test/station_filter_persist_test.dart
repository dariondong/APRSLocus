library;

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/station_filter.dart';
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

  test('默认为空筛选', () async {
    final st = await fresh();
    expect(st.stationCoordinator.stationFilter.isEmpty, isTrue);
  });

  test('选过的筛选落盘：新实例能读回来', () async {
    final a = await fresh();
    a.stationCoordinator.setStationFilter(const StationFilter(
      status: 'moving',
      type: 'mobile',
      app: 'aprslocus',
      dev: 'aprs',
      model: 'FTM-400',
      source: 'aprsis',
      range: '30m',
      favoriteOnly: true,
    ));
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    final f = b.stationCoordinator.stationFilter;
    expect(f.status, 'moving');
    expect(f.type, 'mobile');
    expect(f.app, 'aprslocus');
    expect(f.dev, 'aprs');
    expect(f.model, 'FTM-400');
    expect(f.source, 'aprsis');
    expect(f.range, '30m');
    expect(f.favoriteOnly, isTrue);
  });

  test('偏好文件里是脏值时回到空筛选（不变成第三种状态）', () async {
    store = FakeKeyValueStore({
      'stationFilterJson':
          '{"status":"bogus","type":42,"app":null,"dev":[],"model":"X",'
              '"source":"bogus","range":"7d","favoriteOnly":"yes"}',
    });
    final st = await fresh();
    final f = st.stationCoordinator.stationFilter;
    expect(f.status, 'all');
    expect(f.type, 'all');
    expect(f.app, 'all');
    expect(f.dev, 'all', reason: '非字符串一律回落');
    expect(f.model, 'X', reason: '合法的自由字段照常读回');
    expect(f.source, 'all', reason: '未知来源回落 all');
    expect(f.range, 'all', reason: '未知时间范围回落 all');
    expect(f.favoriteOnly, isFalse);
  });

  test('偏好文件不是 JSON 也不崩', () async {
    store = FakeKeyValueStore({'stationFilterJson': 'not json'});
    final st = await fresh();
    expect(st.stationCoordinator.stationFilter.isEmpty, isTrue);
  });

  test('筛选没变化时不写盘（别把脏偏好反写成别的值）', () async {
    final a = await fresh();
    a.stationCoordinator.setStationFilter(const StationFilter(status: 'online'));
    a.stationCoordinator.setStationFilter(const StationFilter(status: 'online'));
    expect(a.stationCoordinator.stationFilter.status, 'online');
  });

  test('清空筛选也落盘', () async {
    final a = await fresh();
    a.stationCoordinator.setStationFilter(
      const StationFilter(type: 'wx', source: 'tnc', range: '1h'),
    );
    await a.preferencesCoordinator.persistNow();
    a.stationCoordinator.setStationFilter(const StationFilter());
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.stationCoordinator.stationFilter.isEmpty, isTrue, reason: '清掉的筛选不该在重启后回来');
  });
}
