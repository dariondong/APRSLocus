library;

import 'package:aprslocus/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> fresh() async {
    final st = AppState();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('默认不锁（0）', () async {
    final st = await fresh();
    expect(st.mapFollowMode, 0);
  });

  test('选过之后落盘：新实例能读回来', () async {
    final a = await fresh();
    a.setMapFollowMode(2);
    expect(a.mapFollowMode, 2);
    await a.persistNow();

    final b = await fresh();
    expect(b.mapFollowMode, 2, reason: '冷启动后航向朝上那一档该还在');
  });

  test('三档都认', () async {
    final st = await fresh();
    for (final v in [1, 2, 0]) {
      st.setMapFollowMode(v);
      expect(st.mapFollowMode, v);
    }
  });

  test('脏值夹回 0..2，不写进偏好', () async {
    final a = await fresh();
    a.setMapFollowMode(7);
    expect(a.mapFollowMode, 2);
    a.setMapFollowMode(-3);
    expect(a.mapFollowMode, 0);
    await a.persistNow();

    final b = await fresh();
    expect(b.mapFollowMode, 0);
  });

  test('偏好文件里是三档之外的值也夹回默认', () async {
    SharedPreferences.setMockInitialValues({'mapFollowMode': 9});
    final st = await fresh();
    expect(st.mapFollowMode, 2);
  });
}
