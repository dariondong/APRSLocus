abstract interface class PkwdwplDevicePort {
  bool get connected;

  String? get deviceLabel;

  String get lastError;

  bool get autoReconnect;

  Future<bool> connect();

  Future<void> disconnect();

  void markDeviceInUse();

  Future<void> load();
}
