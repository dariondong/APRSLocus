import 'package:shared_preferences/shared_preferences.dart';

import 'shared_preferences_store.dart';
import '../contracts/key_value_store.dart';
import '../../domain/contracts/pref_reader.dart';

class PreferencesDao implements KeyValueStore, PrefReader {
  PreferencesDao([KeyValueStore? store])
      : _store = store ?? SharedPreferencesStore();

  final KeyValueStore _store;

  @override
  Future<void> ensureReady() => _store.ensureReady();

  @override
  String? getString(String key) => _store.getString(key);

  @override
  int? getInt(String key) => _store.getInt(key);

  @override
  bool? getBool(String key) => _store.getBool(key);

  @override
  double? getDouble(String key) => _store.getDouble(key);

  @override
  List<String>? getStringList(String key) => _store.getStringList(key);

  @override
  Object? get(String key) => _store.get(key);

  @override
  bool containsKey(String key) => _store.containsKey(key);

  @override
  Set<String> getKeys() => _store.getKeys();

  @override
  Future<void> setString(String key, String value) =>
      _store.setString(key, value);

  @override
  Future<void> setInt(String key, int value) => _store.setInt(key, value);

  @override
  Future<void> setBool(String key, bool value) => _store.setBool(key, value);

  @override
  Future<void> setDouble(String key, double value) =>
      _store.setDouble(key, value);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _store.setStringList(key, value);

  @override
  Future<void> remove(String key) => _store.remove(key);

  @override
  Future<void> clear() => _store.clear();

  Future<T> withNativePreferences<T>(
    Future<T> Function(SharedPreferences prefs) action,
  ) async {
    await ensureReady();
    final store = _store;
    if (store is SharedPreferencesStore) {
      return action(store.preferences);
    }
    throw StateError('Native preferences unavailable for injected store');
  }
}
