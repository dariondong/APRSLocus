import 'package:flutter/foundation.dart';

abstract class IdentityRepository implements Listenable {
  String get myCall;

  String get myFullCall;

  String get myComment;

  String get beaconSymbolNow;

  String get mySymbol;

  String get mySsid;

  void setCall(String call);

  void setComment(String comment);

  bool setSsid(String raw);

  void applyCallsign(String call, String ssid);

  void applySymbol(String symbol);
}
