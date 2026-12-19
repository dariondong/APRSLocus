abstract interface class AprsIsLinkPort {
  String get server;

  int get port;

  String get filter;

  set callsign(String value);

  set filter(String value);

  Future<bool> connect();

  bool send(String raw);
}
