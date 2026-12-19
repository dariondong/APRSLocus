abstract interface class PrefWriter {
  Future<void> setString(String key, String value);

  Future<void> setInt(String key, int value);

  Future<void> setBool(String key, bool value);

  Future<void> setDouble(String key, double value);

  Future<void> setStringList(String key, List<String> value);

  Future<void> remove(String key);
}
