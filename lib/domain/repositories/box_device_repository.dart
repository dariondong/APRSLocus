import 'package:flutter/foundation.dart';
import '../radio/link/contracts/box_link_contract.dart';

abstract class BoxDeviceRepository implements Listenable {
  BoxLinkContract get box;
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
