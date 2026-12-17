import 'package:flutter/foundation.dart';
import '../../data/devices/k10/k10_link.dart';

abstract class K10DeviceRepository implements Listenable {
  K10Link get k10;
  String get k10Mode;
  void adoptK10Link(bool up);
  Future<String?> guardDeviceConnect(String src);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
}
