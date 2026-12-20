import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/contracts/key_value_store.dart';

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferences? _prefs;
  Future<void>? _ready;

  @override
  Future<void> ensureReady() {
    final ready = _ready;
    if (ready != null) return ready;
    final future = _load();
    _ready = future;
    return future;
  }

  Future<void> _load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  SharedPreferences get preferences {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('SharedPreferencesStore is not ready');
    }
    return prefs;
  }

  @override
  String? getString(String key) => preferences.getString(key);

  @override
  int? getInt(String key) => preferences.getInt(key);

  @override
  bool? getBool(String key) => preferences.getBool(key);

  @override
  double? getDouble(String key) => preferences.getDouble(key);

  @override
  List<String>? getStringList(String key) =>
      preferences.getStringList(key);

  @override
  Object? get(String key) => preferences.get(key);

  @override
  bool containsKey(String key) => preferences.containsKey(key);

  @override
  Set<String> getKeys() => preferences.getKeys();

  @override
  Future<void> setString(String key, String value) async {
    await ensureReady();
    await preferences.setString(key, value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    await ensureReady();
    await preferences.setInt(key, value);
  }

  @override
  Future<void> setBool(String key, bool value) async {
    await ensureReady();
    await preferences.setBool(key, value);
  }

  @override
  Future<void> setDouble(String key, double value) async {
    await ensureReady();
    await preferences.setDouble(key, value);
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    await ensureReady();
    await preferences.setStringList(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await ensureReady();
    await preferences.remove(key);
  }

  @override
  Future<void> clear() async {
    await ensureReady();
    await preferences.clear();
  }
}
