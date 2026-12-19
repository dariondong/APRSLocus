abstract interface class TncDevicePort {
  bool get connected;

  String? get deviceLabel;

  String get lastError;

  bool get autoReconnect;

  bool get rfBeacon;

  DateTime? get lastTxAckAt;

  int get txFrames;

  int get txAckedBytes;

  int get txErrors;

  String get lastTxError;

  Future<bool> connect();

  Future<void> disconnect({bool manual = true});

  Future<void> load();
}
