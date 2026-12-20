import 'package:flutter/foundation.dart';

import '../../model/onair.dart';

abstract class OnAirRepository implements Listenable {
  bool get onAirOn;
  String get onAirFreq;
  String get onAirMode;
  String get onAirExtra;
  int get onAirTtlMinutes;
  int get onAirMaxKm;
  bool get onAirLegacyCompat;
  OnAirInfo get onAirInfo;
  List<OnAirFriend> get onAirFriends;
  bool get onAirVisible;
  bool get onAirServerUp;
  void setOnAirOn(bool v);
  void setOnAirTtlMinutes(int v);
  void setOnAirMaxKm(int v);
  void setOnAirLegacyCompat(bool v);
  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  });
  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  });
}
