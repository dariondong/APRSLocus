import 'package:flutter/foundation.dart';

import '../health/ble_hr_port.dart';

abstract class HealthRepository implements Listenable {
  BleHrPort get bleHr;
  void setBleHrDevice(String id, String name);
  void clearBleHrDevice();
  String get bleHrId;
  String get bleHrName;
  bool get beaconIncludeHr;
  void setBeaconIncludeHr(bool v);
  bool get garminOn;
  bool get garminFresh;
  bool get garminServiceOn;
  int get garminForwarded;
  DateTime? get garminLastFetchAt;
  String get garminLastError;
  String get garminUrl;
  set garminUrl(String v);
  Future<bool> setGarminOn(bool v);
  void Function(String url)? get onGarminShared;
  set onGarminShared(void Function(String url)? f);
  void Function()? get onGarminShareNoLink;
  set onGarminShareNoLink(void Function()? f);
  ({String? url, bool noLink})? consumeShareNotice();
  int? get myHr;
  int get hrAlarmHigh;
  int get hrAlarmLow;
  bool get hrAlarmEnabled;
  String get emergencyTel;
  void setHrAlarmEnabled(bool v);
  void setHrAlarmThresholds({int? high, int? low});
  void setEmergencyTel(String v);
  bool get crashDetectEnabled;
  String get crashSensitivity;
  bool get hasCrashSensor;
  bool get impactPending;
  void setCrashDetectEnabled(bool v);
  void setCrashSensitivity(String v);
}
