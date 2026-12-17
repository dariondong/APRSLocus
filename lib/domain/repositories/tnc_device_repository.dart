import 'package:flutter/foundation.dart';
import '../../data/devices/pkwdwpl_link.dart';
import '../../data/devices/tnc_link.dart';
import '../radio/tnc/conn_phase.dart';
import '../radio/tnc/tnc_base.dart';

abstract class TncDeviceRepository implements Listenable {
  TncLink get tnc;
  PkwdwplLink get pkwdwpl;
  String get myFullCall;
  String get txPath;
  bool ensureRfConsent([VoidCallback? then]);
  void adoptDeviceLink(String src, bool up);
  Future<String?> guardDeviceConnect(String src);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0});
  bool takeOverDeviceBinding(String src, TncDevice? device);
  bool get tncPkwdwplConflict;
}
