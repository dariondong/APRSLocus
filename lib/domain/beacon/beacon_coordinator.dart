import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../contracts/key_value_store.dart';
import '../contracts/persistable_section.dart';
import '../../l10n/app_localizations.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/onair.dart';
import '../../model/packet.dart';
import '../../model/satellite.dart';
import '../../model/station.dart';
import '../../model/track_point.dart';
import '../../utils/aprs_format.dart';
import '../../utils/coord_format.dart';
import '../../utils/geo.dart';
import '../../utils/turn_dot.dart';
import '../device/device_sources.dart';
import '../radio/tnc/conn_phase.dart';
import '../repositories/beacon_repository.dart';
import '../services/clock.dart';
import '../repositories/location_picker_repository.dart';
import '../repositories/on_air_repository.dart';
import '../repositories/track_group_repository.dart';
import '../station/station_coordinator.dart';
import 'beacon_phase.dart';
import 'smart_beacon_tier.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

Future<void> disableBeaconPressureByDefault(KeyValueStore prefs) async {
  await prefs.setBool('beaconIncludePressure', false);
}

class BeaconCoordinator
    with ChangeNotifier
    implements
        BeaconRepository,
        OnAirRepository,
        TrackGroupRepository,
        LocationPickerRepository,
        PersistableSection,
        TimerService {
  factory BeaconCoordinator({
    required KeyValueStore prefs,
    required bool Function() isDisposed,
    required bool Function() myPositionReportable,
    required bool Function() connected,
    required bool Function() myHasFix,
    required double? Function() myLat,
    required double? Function() myLng,
    required double? Function() myAlt,
    required double? Function() mySpeed,
    required bool Function() myFixCoarse,
    required double? Function() myCourse,
    required int? Function() myHr,
    required int? Function() mySats,
    required double? Function() myPressure,
    required String Function() myGrid,
    required String Function() myCall,
    required String Function() myFullCall,
    required String Function() mySymbol,
    required String Function() myComment,
    required String Function() txPath,
    required String Function() locationMode,
    required bool Function() nmeaGpsSupplying,
    required bool Function() garminSupplying,
    required bool Function() usingK10,
    required bool Function() usingRf,
    required bool Function() usingTnc,
    required bool Function() usingAudio,
    required bool Function() k10GlobalTxReady,
    required bool Function() tncRfBeacon,
    required bool Function() audioRfBeacon,
    required Future<void> Function() enableTncRfBeacon,
    required Future<void> Function() enableAudioRfBeacon,
    required String Function() dataSource,
    required String Function(String src) sourceName,
    required bool Function() aprsIsOn,
    required bool Function() acnOn,
    required bool Function(String src) isUp,
    required bool Function() oobeDone,
    required bool Function() anyLinkUp,
    required Future<void> Function() toggleConnect,
    required bool Function() consentSatisfied,
    required bool Function({VoidCallback? then}) ensureBeaconConsent,
    required bool Function([VoidCallback? then]) ensureRfConsent,
    required bool Function(String raw) sendRaw,
    required String? Function(String src, String raw) sendVia,
    required void Function(Packet packet) pushPacket,
    required void Function() markLastTxNow,
    required void Function() onK10FollowBeacon,
    required void Function(ConnPhase phase, {String arg}) setConnStatus,
    required int Function() battery,
    required int Function() stepsToday,
    required SatQso? Function() satQso,
    required List<Station> Function() stations,
    required List<ChatGroup> Function() chatGroups,
    required bool Function(Station s) stationAllowedFor,
    required String Function() mapType,
    required String Function() coordDatum,
    required CoordFormat Function() coordFmt,
    required bool Function() tileCacheOn,
    required bool Function() offlineOnly,
    required AppLocalizations Function() l10n,
    required void Function(LogLevel level, String source, String message) log,
    required VoidCallback onPersist,
    required VoidCallback onChanged,
    required VoidCallback onUpdateNotification,
    void Function(String key)? onBumpAchievement,
    ({int? cpu, int? mem})? Function()? desktopMetrics,
    Clock? clock,
    TimerFactory? timers,
  }) =>
      BeaconCoordinator._(
        prefs,
        isDisposed,
        myPositionReportable,
        connected,
        myHasFix,
        myLat,
        myLng,
        myAlt,
        mySpeed,
        myFixCoarse,
        myCourse,
        myHr,
        mySats,
        myPressure,
        myGrid,
        myCall,
        myFullCall,
        mySymbol,
        myComment,
        txPath,
        locationMode,
        nmeaGpsSupplying,
        garminSupplying,
        usingK10,
        usingRf,
        usingTnc,
        usingAudio,
        k10GlobalTxReady,
        tncRfBeacon,
        audioRfBeacon,
        enableTncRfBeacon,
        enableAudioRfBeacon,
        dataSource,
        sourceName,
        aprsIsOn,
        acnOn,
        isUp,
        oobeDone,
        anyLinkUp,
        toggleConnect,
        consentSatisfied,
        ensureBeaconConsent,
        ensureRfConsent,
        sendRaw,
        sendVia,
        pushPacket,
        markLastTxNow,
        onK10FollowBeacon,
        setConnStatus,
        battery,
        stepsToday,
        satQso,
        stations,
        chatGroups,
        stationAllowedFor,
        mapType,
        coordDatum,
        coordFmt,
        tileCacheOn,
        offlineOnly,
        l10n,
        log,
        onPersist,
        onChanged,
        onUpdateNotification,
        onBumpAchievement,
        desktopMetrics,
        clock ?? const SystemClock(),
        timers ?? const SystemTimerFactory(),
      );

  BeaconCoordinator._(
    this._prefs,
    this._isDisposed,
    this._myPositionReportable,
    this._connected,
    this._myHasFix,
    this._myLat,
    this._myLng,
    this._myAlt,
    this._mySpeed,
    this._myFixCoarse,
    this._myCourse,
    this._myHr,
    this._mySats,
    this._myPressure,
    this._myGrid,
    this._myCall,
    this._myFullCall,
    this._mySymbol,
    this._myComment,
    this._txPath,
    this._locationMode,
    this._nmeaGpsSupplying,
    this._garminSupplying,
    this._usingK10,
    this._usingRf,
    this._usingTnc,
    this._usingAudio,
    this._k10GlobalTxReady,
    this._tncRfBeacon,
    this._audioRfBeacon,
    this._enableTncRfBeacon,
    this._enableAudioRfBeacon,
    this._dataSource,
    this._sourceName,
    this._aprsIsOn,
    this._acnOn,
    this._isUp,
    this._oobeDone,
    this._anyLinkUp,
    this._toggleConnect,
    this._consentSatisfied,
    this._ensureBeaconConsent,
    this._ensureRfConsent,
    this._sendRaw,
    this._sendVia,
    this._pushPacket,
    this._markLastTxNow,
    this._onK10FollowBeacon,
    this._setConnStatus,
    this._battery,
    this._stepsToday,
    this._satQso,
    this._stations,
    this._chatGroups,
    this._stationAllowedFor,
    this._mapType,
    this._coordDatum,
    this._coordFmt,
    this._tileCacheOn,
    this._offlineOnly,
    this._l10n,
    this._log,
    this._onPersist,
    this._onChanged,
    this._onUpdateNotification,
    this._onBumpAchievement,
    this._desktopMetrics,
    this._clock,
    this._timers,
  ) {
    _lastBeacon = _clock.now();
  }

  final KeyValueStore _prefs;
  final bool Function() _isDisposed;
  final bool Function() _myPositionReportable;
  final bool Function() _connected;
  final bool Function() _myHasFix;
  final double? Function() _myLat;
  final double? Function() _myLng;
  final double? Function() _myAlt;
  final double? Function() _mySpeed;
  final bool Function() _myFixCoarse;
  final double? Function() _myCourse;
  final int? Function() _myHr;
  final int? Function() _mySats;
  final double? Function() _myPressure;
  final String Function() _myGrid;
  final String Function() _myCall;
  final String Function() _myFullCall;
  final String Function() _mySymbol;
  final String Function() _myComment;
  final String Function() _txPath;
  final String Function() _locationMode;
  final bool Function() _nmeaGpsSupplying;
  final bool Function() _garminSupplying;
  final bool Function() _usingK10;
  final bool Function() _usingRf;
  final bool Function() _usingTnc;
  final bool Function() _usingAudio;
  final bool Function() _k10GlobalTxReady;
  final bool Function() _tncRfBeacon;
  final bool Function() _audioRfBeacon;
  final Future<void> Function() _enableTncRfBeacon;
  final Future<void> Function() _enableAudioRfBeacon;
  final String Function() _dataSource;
  final String Function(String src) _sourceName;
  final bool Function() _aprsIsOn;
  final bool Function() _acnOn;
  final bool Function(String src) _isUp;
  final bool Function() _oobeDone;
  final bool Function() _anyLinkUp;
  final Future<void> Function() _toggleConnect;
  final bool Function() _consentSatisfied;
  final bool Function({VoidCallback? then}) _ensureBeaconConsent;
  final bool Function([VoidCallback? then]) _ensureRfConsent;
  final bool Function(String raw) _sendRaw;
  final String? Function(String src, String raw) _sendVia;
  final void Function(Packet packet) _pushPacket;
  final void Function() _markLastTxNow;
  final void Function() _onK10FollowBeacon;
  final void Function(ConnPhase phase, {String arg}) _setConnStatus;
  final int Function() _battery;
  final int Function() _stepsToday;
  final SatQso? Function() _satQso;
  final List<Station> Function() _stations;
  final List<ChatGroup> Function() _chatGroups;
  final bool Function(Station s) _stationAllowedFor;
  final String Function() _mapType;
  final String Function() _coordDatum;
  final CoordFormat Function() _coordFmt;
  final bool Function() _tileCacheOn;
  final bool Function() _offlineOnly;
  final AppLocalizations Function() _l10n;
  final void Function(LogLevel level, String source, String message) _log;
  final VoidCallback _onPersist;
  final VoidCallback _onChanged;
  final VoidCallback _onUpdateNotification;
  final void Function(String key)? _onBumpAchievement;
  final ({int? cpu, int? mem})? Function()? _desktopMetrics;
  final Clock _clock;
  final TimerFactory _timers;
  TimerHandle? _autoBeaconTimer;
  bool _timersActive = false;

  bool _beaconEnabled = true;

  @override
  bool get beaconEnabled => _beaconEnabled;

  set beaconEnabled(bool v) {
    if (_beaconEnabled == v) return;
    _beaconEnabled = v;
    _rescheduleAutoBeaconTimer();
  }

  void _cancelAutoBeaconTimer() {
    _autoBeaconTimer?.cancel();
    _autoBeaconTimer = null;
  }

  DateTime? _nextAutoBeaconDeadline() {
    if (!canAutoBeacon || !myPositionReportable) return null;
    var deadline = _lastBeacon.add(Duration(seconds: beaconIntervalNow));
    final minTurn = beaconMinTurnNow;
    if (minTurn > 0 &&
        beaconTurnDeg >= minTurn &&
        (_mySpeed() ?? 0) >= _kTurnMinSpeedKmh) {
      final turnAt = _lastBeacon
          .add(Duration(milliseconds: (_kTurnMinGapSec * 1000).round()));
      if (turnAt.isBefore(deadline)) deadline = turnAt;
    }
    return deadline;
  }

  void _rescheduleAutoBeaconTimer() {
    _cancelAutoBeaconTimer();
    if (!_timersActive) return;
    final deadline = _nextAutoBeaconDeadline();
    if (deadline == null) return;
    var delay = deadline.difference(_clock.now());
    if (delay < const Duration(seconds: 1)) {
      delay = const Duration(seconds: 1);
    }
    _autoBeaconTimer = _timers.once(delay, _onAutoBeaconTimer);
  }

  void _onAutoBeaconTimer() {
    _autoBeaconTimer = null;
    if (!_timersActive || _isDisposed()) return;
    tickAutoBeacon();
  }

  @override
  void startTimers() {
    _timersActive = true;
    _rescheduleAutoBeaconTimer();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelAutoBeaconTimer();
  }

  @override
  void resumeTimers() {
    _timersActive = true;
    _rescheduleAutoBeaconTimer();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelAutoBeaconTimer();
  }

  @override
  void dispose() {
    disposeTimers();
    super.dispose();
  }

  @override
  int beaconInterval = 60;

  @override
  int beaconNetInterval = 300;

  late DateTime _lastBeacon;
  double? _lastBeaconLat;
  double? _lastBeaconLng;

  final TurnDotDetector _turnDot = TurnDotDetector();

  @override
  int beaconsSent = 0;

  bool beaconAutoAsked = false;

  void Function()? onAskBeaconAuto;

  bool _beaconArmed = false;

  @override
  bool get beaconArmed => _beaconArmed;

  set beaconArmed(bool v) {
    if (_beaconArmed == v) return;
    _beaconArmed = v;
    _rescheduleAutoBeaconTimer();
  }

  int autoStartMode = 0;

  @override
  bool beaconIncludeSpeed = true;
  @override
  bool beaconIncludeCourse = true;
  @override
  bool beaconIncludeBattery = true;
  bool beaconIncludeHr = true;
  @override
  bool beaconIncludeTripMileage = false;
  @override
  bool beaconIncludeTotalMileage = false;
  bool beaconIncludeSteps = false;
  @override
  bool beaconIncludeSats = false;

  bool beaconIncludePressure = false;
  @override
  bool beaconIncludeDeskLoad = false;

  @override
  int beaconAmbiguity = 0;

  @override
  bool beaconBarDetailed = true;

  @override
  bool beaconForceCoarse = false;

  @override
  String networkSymbol = '';

  @override
  double? beaconPowerW;
  @override
  double? beaconAntennaHeightFt;
  @override
  double? beaconGainDb;
  @override
  double? beaconAltOverrideM;

  double tripMileageKm = 0;
  double totalMileageKm = 0;
  DateTime _lastMileageSave = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  bool smartBeaconEnabled = false;

  @override
  final List<SmartBeaconTier> smartTiers = [];

  @override
  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  static const double _kTurnMinSpeedKmh = 5;
  static const double _kTurnMinGapSec = 20;
  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

  @override
  bool onAirOn = false;
  @override
  String onAirFreq = '';
  @override
  String onAirMode = 'FM';
  @override
  String onAirExtra = '';
  @override
  bool onAirLegacyCompat = true;
  @override
  int onAirTtlMinutes = 30;
  @override
  int onAirMaxKm = 0;

  void _notifyAll() {
    _rescheduleAutoBeaconTimer();
    notifyListeners();
    _onChanged();
  }

  static List<SmartBeaconTier> defaultSmartTiers() => [
        SmartBeaconTier(minSpeed: 0, intervalSec: 300, symbol: '', minDistM: 200),
        SmartBeaconTier(minSpeed: 5, intervalSec: 120, symbol: '[', minDistM: 250),
        SmartBeaconTier(
            minSpeed: 20, intervalSec: 60, symbol: '>', minDistM: 400, minTurnDeg: 45),
        SmartBeaconTier(
            minSpeed: 70, intervalSec: 30, symbol: '>', minDistM: 700, minTurnDeg: 30),
      ];

  void _ensureSmartTiers() {
    if (smartTiers.isEmpty) smartTiers.addAll(defaultSmartTiers());
  }

  void _normalizeSmartTiers() {
    smartTiers.first.minSpeed = 0;
    for (int i = 1; i < smartTiers.length; i++) {
      final t = smartTiers[i];
      if (t.minSpeed < 1) t.minSpeed = 1;
      if (t.intervalSec < 5) t.intervalSec = 5;
    }
    for (final t in smartTiers) {
      if (t.minDistM != 0) {
        t.minDistM = t.minDistM < 20 ? 20 : (t.minDistM > 20000 ? 20000 : t.minDistM);
      }
      if (t.minTurnDeg != 0) {
        t.minTurnDeg =
            t.minTurnDeg < 10 ? 10 : (t.minTurnDeg > 180 ? 180 : t.minTurnDeg);
      }
    }
    smartTiers.sort((a, b) => a.minSpeed.compareTo(b.minSpeed));
  }

  @override
  bool get myPositionReportable => _myPositionReportable();

  @override
  bool get connected => _connected();

  @override
  String get myGrid => _myGrid();

  @override
  int? get myHr => _myHr();

  @override
  List<ChatGroup> get chatGroups => _chatGroups();

  @override
  List<Station> get stations => _stations();

  @override
  bool stationAllowedFor(Station s) => _stationAllowedFor(s);

  @override
  String get myFullCall => _myFullCall();

  @override
  String get myCall => _myCall();

  @override
  String get mapType => _mapType();

  @override
  String get coordDatum => _coordDatum();

  @override
  CoordFormat get coordFmt => _coordFmt();

  @override
  bool get tileCacheOn => _tileCacheOn();

  @override
  bool get offlineOnly => _offlineOnly();

  @override
  bool get myHasFix => _myHasFix();

  @override
  double? get myLat => _myLat();

  @override
  double? get myLng => _myLng();

  bool get rfBeaconEnabled => _usingK10()
      ? _k10GlobalTxReady()
      : (!_usingRf() || (_usingTnc() ? _tncRfBeacon() : _audioRfBeacon()));

  @override
  bool get beaconNeedsRfEnable => beaconEnabled && _usingRf() && !rfBeaconEnabled;

  bool get canAutoBeacon =>
      connected &&
      beaconEnabled &&
      myPositionReportable &&
      beaconArmed &&
      _consentSatisfied() &&
      (!_myFixCoarse() || beaconForceCoarse || _locationMode() == 'network') &&
      rfBeaconEnabled;

  @override
  void beginReporting() {
    if (!_ensureBeaconConsent(then: beginReporting)) return;
    if (!beaconEnabled) {
      if (myPositionReportable) sendBeacon();
      return;
    }
    beaconArmed = true;
    if (myPositionReportable) sendBeacon();
    _notifyAll();
  }

  void setAutoStartMode(int v) {
    final n = v.clamp(0, 2);
    if (n == autoStartMode) return;
    autoStartMode = n;
    _onPersist();
    _notifyAll();
  }

  Future<void> autoStartOnLaunch() async {
    final mode = autoStartMode;
    if (mode <= 0 || _isDisposed()) return;
    if (!_oobeDone()) return;
    if (!_anyLinkUp()) {
      await _toggleConnect();
      if (_isDisposed()) return;
    }
    if (mode >= 2) startReportingAuto();
  }

  void startReportingAuto() {
    if (_isDisposed()) return;
    if (!_ensureBeaconConsent(then: startReportingAuto)) return;
    if (!beaconEnabled) setBeaconEnabled(true);
    beginReporting();
  }

  void maybeAskBeaconAuto() {
    if (_isDisposed()) return;
    if (beaconAutoAsked) return;
    if (!connected) return;
    if (!beaconEnabled) return;
    onAskBeaconAuto?.call();
  }

  void beaconAutoAnswered() {
    beaconAutoAsked = true;
    _onPersist();
    _notifyAll();
  }

  @override
  Future<void> enableRfBeacon() async {
    if (!_ensureRfConsent(() => unawaited(enableRfBeacon()))) return;
    if (_usingTnc()) {
      await _enableTncRfBeacon();
    } else if (_usingAudio()) {
      await _enableAudioRfBeacon();
    }
    _log(LogLevel.info, '信标', '已打开射频信标（${_sourceName(_dataSource())}）');
    _notifyAll();
    _onUpdateNotification();
  }

  @override
  Future<AutoReportResult> toggleAutoReport() async {
    if (beaconEnabled) {
      setBeaconEnabled(false);
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    if (!_ensureBeaconConsent(then: () => unawaited(toggleAutoReport()))) {
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    setBeaconEnabled(true);
    final needRf = beaconNeedsRfEnable;
    if (needRf) await enableRfBeacon();
    if (myPositionReportable) sendBeacon();
    return AutoReportResult(on: true, rfEnabled: needRf);
  }

  @override
  void setSmartBeaconOn(bool v) {
    smartBeaconEnabled = v;
    _ensureSmartTiers();
    _normalizeSmartTiers();
    _onPersist();
    _notifyAll();
  }

  @override
  void resetSmartTiers() {
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    _onPersist();
    _notifyAll();
  }

  @override
  void addSmartTier() {
    _ensureSmartTiers();
    var next = 10;
    for (final t in smartTiers) {
      if (t.minSpeed >= next) next = t.minSpeed + 10;
    }
    smartTiers.add(SmartBeaconTier(
        minSpeed: next, intervalSec: 60, symbol: '', minDistM: 400, minTurnDeg: 45));
    _normalizeSmartTiers();
    _onPersist();
    _notifyAll();
  }

  @override
  void updateSmartTier(int index, SmartBeaconTier tier) {
    if (index < 0 || index >= smartTiers.length) return;
    smartTiers[index] = tier;
    _normalizeSmartTiers();
    _onPersist();
    _notifyAll();
  }

  @override
  void removeSmartTier(int index) {
    if (index <= 0 || index >= smartTiers.length) return;
    smartTiers.removeAt(index);
    _normalizeSmartTiers();
    _onPersist();
    _notifyAll();
  }

  @override
  SmartBeaconTier? get activeSmartTier {
    if (!smartBeaconEnabled || smartTiers.isEmpty) return null;
    final speed = _mySpeed() ?? 0;
    SmartBeaconTier? hit;
    for (final t in smartTiers) {
      if (t.minSpeed <= speed) {
        hit = t;
      } else {
        break;
      }
    }
    return hit ?? smartTiers.first;
  }

  @override
  int get beaconIntervalNow => _locationMode() == 'network'
      ? beaconNetInterval
      : (activeSmartTier?.intervalSec ?? beaconInterval);

  @override
  int get beaconMinDistNow =>
      _locationMode() == 'network' ? 0 : (activeSmartTier?.minDistM ?? 0);

  @override
  int get beaconMinTurnNow =>
      _locationMode() == 'network' ? 0 : (activeSmartTier?.minTurnDeg ?? 0);

  @override
  double get beaconTurnDeg => _turnDot.deviationDeg;

  int get beaconSecsSinceLast {
    final s = _clock.now().difference(_lastBeacon).inSeconds;
    return s > 0 ? s : 0;
  }

  @override
  double get beaconDistToGoM {
    final need = beaconMinDistNow;
    if (need <= 0 || !myHasFix) return 0;
    final d = need - beaconDistMovedM;
    return d > 0 ? d : 0;
  }

  @override
  int get beaconTurnGateSecLeft {
    final left = turnGateSec - beaconSecsSinceLast;
    return left > 0 ? left : 0;
  }

  double get beaconDistMovedM {
    final la = _lastBeaconLat;
    final ln = _lastBeaconLng;
    if (la == null || ln == null || !myHasFix) return 0;
    return haversine(la, ln, myLat!, myLng!) * 1000;
  }

  @override
  void setNetworkSymbol(String v) {
    networkSymbol = v;
    _onPersist();
    _notifyAll();
  }

  String get beaconSymbolNow {
    final tier = activeSmartTier;
    if (tier != null && tier.symbol.isNotEmpty) return tier.symbol;
    if (_locationMode() == 'network' && networkSymbol.isNotEmpty) {
      return networkSymbol;
    }
    return _mySymbol();
  }

  @override
  void setBeaconEnabled(bool v) {
    if (v && !_ensureBeaconConsent(then: () => setBeaconEnabled(true))) {
      return;
    }
    if (v && !beaconEnabled) resetTripMileage();
    beaconEnabled = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconInterval(int seconds) {
    beaconInterval = seconds < 5 ? 5 : seconds;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconNetInterval(int seconds) {
    beaconNetInterval = seconds < 30 ? 30 : seconds;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeSpeed(bool v) {
    beaconIncludeSpeed = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeSats(bool v) {
    beaconIncludeSats = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludePressure(bool v) {
    beaconIncludePressure = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeCourse(bool v) {
    beaconIncludeCourse = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeBattery(bool v) {
    beaconIncludeBattery = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeDeskLoad(bool v) {
    beaconIncludeDeskLoad = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconAmbiguity(int n) {
    final v = n.clamp(0, 3);
    if (v == beaconAmbiguity) return;
    beaconAmbiguity = v;
    _onPersist();
    _notifyAll();
  }

  void setBeaconIncludeHr(bool v) {
    beaconIncludeHr = v;
    _onPersist();
    _notifyAll();
  }

  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeTripMileage(bool v) {
    beaconIncludeTripMileage = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconIncludeTotalMileage(bool v) {
    beaconIncludeTotalMileage = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconBarDetailed(bool v) {
    beaconBarDetailed = v;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconForceCoarse(bool v) {
    beaconForceCoarse = v;
    _log(
      LogLevel.warn,
      '信标',
      v
          ? '已打开「强制接受网络定位自动上报」：粗定位期间也会自动发射'
          : '已关闭「强制接受网络定位自动上报」：粗定位期间自动上报暂停',
    );
    _onPersist();
    _notifyAll();
    _onUpdateNotification();
  }

  @override
  void setBeaconAltOverride(double? m) {
    beaconAltOverrideM = m;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconPower(double? w) {
    beaconPowerW = w;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconAntennaHeight(double? ft) {
    beaconAntennaHeightFt = ft;
    _onPersist();
    _notifyAll();
  }

  @override
  void setBeaconGain(double? db) {
    beaconGainDb = db;
    _onPersist();
    _notifyAll();
  }

  @override
  bool get hasPhg =>
      beaconPowerW != null ||
      beaconAntennaHeightFt != null ||
      beaconGainDb != null;

  @override
  String get phgPreview {
    if (!hasPhg) return '';
    return AprsPhg.encode(
      watts: beaconPowerW ?? 0,
      heightFeet: beaconAntennaHeightFt ?? 0,
      gainDb: beaconGainDb ?? 0,
    );
  }

  double? get effectiveAltM => beaconAltOverrideM ?? _myAlt();

  @override
  String get autoAltExtension {
    final a = effectiveAltM;
    if (a == null || a < 0) return '';
    final ft = (a / 0.3048).round().clamp(0, 999999);
    return '/A=${ft.toString().padLeft(6, '0')}';
  }

  @override
  int get beaconSecondsLeft {
    final remain =
        beaconIntervalNow - _clock.now().difference(_lastBeacon).inSeconds;
    return remain > 0 ? remain : 0;
  }

  @override
  BeaconPhase get beaconPhase {
    if (!beaconEnabled) return BeaconPhase.off;
    if (!connected) return BeaconPhase.disconnected;
    if (!rfBeaconEnabled) return BeaconPhase.rfDisabled;
    if (!beaconArmed) return BeaconPhase.needConfirm;
    if (_nmeaGpsSupplying()) return BeaconPhase.spp;
    if (_garminSupplying()) return BeaconPhase.garmin;
    if (_myFixCoarse() && _locationMode() != 'network') {
      return beaconForceCoarse
          ? BeaconPhase.coarseForced
          : BeaconPhase.coarseFix;
    }
    if (!myPositionReportable) return BeaconPhase.waitingFix;
    return beaconSecondsLeft > 0 ? BeaconPhase.counting : BeaconPhase.imminent;
  }

  @override
  String get nextBeaconIn {
    final l = _l10n();
    switch (beaconPhase) {
      case BeaconPhase.off:
        return l.beaconDisabled;
      case BeaconPhase.disconnected:
        return l.beaconNotConnected;
      case BeaconPhase.rfDisabled:
        return l.beaconRfBeaconOff;
      case BeaconPhase.needConfirm:
        return l.beaconNeedConfirm;
      case BeaconPhase.coarseFix:
        return l.beaconCoarseFix;
      case BeaconPhase.coarseForced:
        return '${beaconSecondsLeft}s';
      case BeaconPhase.garmin:
        return l.beaconGarminSource;
      case BeaconPhase.spp:
        return l.beaconSppSource;
      case BeaconPhase.waitingFix:
        return l.beaconWaitingFix;
      case BeaconPhase.imminent:
        return l.beaconSoon;
      case BeaconPhase.counting:
        return '${beaconSecondsLeft}s';
    }
  }

  @override
  String get beaconAttachedDetail {
    final hr = beaconHeartRate;
    return hr == null ? '' : _l10n().beaconAttachedHr('$hr bpm');
  }

  int? get beaconHeartRate {
    final hr = myHr;
    return beaconIncludeHr && hr != null && hr > 0 ? hr : null;
  }

  @override
  OnAirInfo get onAirInfo =>
      OnAirInfo(freq: onAirFreq, mode: onAirMode, extra: onAirExtra);

  @override
  bool get onAirVisible =>
      (_aprsIsOn() || _acnOn()) && StationCoordinator.isValidCallsign(myCall);

  @override
  bool get onAirServerUp =>
      _isUp(DeviceSources.aprsIs) || _isUp(DeviceSources.acn);

  @override
  List<OnAirFriend> get onAirFriends => filterOnAirByDistance(
        onAirFriendsOf(
          stations,
          self: myFullCall,
          ttl: Duration(minutes: onAirTtlMinutes.clamp(1, 1440)),
        ),
        myLat: myLat,
        myLng: myLng,
        maxKm: onAirMaxKm,
      );

  @override
  void setOnAirOn(bool v) {
    if (onAirOn == v) return;
    onAirOn = v;
    _onPersist();
    _notifyAll();
    if (v) publishOnAirNow();
  }

  @override
  void setOnAirTtlMinutes(int v) {
    final n = v.clamp(1, 1440);
    if (onAirTtlMinutes == n) return;
    onAirTtlMinutes = n;
    _onPersist();
    _notifyAll();
  }

  @override
  void setOnAirMaxKm(int v) {
    final n = v.clamp(0, 20000);
    if (onAirMaxKm == n) return;
    onAirMaxKm = n;
    _onPersist();
    _notifyAll();
  }

  @override
  void setOnAirLegacyCompat(bool v) {
    if (onAirLegacyCompat == v) return;
    onAirLegacyCompat = v;
    _onPersist();
    _notifyAll();
  }

  @override
  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) {
    final f = normalizeOnAirFreq(freq);
    if (freq.trim().isNotEmpty && f.isEmpty) return false;
    final m = mode.trim().isEmpty ? 'FM' : mode.trim().toUpperCase();
    if (!isValidOnAirMode(m)) return false;
    onAirFreq = f;
    onAirMode = m;
    onAirExtra = extra.trim();
    _onPersist();
    _notifyAll();
    publishOnAirNow();
    return true;
  }

  @override
  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  }) {
    final f = normalizeOnAirFreq(freq);
    if (f.isEmpty) return false;
    final m = mode.trim().isEmpty ? 'FM' : mode.trim().toUpperCase();
    if (!isValidOnAirMode(m)) return false;
    onAirFreq = f;
    onAirMode = m;
    if (tone.isNotEmpty || offset.isNotEmpty) {
      final head = [tone, offset].where((x) => x.isNotEmpty).join(' ');
      final tail = onAirExtra.trim();
      onAirExtra = tail.isEmpty ? head : '$head $tail';
    }
    onAirOn = true;
    _onPersist();
    _notifyAll();
    publishOnAirNow();
    _onUpdateNotification();
    return true;
  }

  bool publishOnAirNow() {
    if (!onAirOn || onAirFreq.isEmpty) return false;
    if (!canAutoBeacon) return false;
    sendBeacon();
    return true;
  }

  int? boxUploadInSec() {
    if (!canAutoBeacon) return -1;
    final since = _clock.now().difference(_lastBeacon).inSeconds;
    final left = beaconIntervalNow - since;
    return left < 0 ? 0 : left;
  }

  void onLocationCourse(double course) {
    _turnDot.onCourse(course, _clock.now());
    _rescheduleAutoBeaconTimer();
  }

  void tickAutoBeacon() {
    if (canAutoBeacon && myPositionReportable) {
      final sinceSec =
          _clock.now().difference(_lastBeacon).inSeconds.toDouble();
      final dueByTime = sinceSec >= beaconIntervalNow;
      final minDistM = beaconMinDistNow;
      final dueByDist = minDistM > 0 && beaconDistMovedM >= minDistM;
      final minTurn = beaconMinTurnNow;
      final mySpeed = _mySpeed();
      final dueByTurn = minTurn > 0 &&
          sinceSec >= _kTurnMinGapSec &&
          (mySpeed ?? 0) >= _kTurnMinSpeedKmh &&
          beaconTurnDeg >= minTurn;
      if (dueByTime || dueByDist || dueByTurn) _sendBeaconNow();
    }
    _rescheduleAutoBeaconTimer();
  }

  @override
  BeaconSendResult sendBeacon() => _sendBeaconNow(force: true);

  void sendBeaconNow({bool force = false}) => _sendBeaconNow(force: force);

  BeaconSendResult _sendBeaconNow({bool force = false}) {
    if (!myPositionReportable) {
      return const BeaconSendResult(BeaconSendStatus.waitingFix);
    }
    if (!force && !beaconEnabled) {
      return const BeaconSendResult(BeaconSendStatus.rejected);
    }
    if (!_consentSatisfied()) {
      _ensureBeaconConsent();
      return const BeaconSendResult(BeaconSendStatus.consentRequired);
    }
    final lat = myLat!;
    final lng = myLng!;
    final now = _clock.now();
    final grid = myGrid;
    final heartRate = beaconHeartRate;
    final raw = AprsFmt.position(
      myFullCall,
      lat,
      lng,
      beaconSymbolNow,
      ambiguity: beaconAmbiguity,
      comment: _beaconComment(heartRate),
      path: _txPath(),
    );
    if (_usingK10()) {
      final accepted = _sendVia(DeviceSources.k10, raw) == null;
      if (accepted) _markBeaconAttempt(now, lat, lng);
      _notifyAll();
      return accepted
          ? BeaconSendResult(
              BeaconSendStatus.queued,
              grid: grid,
              heartRate: heartRate,
            )
          : const BeaconSendResult(BeaconSendStatus.rejected);
    }
    final online = connected;
    if (online && !_sendRaw(raw)) {
      _markBeaconAttempt(now, lat, lng);
      _notifyAll();
      return const BeaconSendResult(BeaconSendStatus.rejected);
    }
    _pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'position',
        now,
        source: _dataSource(),
        info: '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} · 手动上报',
      ),
    );
    if (online) {
      _markLastTxNow();
      _onK10FollowBeacon();
      final mark = TrackPt(lat, lng, now);
      final prev = beaconMarks.isEmpty ? null : beaconMarks.last;
      if (prev == null ||
          haversine(prev.lat, prev.lng, lat, lng) * 1000 >= 5) {
        beaconMarks.add(mark);
        if (beaconMarks.length > maxBeaconMarks) {
          beaconMarks.removeRange(0, beaconMarks.length - maxBeaconMarks);
        }
      } else if (beaconMarks.isNotEmpty) {
        beaconMarks[beaconMarks.length - 1] = mark;
      }
      _setConnStatus(
        _usingTnc()
            ? ConnPhase.positionSentTnc
            : (_usingAudio()
                ? ConnPhase.positionSentAudio
                : ConnPhase.positionSent),
        arg: myCall,
      );
    } else {
      _setConnStatus(ConnPhase.demoBeacon);
    }
    beaconsSent++;
    _markBeaconAttempt(now, lat, lng);
    _onBumpAchievement?.call('sendCoord');
    final mySpeed = _mySpeed();
    _log(
      LogLevel.info,
      '信标',
      '已上报位置 网格 $myGrid'
          '${mySpeed != null && mySpeed > 0 ? ' ${mySpeed.toStringAsFixed(0)}km/h' : ''}'
          '${online ? ' · 已发送' : ' · 未连接，仅本地记录'}',
    );
    _notifyAll();
    _onUpdateNotification();
    return online
        ? BeaconSendResult(
            BeaconSendStatus.submitted,
            grid: grid,
            heartRate: heartRate,
          )
        : BeaconSendResult(BeaconSendStatus.recordedLocally, grid: grid);
  }

  void _markBeaconAttempt(DateTime at, double latitude, double longitude) {
    _lastBeacon = at;
    _lastBeaconLat = latitude;
    _lastBeaconLng = longitude;
    _turnDot.markSent();
  }

  void clearBeaconMarks() {
    beaconMarks.clear();
  }

  void addMileage(double dKm) {
    if (!dKm.isFinite || dKm <= 0) return;
    tripMileageKm += dKm;
    totalMileageKm += dKm;
    _saveMileageThrottled();
  }

  void _saveMileageThrottled() {
    final now = _clock.now();
    if (now.difference(_lastMileageSave).inSeconds < 20) return;
    _lastMileageSave = now;
    unawaited(_persistTotalMileage());
  }

  Future<void> _persistTotalMileage() async {
    try {
      await _prefs.ensureReady();
      await _prefs.setDouble('totalMileageKm', totalMileageKm);
    } catch (_) {}
  }

  void resetTripMileage() {
    tripMileageKm = 0;
  }

  static String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }

  String buildBeaconComment() => _beaconComment(beaconHeartRate);

  String _beaconComment(int? heartRate) {
    final ext = StringBuffer();
    final myCourse = _myCourse();
    final mySpeed = _mySpeed();
    String? cst;
    if (beaconIncludeSpeed &&
        beaconIncludeCourse &&
        myCourse != null &&
        mySpeed != null) {
      final crs = myCourse.round().clamp(0, 359).toString().padLeft(3, '0');
      final kt = (mySpeed * 0.539957)
          .round()
          .clamp(0, 999)
          .toString()
          .padLeft(3, '0');
      cst = '$crs/$kt';
    }
    if (hasPhg) {
      ext.write(AprsPhg.encode(
        watts: beaconPowerW ?? 0,
        heightFeet: beaconAntennaHeightFt ?? 0,
        gainDb: beaconGainDb ?? 0,
      ));
    } else if (cst != null) {
      ext.write(cst);
    }
    final alt = effectiveAltM;
    if (alt != null && alt >= 0) {
      final ft = (alt / 0.3048).round().clamp(0, 999999);
      ext.write('/A=${ft.toString().padLeft(6, '0')}');
    }

    final parts = <String>[];
    if (ext.isNotEmpty) parts.add(ext.toString());
    if (onAirOn && onAirFreq.isNotEmpty) {
      final token = onAirInfo.encode();
      if (token.isNotEmpty) {
        parts.add(onAirLegacyCompat
            ? '$token ${onAirInfo.encodeLegacy()}'
            : token);
      }
    }
    final batt = _battery();
    if (beaconIncludeBattery && batt >= 0) {
      parts.add('Bat:$batt%');
    }
    if (heartRate != null) {
      parts.add('HR=$heartRate');
    }
    if (beaconIncludeTripMileage) {
      parts.add('TRV:${_fmtMileageField(tripMileageKm)}');
    }
    if (beaconIncludeTotalMileage) {
      parts.add('ODO:${_fmtMileageField(totalMileageKm)}');
    }
    final steps = _stepsToday();
    if (beaconIncludeSteps && steps > 0) {
      parts.add('STEPS=$steps');
    }
    final sats = _mySats();
    if (beaconIncludeSats && (sats ?? 0) > 0) {
      parts.add('SAT=$sats');
    }
    if (beaconIncludePressure) {
      final pressure = _myPressure();
      if (pressure != null &&
          pressure.isFinite &&
          pressure >= 300 &&
          pressure <= 1100) {
        parts.add('BARO=${pressure.toStringAsFixed(1)}hPa');
      }
    }
    if (beaconIncludeDeskLoad) {
      final u = _desktopMetrics?.call();
      final cpu = u?.cpu;
      final mem = u?.mem;
      if (cpu != null && cpu >= 0) parts.add('CPU=$cpu%');
      if (mem != null && mem >= 0) parts.add('MEM=$mem%');
    }
    final comment = _myComment().trim();
    if (comment.isNotEmpty) {
      parts.add(comment);
    }
    final sat = _satQso();
    if (sat != null) parts.add(sat.encode());
    return parts.join(' ');
  }

  @override
  Set<String> get prefKeys => const {
        'beacon',
        'beaconAutoAsked',
        'beaconInterval',
        'beaconNetInterval',
        'smartBeaconOn',
        'smartTiers',
        'beaconIncludeSpeed',
        'beaconIncludeCourse',
        'beaconIncludeBattery',
        'beaconPowerW',
        'beaconAntennaHeightFt',
        'beaconGainDb',
        'beaconAltOverrideM',
        'beaconIncludeHr',
        'beaconBarDetailed',
        'networkSymbol',
        'beaconIncludeSteps',
        'beaconIncludeSats',
        'beaconIncludePressure',
        'beaconIncludeDeskLoad',
        'beaconAmbiguity',
        'beaconIncludeTripMileage',
        'beaconIncludeTotalMileage',
        'totalMileageKm',
        'beaconForceCoarse',
        'autoStartMode',
        'onAirOn',
        'onAirFreq',
        'onAirMode',
        'onAirExtra',
        'onAirLegacyCompat',
        'onAirTtlMinutes',
        'onAirMaxKm',
      };

  @override
  Future<void> load(PrefReader p) async {
    beaconEnabled = p.getBool('beacon') ?? beaconEnabled;
    beaconAutoAsked = p.getBool('beaconAutoAsked') ?? beaconAutoAsked;
    beaconInterval = p.getInt('beaconInterval') ?? beaconInterval;
    beaconNetInterval = p.getInt('beaconNetInterval') ?? beaconNetInterval;
    smartBeaconEnabled = p.getBool('smartBeaconOn') ?? smartBeaconEnabled;
    final smartJson = p.getString('smartTiers');
    if (smartJson != null && smartJson.isNotEmpty) {
      try {
        final list = jsonDecode(smartJson) as List;
        smartTiers
          ..clear()
          ..addAll(list
              .map((j) => SmartBeaconTier.fromJson(j as Map<String, dynamic>)));
      } catch (_) {}
    }
    _ensureSmartTiers();
    _normalizeSmartTiers();
    beaconIncludeSpeed =
        p.getBool('beaconIncludeSpeed') ?? beaconIncludeSpeed;
    beaconIncludeCourse =
        p.getBool('beaconIncludeCourse') ?? beaconIncludeCourse;
    beaconIncludeBattery =
        p.getBool('beaconIncludeBattery') ?? beaconIncludeBattery;
    beaconPowerW = p.getDouble('beaconPowerW');
    beaconAntennaHeightFt = p.getDouble('beaconAntennaHeightFt');
    beaconGainDb = p.getDouble('beaconGainDb');
    beaconAltOverrideM = p.getDouble('beaconAltOverrideM');
    beaconIncludeHr = p.getBool('beaconIncludeHr') ?? beaconIncludeHr;
    beaconBarDetailed = p.getBool('beaconBarDetailed') ?? beaconBarDetailed;
    networkSymbol = p.getString('networkSymbol') ?? networkSymbol;
    beaconIncludeSteps =
        p.getBool('beaconIncludeSteps') ?? beaconIncludeSteps;
    beaconIncludeSats = p.getBool('beaconIncludeSats') ?? beaconIncludeSats;
    beaconIncludePressure =
        p.getBool('beaconIncludePressure') ?? beaconIncludePressure;
    beaconIncludeDeskLoad =
        p.getBool('beaconIncludeDeskLoad') ?? beaconIncludeDeskLoad;
    beaconAmbiguity =
        (p.getInt('beaconAmbiguity') ?? beaconAmbiguity).clamp(0, 3);
    beaconIncludeTripMileage =
        p.getBool('beaconIncludeTripMileage') ?? beaconIncludeTripMileage;
    beaconIncludeTotalMileage =
        p.getBool('beaconIncludeTotalMileage') ?? beaconIncludeTotalMileage;
    totalMileageKm = p.getDouble('totalMileageKm') ?? totalMileageKm;
    beaconForceCoarse = p.getBool('beaconForceCoarse') ?? beaconForceCoarse;
    autoStartMode = (p.getInt('autoStartMode') ?? autoStartMode).clamp(0, 2);
    onAirOn = p.getBool('onAirOn') ?? onAirOn;
    onAirFreq = p.getString('onAirFreq') ?? onAirFreq;
    onAirMode = p.getString('onAirMode') ?? onAirMode;
    onAirExtra = p.getString('onAirExtra') ?? onAirExtra;
    onAirLegacyCompat = p.getBool('onAirLegacyCompat') ?? onAirLegacyCompat;
    onAirTtlMinutes = p.getInt('onAirTtlMinutes') ?? onAirTtlMinutes;
    onAirMaxKm = p.getInt('onAirMaxKm') ?? onAirMaxKm;
  }

  @override
  Future<void> save(PrefWriter w) async {
    await w.setBool('beacon', beaconEnabled);
    await w.setBool('beaconAutoAsked', beaconAutoAsked);
    await w.setInt('beaconInterval', beaconInterval);
    await w.setInt('beaconNetInterval', beaconNetInterval);
    _ensureSmartTiers();
    await w.setBool('smartBeaconOn', smartBeaconEnabled);
    await w.setString(
        'smartTiers',
        jsonEncode(smartTiers.map((t) => t.toJson()).toList()));
    await w.setBool('beaconIncludeSpeed', beaconIncludeSpeed);
    await w.setBool('beaconIncludeCourse', beaconIncludeCourse);
    await w.setBool('beaconIncludeBattery', beaconIncludeBattery);
    if (beaconPowerW != null) {
      await w.setDouble('beaconPowerW', beaconPowerW!);
    } else {
      await w.remove('beaconPowerW');
    }
    if (beaconAntennaHeightFt != null) {
      await w.setDouble('beaconAntennaHeightFt', beaconAntennaHeightFt!);
    } else {
      await w.remove('beaconAntennaHeightFt');
    }
    if (beaconGainDb != null) {
      await w.setDouble('beaconGainDb', beaconGainDb!);
    } else {
      await w.remove('beaconGainDb');
    }
    if (beaconAltOverrideM != null) {
      await w.setDouble('beaconAltOverrideM', beaconAltOverrideM!);
    } else {
      await w.remove('beaconAltOverrideM');
    }
    await w.setBool('beaconIncludeHr', beaconIncludeHr);
    await w.setBool('beaconBarDetailed', beaconBarDetailed);
    await w.setString('networkSymbol', networkSymbol);
    await w.setBool('beaconIncludeSteps', beaconIncludeSteps);
    await w.setBool('beaconIncludeSats', beaconIncludeSats);
    await w.setBool('beaconIncludePressure', beaconIncludePressure);
    await w.setBool('beaconIncludeDeskLoad', beaconIncludeDeskLoad);
    await w.setInt('beaconAmbiguity', beaconAmbiguity);
    await w.setBool('beaconIncludeTripMileage', beaconIncludeTripMileage);
    await w.setBool('beaconIncludeTotalMileage', beaconIncludeTotalMileage);
    await w.setDouble('totalMileageKm', totalMileageKm);
    await w.setBool('beaconForceCoarse', beaconForceCoarse);
    await w.setInt('autoStartMode', autoStartMode);
    await w.setBool('onAirOn', onAirOn);
    await w.setString('onAirFreq', onAirFreq);
    await w.setString('onAirMode', onAirMode);
    await w.setString('onAirExtra', onAirExtra);
    await w.setBool('onAirLegacyCompat', onAirLegacyCompat);
    await w.setInt('onAirTtlMinutes', onAirTtlMinutes);
    await w.setInt('onAirMaxKm', onAirMaxKm);
  }

  @override
  Future<void> resetToDefaults() async {
    beaconEnabled = true;
    beaconAutoAsked = false;
    beaconInterval = 60;
    beaconNetInterval = 300;
    smartBeaconEnabled = false;
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    beaconIncludeSpeed = true;
    beaconIncludeCourse = true;
    beaconIncludeBattery = true;
    beaconPowerW = null;
    beaconAntennaHeightFt = null;
    beaconGainDb = null;
    beaconAltOverrideM = null;
    beaconIncludeHr = true;
    beaconBarDetailed = true;
    networkSymbol = '';
    beaconIncludeSteps = false;
    beaconIncludeSats = false;
    beaconIncludePressure = false;
    beaconIncludeDeskLoad = false;
    beaconAmbiguity = 0;
    beaconIncludeTripMileage = false;
    beaconIncludeTotalMileage = false;
    totalMileageKm = 0;
    tripMileageKm = 0;
    beaconForceCoarse = false;
    autoStartMode = 0;
    onAirOn = false;
    onAirFreq = '';
    onAirMode = 'FM';
    onAirExtra = '';
    onAirLegacyCompat = true;
    onAirTtlMinutes = 30;
    onAirMaxKm = 0;
    beaconMarks.clear();
    _rescheduleAutoBeaconTimer();
  }
}
