abstract interface class BoxDevicePort {
  bool get connected;

  String? get deviceLabel;

  String get lastError;

  set lastError(String value);

  Future<bool> connect();

  Future<void> load();
}
