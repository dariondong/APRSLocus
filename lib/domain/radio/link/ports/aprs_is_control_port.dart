import '../../tnc/conn_phase.dart';

abstract interface class AprsIsControlPort {
  bool get isUp;

  bool get connecting;

  bool get sourceEnabled;

  String get myCall;

  String get myFullCall;

  String get filterString;

  int get reconnectAttempt;

  void setConnecting(bool value);

  void setLinkUp(String src, bool up);

  void setConnStatus(ConnPhase phase, {String arg, int seconds});

  void resetVerified();

  void noteConnected(String filter);

  Future<String?> installMarkPreview();

  bool commitInstallMark(String text);

  bool sendAprs(String raw);

  String defaultStatusFrame();

  String? customStatusFrame();

  void setCustomStatusLost(bool value);

  void flushPendingTx();

  void updateNotification();

  void scheduleReconnectIfNeeded();
}
