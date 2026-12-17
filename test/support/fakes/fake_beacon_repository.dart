import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:flutter/foundation.dart';

class FakeBeaconRepository extends ChangeNotifier
    implements BeaconRepository {
  int toggleAutoReportCalls = 0;
  int sendBeaconCalls = 0;
  int beginReportingCalls = 0;

  AutoReportResult toggleResult =
      const AutoReportResult(on: false, rfEnabled: false);

  @override
  bool myPositionReportable = false;

  @override
  bool connected = false;

  @override
  String myGrid = '--';

  @override
  String beaconAttachedDetail = '';

  @override
  bool beaconEnabled = false;

  @override
  bool beaconArmed = false;

  @override
  BeaconPhase beaconPhase = BeaconPhase.off;

  @override
  String nextBeaconIn = '--';

  @override
  int? myHr;

  @override
  int beaconsSent = 0;

  @override
  bool smartBeaconEnabled = false;

  @override
  int beaconIntervalNow = 60;

  @override
  bool beaconNeedsRfEnable = false;

  @override
  Future<AutoReportResult> toggleAutoReport() async {
    toggleAutoReportCalls++;
    return toggleResult;
  }

  @override
  void sendBeacon() {
    sendBeaconCalls++;
  }

  @override
  void beginReporting() {
    beginReportingCalls++;
  }
}
