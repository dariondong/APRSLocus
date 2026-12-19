import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

abstract class KeyValueStore implements PrefReader, PrefWriter {
  Future<void> ensureReady();

  String? getString(String key);

  int? getInt(String key);

  bool? getBool(String key);

  double? getDouble(String key);

  List<String>? getStringList(String key);

  Object? get(String key);

  bool containsKey(String key);

  Set<String> getKeys();

  Future<void> setString(String key, String value);

  Future<void> setInt(String key, int value);

  Future<void> setBool(String key, bool value);

  Future<void> setDouble(String key, double value);

  Future<void> setStringList(String key, List<String> value);

  Future<void> remove(String key);

  Future<void> clear();
}
