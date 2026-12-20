abstract interface class AcnLinkPort {
  bool get connected;

  set server(String value);

  set port(int value);

  set callsign(String value);

  set passcode(String value);

  set account(String value);

  set password(String value);

  set filter(String value);

  Future<bool> connect();

  bool send(String raw);

  void disconnect();
}
