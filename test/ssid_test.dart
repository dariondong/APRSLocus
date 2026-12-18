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
    st.identityRepository.myCall = 'BG7LZQ';
    expect(st.identityRepository.mySsid, '');
    expect(st.identityRepository.myFullCall, 'BG7LZQ');
  });

  test('数字后缀照旧', () async {
    final st = await fresh();
    st.identityRepository.myCall = 'BG7LZQ';
    expect(st.identityRepository.setSsid('9'), isTrue);
    expect(st.identityRepository.myFullCall, 'BG7LZQ-9');
  });

  test('字母后缀可以用，大小写与前导 - 都规整掉', () async {
    final st = await fresh();
    st.identityRepository.myCall = 'BI1QKA';
    expect(st.identityRepository.setSsid('-b'), isTrue);
    expect(st.identityRepository.mySsid, 'B');
    expect(st.identityRepository.myFullCall, 'BI1QKA-B');
  });

  test('两位后缀可以', () async {
    final st = await fresh();
    st.identityRepository.myCall = 'BG7LZQ';
    expect(st.identityRepository.setSsid('ab'), isTrue);
    expect(st.identityRepository.myFullCall, 'BG7LZQ-AB');
  });

  test('0 等于不要后缀（-0 与无后缀是一回事）', () async {
    expect(normalizeSsid('0'), '');
    expect(normalizeSsid('-0'), '');
  });

  test('形状不对的一律不接受，且不改动已有值', () async {
    final st = await fresh();
    st.identityRepository.myCall = 'BG7LZQ';
    st.identityRepository.setSsid('7');
    for (final bad in ['', '   ', '!!!', '123', 'a-b', '中']) {
      if (bad.trim().isEmpty) continue;
      expect(st.identityRepository.setSsid(bad), isFalse, reason: '不该接受「$bad」');
      expect(st.identityRepository.mySsid, '7', reason: '被拒绝时不能把原值改坏');
    }
  });

  test('清空后缀', () async {
    final st = await fresh();
    st.identityRepository.myCall = 'BG7LZQ';
    st.identityRepository.setSsid('B');
    expect(st.identityRepository.setSsid(''), isTrue);
    expect(st.identityRepository.myFullCall, 'BG7LZQ');
  });

  test('落盘后新实例读得回来', () async {
    final a = await fresh();
    a.identityRepository.myCall = 'BI1QKA';
    a.identityRepository.setSsid('B');
    await a.preferencesCoordinator.persistNow();

    final b = await fresh();
    expect(b.identityRepository.mySsid, 'B');
    expect(b.identityRepository.myFullCall, 'BI1QKA-B');
  });

  test('老版本存的是整数：升级后变成字符串后缀', () async {
    store = FakeKeyValueStore({'mySsid': 3});
    final st = await fresh();
    expect(st.identityRepository.mySsid, '3');
    expect(st.identityRepository.myFullCall, '${st.identityRepository.myCall}-3');
  });

  test('老版本的 0（无后缀）迁移成空串', () async {
    store = FakeKeyValueStore({'mySsid': 0});
    final st = await fresh();
    expect(st.identityRepository.mySsid, '');
  });

  test('偏好里是脏字符串时回到无后缀', () async {
    store = FakeKeyValueStore({'mySsid': 'zzz'});
    final st = await fresh();
    expect(st.identityRepository.mySsid, '');
  });

  test('纯工具函数 normalizeSsid 的边界', () {
    expect(normalizeSsid(' 0 '), '');
    expect(normalizeSsid('-7'), '7');
    expect(normalizeSsid('123'), null);
  });
}
