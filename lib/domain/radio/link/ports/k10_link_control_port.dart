abstract interface class K10LinkControlPort {
  bool get disposed;

  bool get userDisconnected;

  bool get canRetry;

  Future<String?> guardDeviceConnect(String src);

  void setLinkUp(String src, bool up);

  void emitSessionEnded(String src);

  void stopReconnect();

  void startReconnect();

  void updateNotification();
}
