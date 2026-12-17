import 'package:flutter/foundation.dart';
import '../../data/devices/box_link.dart';

abstract class BoxDeviceRepository implements Listenable {
  BoxLink get box;
  bool get myPositionReportable;
  double? get myLat;
  double? get myLng;
  double? get myAlt;
  double? get mySpeed;
  double? get myCourse;
  void adoptBoxLink(bool up);
  Future<String?> guardDeviceConnect(String src);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
}
