library;

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/utils/ssid.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeKeyValueStore store;
  setUp(() => store = FakeKeyValueStore());

  Future<AppContainer> fresh() async {
    final st = TestAppContainer(store: store).container;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return st;
  }

  test('空后缀就是纯呼号', () async {
    final st = await fresh();
    st.myCall = 'BG7LZQ';
    expect(st.mySsid, '');
    expect(st.myFullCall, 'BG7LZQ');
  });

  test('数字后缀照旧', () async {
    final st = await fresh();
    st.myCall = 'BG7LZQ';
    expect(st.setSsid('9'), isTrue);
    expect(st.myFullCall, 'BG7LZQ-9');
  });

  test('字母后缀可以用，大小写与前导 - 都规整掉', () async {
    final st = await fresh();
    st.myCall = 'BI1QKA';
    expect(st.setSsid('-b'), isTrue);
    expect(st.mySsid, 'B');
    expect(st.myFullCall, 'BI1QKA-B');
  });

  test('两位后缀可以', () async {
    final st = await fresh();
    st.myCall = 'BG7LZQ';
    expect(st.setSsid('ab'), isTrue);
    expect(st.myFullCall, 'BG7LZQ-AB');
  });

  test('0 等于不要后缀（-0 与无后缀是一回事）', () async {
    expect(AppContainer.normalizeSsid('0'), '');
    expect(AppContainer.normalizeSsid('-0'), '');
  });

  test('形状不对的一律不接受，且不改动已有值', () async {
    final st = await fresh();
    st.myCall = 'BG7LZQ';
    st.setSsid('7');
    for (final bad in ['', '   ', '!!!', '123', 'a-b', '中']) {
      if (bad.trim().isEmpty) continue;
      expect(st.setSsid(bad), isFalse, reason: '不该接受「$bad」');
      expect(st.mySsid, '7', reason: '被拒绝时不能把原值改坏');
    }
  });

  test('清空后缀', () async {
    final st = await fresh();
    st.myCall = 'BG7LZQ';
    st.setSsid('B');
    expect(st.setSsid(''), isTrue);
    expect(st.myFullCall, 'BG7LZQ');
  });

  test('落盘后新实例读得回来', () async {
    final a = await fresh();
    a.myCall = 'BI1QKA';
    a.setSsid('B');
    await a.persistNow();

    final b = await fresh();
    expect(b.mySsid, 'B');
    expect(b.myFullCall, 'BI1QKA-B');
  });

  test('老版本存的是整数：升级后变成字符串后缀', () async {
    store = FakeKeyValueStore({'mySsid': 3});
    final st = await fresh();
    expect(st.mySsid, '3');
    expect(st.myFullCall, '${st.myCall}-3');
  });

  test('老版本的 0（无后缀）迁移成空串', () async {
    store = FakeKeyValueStore({'mySsid': 0});
    final st = await fresh();
    expect(st.mySsid, '');
  });

  test('偏好里是脏字符串时回到无后缀', () async {
    store = FakeKeyValueStore({'mySsid': 'zzz'});
    final st = await fresh();
    expect(st.mySsid, '');
  });

  test('纯工具函数 normalizeSsid 的边界', () {
    expect(normalizeSsid(' 0 '), '');
    expect(normalizeSsid('-7'), '7');
    expect(normalizeSsid('123'), null);
  });
}
