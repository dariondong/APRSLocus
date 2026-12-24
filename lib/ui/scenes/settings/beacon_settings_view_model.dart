import 'package:flutter/foundation.dart';

import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/beacon/smart_beacon_tier.dart';
import '../../../domain/health/steps_status.dart';
import '../../../domain/position/position_source_now.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/power_save_repository.dart';
import '../../../domain/repositories/sport_rank_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../model/consent.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

bool _tiersEqual(List<SmartBeaconTier> a, List<SmartBeaconTier> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.minSpeed != y.minSpeed ||
        x.intervalSec != y.intervalSec ||
        x.symbol != y.symbol ||
        x.minDistM != y.minDistM ||
        x.minTurnDeg != y.minTurnDeg) {
      return false;
    }
  }
  return true;
}

int _tiersHash(List<SmartBeaconTier> tiers) => Object.hashAll(
      tiers.map(
        (t) => Object.hash(
          t.minSpeed,
          t.intervalSec,
          t.symbol,
          t.minDistM,
          t.minTurnDeg,
        ),
      ),
    );

bool _eventsEqual(List<ConsentEvent> a, List<ConsentEvent> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.scope != y.scope ||
        x.granted != y.granted ||
        x.at != y.at ||
        x.version != y.version) {
      return false;
    }
  }
  return true;
}

int _eventsHash(List<ConsentEvent> events) => Object.hashAll(
      events.map((e) => Object.hash(e.scope, e.granted, e.at, e.version)),
    );

class BeaconSettingsState {
  final String mySymbol;
  final bool useSimLocation;
  final bool myHasFix;
  final bool locRunning;
  final String myGrid;
  final String locationStatus;
  final double? myLat;
  final double? myLng;
  final int? mySats;
  final String locationMode;
  final int gpsIntervalSec;
  final bool gpsAdaptive;
  final bool extGpsStandby;
  final String networkSymbol;
  final PositionSourceNow positionSourceNow;
  final StepsStatus stepsStatus;
  final int stepsToday;
  final bool beaconEnabled;
  final int beaconAmbiguity;
  final int autoStartMode;
  final bool beaconBarDetailed;
  final bool smartBeaconEnabled;
  final List<SmartBeaconTier> smartTiers;
  final int beaconInterval;
  final int beaconNetInterval;
  final bool beaconIncludeSpeed;
  final bool beaconIncludeCourse;
  final bool beaconIncludeBattery;
  final bool beaconIncludeTripMileage;
  final bool beaconIncludeTotalMileage;
  final bool beaconIncludeSteps;
  final bool beaconIncludeSats;
  final bool beaconIncludePressure;
  final bool beaconIncludeDeskLoad;
  final int beaconsSent;
  final String nextBeaconIn;
  final bool beaconNeedsRfEnable;
  final BeaconPhase beaconPhase;
  final bool beaconForceCoarse;
  final bool powerSave;
  final bool powerSaveNotice;
  final bool lowBatteryAsk;
  final bool sensorAssist;
  final List<ConsentEvent> consentEvents;
  final Set<ConsentScope> grantedScopes;

  const BeaconSettingsState({
    this.mySymbol = '>',
    this.useSimLocation = false,
    this.myHasFix = false,
    this.locRunning = false,
    this.myGrid = '--',
    this.locationStatus = '',
    this.myLat,
    this.myLng,
    this.mySats,
    this.locationMode = 'gps',
    this.gpsIntervalSec = 1,
    this.gpsAdaptive = true,
    this.extGpsStandby = false,
    this.networkSymbol = '',
    this.positionSourceNow = PositionSourceNow.none,
    this.stepsStatus = StepsStatus.unsupported,
    this.stepsToday = 0,
    this.beaconEnabled = false,
    this.beaconAmbiguity = 0,
    this.autoStartMode = 0,
    this.beaconBarDetailed = true,
    this.smartBeaconEnabled = false,
    this.smartTiers = const <SmartBeaconTier>[],
    this.beaconInterval = 60,
    this.beaconNetInterval = 300,
    this.beaconIncludeSpeed = true,
    this.beaconIncludeCourse = true,
    this.beaconIncludeBattery = true,
    this.beaconIncludeTripMileage = false,
    this.beaconIncludeTotalMileage = false,
    this.beaconIncludeSteps = false,
    this.beaconIncludeSats = false,
    this.beaconIncludePressure = false,
    this.beaconIncludeDeskLoad = false,
    this.beaconsSent = 0,
    this.nextBeaconIn = '--',
    this.beaconNeedsRfEnable = false,
    this.beaconPhase = BeaconPhase.off,
    this.beaconForceCoarse = false,
    this.powerSave = false,
    this.powerSaveNotice = false,
    this.lowBatteryAsk = true,
    this.sensorAssist = true,
    this.consentEvents = const <ConsentEvent>[],
    this.grantedScopes = const <ConsentScope>{},
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BeaconSettingsState &&
          other.mySymbol == mySymbol &&
          other.useSimLocation == useSimLocation &&
          other.myHasFix == myHasFix &&
          other.locRunning == locRunning &&
          other.myGrid == myGrid &&
          other.locationStatus == locationStatus &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.mySats == mySats &&
          other.locationMode == locationMode &&
          other.gpsIntervalSec == gpsIntervalSec &&
          other.gpsAdaptive == gpsAdaptive &&
          other.extGpsStandby == extGpsStandby &&
          other.networkSymbol == networkSymbol &&
          other.positionSourceNow == positionSourceNow &&
          other.stepsStatus == stepsStatus &&
          other.stepsToday == stepsToday &&
          other.beaconEnabled == beaconEnabled &&
          other.beaconAmbiguity == beaconAmbiguity &&
          other.autoStartMode == autoStartMode &&
          other.beaconBarDetailed == beaconBarDetailed &&
          other.smartBeaconEnabled == smartBeaconEnabled &&
          _tiersEqual(other.smartTiers, smartTiers) &&
          other.beaconInterval == beaconInterval &&
          other.beaconNetInterval == beaconNetInterval &&
          other.beaconIncludeSpeed == beaconIncludeSpeed &&
          other.beaconIncludeCourse == beaconIncludeCourse &&
          other.beaconIncludeBattery == beaconIncludeBattery &&
          other.beaconIncludeTripMileage == beaconIncludeTripMileage &&
          other.beaconIncludeTotalMileage == beaconIncludeTotalMileage &&
          other.beaconIncludeSteps == beaconIncludeSteps &&
          other.beaconIncludeSats == beaconIncludeSats &&
          other.beaconIncludePressure == beaconIncludePressure &&
          other.beaconIncludeDeskLoad == beaconIncludeDeskLoad &&
          other.beaconsSent == beaconsSent &&
          other.nextBeaconIn == nextBeaconIn &&
          other.beaconNeedsRfEnable == beaconNeedsRfEnable &&
          other.beaconPhase == beaconPhase &&
          other.beaconForceCoarse == beaconForceCoarse &&
          other.powerSave == powerSave &&
          other.powerSaveNotice == powerSaveNotice &&
          other.lowBatteryAsk == lowBatteryAsk &&
          other.sensorAssist == sensorAssist &&
          _eventsEqual(other.consentEvents, consentEvents) &&
          setEquals(other.grantedScopes, grantedScopes);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        mySymbol,
        useSimLocation,
        myHasFix,
        locRunning,
        myGrid,
        locationStatus,
        myLat,
        myLng,
        mySats,
        locationMode,
        gpsIntervalSec,
        gpsAdaptive,
        extGpsStandby,
        networkSymbol,
        positionSourceNow,
        stepsStatus,
        stepsToday,
        beaconEnabled,
        beaconAmbiguity,
        autoStartMode,
        beaconBarDetailed,
        smartBeaconEnabled,
        _tiersHash(smartTiers),
        beaconInterval,
        beaconNetInterval,
        beaconIncludeSpeed,
        beaconIncludeCourse,
        beaconIncludeBattery,
        beaconIncludeTripMileage,
        beaconIncludeTotalMileage,
        beaconIncludeSteps,
        beaconIncludeSats,
        beaconIncludePressure,
        beaconIncludeDeskLoad,
        beaconsSent,
        nextBeaconIn,
        beaconNeedsRfEnable,
        beaconPhase,
        beaconForceCoarse,
        powerSave,
        powerSaveNotice,
        lowBatteryAsk,
        sensorAssist,
        _eventsHash(consentEvents),
        Object.hashAllUnordered(grantedScopes),
      ]);
}

class BeaconSettingsViewModel extends ViewModel<BeaconSettingsState> {
  BeaconSettingsViewModel({
    required BeaconRepository beacon,
    required LocationRepository location,
    required SportRankRepository sport,
    required PowerSaveRepository power,
    required GateRepository gate,
    required UiSettingsRepository ui,
    required UiIntentRepository uiIntent,
    required IdentityRepository identity,
  })  : _beacon = beacon,
        _location = location,
        _sport = sport,
        _power = power,
        _gate = gate,
        _ui = ui,
        _uiIntent = uiIntent,
        _identity = identity,
        super(const BeaconSettingsState()) {
    startTrackingCommand = Command0<bool>(_startTracking);
    enableRfBeaconCommand = Command0<void>(_enableRfBeacon);
    requestStepsPermissionCommand = Command0<bool>(_requestStepsPermission);
    clearConsentLogCommand = Command0<void>(_clearConsentLog);
    revokeConsentCommand = Command1<void, ConsentScope>(_revokeConsent);
    _sources = <Listenable>[
      beacon,
      location,
      sport,
      power,
      gate,
      ui,
      identity,
    ];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final BeaconRepository _beacon;
  final LocationRepository _location;
  final SportRankRepository _sport;
  final PowerSaveRepository _power;
  final GateRepository _gate;
  final UiSettingsRepository _ui;
  final UiIntentRepository _uiIntent;
  final IdentityRepository _identity;
  late final List<Listenable> _sources;
  late final Command0<bool> startTrackingCommand;
  late final Command0<void> enableRfBeaconCommand;
  late final Command0<bool> requestStepsPermissionCommand;
  late final Command0<void> clearConsentLogCommand;
  late final Command1<void, ConsentScope> revokeConsentCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final tiers = List<SmartBeaconTier>.unmodifiable(
      _beacon.smartTiers.map((t) => t.copy()),
    );
    final events = List<ConsentEvent>.unmodifiable(_gate.consentEvents);
    final granted = Set<ConsentScope>.unmodifiable(_gate.grantedConsentScopes);
    final next = BeaconSettingsState(
      mySymbol: _identity.mySymbol,
      useSimLocation: _location.useSimLocation,
      myHasFix: _location.myHasFix,
      locRunning: _location.locRunning,
      myGrid: _location.myGrid,
      locationStatus: _location.locStatus,
      myLat: _location.myLat,
      myLng: _location.myLng,
      mySats: _location.mySats,
      locationMode: _location.locationMode,
      gpsIntervalSec: _location.gpsIntervalSec,
      gpsAdaptive: _location.gpsAdaptive,
      extGpsStandby: _location.extGpsStandby,
      networkSymbol: _beacon.networkSymbol,
      positionSourceNow: _location.positionSourceNow,
      stepsStatus: _sport.stepsStatus,
      stepsToday: _sport.stepsToday,
      beaconEnabled: _beacon.beaconEnabled,
      beaconAmbiguity: _beacon.beaconAmbiguity,
      autoStartMode: _ui.autoStartMode,
      beaconBarDetailed: _beacon.beaconBarDetailed,
      smartBeaconEnabled: _beacon.smartBeaconEnabled,
      smartTiers: tiers,
      beaconInterval: _beacon.beaconInterval,
      beaconNetInterval: _beacon.beaconNetInterval,
      beaconIncludeSpeed: _beacon.beaconIncludeSpeed,
      beaconIncludeCourse: _beacon.beaconIncludeCourse,
      beaconIncludeBattery: _beacon.beaconIncludeBattery,
      beaconIncludeTripMileage: _beacon.beaconIncludeTripMileage,
      beaconIncludeTotalMileage: _beacon.beaconIncludeTotalMileage,
      beaconIncludeSteps: _sport.beaconIncludeSteps,
      beaconIncludeSats: _beacon.beaconIncludeSats,
      beaconIncludePressure: _beacon.beaconIncludePressure,
      beaconIncludeDeskLoad: _beacon.beaconIncludeDeskLoad,
      beaconsSent: _beacon.beaconsSent,
      nextBeaconIn: _beacon.nextBeaconIn,
      beaconNeedsRfEnable: _beacon.beaconNeedsRfEnable,
      beaconPhase: _beacon.beaconPhase,
      beaconForceCoarse: _beacon.beaconForceCoarse,
      powerSave: _power.powerSave,
      powerSaveNotice: _power.powerSaveNotice,
      lowBatteryAsk: _ui.lowBatteryAsk,
      sensorAssist: _ui.sensorAssist,
      consentEvents: events,
      grantedScopes: granted,
    );
    if (next == state) return;
    state = next;
  }

  void setUseSimLocation(bool v) {
    _location.setUseSimLocation(v);
    _sync();
  }

  void setLocationMode(String v) {
    _location.setLocationMode(v);
    _sync();
  }

  void setGpsIntervalSec(int v) {
    _location.setGpsIntervalSec(v);
    _sync();
  }

  void setGpsAdaptive(bool v) {
    _location.setGpsAdaptive(v);
    _sync();
  }

  void setExtGpsStandby(bool v) {
    _location.setExtGpsStandby(v);
    _sync();
  }

  void setMyPosition(double lat, double lng) {
    _location.setMyPosition(lat, lng);
    _sync();
  }

  void startPick() {
    _uiIntent.startPick();
  }

  void setNetworkSymbol(String v) {
    _beacon.setNetworkSymbol(v);
    _sync();
  }

  void setBeaconEnabled(bool v) {
    _beacon.setBeaconEnabled(v);
    _sync();
  }

  void setBeaconInterval(int v) {
    _beacon.setBeaconInterval(v);
    _sync();
  }

  void setBeaconNetInterval(int v) {
    _beacon.setBeaconNetInterval(v);
    _sync();
  }

  void setBeaconAmbiguity(int v) {
    _beacon.setBeaconAmbiguity(v);
    _sync();
  }

  void setAutoStartMode(int v) {
    _ui.setAutoStartMode(v);
    _sync();
  }

  void setBeaconBarDetailed(bool v) {
    _beacon.setBeaconBarDetailed(v);
    _sync();
  }

  void setSmartBeaconOn(bool v) {
    _beacon.setSmartBeaconOn(v);
    _sync();
  }

  void addSmartTier() {
    _beacon.addSmartTier();
    _sync();
  }

  void updateSmartTier(int index, SmartBeaconTier tier) {
    _beacon.updateSmartTier(index, tier);
    _sync();
  }

  void removeSmartTier(int index) {
    _beacon.removeSmartTier(index);
    _sync();
  }

  void resetSmartTiers() {
    _beacon.resetSmartTiers();
    _sync();
  }

  void setBeaconIncludeSpeed(bool v) {
    _beacon.setBeaconIncludeSpeed(v);
    _sync();
  }

  void setBeaconIncludeCourse(bool v) {
    _beacon.setBeaconIncludeCourse(v);
    _sync();
  }

  void setBeaconIncludeBattery(bool v) {
    _beacon.setBeaconIncludeBattery(v);
    _sync();
  }

  void setBeaconIncludeTripMileage(bool v) {
    _beacon.setBeaconIncludeTripMileage(v);
    _sync();
  }

  void setBeaconIncludeTotalMileage(bool v) {
    _beacon.setBeaconIncludeTotalMileage(v);
    _sync();
  }

  void setBeaconIncludeSteps(bool v) {
    _sport.setBeaconIncludeSteps(v);
    _sync();
  }

  void setBeaconIncludeSats(bool v) {
    _beacon.setBeaconIncludeSats(v);
    _sync();
  }

  void setBeaconIncludePressure(bool v) {
    _beacon.setBeaconIncludePressure(v);
    _sync();
  }

  void setBeaconIncludeDeskLoad(bool v) {
    _beacon.setBeaconIncludeDeskLoad(v);
    _sync();
  }

  void setBeaconForceCoarse(bool v) {
    _beacon.setBeaconForceCoarse(v);
    _sync();
  }

  void setPowerSave(bool v) {
    _power.setPowerSave(v);
    _sync();
  }

  void setPowerSaveNotice(bool v) {
    _power.setPowerSaveNotice(v);
    _sync();
  }

  void setLowBatteryAsk(bool v) {
    _ui.setLowBatteryAsk(v);
    _sync();
  }

  void setSensorAssist(bool v) {
    _ui.setSensorAssist(v);
    _sync();
  }

  void ensureConsent(ConsentScope scope) {
    _gate.ensureConsent(<ConsentScope>{scope});
    _sync();
  }

  Future<Result<bool>> _startTracking() async {
    if (_disposed) return Error<bool>(StateError('disposed'));
    try {
      final ok = await _location.startTracking();
      if (_disposed) return Error<bool>(StateError('disposed'));
      _sync();
      return Ok<bool>(ok);
    } catch (error, stackTrace) {
      return Error<bool>(error, stackTrace);
    }
  }

  Future<Result<void>> _enableRfBeacon() async {
    if (_disposed) return Error<void>(StateError('disposed'));
    try {
      await _beacon.enableRfBeacon();
      if (_disposed) return Error<void>(StateError('disposed'));
      _sync();
      return Ok<void>(null);
    } catch (error, stackTrace) {
      return Error<void>(error, stackTrace);
    }
  }

  Future<Result<bool>> _requestStepsPermission() async {
    if (_disposed) return Error<bool>(StateError('disposed'));
    try {
      final ok = await _sport.requestStepsPermission();
      if (_disposed) return Error<bool>(StateError('disposed'));
      _sync();
      return Ok<bool>(ok);
    } catch (error, stackTrace) {
      return Error<bool>(error, stackTrace);
    }
  }

  Future<Result<void>> _clearConsentLog() async {
    if (_disposed) return Error<void>(StateError('disposed'));
    try {
      await _gate.clearConsentLog();
      if (_disposed) return Error<void>(StateError('disposed'));
      _sync();
      return Ok<void>(null);
    } catch (error, stackTrace) {
      return Error<void>(error, stackTrace);
    }
  }

  Future<Result<void>> _revokeConsent(ConsentScope scope) async {
    if (_disposed) return Error<void>(StateError('disposed'));
    try {
      await _gate.revokeConsent(scope);
      if (_disposed) return Error<void>(StateError('disposed'));
      _sync();
      return Ok<void>(null);
    } catch (error, stackTrace) {
      return Error<void>(error, stackTrace);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    startTrackingCommand.dispose();
    enableRfBeaconCommand.dispose();
    requestStepsPermissionCommand.dispose();
    clearConsentLogCommand.dispose();
    revokeConsentCommand.dispose();
    super.dispose();
  }
}
