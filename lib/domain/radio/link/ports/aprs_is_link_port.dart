abstract interface class AprsIsLinkPort {
  String get server;

  int get port;

  String get filter;

  set callsign(String value);

  set filter(String value);

  Future<bool> connect();

  void disconnect();

  bool send(String raw);
}
