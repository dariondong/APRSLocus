abstract interface class AudioDevicePort {
  bool get connected;

  bool get isIcomLan;

  String get icomModelId;

  String get icomHost;

  int get icomControlPort;

  String get backendName;

  int get sampleRate;

  String get lastError;

  bool get autoReconnect;

  bool get rfBeacon;

  Future<bool> connect();

  Future<void> disconnect({bool manual = true});

  Future<void> load();
}
