abstract class IdentityRepository {
  String get myCall;

  String get myFullCall;

  String get myComment;

  String get beaconSymbolNow;

  String get mySymbol;

  String get mySsid;

  void applyCallsign(String call, String ssid);

  void applySymbol(String symbol);
}
