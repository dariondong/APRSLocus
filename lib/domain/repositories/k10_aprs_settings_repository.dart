import 'package:flutter/foundation.dart';
import '../radio/link/contracts/k10_link_contract.dart';

abstract class K10AprsSettingsRepository implements Listenable {
  K10LinkContract get k10;
  void adoptK10Link(bool up);
  double? get myLat;
  double? get myLng;
  double? get myAlt;
  double? get effectiveAltM;
  bool get myPositionReportable;
}
