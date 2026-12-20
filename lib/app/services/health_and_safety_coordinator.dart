import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/contracts/persistable_section.dart';
import '../../data/network/garmin_track_service.dart';
import '../../data/platform/ble_hr_service.dart';
import '../../data/platform/motion_service.dart';
import '../../data/platform/share_in_service.dart';
import '../../data/sources/preferences_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_zh.dart';
import '../../model/garmin.dart';
import '../../model/log_entry.dart';
import '../../model/station.dart';
import '../../model/track_log.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/repositories/hr_alarm_repository.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/sport_rank_repository.dart';
import '../../domain/health/steps_status.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

typedef ExternalFixIngestor = bool Function(
  double lat,
  double lng, {
  required String status,
  double? altM,
  double? speedKmh,
  double? courseDeg,
  double? prevLat,
  double? prevLng,
  int? hr,
  double accuracyM,
  int? satellites,
});

typedef SendMessageFn = String? Function(
  String to,
  String text, {
  String? sentAs,
  String? fromCall,
});

class HealthAndSafetyCoordinator
    with ChangeNotifier
    implements
        HealthRepository,
        HrAlarmRepository,
        SportRankRepository,
        PersistableSection {
  factory HealthAndSafetyCoordinator({
    BleHrService? bleHr,
    GarminTrackService? garmin,
    ShareInService? shareIn,
    MotionService? motion,
    PreferencesDao? prefs,
    LocationRepository? locationRepository,
    ExternalFixIngestor? ingestExternalFix,
    List<Station> Function()? stations,
    String Function()? myFullCall,
    bool Function()? myPositionReportable,
    bool Function()? myHasFix,
    double? Function()? myLat,
    double? Function()? myLng,
    bool Function()? isLocRunning,
    bool Function()? needMotion,
    bool Function()? shouldPollBattery,
    bool Function()? isPowerSave,
    Future<int> Function()? getBatteryLevel,
    Future<bool?> Function()? chargingNow,
    Future<void> Function(String title, String body)? showAlarmNotification,
    SendMessageFn? sendMessage,
    AppLocalizations Function()? l10n,
    void Function(LogLevel level, String source, String message)? log,
    VoidCallback? onPersist,
    VoidCallback? onChanged,
    bool Function()? getBeaconIncludeHr,
    void Function(bool)? setBeaconIncludeHr,
    bool Function()? getBeaconIncludeSteps,
    void Function(bool)? setBeaconIncludeSteps,
  }) =>
      HealthAndSafetyCoordinator._(
        bleHr ?? BleHrService.instance,
        garmin ?? GarminTrackService.instance,
        shareIn ?? ShareInService.instance,
        motion ?? MotionService.instance,
        prefs ?? PreferencesDao(),
        locationRepository,
        ingestExternalFix,
        stations,
        myFullCall,
        myPositionReportable,
        myHasFix,
        myLat,
        myLng,
        isLocRunning,
        needMotion,
        shouldPollBattery,
        isPowerSave,
        getBatteryLevel,
        chargingNow,
        showAlarmNotification,
        sendMessage,
        l10n,
        log,
        onPersist,
        onChanged,
        getBeaconIncludeHr,
        setBeaconIncludeHr,
        getBeaconIncludeSteps,
        setBeaconIncludeSteps,
      );

  HealthAndSafetyCoordinator._(
    this.bleHr,
    this.garmin,
    this._shareIn,
    this._motion,
    this._prefs,
    this._location,
    this._ingestExternalFix,
    this._stations,
    this._myFullCall,
    this._myPositionReportable,
    this._myHasFix,
    this._myLat,
    this._myLng,
    this._isLocRunning,
    this._needMotion,
    this._shouldPollBattery,
    this._isPowerSave,
    this._getBatteryLevel,
    this._chargingNow,
    this._showAlarmNotification,
    this._sendMessage,
    this._l10n,
    this._log,
    this._onPersist,
    this._onChanged,
    this._getBeaconIncludeHr,
    this._setBeaconIncludeHr,
    this._getBeaconIncludeSteps,
    this._setBeaconIncludeSteps,
  );

  static const String apalocToCall = 'APALOC';
  static final RegExp _stepsRe = RegExp(r'STEPS=(\d+)');
  static final RegExp _wsRe = RegExp(r'\s+');
  static const Duration _kHrAlarmCooldown = Duration(minutes: 3);

  @override
  final BleHrService bleHr;

  final GarminTrackService garmin;

  final ShareInService _shareIn;

  ShareInService get shareIn => _shareIn;

  @visibleForTesting
  void debugOnSharedIncoming(String text) => _onSharedIncoming(text);
  final MotionService _motion;
  final PreferencesDao _prefs;
  final LocationRepository? _location;
  final ExternalFixIngestor? _ingestExternalFix;
  final List<Station> Function()? _stations;
  final String Function()? _myFullCall;
  final bool Function()? _myPositionReportable;
  final bool Function()? _myHasFix;
  final double? Function()? _myLat;
  final double? Function()? _myLng;
  final bool Function()? _isLocRunning;
  final bool Function()? _needMotion;
  final bool Function()? _shouldPollBattery;
  final bool Function()? _isPowerSave;
  final Future<int> Function()? _getBatteryLevel;
  final Future<bool?> Function()? _chargingNow;
  final Future<void> Function(String title, String body)?
      _showAlarmNotification;
  final SendMessageFn? _sendMessage;
  final AppLocalizations Function()? _l10n;
  final void Function(LogLevel level, String source, String message)? _log;
  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;
  final bool Function()? _getBeaconIncludeHr;
  final void Function(bool)? _setBeaconIncludeHr;
  final bool Function()? _getBeaconIncludeSteps;
  final void Function(bool)? _setBeaconIncludeSteps;

  StreamSubscription<GarminPoint>? _garminPointSub;
  StreamSubscription<String>? _shareInSub;
  Timer? _crashTimer;
  Timer? _batteryTimer;

  final StreamController<int> _lowBatteryController =
      StreamController<int>.broadcast(sync: true);

  Stream<int> get lowBatteryEvents => _lowBatteryController.stream;

  bool _started = false;
  bool _disposed = false;

  @override
  String bleHrId = '';

  @override
  String bleHrName = '';

  bool _beaconIncludeHrFallback = true;

  @override
  bool get beaconIncludeHr =>
      _getBeaconIncludeHr?.call() ?? _beaconIncludeHrFallback;

  @override
  int? myHr;

  DateTime? myHrAt;

  GarminPoint? _lastGarminPoint;

  @override
  String garminUrl = '';

  @override
  bool garminOn = false;

  @override
  bool get garminFresh => garmin.fresh;

  @override
  bool get garminServiceOn => garmin.on;

  @override
  int get garminForwarded => garmin.forwarded;

  @override
  DateTime? get garminLastFetchAt => garmin.lastFetchAt;

  @override
  String get garminLastError => garmin.lastError;

  @override
  void Function(String url)? onGarminShared;

  @override
  void Function()? onGarminShareNoLink;

  String? _shareNotice;
  bool _shareNoticeNoLink = false;

  bool _beaconIncludeStepsFallback = false;

  @override
  bool get beaconIncludeSteps =>
      _getBeaconIncludeSteps?.call() ?? _beaconIncludeStepsFallback;

  @override
  int stepsToday = 0;

  int _stepsCarry = 0;
  int _stepsBaseline = -1;
  String _stepsDayKey = '';

  @override
  int stepsRaw = -1;

  @override
  bool hasStepSensor = false;

  bool _stepsPermission = false;

  @override
  bool crashDetectEnabled = true;

  @override
  String? crashAlarm;

  @override
  String crashSensitivity = 'standard';

  @override
  String crashAlarmKind = 'crash';

  @override
  int crashAlarmSeq = 0;

  @override
  bool impactPending = false;

  @override
  bool hasCrashSensor = false;

  int _crashSeqSeen = 0;
  bool _crashSeqInited = false;

  @override
  bool hrAlarmEnabled = true;

  @override
  int hrAlarmHigh = 150;

  @override
  int hrAlarmLow = 40;

  @override
  String emergencyTel = '120';

  @override
  int? hrAlarm;

  @override
  int hrAlarmSeq = 0;

  DateTime _lastHrAlarm = DateTime.fromMillisecondsSinceEpoch(0);

  int _battery = -1;
  bool? _charging;
  int _lowBatteryWarned = -1;
  DateTime? _batteryAt;
  bool lowBatteryAsk = true;

  int get battery => _battery;
  DateTime? get batteryAt => _batteryAt;
  bool? get charging => _charging;

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _garminPointSub = garmin.points.listen(_onGarminPoint);
    garmin.addListener(_onGarminChanged);
    _shareInSub = _shareIn.sharedTexts.listen(_onSharedIncoming);
    bleHr.addListener(_onBleHrChanged);
    unawaited(_shareIn.ensureInit());
    _syncCrashTimer();
    _batteryTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(refreshBattery()),
    );
  }

  @override
  void Function(int level)? _onLowBatteryLegacy;
  StreamSubscription<int>? _lowBatteryLegacySub;

  void Function(int level)? get onLowBattery => _onLowBatteryLegacy;

  set onLowBattery(void Function(int level)? f) {
    _onLowBatteryLegacy = f;
    _lowBatteryLegacySub?.cancel();
    _lowBatteryLegacySub = f == null ? null : lowBatteryEvents.listen(f);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _started = false;
    _crashTimer?.cancel();
    _crashTimer = null;
    _batteryTimer?.cancel();
    _batteryTimer = null;
    unawaited(_garminPointSub?.cancel());
    _garminPointSub = null;
    unawaited(_shareInSub?.cancel());
    _shareInSub = null;
    garmin.removeListener(_onGarminChanged);
    bleHr.removeListener(_onBleHrChanged);
    onGarminShared = null;
    onGarminShareNoLink = null;
    onLowBattery = null;
    unawaited(_lowBatteryController.close());
    super.dispose();
  }

  void _emitChanged({bool persist = true}) {
    if (persist) _onPersist?.call();
    if (!_disposed) {
      notifyListeners();
      _onChanged?.call();
    }
  }

  @override
  List<Station> get stations => _stations?.call() ?? const [];

  @override
  String get myFullCall => _myFullCall?.call() ?? '';

  @override
  bool get myPositionReportable =>
      _myPositionReportable?.call() ?? _location?.myPositionReportable ?? false;

  bool get _hasFix => _myHasFix?.call() ?? _location?.myHasFix ?? false;

  @override
  double? get myLat => _myLat?.call() ?? _location?.myLat;

  @override
  double? get myLng => _myLng?.call() ?? _location?.myLng;

  bool get _locRunning =>
      _isLocRunning?.call() ?? _location?.loc.running ?? false;

  @override
  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    _emitChanged();
  }

  @override
  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    bleHr.forget();
    _emitChanged();
  }

  @override
  void setBeaconIncludeHr(bool v) {
    final setter = _setBeaconIncludeHr;
    if (setter != null) {
      setter(v);
    } else {
      _beaconIncludeHrFallback = v;
    }
    _emitChanged();
  }

  void _onBleHrChanged() {
    if (_disposed) return;
    final b = bleHr.bpm;
    if (b != null && b > 0) {
      myHr = b;
      myHrAt = DateTime.now();
    } else if (!bleHr.connected && !(garmin.on && garmin.fresh)) {
      myHr = null;
    }
    checkHrAlarm();
    checkCrash();
    _emitChanged(persist: false);
  }

  void recordExternalHr(int? hr) {
    if (hr != null && hr > 0) {
      myHr = hr;
      myHrAt = DateTime.now();
      checkHrAlarm();
      _emitChanged(persist: false);
    }
  }

  @override
  ({String? url, bool noLink})? consumeShareNotice() {
    if (_shareNotice == null && !_shareNoticeNoLink) return null;
    final r = (url: _shareNotice, noLink: _shareNoticeNoLink);
    _shareNotice = null;
    _shareNoticeNoLink = false;
    return r;
  }

  void _deliverShareNotice({String? url, bool noLink = false}) {
    if (noLink) {
      final cb = onGarminShareNoLink;
      if (cb != null) {
        cb();
        return;
      }
      _shareNoticeNoLink = true;
      return;
    }
    final cbu = onGarminShared;
    if (cbu != null) {
      cbu(url ?? '');
      return;
    }
    _shareNotice = url;
  }

  void _onGarminPoint(GarminPoint p) {
    if (_disposed) return;
    final prev = _lastGarminPoint;
    _lastGarminPoint = p;
    final ingest = _ingestExternalFix ?? _location?.ingestExternalFix;
    final first = ingest?.call(
          p.lat,
          p.lng,
          status: '佳明 LiveTrack',
          altM: p.altM,
          speedKmh: p.speedMps == null ? null : p.speedMps! * 3.6,
          prevLat: prev?.lat,
          prevLng: prev?.lng,
          hr: p.hr,
          accuracyM: 0,
        ) ??
        false;
    if (first) {
      _log?.call(
        LogLevel.info,
        '佳明',
        'LiveTrack 首个点 ${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}',
      );
    }
  }

  void _onGarminChanged() {
    if (_disposed) return;
    _emitChanged(persist: false);
  }

  void _onSharedIncoming(String text) {
    if (_disposed) return;
    final url = extractLiveTrackUrl(text);
    if (url == null) {
      final brief = text.replaceAll(_wsRe, ' ').trim();
      _log?.call(
        LogLevel.warn,
        '佳明',
        '分享内容里没有找到 LiveTrack 链接（前 120 字）：'
            '${brief.length > 120 ? '${brief.substring(0, 120)}…' : brief}',
      );
      _deliverShareNotice(noLink: true);
      _emitChanged(persist: false);
      return;
    }
    garminUrl = url;
    _log?.call(LogLevel.info, '佳明', '收到分享的 LiveTrack 链接，开始追踪');
    unawaited(garmin.start(url));
    garminOn = true;
    _deliverShareNotice(url: url);
    _emitChanged();
  }

  @override
  Future<bool> setGarminOn(bool v) async {
    if (!v) {
      garmin.stop();
      garminOn = false;
      _emitChanged();
      return true;
    }
    final url = extractLiveTrackUrl(garminUrl);
    if (url == null) return false;
    final ok = await garmin.start(url);
    garminOn = ok;
    if (ok) garminUrl = url;
    _emitChanged();
    return ok;
  }

  @override
  StepsStatus get stepsStatus {
    if (!hasStepSensor) return StepsStatus.unsupported;
    if (!_stepsPermission) return StepsStatus.needPermission;
    if (stepsRaw < 0) return StepsStatus.waiting;
    return StepsStatus.ok;
  }

  @override
  void setBeaconIncludeSteps(bool v) {
    final setter = _setBeaconIncludeSteps;
    if (setter != null) {
      setter(v);
    } else {
      _beaconIncludeStepsFallback = v;
    }
    _emitChanged();
  }

  @override
  Future<bool> requestStepsPermission() async {
    final ok = await _motion.requestActivityPermission();
    if (ok) {
      await _motion.refresh();
      syncSteps();
    }
    _emitChanged(persist: false);
    return ok;
  }

  void syncSteps() {
    final smp = _motion.sample;
    hasStepSensor = smp.hasSteps;
    _stepsPermission = smp.stepsPermission;
    final raw = smp.steps;
    if (raw < 0) {
      stepsRaw = -1;
      return;
    }
    stepsRaw = raw;
    final today = trackDayKey(DateTime.now());
    if (_stepsDayKey != today) {
      _stepsDayKey = today;
      _stepsBaseline = raw;
      _stepsCarry = 0;
      stepsToday = 0;
      _persistSteps();
      return;
    }
    if (_stepsBaseline < 0 || raw < _stepsBaseline) {
      if (_stepsBaseline >= 0) _stepsCarry = stepsToday;
      _stepsBaseline = raw;
      _persistSteps();
    }
    var delta = raw - _stepsBaseline;
    if (delta < 0) delta = 0;
    final v = _stepsCarry + delta;
    if (v != stepsToday) {
      stepsToday = v;
      _persistSteps();
      _emitChanged(persist: false);
    }
  }

  void _persistSteps() {
    unawaited(_persistStepsNow());
  }

  Future<void> _persistStepsNow() async {
    try {
      await _prefs.ensureReady();
      await _prefs.setInt('stepsToday', stepsToday);
      await _prefs.setInt('stepsBaseline', _stepsBaseline);
      await _prefs.setString('stepsDayKey', _stepsDayKey);
      await _prefs.setInt('stepsCarry', _stepsCarry);
    } catch (_) {}
  }

  @override
  List<(Station, int)> sportRank({int limit = 50}) {
    final now = DateTime.now();
    final out = <(Station, int)>[];
    for (final s in stations) {
      if (s.toCall != apalocToCall) continue;
      if (!_heardToday(s.lastHeard, now)) continue;
      final m = _stepsRe.firstMatch(s.comment ?? '');
      if (m == null) continue;
      final n = int.tryParse(m.group(1)!) ?? 0;
      if (n <= 0) continue;
      out.add((s, n));
    }
    out.sort((a, b) => b.$2.compareTo(a.$2));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  static bool _heardToday(DateTime t, DateTime now) =>
      t.year == now.year && t.month == now.month && t.day == now.day;

  void _syncCrashTimer() {
    if (_started && !_disposed && crashDetectEnabled) {
      _crashTimer ??= Timer.periodic(
        const Duration(seconds: 2),
        (_) => _pollCrash(),
      );
    } else {
      _crashTimer?.cancel();
      _crashTimer = null;
    }
  }

  void _pollCrash() {
    if (_disposed || !crashDetectEnabled) return;
    if (!_motion.running) {
      unawaited(_motion.start(motion: _needMotion?.call() ?? true));
    }
    unawaited(_motion.refresh().then((_) {
      if (!_disposed) checkCrash();
    }));
  }

  @override
  void setCrashDetectEnabled(bool v) {
    crashDetectEnabled = v;
    if (!v) clearCrashAlarm();
    if (_locRunning) {
      unawaited(_motion.start(motion: _needMotion?.call() ?? v));
    }
    _syncCrashTimer();
    _emitChanged();
  }

  @override
  void setCrashSensitivity(String v) {
    if (v != 'gentle' && v != 'standard' && v != 'firm') v = 'standard';
    if (v == crashSensitivity) return;
    crashSensitivity = v;
    unawaited(_motion.setSensitivity(v));
    _emitChanged();
  }

  @override
  void clearCrashAlarm() {
    if (crashAlarm == null) return;
    crashAlarm = null;
    _emitChanged(persist: false);
  }

  void checkCrash() {
    final smp = _motion.sample;
    hasCrashSensor = smp.hasCrashSensor;
    impactPending = smp.impactPending;
    if (!_crashSeqInited) {
      _crashSeqInited = true;
      _crashSeqSeen = smp.crashSeq;
      unawaited(_motion.setSensitivity(crashSensitivity));
      return;
    }
    if (smp.crashSeq == _crashSeqSeen) return;
    _crashSeqSeen = smp.crashSeq;
    if (!crashDetectEnabled) return;
    crashAlarm = 'crash';
    crashAlarmKind = smp.crashKind.isEmpty ? 'crash' : smp.crashKind;
    crashAlarmSeq++;
    _log?.call(
      LogLevel.warn,
      '生命守护',
      crashAlarmKind == 'fall' ? '检测到疑似摔倒（自由落体后静止）' : '检测到疑似碰撞（冲击后持续静止）',
    );
    _notifyStrongAlarm();
    _emitChanged(persist: false);
  }

  @override
  void setEmergencyTel(String v) {
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    _emitChanged();
  }

  @override
  void setHrAlarmEnabled(bool v) {
    hrAlarmEnabled = v;
    if (!v) clearHrAlarm();
    _emitChanged();
  }

  @override
  void setHrAlarmThresholds({int? high, int? low}) {
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    _emitChanged();
  }

  @override
  void clearHrAlarm() {
    if (hrAlarm == null) return;
    hrAlarm = null;
    _emitChanged(persist: false);
  }

  void checkHrAlarm() {
    if (!hrAlarmEnabled) return;
    final b = myHr;
    if (b == null || b <= 0) return;
    final bool bad = b >= hrAlarmHigh || b <= hrAlarmLow;
    if (!bad) {
      if (hrAlarm != null) {
        hrAlarm = null;
        _emitChanged(persist: false);
      }
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastHrAlarm) < _kHrAlarmCooldown) return;
    _lastHrAlarm = now;
    hrAlarm = b;
    hrAlarmSeq++;
    _log?.call(
      LogLevel.warn,
      '心率',
      '心率异常：$b bpm（阈值 $hrAlarmLow~$hrAlarmHigh）',
    );
    _notifyStrongAlarm();
    _emitChanged(persist: false);
  }

  void _notifyStrongAlarm() {
    final l = _l10n?.call() ?? AppLocalizationsZh();
    final crash = crashAlarm != null && hrAlarm == null;
    final title = crash
        ? (crashAlarmKind == 'fall' ? l.crashFallAlarmTitle : l.crashAlarmTitle)
        : l.hrAlarmTitle;
    final body = crash ? l.crashAlarmBody : l.hrAlarmNotif('${hrAlarm ?? 0}');
    final show = _showAlarmNotification ?? _location?.loc.showAlarmNotification;
    if (show != null) {
      unawaited(show(title, body));
    }
  }

  @override
  List<Station> nearbyStations(double radiusKm, {int limit = 5}) {
    if (!_hasFix || myLat == null || myLng == null) return const [];
    final lat = myLat!;
    final lng = myLng!;
    final call = myFullCall;
    final out = <Station>[];
    for (final s in stations) {
      if (s.call == call) continue;
      if (s.distKm(lat, lng) <= radiusKm) out.add(s);
    }
    out.sort((a, b) => a.distKm(lat, lng).compareTo(b.distKm(lat, lng)));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      _sendMessage?.call(to, text, sentAs: sentAs, fromCall: fromCall);

  void setLowBatteryAsk(bool v) {
    if (lowBatteryAsk == v) return;
    lowBatteryAsk = v;
    if (v) _lowBatteryWarned = -1;
    _emitChanged();
  }

  void onPowerSaveChanged(bool v) {
    if (v) _lowBatteryWarned = -1;
  }

  void debugBattery(int level, {bool? charging}) {
    _battery = level;
    _charging = charging;
    _checkLowBattery();
  }

  Future<void> refreshBattery({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _batteryAt != null &&
        now.difference(_batteryAt!).inSeconds < 30) {
      return;
    }
    _batteryAt = now;
    if (_shouldPollBattery != null && !_shouldPollBattery()) {
      return;
    }
    try {
      final getLevel = _getBatteryLevel ?? _location?.loc.getBatteryLevel;
      if (getLevel != null) {
        final v = await getLevel();
        if (v >= 0) _battery = v;
      }
      final getCharging = _chargingNow ?? _location?.loc.chargingNow;
      if (getCharging != null) {
        final ch = await getCharging();
        if (ch != null) _charging = ch;
      }
      _checkLowBattery();
    } catch (_) {}
  }

  void _checkLowBattery() {
    if (!lowBatteryAsk) return;
    final level = _battery;
    if (level < 0) return;
    if (_charging == true || (_isPowerSave?.call() ?? false) || level > 25) {
      _lowBatteryWarned = -1;
      return;
    }
    if (level > 20) return;
    final band = level <= 5 ? 5 : (level <= 10 ? 10 : 20);
    if (_lowBatteryWarned != -1 && band >= _lowBatteryWarned) return;
    _lowBatteryWarned = band;
    if (!_lowBatteryController.isClosed) {
      _lowBatteryController.add(level);
    }
  }

  @override
  Set<String> get prefKeys => const {
        'hrAlarmEnabled',
        'hrAlarmHigh',
        'hrAlarmLow',
        'crashDetectEnabled',
        'crashSensitivity',
        'emergencyTel',
        'stepsBaseline',
        'stepsDayKey',
        'stepsCarry',
        'stepsToday',
        'bleHrId',
        'bleHrName',
        'garminUrl',
        'lowBatteryAsk',
      };

  @override
  Future<void> load(PrefReader prefs) async {
    hrAlarmEnabled = prefs.getBool('hrAlarmEnabled') ?? hrAlarmEnabled;
    hrAlarmHigh = prefs.getInt('hrAlarmHigh') ?? hrAlarmHigh;
    hrAlarmLow = prefs.getInt('hrAlarmLow') ?? hrAlarmLow;
    crashDetectEnabled =
        prefs.getBool('crashDetectEnabled') ?? crashDetectEnabled;
    crashSensitivity = prefs.getString('crashSensitivity') ?? crashSensitivity;
    emergencyTel = prefs.getString('emergencyTel') ?? emergencyTel;
    _stepsBaseline = prefs.getInt('stepsBaseline') ?? _stepsBaseline;
    _stepsDayKey = prefs.getString('stepsDayKey') ?? _stepsDayKey;
    _stepsCarry = prefs.getInt('stepsCarry') ?? _stepsCarry;
    final savedToday = prefs.getInt('stepsToday');
    if (savedToday != null) stepsToday = savedToday;
    bleHrId = prefs.getString('bleHrId') ?? bleHrId;
    bleHrName = prefs.getString('bleHrName') ?? bleHrName;
    if (bleHrId.isNotEmpty) {
      bleHr.deviceId = bleHrId;
      bleHr.deviceName = bleHrName;
    }
    garminUrl = prefs.getString('garminUrl') ?? garminUrl;
    garminOn = false;
    lowBatteryAsk = prefs.getBool('lowBatteryAsk') ?? lowBatteryAsk;
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('hrAlarmEnabled', hrAlarmEnabled);
    await writer.setInt('hrAlarmHigh', hrAlarmHigh);
    await writer.setInt('hrAlarmLow', hrAlarmLow);
    await writer.setBool('crashDetectEnabled', crashDetectEnabled);
    await writer.setString('crashSensitivity', crashSensitivity);
    await writer.setString('emergencyTel', emergencyTel);
    await writer.setInt('stepsBaseline', _stepsBaseline);
    await writer.setString('stepsDayKey', _stepsDayKey);
    await writer.setInt('stepsCarry', _stepsCarry);
    await writer.setInt('stepsToday', stepsToday);
    await writer.setString('bleHrId', bleHrId);
    await writer.setString('bleHrName', bleHrName);
    await writer.setString('garminUrl', garminUrl);
    await writer.setBool('lowBatteryAsk', lowBatteryAsk);
  }

  @override
  Future<void> resetToDefaults() async {
    hrAlarmEnabled = true;
    hrAlarmHigh = 150;
    hrAlarmLow = 40;
    crashDetectEnabled = true;
    crashSensitivity = 'standard';
    emergencyTel = '120';
    _stepsBaseline = -1;
    _stepsDayKey = '';
    _stepsCarry = 0;
    stepsToday = 0;
    bleHrId = '';
    bleHrName = '';
    bleHr.deviceId = '';
    bleHr.deviceName = '';
    garminUrl = '';
    if (garminOn || garmin.on) {
      garmin.stop();
    }
    garminOn = false;
    lowBatteryAsk = true;
    _lowBatteryWarned = -1;
    myHr = null;
    myHrAt = null;
    hrAlarm = null;
    crashAlarm = null;
    _emitChanged(persist: false);
  }
}
