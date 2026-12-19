import 'package:flutter/foundation.dart' show listEquals;

import '../contracts/key_value_store.dart';
import '../../domain/contracts/pref_writer.dart';

class PrefWriteCache implements KeyValueStore, PrefWriter {
  PrefWriteCache(this._store);

  final KeyValueStore _store;
  final Map<String, Object?> _written = {};

  static const Object _absent = Object();

  bool _unchanged(String key, Object? value) {
    if (!_written.containsKey(key)) return false;
    final prev = _written[key];
    if (prev is List<String> && value is List<String>) {
      return listEquals(prev, value);
    }
    return prev == value;
  }

  void forgetAll() {
    _written.clear();
  }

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
  Future<void> setString(String key, String value) async {
    if (_unchanged(key, value)) return;
    await _store.setString(key, value);
    _written[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    if (_unchanged(key, value)) return;
    await _store.setInt(key, value);
    _written[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    if (_unchanged(key, value)) return;
    await _store.setBool(key, value);
    _written[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    if (_unchanged(key, value)) return;
    await _store.setDouble(key, value);
    _written[key] = value;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    if (_unchanged(key, value)) return;
    await _store.setStringList(key, value);
    _written[key] = List<String>.of(value);
  }

  @override
  Future<void> remove(String key) async {
    if (_written[key] == _absent) return;
    await _store.remove(key);
    _written[key] = _absent;
  }

  @override
  Future<void> clear() async {
    await _store.clear();
    _written.clear();
  }
}
