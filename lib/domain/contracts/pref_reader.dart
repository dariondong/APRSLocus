abstract interface class PrefReader {
  Future<void> ensureReady();

  String? getString(String key);

  int? getInt(String key);

  bool? getBool(String key);

  double? getDouble(String key);

  List<String>? getStringList(String key);

  Object? get(String key);

  bool containsKey(String key);
}
