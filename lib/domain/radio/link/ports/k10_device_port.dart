abstract interface class K10DevicePort {
  bool get connected;

  bool get connecting;

  String? get deviceLabel;

  String get lastError;

  Future<bool> connect();

  void markConflict(String conflict);
}
