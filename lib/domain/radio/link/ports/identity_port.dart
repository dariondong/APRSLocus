abstract interface class IdentityPort {
  String get myCall;

  String get myFullCall;

  String get aprsStatusText;

  set aprsStatusText(String value);

  bool get installMarkSent;

  void markInstallSent();

  Future<String> deviceId();
}
