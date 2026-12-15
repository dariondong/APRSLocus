abstract class AprsConnector {
  bool connected = false;
  String server = '';
  int port = 14580;
  String? wsUrl;
  String callsign = 'BV2AAA';
  String passcode = '-1';

  String account = '';
  String password = '';

  String filter = 'r/39.90/116.40/300';

  bool get supportsAccountLogin => false;

  String get authSegment {
    if (!supportsAccountLogin) return '';
    final a = account.trim();
    if (a.isEmpty || password.isEmpty) return '';
    return ' auth $a $password';
  }
  int rxCount = 0;
  void Function(String line)? onLine;
  void Function()? onDisconnected;

  Future<bool> connect();
  bool send(String raw);
  void disconnect();
}
