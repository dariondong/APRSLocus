abstract interface class LinkControllerPort {
  bool get userDisconnected;

  bool get disposed;

  bool isSourceEnabled(String src);

  void setLinkUp(String src, bool up);

  void setConnecting(bool value);

  void scheduleReconnectIfNeeded();

  void updateNotification();

  void notifyRx();

  String sourceName(String src);
}
