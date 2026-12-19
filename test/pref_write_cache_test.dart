import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/data/sources/pref_write_cache.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingStore implements KeyValueStore {
  final Map<String, Object?> data = {};
  final List<String> writes = [];

  @override
  Future<void> ensureReady() async {}

  @override
  String? getString(String key) => data[key] as String?;

  @override
  int? getInt(String key) => data[key] as int?;

  @override
  bool? getBool(String key) => data[key] as bool?;

  @override
  double? getDouble(String key) => data[key] as double?;

  @override
  List<String>? getStringList(String key) => data[key] as List<String>?;

  @override
  Object? get(String key) => data[key];

  @override
  bool containsKey(String key) => data.containsKey(key);

  @override
  Set<String> getKeys() => data.keys.toSet();

  @override
  Future<void> setString(String key, String value) async {
    writes.add('s:$key');
    data[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    writes.add('i:$key');
    data[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    writes.add('b:$key');
    data[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    writes.add('d:$key');
    data[key] = value;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    writes.add('l:$key');
    data[key] = List<String>.of(value);
  }

  @override
  Future<void> remove(String key) async {
    writes.add('r:$key');
    data.remove(key);
  }

  @override
  Future<void> clear() async {
    writes.add('c');
    data.clear();
  }
}

void main() {
  test('值未变不重复写入，变化才写', () async {
    final store = _CountingStore();
    final cache = PrefWriteCache(store);
    await cache.setString('a', 'x');
    await cache.setString('a', 'x');
    await cache.setString('a', 'y');
    expect(store.writes, ['s:a', 's:a']);
    expect(store.data['a'], 'y');
  });

  test('字符串列表按内容比较', () async {
    final store = _CountingStore();
    final cache = PrefWriteCache(store);
    await cache.setStringList('l', ['a', 'b']);
    await cache.setStringList('l', ['a', 'b']);
    await cache.setStringList('l', ['a', 'c']);
    expect(store.writes, ['l:l', 'l:l']);
  });

  test('remove 只发一次', () async {
    final store = _CountingStore();
    final cache = PrefWriteCache(store);
    await cache.remove('k');
    await cache.remove('k');
    await cache.setBool('k', true);
    await cache.remove('k');
    expect(store.writes, ['r:k', 'b:k', 'r:k']);
  });

  test('clear 与 forgetAll 后重新写入', () async {
    final store = _CountingStore();
    final cache = PrefWriteCache(store);
    await cache.setInt('n', 1);
    await cache.setInt('n', 1);
    cache.forgetAll();
    await cache.setInt('n', 1);
    await cache.clear();
    await cache.setInt('n', 1);
    expect(store.writes, ['i:n', 'i:n', 'c', 'i:n']);
  });
}
