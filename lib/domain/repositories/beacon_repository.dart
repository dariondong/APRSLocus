import 'package:flutter/foundation.dart';
import '../beacon/beacon_phase.dart';

abstract class BeaconRepository implements Listenable {
  Future<AutoReportResult> toggleAutoReport();
  bool get myPositionReportable;
  bool get connected;
  void sendBeacon();
  void beginReporting();
  String get myGrid;
  String get beaconAttachedDetail;
  bool get beaconEnabled;
  bool get beaconArmed;
  BeaconPhase get beaconPhase;
  String get nextBeaconIn;
  int? get myHr;
  int get beaconsSent;
  bool get smartBeaconEnabled;
  int get beaconIntervalNow;
  bool get beaconNeedsRfEnable;
}
