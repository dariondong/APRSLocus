library;

class RigStatus {
  final int? freqHz;

  final String mode;

  final String info;

  const RigStatus({this.freqHz, this.mode = '', this.info = ''});
}

abstract class RigLink {
  bool get connected;

  String get lastError;

  Future<bool> connect(String host, int port);

  void disconnect();

  Future<RigStatus?> status();

  Future<bool> setFreq(int hz);

  Future<bool> setMode(String mode);

  Future<bool> setPtt(bool on);
}

class RigStub implements RigLink {
  @override
  bool get connected => false;

  @override
  String get lastError => 'unsupported';

  @override
  Future<bool> connect(String host, int port) async => false;

  @override
  void disconnect() {}

  @override
  Future<RigStatus?> status() async => null;

  @override
  Future<bool> setFreq(int hz) async => false;

  @override
  Future<bool> setMode(String mode) async => false;

  @override
  Future<bool> setPtt(bool on) async => false;
}
