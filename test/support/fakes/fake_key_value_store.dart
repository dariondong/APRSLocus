import 'package:aprslocus/domain/contracts/key_value_store.dart';

class FakeKeyValueStore implements KeyValueStore {
  FakeKeyValueStore([Map<String, Object?>? initial]) {
    if (initial != null) data.addAll(initial);
  }

  final Map<String, Object?> data = {};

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
    data[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    data[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    data[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    data[key] = value;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    data.remove(key);
  }

  @override
  Future<void> clear() async {
    data.clear();
  }
}
