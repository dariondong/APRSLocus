import 'package:flutter/foundation.dart';

import '../radio/rig/rig_daemon_base.dart';

abstract class RigRepository implements Listenable {
  bool get rigOn;
  String get rigHost;
  int get rigPort;
  bool get rigConnected;
  bool get rigBusy;
  String get rigError;
  String get rigInfo;
  int? get rigFreqHz;
  String get rigMode;
  bool get rigPtt;
  String get rigAddr;
  bool get rigLocalOn;
  String get rigLocalDevice;
  int get rigLocalModel;
  int get rigLocalBaud;
  String get rigLocalPttType;
  int get rigLocalPort;
  bool get rigReuseExisting;
  bool get rigDaemonBusy;
  RigDaemonError get rigDaemonError;
  RigDaemon get rigDaemon;
  bool get rigKeyTx;
  int get rigTxFreqHz;
  String get rigTxMode;
  void setRigHost(String v);
  void setRigPort(int v);
  void setRigLocalModel(int v);
  void setRigLocalDevice(String v);
  void setRigLocalBaud(int v);
  void setRigLocalPttType(String v);
  void setRigLocalPort(int v);
  void setRigKeyTx(bool v);
  void setRigTxFreq(int hz);
  void setRigTxMode(String mode);
  Future<void> setRigLocalOn(bool v);
  Future<bool> startRigDaemon({bool connect = true});
  Future<void> stopRigDaemon();
  Future<void> setRigReuseExisting(bool v);
  Future<void> setRigOn(bool v);
  Future<void> reconnectRig();
  Future<void> rigSetFreq(int hz);
  Future<void> rigSetMode(String mode);
  Future<void> rigSetPtt(bool on);
}
