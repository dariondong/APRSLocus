import 'package:flutter/foundation.dart';
import '../radio/tnc/conn_phase.dart';
import '../radio/tnc/tnc_base.dart';

abstract class DeviceControlRepository implements Listenable {
  Future<String?> guardDeviceConnect(String src);
  void adoptDeviceLink(String src, bool up);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0});
  bool takeOverDeviceBinding(String src, TncDevice? device);
  bool get tncPkwdwplConflict;
}
