abstract interface class AcnLinkControlPort {
  bool get isWeb;

  bool get acnOn;

  bool get disposed;

  bool get userDisconnected;

  String get acnServer;

  int get acnPort;

  String get acnPasscode;

  String get aprsPasscode;

  String get acnAccount;

  String get acnPassword;

  String get myFullCall;

  String get filterString;

  void setLinkUp(String src, bool up);

  void clearAcnLogin();

  void cancelRetryTimer();

  void armRetryTimer();

  Future<String?> installMarkPreview();

  bool commitInstallMark(String text);
}
