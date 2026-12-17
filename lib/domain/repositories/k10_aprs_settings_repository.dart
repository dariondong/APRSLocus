import 'package:flutter/foundation.dart';
import '../../data/devices/k10/k10_link.dart';

abstract class K10AprsSettingsRepository implements Listenable {
  K10Link get k10;
  void adoptK10Link(bool up);
  double? get myLat;
  double? get myLng;
  double? get myAlt;
  bool get myPositionReportable;
}
