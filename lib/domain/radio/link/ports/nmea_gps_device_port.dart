abstract interface class NmeaGpsDevicePort {
  bool get connected;

  String? get deviceId;

  String? get deviceLabel;

  String get lastError;

  int get fixes;

  bool get autoReconnect;

  Future<bool> connect();

  Future<void> disconnect();

  void markDeviceInUse();
}
