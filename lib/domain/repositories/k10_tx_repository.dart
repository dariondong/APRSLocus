import 'package:flutter/foundation.dart';
import '../radio/link/contracts/k10_link_contract.dart';
import '../device/k10_rf_blocker.dart';
import '../device/k10_work_mode.dart';

abstract class K10TxRepository implements Listenable {
  K10LinkContract get k10;
  K10WorkMode get k10WorkMode;
  String get k10Mode;
  bool get k10AutoFollow;
  bool get k10AutoFeed;
  int get k10AutoIntervalSec;
  bool get k10ForwardArmed;
  bool get k10ScheduledByApp;
  bool get canK10Transmit;
  bool get usingRf;
  bool get rfBeaconEnabled;
  bool get beaconEnabled;
  int get beaconAmbiguity;
  bool get myPositionReportable;
  double? get myLat;
  double? get myLng;
  double? get myAlt;
  bool get igateActive;
  bool get k10GlobalTxReady;
  int get pendingK10AckCount;
  int get pendingK10TxCount;
  List<K10RfBlocker> get k10RfBlockers;
  void setK10AutoFollow(bool v);
  void setK10AutoFeed(bool v);
  void setK10AutoIntervalSec(int v);
  void setK10Mode(String v);
  List<String> k10PresetBlockers(K10WorkMode mode);
  bool applyK10WorkMode(K10WorkMode mode);
  void armK10Forwarding(bool enabled);
  void noteK10Tx(String tnc2, {String kind = 'position', String? info});
  bool ensureRfConsent([VoidCallback? then]);
  void reloadUi();
}
