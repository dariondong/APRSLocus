import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show ChangeNotifier, defaultTargetPlatform, kIsWeb, TargetPlatform;

import '../../domain/position/gps_debug_log.dart';
import '../../domain/position/location_host.dart';
import '../../domain/position/position_source_now.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/services/clock.dart';
import '../../model/garmin.dart';
import '../../model/log_entry.dart';
import '../../model/motion_sample.dart';
import '../../model/track_point.dart';
import '../../utils/geo.dart';
import '../../utils/gps_adaptive.dart';
import '../../utils/pos_quality.dart';
import '../../domain/contracts/persistable_section.dart';
import '../platform/location_service.dart';
import '../platform/motion_service.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class LocationRepositoryImpl extends ChangeNotifier
    implements LocationRepository, TimerService, PersistableSection {
  LocationRepositoryImpl({
    required LocationHost host,
    LocService? loc,
    Clock? clock,
    TimerFactory? timers,
  }) : _host = host,
       _loc = loc ?? LocService(),
       _clock = clock ?? const SystemClock(),
       _timers = timers ?? const SystemTimerFactory() {
    _loc.onFix = _onFix;
    _loc.onStatus = _onStatus;
  }

  final Clock _clock;
  final TimerFactory _timers;
  TimerHandle? _phoneGpsTimer;
  bool _timersActive = false;

  void _cancelPhoneGpsTimer() {
    _phoneGpsTimer?.cancel();
    _phoneGpsTimer = null;
  }

  void _armPhoneGpsTimer() {
    _cancelPhoneGpsTimer();
    if (!_timersActive) return;
    _phoneGpsTimer = _timers.periodic(const Duration(seconds: 1), () {
      if (!_timersActive || _host.isDisposed) return;
      syncPhoneGps();
    });
  }

  @override
  void startTimers() {
    _timersActive = true;
    _armPhoneGpsTimer();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelPhoneGpsTimer();
  }

  @override
  void resumeTimers() {
    _timersActive = true;
    _armPhoneGpsTimer();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelPhoneGpsTimer();
  }

  @override
  void dispose() {
    _disposed = true;
    disposeTimers();
    super.dispose();
  }

  static const int powerSaveGpsSec = 30;
  static const List<int> gpsSampleChoices = <int>[1, 2, 3, 5, 10, 30];
  static const int maxTrackPts = 300;
  static const int _kCoarseHoldSec = 300;
  static const double _kCoarseJumpKm = 3.0;
  static const double _kCoarseAccuracyFloorM = 300.0;
  static const double _kFixJumpKm = 30.0;
  static const int _kFixJumpWindowSec = 600;
  static const double _kFixConfirmKm = 1.0;
  static const int _kFixConfirmNeed = 3;
  static const double _kTurnMinSpeedKmh = 5;

  final LocationHost _host;
  final LocService _loc;
  bool _disposed = false;
  bool _myHasFix = false;
  bool _pendingSavedPos = false;
  double? _myLat, _myLng, _myAlt, _mySpeed, _myCourse;
  String _locStatus = '未定位';
  double _myAccuracy = 0;
  int? _mySats;
  bool _myFixCoarse = false;
  DateTime? _myFixAt;
  bool _useSimLocation = false;
  String _locationMode = 'gps_network';
  int _gpsIntervalSec = 1;
  bool _gpsAdaptive = true;
  bool _extGpsStandby = true;
  bool _phoneGpsPaused = false;
  DateTime? _phoneGpsResumeAt;
  final List<TrackPt> _myTrack = [];
  final GpsAdaptiveSampling _gpsAdaptiveSampler = GpsAdaptiveSampling();
  final SelfFixFilter _selfFilter = SelfFixFilter();
  bool _hadLiveFix = false;
  bool _motionLease = false;
  double? _lastFixLat, _lastFixLng;
  DateTime? _lastFixTime;
  double? _pendingFixLat;
  double? _pendingFixLng;
  int _pendingFixCount = 0;
  int _serviceUpRetry = 0;

  @override
  LocService get loc => _loc;

  @override
  bool get locRunning => _loc.running;

  @override
  Future<String> notifDiag({
    String liveText = '',
    bool dartRunning = false,
    String dartStatus = '',
  }) => _loc.notifDiag(
    liveText: liveText,
    dartRunning: dartRunning,
    dartStatus: dartStatus,
  );

  @override
  bool get myHasFix => _myHasFix;

  @override
  bool get myPositionReportable => _myHasFix && !_pendingSavedPos;

  @override
  double? get myLat => _myLat;

  @override
  double? get myLng => _myLng;

  @override
  double? get myAlt => _myAlt;

  @override
  double? get mySpeed => _mySpeed;

  @override
  double? get myCourse => _myCourse;

  @override
  bool get myFixCoarse => _myFixCoarse;

  @override
  double get myAccuracy => _myAccuracy;

  @override
  int? get mySats => _mySats;

  @override
  DateTime? get myFixAt => _myFixAt;

  @override
  String get locStatus => _locStatus;

  @override
  String get myGrid => _myHasFix ? maidenhead(_myLat!, _myLng!) : '--';

  @override
  String get myPosStr => _myHasFix
      ? '${_myLat!.toStringAsFixed(4)}, ${_myLng!.toStringAsFixed(4)}'
      : '--';

  @override
  bool get useSimLocation => _useSimLocation;

  @override
  String get locationMode => _locationMode;

  @override
  int get gpsIntervalSec => _gpsIntervalSec;

  @override
  bool get gpsAdaptive => _gpsAdaptive;

  @override
  bool get extGpsStandby => _extGpsStandby;

  @override
  int get effectiveGpsIntervalSec =>
      _host.powerSave && _gpsIntervalSec < powerSaveGpsSec
      ? powerSaveGpsSec
      : _gpsIntervalSec;

  @override
  bool get externalFixFresh =>
      nmeaGpsSupplying || (_host.garminOn && _host.garminFresh);

  @override
  bool get nmeaGpsSupplying => _host.nmeaGpsFresh;

  @override
  PositionSourceNow get positionSourceNow {
    if (_useSimLocation) return PositionSourceNow.sim;
    if (_host.nmeaGpsFresh) return PositionSourceNow.spp;
    if (_host.garminOn && _host.garminFresh) return PositionSourceNow.garmin;
    if (_myHasFix || _loc.running) return PositionSourceNow.phone;
    return PositionSourceNow.none;
  }

  @override
  List<TrackPt> get myTrack => _myTrack;

  void _notify() {
    if (_disposed || _host.isDisposed) return;
    notifyListeners();
    _host.locationNotify();
  }

  void _notifyCoalesced() {
    if (_disposed || _host.isDisposed) return;
    _host.locationNotify(coalesced: true);
  }

  void _persistAndNotify() {
    _host.locationPersist();
    _notify();
  }

  void _gpsDbg(
    String message, {
    bool raw = false,
    bool accepted = false,
    bool ignored = false,
    bool track = false,
  }) {
    if (!_host.gpsDebug) return;
    GpsDebugLog.instance.add(
      message,
      raw: raw,
      accepted: accepted,
      ignored: ignored,
      track: track,
    );
  }

  void _onStatus(String s) {
    if (_disposed || _host.isDisposed) return;
    _locStatus = s;
    _gpsDbg('状态：$s');
    _notify();
  }

  @override
  void onLocationStatus(String s) => _onStatus(s);

  void _holdMotion() {
    if (_motionLease) return;
    _motionLease = true;
    unawaited(MotionService.instance.acquire(motion: _host.needMotion));
  }

  void _releaseMotion() {
    if (!_motionLease) return;
    _motionLease = false;
    unawaited(MotionService.instance.release());
  }

  void _resetSelfFix() {
    _selfFilter.reset();
    _hadLiveFix = false;
    _lastFixLat = null;
    _lastFixLng = null;
    _lastFixTime = null;
    _pendingFixLat = null;
    _pendingFixLng = null;
    _pendingFixCount = 0;
    _myAccuracy = 0;
    _myFixCoarse = false;
    _mySats = null;
    _pendingSavedPos = true;
  }

  @override
  set myHasFix(bool v) => _myHasFix = v;

  @override
  set myLat(double? v) => _myLat = v;

  @override
  set myLng(double? v) => _myLng = v;

  @override
  set myAlt(double? v) => _myAlt = v;

  @override
  set mySpeed(double? v) => _mySpeed = v;

  @override
  set myCourse(double? v) => _myCourse = v;

  @override
  set myFixCoarse(bool v) => _myFixCoarse = v;

  @override
  set myAccuracy(double v) => _myAccuracy = v;

  @override
  set mySats(int? v) => _mySats = v;

  @override
  set myFixAt(DateTime? v) => _myFixAt = v;

  @override
  set locStatus(String v) => _locStatus = v;

  @override
  void resetSelfFix() => _resetSelfFix();

  @override
  void debugSetFreshFix() => _pendingSavedPos = false;

  @override
  void debugSetSavedPosPending() => _pendingSavedPos = true;

  @override
  void setMyPosition(double lat, double lng, {double? alt}) {
    _myLat = lat;
    _myLng = lng;
    _myAlt = alt;
    _myHasFix = true;
    _myFixAt = DateTime.now();
    _useSimLocation = true;
    if (_loc.running) _loc.stop();
    unawaited(startTracking());
    _resetSelfFix();
    _pendingSavedPos = false;
    _locStatus = '模拟位置';
    _host.locationFilterPosition(lat, lng);
    _persistAndNotify();
  }

  @override
  void setUseSimLocation(bool v) {
    _useSimLocation = v;
    if (v) {
      _releaseMotion();
      if (_host.crashDetectEnabled) {
        unawaited(MotionService.instance.start(motion: true));
      }
      unawaited(startTracking());
      if (_myLat == null || _myLng == null) {
        setMyPosition(39.9042, 116.4074);
      } else {
        _myHasFix = true;
        _pendingSavedPos = false;
        _locStatus = '模拟位置';
        _host.locationFilterPosition(_myLat!, _myLng!);
      }
    } else {
      _locStatus = '未定位';
      startTracking();
    }
    _persistAndNotify();
  }

  @override
  void setLocationMode(String v) {
    if (v != 'gps' && v != 'gps_network' && v != 'network') return;
    _locationMode = v;
    _loc.setMode(v);
    _persistAndNotify();
  }

  @override
  void setGpsIntervalSec(int v) {
    if (!gpsSampleChoices.contains(v)) return;
    _gpsIntervalSec = v;
    _gpsAdaptiveSampler.reset();
    unawaited(_loc.setSampling(effectiveGpsIntervalSec * 1000));
    _persistAndNotify();
  }

  @override
  void setGpsAdaptive(bool v) {
    if (_gpsAdaptive == v) return;
    _gpsAdaptive = v;
    _gpsAdaptiveSampler.reset();
    unawaited(_loc.setSampling(effectiveGpsIntervalSec * 1000));
    _persistAndNotify();
  }

  @override
  void setExtGpsStandby(bool v) {
    _extGpsStandby = v;
    _persistAndNotify();
  }

  @override
  void onPowerSaveChanged() {
    _gpsAdaptiveSampler.reset();
    unawaited(_loc.setSampling(effectiveGpsIntervalSec * 1000));
  }

  void _adaptGpsSampling({
    required double lat,
    required double lng,
    required double speed,
    required double accuracy,
  }) {
    if (!_gpsAdaptive || _host.powerSave || _locationMode == 'network') return;
    if (nmeaGpsSupplying || (_host.garminOn && _host.garminFresh)) return;
    final ms = _gpsAdaptiveSampler.update(
      at: DateTime.now(),
      lat: lat,
      lng: lng,
      speedMps: speed.isFinite && speed >= 0 ? speed : null,
      accuracyM: accuracy > 0 ? accuracy : null,
      userSec: _gpsIntervalSec,
    );
    if (ms != null) unawaited(_loc.setSampling(ms));
  }

  @override
  void syncPhoneGps() {
    if (_useSimLocation) return;
    final ext = externalFixFresh;
    if (_extGpsStandby && ext && !_phoneGpsPaused) {
      _phoneGpsPaused = true;
      _phoneGpsResumeAt = null;
      unawaited(_loc.pauseForExternal());
      _locStatus = '外置 GPS 供位 · 手机 GPS 已待机';
      _host.locationLog(
        LogLevel.info,
        '定位',
        '外置 GPS（${nmeaGpsSupplying ? '外接模块' : '佳明'}）接管，手机 GPS 已待机',
      );
      _notify();
      return;
    }
    if (_phoneGpsPaused && (!ext || !_extGpsStandby)) {
      final due = _phoneGpsResumeAt;
      if (due != null && _clock.now().isBefore(due)) return;
      _phoneGpsPaused = false;
      _locStatus = ext ? '手机 GPS 已接管' : '外置 GPS 已失效 · 改用手机 GPS';
      _host.locationLog(
        LogLevel.info,
        '定位',
        ext ? '手机 GPS 已接管' : '外置 GPS 已失效，改用手机 GPS',
      );
      _notify();
      unawaited(resumePhoneGps());
    }
  }

  @override
  Future<void> resumePhoneGps() async {
    if (_disposed || _host.isDisposed) return;
    final ok = _loc.pausedForExternal
        ? await _loc.resumeFromExternal()
        : await startTracking();
    if (_disposed || _host.isDisposed) return;
    if (ok) {
      _phoneGpsResumeAt = null;
      return;
    }
    if (_useSimLocation) return;
    _phoneGpsPaused = true;
    _phoneGpsResumeAt = _clock.now().add(const Duration(seconds: 10));
    _host.locationLog(LogLevel.warn, '定位', '手机定位没接回来，10 秒后重试');
  }

  @override
  bool ingestExternalFix(
    double lat,
    double lng, {
    required String status,
    double? altM,
    double? speedKmh,
    double? courseDeg,
    double? prevLat,
    double? prevLng,
    int? hr,
    double accuracyM = 0,
    int? satellites,
  }) {
    final first = !_myHasFix;
    _myLat = lat;
    _myLng = lng;
    _myHasFix = true;
    _myFixAt = DateTime.now();
    _pendingSavedPos = false;
    _myFixCoarse = false;
    _myAccuracy = accuracyM;
    _mySats = satellites;
    _myAlt = altM?.isFinite == true ? altM : null;
    if (speedKmh != null) _mySpeed = speedKmh;
    _host.locationCheckAlarms(hr);
    final course =
        courseDeg ??
        (prevLat == null || prevLng == null
            ? null
            : bearingDeg(prevLat, prevLng, lat, lng));
    if (course != null) _myCourse = course;
    if ((_mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
      _host.locationTurnDot(_myCourse!);
    }
    _lastFixLat = lat;
    _lastFixLng = lng;
    _lastFixTime = DateTime.now();
    _hadLiveFix = true;
    final speed = speedKmh ?? 0;
    final last = _myTrack.isEmpty ? null : _myTrack.last;
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracyM);
    final weakGate = weak && !_host.beaconForceCoarse;
    var minDistM = PosQuality.trackMinDistM(speedKmh: speed);
    if (weakGate) {
      minDistM = math.max(minDistM, PosQuality.weakTrackMinDistM);
    }
    final movedM = last == null
        ? double.infinity
        : haversine(last.lat, last.lng, lat, lng) * 1000;
    final gapSec = last == null
        ? double.infinity
        : DateTime.now().difference(last.time).inSeconds.toDouble();
    final farEnough = weakGate
        ? (movedM > minDistM && gapSec >= PosQuality.weakTrackMinGapSec)
        : movedM > minDistM;
    final skipWeak = weakGate && accuracyM > PosQuality.weakSkipAccuracyM;
    if (!skipWeak && (last == null || farEnough)) {
      _myTrack.add(TrackPt(lat, lng, DateTime.now()));
      if (_myTrack.length > _host.maxTrackPts) {
        _myTrack.removeRange(0, _myTrack.length - _host.maxTrackPts);
      }
      _host.locationTrackPoint(
        lat,
        lng,
        speed,
        _myCourse,
        altM,
        accuracyM,
        _host.myHr,
      );
      if (last != null) _host.locationMileage(movedM / 1000.0);
    }
    _host.locationFilterPosition(lat, lng);
    _locStatus = status;
    _notify();
    _host.locationUpdateNotification();
    return first;
  }

  @override
  Future<bool> startTracking() async {
    if (_disposed || _host.isDisposed) return false;
    if (_useSimLocation) {
      _gpsDbg('启动定位：当前为模拟位置，不读取手机 GPS');
      final alive = await _loc.startKeepAlive();
      if (_disposed || _host.isDisposed) return true;
      _locStatus = alive ? '模拟位置 · 后台保活' : '模拟位置';
      _notify();
      return true;
    }
    _gpsDbg(
      '启动定位：模式=$locationMode 间隔=${effectiveGpsIntervalSec}s '
      '自适应=$gpsAdaptive 外置接管=$extGpsStandby',
    );
    final ok = await _loc.start();
    if (_disposed || _host.isDisposed) return ok;
    if (!ok) {
      _locStatus = '定位失败';
      _host.locationLog(LogLevel.error, '定位', '定位启动失败');
      _gpsDbg('定位启动失败（模式=$locationMode）', ignored: true);
      _notify();
    } else {
      _host.locationLog(LogLevel.info, '定位', '定位服务已启动');
      _verifyServiceUp();
      _holdMotion();
      unawaited(
        MotionService.instance.refresh().then((_) {
          if (!_disposed && !_host.isDisposed) _host.locationSyncSteps();
        }),
      );
    }
    return ok;
  }

  void _verifyServiceUp() {
    Future.delayed(const Duration(seconds: 3), () async {
      if (_disposed || _host.isDisposed || !_loc.running) return;
      if (await _loc.serviceAlive()) {
        _serviceUpRetry = 0;
        return;
      }
      if (_disposed || _host.isDisposed) return;
      if (_serviceUpRetry >= 3) {
        _locStatus = '定位失败';
        _host.locationLog(LogLevel.error, '定位', '前台服务三次都没起来');
        _notify();
        return;
      }
      _serviceUpRetry++;
      _host.locationLog(LogLevel.error, '定位', '前台服务没起来，第 $_serviceUpRetry 次重试');
      _notify();
      await startTracking();
    });
  }

  @override
  void stopTracking() {
    _gpsDbg('停止定位（模式=$locationMode）');
    _loc.stop();
    _releaseMotion();
    if (_host.crashDetectEnabled) {
      unawaited(MotionService.instance.start(motion: true));
    }
    _myHasFix = false;
    _resetSelfFix();
    _locStatus = '定位已停止';
    _host.locationLog(LogLevel.info, '定位', '定位已停止');
    _notify();
  }

  @override
  Future<void> ensureLocationRunning() async {
    _gpsDbg(
      '检查定位：running=${_loc.running} 模式=$locationMode 状态=$_locStatus',
    );
    if (_host.isDisposed || !_host.locationReady) return;
    if (_useSimLocation) return;
    if (_phoneGpsPaused) return;
    if (_loc.running) {
      if (defaultTargetPlatform == TargetPlatform.android &&
          !await _loc.serviceAlive()) {
        _host.locationLog(LogLevel.warn, '定位', '前台服务已不在，回到前台时重新启动');
        _loc.stop();
        await startTracking();
      }
      return;
    }
    await startTracking();
  }

  @override
  Future<void> requestLocationAfterOobe() async {
    if (_host.isDisposed || _useSimLocation) return;
    for (int i = 0; i < 6; i++) {
      final ok = await startTracking();
      if (ok) break;
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  Future<void> _onFix(
    double lat,
    double lng,
    double? alt,
    double speed,
    double bearing,
    bool lastKnown,
    double accuracy,
    String source,
    int? satellites,
  ) async {
    if (_disposed || _host.isDisposed) return;
    if (_host.garminOn && _host.garminFresh) return;
    _gpsDbg(
      '原始 #${GpsDebugLog.instance.rawCount + 1} 来源=$source '
      'lat=${lat.toStringAsFixed(6)} lng=${lng.toStringAsFixed(6)} '
      '精度=±${accuracy.toStringAsFixed(0)}m 卫星=${satellites ?? '-'} '
      '速度=${(speed * 3.6).toStringAsFixed(1)}km/h '
      '航向=${bearing >= 0 ? bearing.toStringAsFixed(0) : '-'} '
      '海拔=${alt == null ? '-' : alt.toStringAsFixed(0)}m '
      '缓存=$lastKnown',
      raw: true,
    );
    if (_useSimLocation) {
      _gpsDbg('跳过：当前为模拟位置', ignored: true);
      return;
    }
    if (nmeaGpsSupplying) {
      _gpsDbg('跳过：外接 NMEA GPS 正在供位', ignored: true);
      return;
    }

    final coarse = !lastKnown && (source == 'network' || source == 'passive');
    if (coarse && _host.garminOn) return;
    if (coarse) {
      final gapSec = _lastFixTime == null
          ? 1 << 30
          : DateTime.now().difference(_lastFixTime!).inSeconds;
      final jumpKm = _lastFixLat == null
          ? 0.0
          : haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      if (gapSec < _kCoarseHoldSec || jumpKm > _kCoarseJumpKm) {
        _host.locationLog(
          LogLevel.debug,
          '定位',
          '忽略粗定位点（来源 $source）：'
              '距上次 GPS ${gapSec}s / 位移 ${jumpKm.toStringAsFixed(2)}km',
        );
        _gpsDbg(
          '忽略粗定位（来源=$source）：距上次 GPS ${gapSec}s / 位移 ${jumpKm.toStringAsFixed(2)}km',
          ignored: true,
        );
        _notify();
        return;
      }
    }

    if (!coarse && !lastKnown) {
      _adaptGpsSampling(lat: lat, lng: lng, speed: speed, accuracy: accuracy);
      _host.locationFeedK10();
    }

    final motion = _host.sensorAssist
        ? await MotionService.instance.refresh()
        : MotionSample.unknown;
    if (!_host.sensorAssist) await MotionService.instance.refresh();
    if (_disposed || _host.isDisposed) return;
    _host.locationSyncSteps();

    if (!lastKnown && !coarse && _lastFixLat != null) {
      final dKm = haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      final gapSec = DateTime.now().difference(_lastFixTime!).inSeconds;
      if (dKm > _kFixJumpKm && gapSec < _kFixJumpWindowSec) {
        final nearPending =
            _pendingFixLat != null &&
            haversine(_pendingFixLat!, _pendingFixLng!, lat, lng) <
                _kFixConfirmKm;
        if (nearPending) {
          _pendingFixCount++;
        } else {
          _pendingFixLat = lat;
          _pendingFixLng = lng;
          _pendingFixCount = 1;
        }
        if (_pendingFixCount < _kFixConfirmNeed) {
          _host.locationLog(
            LogLevel.info,
            '定位',
            '疑似跳变，暂不记录：距上次可信位置 ${dKm.toStringAsFixed(1)}km'
                '（第 $_pendingFixCount 次，连续 $_kFixConfirmNeed 次一致才接受）',
          );
          _gpsDbg(
            '疑似跳变（第 $_pendingFixCount 次）：距上次可信位置 ${dKm.toStringAsFixed(1)}km，'
            '间隔 ${gapSec}s，暂不采用',
            ignored: true,
          );
          _notify();
          return;
        }
        _host.locationLog(
          LogLevel.info,
          '定位',
          '位置确认已变化（${_pendingFixCount} 次一致）：轨迹从新位置重新开始',
        );
        _gpsDbg(
          '跳变确认（${_pendingFixCount} 次一致）：距上次可信位置 ${dKm.toStringAsFixed(1)}km，'
          '轨迹重新开始',
        );
        _myTrack.clear();
        _pendingFixLat = null;
        _pendingFixLng = null;
        _pendingFixCount = 0;
      } else {
        _pendingFixLat = null;
        _pendingFixLng = null;
        _pendingFixCount = 0;
      }
    }

    if (lastKnown && _hadLiveFix) {
      _host.locationLog(LogLevel.debug, '定位', '已有实时定位，忽略系统缓存位置');
      _gpsDbg('忽略系统缓存位置（已有实时定位）', ignored: true);
      return;
    }

    final out = (lastKnown || coarse)
        ? (lat, lng, false)
        : _selfFilter.feed(
            lat,
            lng,
            speed * 3.6,
            accuracy,
            sensorMoving: motion.available ? motion.moving : null,
          );
    final outLat = out.$1;
    final outLng = out.$2;
    final still = out.$3;

    final first = !_myHasFix;
    _myLat = outLat;
    _myLng = outLng;
    _myAlt = alt;
    _myHasFix = true;
    if (!lastKnown) _myFixAt = DateTime.now();
    if (!lastKnown) _pendingSavedPos = false;
    _myFixCoarse = coarse;
    _myAccuracy = coarse
        ? (accuracy > _kCoarseAccuracyFloorM
              ? accuracy
              : _kCoarseAccuracyFloorM)
        : (accuracy > 0 ? accuracy : 0);
    if (!lastKnown) _mySats = satellites;
    if (!lastKnown && !coarse) {
      _lastFixLat = outLat;
      _lastFixLng = outLng;
      _lastFixTime = DateTime.now();
      _hadLiveFix = true;
    }
    if (!coarse) {
      _mySpeed = speed * 3.6;
      if (bearing >= 0) _myCourse = bearing;
      if (motion.hasCompass &&
          motion.heading >= 0 &&
          motion.moving &&
          _mySpeed! < 3.0) {
        _myCourse = motion.heading;
      }
      if ((_mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
        _host.locationTurnDot(_myCourse!);
      }
    }
    _locStatus = coarse ? '网络定位（粗）' : (still ? '静止' : '已定位');
    final last = _myTrack.isEmpty ? null : _myTrack.last;
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracy);
    final weakGate = weak && !_host.beaconForceCoarse;
    var trackAdded = false;
    if (!lastKnown &&
        !coarse &&
        !still &&
        accuracy <= SelfFixFilter.trackAccuracyLimitM &&
        !(weakGate && accuracy > PosQuality.weakSkipAccuracyM)) {
      var minDistM = PosQuality.trackMinDistM(speedKmh: speed * 3.6);
      var gapNeed = PosQuality.trackMaxGapSec;
      if (weakGate) {
        minDistM = math.max(minDistM, PosQuality.weakTrackMinDistM);
        gapNeed = PosQuality.weakTrackMinGapSec;
      }
      final movedM = last == null
          ? double.infinity
          : haversine(last.lat, last.lng, outLat, outLng) * 1000;
      final gapSec = last == null
          ? double.infinity
          : DateTime.now().difference(last.time).inSeconds.toDouble();
      final keepAlive = gapSec >= gapNeed && movedM >= PosQuality.trackMinMoveM;
      if (last == null || movedM > minDistM || keepAlive) {
        _myTrack.add(TrackPt(outLat, outLng, DateTime.now()));
        if (_myTrack.length > _host.maxTrackPts) {
          _myTrack.removeRange(0, _myTrack.length - _host.maxTrackPts);
        }
        _host.locationTrackPoint(
          outLat,
          outLng,
          speed * 3.6,
          _myCourse,
          alt,
          accuracy,
          _host.myHr,
        );
        trackAdded = true;
        _gpsDbg(
          '轨迹 +1：距上点 ${movedM.isFinite ? '${movedM.toStringAsFixed(1)}m' : '首点'} / '
          '间隔 ${gapSec.isFinite ? '${gapSec.toStringAsFixed(0)}s' : '首点'}',
          track: true,
        );
        if (last != null) _host.locationMileage(movedM / 1000.0);
      }
    }
    _gpsDbg(
      '采用 ${outLat.toStringAsFixed(6)}, ${outLng.toStringAsFixed(6)} '
      '${coarse ? '粗定位' : still ? '静止' : '移动'} '
      '原始速度=${(speed * 3.6).toStringAsFixed(1)}km/h '
      '精度=±${accuracy.toStringAsFixed(0)}m 卫星=${satellites ?? '-'} '
      '传感器=${motion.available ? (motion.moving ? '在动' : '静止') : '不可用'} '
      '轨迹=${trackAdded ? '+1' : '否'}',
      accepted: true,
    );
    if (!coarse) {
      _host.locationFilterPosition(outLat, outLng);
    }
    if (first) {
      _host.locationLog(
        LogLevel.info,
        '定位',
        '首次定位 ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} 网格 $myGrid',
      );
    }
    _host.locationSignalEmit();
    _notifyCoalesced();
    _host.locationUpdateNotification();
    unawaited(_host.locationRefreshBattery());
  }

  @override
  Set<String> get prefKeys => const {
    'extGpsStandby',
    'locationMode',
    'gpsIntervalSec',
    'gpsAdaptive',
    'useSimLocation',
    'myLat',
    'myLng',
  };

  @override
  Future<void> load(PrefReader prefs) async {
    loadExtGpsStandby(prefs.getBool('extGpsStandby'));
    loadLocationMode(prefs.getString('locationMode'));
    loadGpsIntervalSec(prefs.getInt('gpsIntervalSec'));
    loadGpsAdaptive(prefs.getBool('gpsAdaptive'));
    loadUseSimLocation(prefs.getBool('useSimLocation'));
    loadSavedPosition(prefs.getDouble('myLat'), prefs.getDouble('myLng'));
    applyLoadedSampling();
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('extGpsStandby', _extGpsStandby);
    await writer.setString('locationMode', _locationMode);
    await writer.setInt('gpsIntervalSec', _gpsIntervalSec);
    await writer.setBool('gpsAdaptive', _gpsAdaptive);
    await writer.setBool('useSimLocation', _useSimLocation);
    if (_myHasFix && _myLat != null && _myLng != null) {
      await writer.setDouble('myLat', _myLat!);
      await writer.setDouble('myLng', _myLng!);
    }
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  @override
  void loadExtGpsStandby(bool? v) {
    if (v != null) _extGpsStandby = v;
  }

  @override
  void loadLocationMode(String? v) {
    if (v != null) _locationMode = v;
    _loc.mode = _locationMode;
  }

  @override
  void loadGpsIntervalSec(int? v) {
    if (v != null) _gpsIntervalSec = v;
    if (!gpsSampleChoices.contains(_gpsIntervalSec)) _gpsIntervalSec = 1;
  }

  @override
  void loadGpsAdaptive(bool? v) {
    if (v != null) _gpsAdaptive = v;
  }

  @override
  void loadUseSimLocation(bool? v) {
    if (v != null) _useSimLocation = v;
  }

  @override
  void applyLoadedSampling() {
    _loc.samplingMs = effectiveGpsIntervalSec * 1000;
  }

  @override
  void loadSavedPosition(double? lat, double? lng) {
    if (lat != null && lng != null) {
      _myLat = lat;
      _myLng = lng;
      _myHasFix = true;
      _pendingSavedPos = true;
      _locStatus = '已保存位置';
    }
    if (_useSimLocation && lat != null && lng != null) {
      _pendingSavedPos = false;
      _locStatus = '模拟位置';
      _host.locationFilterPosition(lat, lng);
    }
  }

  @override
  void reset() {
    _useSimLocation = false;
    _locationMode = 'gps_network';
    _loc.mode = _locationMode;
    _gpsIntervalSec = 1;
    _gpsAdaptive = true;
    _extGpsStandby = true;
    _myLat = null;
    _myLng = null;
    _myAlt = null;
    _mySpeed = null;
    _myCourse = null;
    _myHasFix = false;
    _myFixAt = null;
    _locStatus = '未定位';
    _myTrack.clear();
    _resetSelfFix();
    _phoneGpsPaused = false;
    _phoneGpsResumeAt = null;
    _loc.samplingMs = 1000;
  }

  @override
  void disposeLocation() {
    _releaseMotion();
    _loc.onFix = null;
    _loc.onStatus = null;
  }
}
