import 'package:flutter/foundation.dart';

abstract class DeviceControlRepository implements Listenable {
  Future<String?> guardDeviceConnect(String src);
  void adoptDeviceLink(String src, bool up);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
}
