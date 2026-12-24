import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/domain/beacon/smart_beacon_tier.dart';
import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:aprslocus/model/track_point.dart';
import 'package:flutter/foundation.dart';

class FakeBeaconRepository extends ChangeNotifier
    implements BeaconRepository {
  int toggleAutoReportCalls = 0;
  int sendBeaconCalls = 0;
  int beginReportingCalls = 0;
  int enableRfBeaconCalls = 0;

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
  int beaconInterval = 60;

  @override
  int beaconNetInterval = 300;

  @override
  List<SmartBeaconTier> smartTiers = <SmartBeaconTier>[];

  @override
  int beaconAmbiguity = 0;

  @override
  bool beaconBarDetailed = true;

  @override
  bool beaconForceCoarse = false;

  @override
  bool beaconIncludeSpeed = true;

  @override
  bool beaconIncludeCourse = true;

  @override
  bool beaconIncludeBattery = true;

  @override
  bool beaconIncludeSats = false;

  @override
  bool beaconIncludePressure = false;

  @override
  bool beaconIncludeDeskLoad = false;

  @override
  bool beaconIncludeTotalMileage = false;

  @override
  bool beaconIncludeTripMileage = false;

  @override
  String networkSymbol = '';

  @override
  double? beaconPowerW;

  @override
  double? beaconGainDb;

  @override
  double? beaconAntennaHeightFt;

  @override
  double? beaconAltOverrideM;

  @override
  bool hasPhg = false;

  @override
  String phgPreview = '';

  @override
  String autoAltExtension = '';

  @override
  List<TrackPt> beaconMarks = <TrackPt>[];

  @override
  int beaconSecondsLeft = 0;

  @override
  int beaconMinDistNow = 0;

  @override
  int beaconMinTurnNow = 0;

  @override
  double beaconDistToGoM = 0;

  @override
  double beaconTurnDeg = 0;

  @override
  int beaconTurnGateSecLeft = 0;

  @override
  SmartBeaconTier? activeSmartTier;

  void _syncPhg() {
    hasPhg = beaconPowerW != null ||
        beaconGainDb != null ||
        beaconAntennaHeightFt != null;
  }

  @override
  Future<AutoReportResult> toggleAutoReport() async {
    toggleAutoReportCalls++;
    return toggleResult;
  }

  @override
  BeaconSendResult sendBeacon() {
    sendBeaconCalls++;
    notifyListeners();
    return const BeaconSendResult(BeaconSendStatus.submitted);
  }

  @override
  void beginReporting() {
    beginReportingCalls++;
    notifyListeners();
  }

  @override
  Future<void> enableRfBeacon() async {
    enableRfBeaconCalls++;
    notifyListeners();
  }

  @override
  void setBeaconEnabled(bool v) {
    beaconEnabled = v;
    notifyListeners();
  }

  @override
  void setSmartBeaconOn(bool v) {
    smartBeaconEnabled = v;
    notifyListeners();
  }

  @override
  void setBeaconInterval(int seconds) {
    beaconInterval = seconds;
    notifyListeners();
  }

  @override
  void setBeaconNetInterval(int seconds) {
    beaconNetInterval = seconds;
    notifyListeners();
  }

  @override
  void addSmartTier() {
    smartTiers = <SmartBeaconTier>[
      ...smartTiers,
      SmartBeaconTier(minSpeed: 10),
    ];
    notifyListeners();
  }

  @override
  void updateSmartTier(int index, SmartBeaconTier tier) {
    final next = smartTiers.map((t) => t.copy()).toList();
    if (index >= 0 && index < next.length) next[index] = tier;
    smartTiers = next;
    notifyListeners();
  }

  @override
  void removeSmartTier(int index) {
    final next = smartTiers.map((t) => t.copy()).toList();
    if (index > 0 && index < next.length) next.removeAt(index);
    smartTiers = next;
    notifyListeners();
  }

  @override
  void resetSmartTiers() {
    smartTiers = <SmartBeaconTier>[];
    notifyListeners();
  }

  @override
  void setBeaconAmbiguity(int n) {
    beaconAmbiguity = n;
    notifyListeners();
  }

  @override
  void setBeaconBarDetailed(bool v) {
    beaconBarDetailed = v;
    notifyListeners();
  }

  @override
  void setBeaconForceCoarse(bool v) {
    beaconForceCoarse = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeSpeed(bool v) {
    beaconIncludeSpeed = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeCourse(bool v) {
    beaconIncludeCourse = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeBattery(bool v) {
    beaconIncludeBattery = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeSats(bool v) {
    beaconIncludeSats = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludePressure(bool v) {
    beaconIncludePressure = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeDeskLoad(bool v) {
    beaconIncludeDeskLoad = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeTotalMileage(bool v) {
    beaconIncludeTotalMileage = v;
    notifyListeners();
  }

  @override
  void setBeaconIncludeTripMileage(bool v) {
    beaconIncludeTripMileage = v;
    notifyListeners();
  }

  @override
  void setNetworkSymbol(String v) {
    networkSymbol = v;
    notifyListeners();
  }

  @override
  void setBeaconAltOverride(double? m) {
    beaconAltOverrideM = m;
    autoAltExtension = m == null ? '' : '/A=TEST';
    notifyListeners();
  }

  @override
  void setBeaconPower(double? w) {
    beaconPowerW = w;
    _syncPhg();
    notifyListeners();
  }

  @override
  void setBeaconAntennaHeight(double? ft) {
    beaconAntennaHeightFt = ft;
    _syncPhg();
    notifyListeners();
  }

  @override
  void setBeaconGain(double? db) {
    beaconGainDb = db;
    _syncPhg();
    notifyListeners();
  }
}
