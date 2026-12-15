import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform, compute;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'models.dart';
import 'aprs_telemetry.dart';
import 'onair.dart';
import 'satellite.dart';
import 'install_mark.dart';
import 'cloud_sync.dart';
import 'utils/coord_format.dart';
import 'update_channels.dart';
import 'utils/features.dart';
import 'mock_data.dart';
import 'services.dart';
import 'aprs_parse.dart';
import 'device/aprs_device.dart';
import 'utils/pos_quality.dart';
import 'track_log.dart';
import 'desktop_metrics.dart';
import 'ssid_remote.dart';
import 'subscriptions.dart';
import 'motion.dart';
import 'adif.dart';
import 'l10n/app_localizations.dart';
import 'l10n/app_localizations_en.dart';
import 'l10n/app_localizations_es.dart';
import 'l10n/app_localizations_id.dart';
import 'l10n/app_localizations_ja.dart';
import 'l10n/app_localizations_zh.dart';
import 'net/aprs.dart';
import 'net/http_send.dart';
import 'net/rig_daemon.dart';
import 'net/rig_link.dart';
import 'net/tnc.dart';
import 'aprsnetcn.dart';
import 'device/audio.dart';
import 'device/box.dart';
import 'clock_mode_config.dart';
import 'utils/gps_adaptive.dart';
import 'impl/dao/packet_dao_factory.dart';
import 'dao/preferences_dao.dart';
import 'interface/dao/key_value_store.dart';
import 'interface/repository/packet_repository.dart';
import 'repository/packet_repository_impl.dart';
import 'logic/foreground/ui_intent_controller.dart';
import 'perf_guard.dart';
import 'device/k10/k10.dart';
import 'device/k10/k10_aprs_cps.dart';
import 'device/k10/k10_aprs_settings.dart';
import 'device/k10/k10_aprs_tx.dart';
import 'rf_relay.dart';
import 'kiss.dart' show Ax25;
import 'device/pkwdwpl.dart';
import 'nmea.dart';
import 'device/nmea_gps.dart';
import 'diag.dart';
import 'group_chat.dart';
import 'strategy_map.dart';
import 'igate.dart';
import 'consent.dart';
import 'live_activity.dart';
import 'terms_version.dart';
import 'device/tnc.dart';
import 'translate.dart';
import 'agent.dart';
import 'ui/scenes/home/early_member.dart';
import 'achievements.dart';
import 'theme.dart';
import 'theme_store.dart';
import 'tile_cache.dart';
import 'ble_hr.dart';
import 'blacklist.dart';
import 'strong_notice.dart';
import 'min_version.dart';
import 'agent_allow.dart';
import 'garmin.dart';
import 'share_in.dart';
import 'utils/turn_dot.dart';

class SmartBeaconTier {
  int minSpeed;
  int intervalSec;
  String symbol;

  int minDistM;

  int minTurnDeg;

  SmartBeaconTier({
    this.minSpeed = 0,
    this.intervalSec = 60,
    this.symbol = '',
    this.minDistM = 0,
    this.minTurnDeg = 0,
  });

  SmartBeaconTier copy() => SmartBeaconTier(
        minSpeed: minSpeed,
        intervalSec: intervalSec,
        symbol: symbol,
        minDistM: minDistM,
        minTurnDeg: minTurnDeg,
      );

  Map<String, dynamic> toJson() => {
        'minSpeed': minSpeed,
        'intervalSec': intervalSec,
        'symbol': symbol,
        'minDistM': minDistM,
        'minTurnDeg': minTurnDeg,
      };

  factory SmartBeaconTier.fromJson(Map<String, dynamic> j) => SmartBeaconTier(
        minSpeed: ((j['minSpeed'] as num?) ?? 0).toInt(),
        intervalSec: ((j['intervalSec'] as num?) ?? 60).toInt(),
        symbol: (j['symbol'] as String?) ?? '',
        minDistM: ((j['minDistM'] as num?) ?? 0).toInt(),
        minTurnDeg: ((j['minTurnDeg'] as num?) ?? 0).toInt(),
      );
}

class MsgResend {
  MsgResend(this.id, this.raw, this.to, this.dueAt);

  final String id;

  final String raw;

  final String to;

  DateTime dueAt;

  final DateTime startedAt = DateTime.now();

  int tries = 0;
}

enum AppMode { classic, sheet, lite, light, satellite }

enum K10WorkMode { custom, radio, bluetoothTnc, offlineDigi, offlineAck, receiveGate, twoWayGate }

enum K10RfBlocker {
  mode,
  link,
  rfConsent,
  noSnapshot,
  firmware,
  stale,
  interval,
  call,
  uncertain,
}

class AppState extends ChangeNotifier {
  static const appVersion = '2.2.45';
  String myCall = 'BV2AAA';

  String mySsid = '';

  static final RegExp ssidPattern = RegExp(r'^[0-9A-Z]{1,2}$');

  static String? normalizeSsid(String raw) {
    var v = raw.trim().toUpperCase();
    if (v.startsWith('-')) v = v.substring(1);
    if (v.isEmpty || v == '0') return '';
    if (!ssidPattern.hasMatch(v)) return null;
    return v;
  }

  static final RegExp toCallPattern =
      RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');
  static final RegExp _wsRe = RegExp(r'\s+');
  static final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _stepsRe = RegExp(r'STEPS=(\d+)');
  static final RegExp _digiAckRe = RegExp(r'\{[A-Za-z0-9]{1,5}$');
  static final RegExp _rfAckMsgRe =
      RegExp(r'^:([^:]{9}):.*\{([A-Za-z0-9]{1,5})$');
  static final RegExp _telemetryMetaRe =
      RegExp(r'^(PARM|UNIT|EQNS|BITS)[.,]', caseSensitive: false);
  static final RegExp _leadingCommaSpaceRe = RegExp(r'^[,\s]+');
  static final RegExp _isLogRespRe = RegExp(
      r'#\s*logresp[:\s]*(\S+)\s+(unverified|verified)',
      caseSensitive: false);
  static final RegExp _ackIdRe = RegExp(r'^[A-Za-z0-9]{1,5}$');
  static final RegExp _pathSepRe = RegExp(r'[, ]');
  static final RegExp _ackSuffixRe = RegExp(r'^([A-Za-z0-9]{1,5})(_?)$');
  static final RegExp _aprsLocusVerRe = RegExp(
      r'APRSLOCUS(?:\s+CONNECT)?\s*v?(\d[\d.]*)',
      caseSensitive: false);
  static final RegExp _aprsLocusPlatformRe = RegExp(
      r'APRSLOCUS(?:\s+CONNECT)?\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
      caseSensitive: false);
  static final RegExp _aprsLocusBatRe =
      RegExp(r'Bat:(\d+)%', caseSensitive: false);
  static final RegExp _fmoOnlineRe = RegExp(r'(\d+)/(\d+)');
  static final RegExp _fmoVerRe = RegExp(r'FMO-V(\d)');
  static final RegExp _cnRe = RegExp(r',CN,([^,]+)');
  static final RegExp _ipRe = RegExp(r'\d{1,3}(?:\.\d{1,3}){3}');
  static final RegExp _fmoPortRe = RegExp(r'P(\d+)');
  static final RegExp _fmoRangeRe = RegExp(
      r'[FR](\d{2,4})\s*KM',
      caseSensitive: false);
  static final RegExp _fmoRangeCnRe = RegExp(r'接收范围[：:]\s*(\d{2,4})');
  static final RegExp _fmoUsersRe = RegExp(r'U(\d+)/(\d+)');
  static final RegExp _groupSsidRe = RegExp(r'-G(\d+)$');

  static String? normalizeToCall(String raw) {
    final v = raw.trim().toUpperCase().replaceAll(_wsRe, '');
    if (v.isEmpty) return apalocToCall;
    if (!toCallPattern.hasMatch(v)) return null;
    return v;
  }

  bool setSsid(String raw) {
    final v = normalizeSsid(raw);
    if (v == null) return false;
    if (v == mySsid) return true;
    mySsid = v;
    persist();
    _notify();
    return true;
  }

  String mySymbol = '>';
  String myComment = '';

  static const _legacyDefaultComment = 'APRSlocus 移动台';

  String aprsStatusText = '';

  static const int statusMaxLen = 60;

  bool installMarkSent = false;

  int onlineWindowMin = 5;

  void _applyOnlineWindow() {
    Station.onlineWindowSec = onlineWindowMin * 60;
  }

  void setOnlineWindowMin(int v) {
    onlineWindowMin = v.clamp(1, 240);
    _applyOnlineWindow();
    persist();
    _notify();
  }

  String get myFullCall => mySsid.isEmpty ? myCall : '$myCall-$mySsid';

  static String get platformTag {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Win';
      case TargetPlatform.macOS:
        return 'Mac';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  final List<void Function(String src, String text, String? groupId)>
      _newMessageListeners = [];

  void addNewMessageListener(
          void Function(String src, String text, String? groupId) f) {
    if (!_newMessageListeners.contains(f)) _newMessageListeners.add(f);
  }

  void removeNewMessageListener(
          void Function(String src, String text, String? groupId) f) {
    _newMessageListeners.remove(f);
  }

  void _emitNewMessage(String src, String text, String? groupId) {
    for (final f in List.of(_newMessageListeners)) {
      f(src, text, groupId);
    }
  }

  @visibleForTesting
  void emitNewMessageForTest(String src, String text, String? groupId) =>
      _emitNewMessage(src, text, groupId);

  void Function(String from, String groupCall, String groupName)?
  onInviteReceived;

  void Function(String groupCall, String event)? onGroupEvent;

  bool myHasFix = false;

  bool _pendingSavedPos = false;

  bool get myPositionReportable => myHasFix && !_pendingSavedPos;

  double? myLat, myLng, myAlt;
  double? mySpeed, myCourse;
  String locStatus = '未定位';

  double myAccuracy = 0;

  int? mySats;

  bool myFixCoarse = false;

  int? myHr;

  DateTime? myFixAt;

  DateTime? myHrAt;

  final BleHrService bleHr = BleHrService.instance;

  final GarminTrackService garmin = GarminTrackService.instance;

  final ShareInService shareIn = ShareInService.instance;

  void Function()? _bleHrCallback;

  String bleHrId = '';
  String bleHrName = '';

  GarminPoint? _lastGarminPoint;

  NmeaFix? _lastNmeaFix;

  String garminUrl = '';
  bool garminOn = false;

  void Function(String url)? onGarminShared;

  void Function()? onGarminShareNoLink;

  String? _shareNotice;
  bool _shareNoticeNoLink = false;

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
    final first = _ingestExternalFix(
      p.lat,
      p.lng,
      status: '佳明 LiveTrack',
      altM: p.altM,
      speedKmh: p.speedMps == null ? null : p.speedMps! * 3.6,
      prevLat: prev?.lat,
      prevLng: prev?.lng,
      hr: p.hr,
      accuracyM: 0,
    );
    if (first) {
      _log(
        LogLevel.info,
        '佳明',
        'LiveTrack 首个点 ${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}',
      );
    }
  }

  void _onGarminChanged() {
    if (_disposed) return;
    _notify();
  }

  bool _ingestExternalFix(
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
    final first = !myHasFix;
    myLat = lat;
    myLng = lng;
    myHasFix = true;
    myFixAt = DateTime.now();
    _pendingSavedPos = false;
    myFixCoarse = false;
    myAccuracy = accuracyM;
    mySats = satellites;
    if (altM != null) myAlt = altM;
    if (speedKmh != null) mySpeed = speedKmh;
    if (hr != null && hr > 0) {
      myHr = hr;
      myHrAt = DateTime.now();
      _checkHrAlarm();
    }
    _checkCrash();
    final course = courseDeg ??
        (prevLat == null || prevLng == null
            ? null
            : bearingDeg(prevLat, prevLng, lat, lng));
    if (course != null) myCourse = course;
    if ((mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
      _turnDot.onCourse(myCourse, DateTime.now());
    }
    _lastFixLat = lat;
    _lastFixLng = lng;
    _lastFixTime = DateTime.now();
    _hadLiveFix = true;
    final speed = speedKmh ?? 0;
    final last = myTrack.isEmpty ? null : myTrack.last;
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracyM);
    final weakGate = weak && !beaconForceCoarse;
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
      myTrack.add(TrackPt(lat, lng, DateTime.now()));
      if (myTrack.length > maxTrackPts) {
        myTrack.removeRange(0, myTrack.length - maxTrackPts);
      }
      if (trackLogOn) {
        TrackLogStore.instance.record(
          lat: lat,
          lng: lng,
          speedKmh: speed,
          course: myCourse,
          alt: altM,
          accuracyM: accuracyM,
          hr: myHr,
        );
      }
      if (last != null) _addMileage(movedM / 1000.0);
    }
    if (filterFollow) {
      filterLat = lat;
      filterLng = lng;
    }
    locStatus = status;
    _notify();
    _updateNotification();
    return first;
  }

  void _onSharedIncoming(String text) {
    if (_disposed) return;
    final url = extractLiveTrackUrl(text);
    if (url == null) {
      final brief = text.replaceAll(_wsRe, ' ').trim();
      _log(
        LogLevel.warn,
        '佳明',
        '分享内容里没有找到 LiveTrack 链接（前 120 字）：'
            '${brief.length > 120 ? '${brief.substring(0, 120)}…' : brief}',
      );
      _deliverShareNotice(noLink: true);
      _notify();
      return;
    }
    garminUrl = url;
    _log(LogLevel.info, '佳明', '收到分享的 LiveTrack 链接，开始追踪');
    unawaited(garmin.start(url));
    garminOn = true;
    persist();
    _deliverShareNotice(url: url);
    _notify();
  }

  bool get externalFixFresh =>
      nmeaGpsSupplying || (garmin.on && garmin.fresh);

  bool get nmeaGpsSupplying => nmeaGpsOn && nmeaGps.fresh;

  PositionSourceNow get positionSourceNow {
    if (useSimLocation) return PositionSourceNow.sim;
    if (nmeaGpsOn && nmeaGps.fresh) return PositionSourceNow.spp;
    if (garmin.on && garmin.fresh) return PositionSourceNow.garmin;
    if (myHasFix || loc.running) return PositionSourceNow.phone;
    return PositionSourceNow.none;
  }

  void setMyPosition(double lat, double lng, {double? alt}) {
    myLat = lat;
    myLng = lng;
    myAlt = alt;
    myHasFix = true;
    myFixAt = DateTime.now();
    useSimLocation = true;
    if (loc.running) loc.stop();
    unawaited(startTracking());
    _resetSelfFix();
    _pendingSavedPos = false;
    locStatus = '模拟位置';
    _syncFilterToPosition();
    persist();
    _notify();
  }

  void _syncFilterToPosition() {
    if (!filterFollow) return;
    if (myLat == null || myLng == null) return;
    filterLat = myLat!;
    filterLng = myLng!;
    _refreshFilter();
  }

  bool beaconEnabled = true;
  int beaconInterval = 60;

  int beaconNetInterval = 300;
  DateTime _lastBeacon = DateTime.now();

  double? _lastBeaconLat;
  double? _lastBeaconLng;

  final TurnDotDetector _turnDot = TurnDotDetector();
  int beaconsSent = 0;

  bool beaconAutoAsked = false;

  void Function()? onAskBeaconAuto;

  bool beaconArmed = false;

  void beginReporting() {
    if (!ensureConsent(beaconConsentScopes, then: beginReporting)) return;
    if (!beaconEnabled) {
      if (myPositionReportable) sendBeacon();
      return;
    }
    beaconArmed = true;
    if (myPositionReportable) sendBeacon();
    _notify();
  }

  int autoStartMode = 0;

  void setAutoStartMode(int v) {
    final n = v.clamp(0, 2);
    if (n == autoStartMode) return;
    autoStartMode = n;
    persist();
    _notify();
  }

  Future<void> autoStartOnLaunch() async {
    final mode = autoStartMode;
    if (mode <= 0 || _disposed) return;
    if (!oobeDone) return;
    if (!anyLinkUp) {
      await toggleConnect();
      if (_disposed) return;
    }
    if (mode >= 2) startReportingAuto();
  }

  void startReportingAuto() {
    if (_disposed) return;
    if (!ensureConsent(beaconConsentScopes, then: startReportingAuto)) return;
    if (!beaconEnabled) setBeaconEnabled(true);
    beginReporting();
  }

  bool beaconIncludeSpeed = true;
  bool beaconIncludeCourse = true;
  bool beaconIncludeBattery = true;
  bool beaconIncludeHr = true;

  bool beaconIncludeTripMileage = false;

  bool beaconIncludeTotalMileage = false;

  static const String apalocToCall = 'APALOC';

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

  String notifExtra = '';

  void setNotifExtra(String v) {
    if (notifExtra == v) return;
    notifExtra = v;
    _updateNotification();
  }

  String notifStyle = 'plain';

  bool get notifLiveUpdates => notifStyle == 'live';

  void setNotifStyle(String v) {
    if (v != 'plain' && v != 'live') return;
    if (notifStyle == v) return;
    notifStyle = v;
    persist();
    loc.setLiveUpdates(notifLiveUpdates);
    _updateNotification();
    _notify();
  }

  String notifLiveText = 'default';

  static const _notifLiveTexts = <String>[
    'default',
    'counts',
    'msgs',
    'near',
    'grid',
    'course',
    'speed',
    'alt',
    'hr',
    'batt',
    'trip',
    'beacon',
  ];

  void setNotifLiveText(String v) {
    if (!_notifLiveTexts.contains(v)) return;
    if (notifLiveText == v) return;
    notifLiveText = v;
    persist();
    _updateNotification();
    _notify();
  }

  bool beaconIncludeSteps = false;

  bool beaconIncludeSats = false;

  bool beaconIncludeDeskLoad = false;

  void setBeaconIncludeDeskLoad(bool v) {
    beaconIncludeDeskLoad = v;
    persist();
    _notify();
  }

  int beaconAmbiguity = 0;

  void setBeaconAmbiguity(int n) {
    final v = n.clamp(0, 3);
    if (v == beaconAmbiguity) return;
    beaconAmbiguity = v;
    persist();
    _notify();
  }

  int stepsToday = 0;

  int _stepsCarry = 0;

  int _stepsBaseline = -1;

  String _stepsDayKey = '';

  int stepsRaw = -1;

  bool hasStepSensor = false;

  bool stepsPermission = false;

  StepsStatus get stepsStatus {
    if (!hasStepSensor) return StepsStatus.unsupported;
    if (!stepsPermission) return StepsStatus.needPermission;
    if (stepsRaw < 0) return StepsStatus.waiting;
    return StepsStatus.ok;
  }

  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    persist();
    _notify();
  }

  Future<bool> requestStepsPermission() async {
    final ok = await MotionService.instance.requestActivityPermission();
    if (ok) {
      await MotionService.instance.refresh();
      _syncSteps();
    }
    _notify();
    return ok;
  }

  void _syncSteps() {
    final smp = MotionService.instance.sample;
    hasStepSensor = smp.hasSteps;
    stepsPermission = smp.stepsPermission;
    final raw = smp.steps;
    if (raw < 0) {
      stepsRaw = -1;
      return;
    }
    stepsRaw = raw;
    final today = TrackLogStore.dayKey(DateTime.now());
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
      _notify();
    }
  }

  void _persistSteps() {
    unawaited(_persistStepsNow());
  }

  Future<void> _persistStepsNow() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      await p.setInt('stepsToday', stepsToday);
      await p.setInt('stepsBaseline', _stepsBaseline);
      await p.setString('stepsDayKey', _stepsDayKey);
      await p.setInt('stepsCarry', _stepsCarry);
    } catch (_) {}
  }

  bool extGpsStandby = true;

  bool _phoneGpsPaused = false;

  DateTime? _phoneGpsResumeAt;

  void setExtGpsStandby(bool v) {
    extGpsStandby = v;
    persist();
    _notify();
  }

  void _syncPhoneGps() {
    if (useSimLocation) return;
    final ext = externalFixFresh;
    if (extGpsStandby && ext && !_phoneGpsPaused) {
      _phoneGpsPaused = true;
      _phoneGpsResumeAt = null;
      unawaited(loc.pauseForExternal());
      locStatus = '外置 GPS 供位 · 手机 GPS 已待机';
      _log(LogLevel.info, '定位',
          '外置 GPS（${nmeaGpsSupplying ? '外接模块' : '佳明'}）接管，手机 GPS 已待机');
      _notify();
      return;
    }
    if (_phoneGpsPaused && (!ext || !extGpsStandby)) {
      final due = _phoneGpsResumeAt;
      if (due != null && DateTime.now().isBefore(due)) return;
      _phoneGpsPaused = false;
      locStatus = ext ? '手机 GPS 已接管' : '外置 GPS 已失效 · 改用手机 GPS';
      _log(LogLevel.info, '定位',
          ext ? '手机 GPS 已接管' : '外置 GPS 已失效，改用手机 GPS');
      _notify();
      unawaited(_resumePhoneGps());
    }
  }

  Future<void> _resumePhoneGps() async {
    if (_disposed) return;
    final ok = loc.pausedForExternal
        ? await loc.resumeFromExternal()
        : await startTracking();
    if (_disposed) return;
    if (ok) {
      _phoneGpsResumeAt = null;
      return;
    }
    if (useSimLocation) return;
    _phoneGpsPaused = true;
    _phoneGpsResumeAt = DateTime.now().add(const Duration(seconds: 10));
    _log(LogLevel.warn, '定位', '手机定位没接回来，10 秒后重试');
  }

  bool crashDetectEnabled = true;

  String? crashAlarm;

  String crashSensitivity = 'standard';

  String crashAlarmKind = 'crash';

  int crashAlarmSeq = 0;

  bool impactPending = false;

  bool hasCrashSensor = false;

  int _crashSeqSeen = 0;

  int _crashPollTick = 0;

  int _notifPollTick = 0;

  bool _crashSeqInited = false;

  void setCrashDetectEnabled(bool v) {
    crashDetectEnabled = v;
    if (!v) clearCrashAlarm();
    if (loc.running) {
      unawaited(MotionService.instance.start(motion: _needMotion));
    }
    persist();
    _notify();
  }

  void setCrashSensitivity(String v) {
    if (v != 'gentle' && v != 'standard' && v != 'firm') v = 'standard';
    if (v == crashSensitivity) return;
    crashSensitivity = v;
    unawaited(MotionService.instance.setSensitivity(v));
    persist();
    _notify();
  }

  void clearCrashAlarm() {
    if (crashAlarm == null) return;
    crashAlarm = null;
    _notify();
  }

  void _checkCrash() {
    final smp = MotionService.instance.sample;
    hasCrashSensor = smp.hasCrashSensor;
    impactPending = smp.impactPending;
    if (!_crashSeqInited) {
      _crashSeqInited = true;
      _crashSeqSeen = smp.crashSeq;
      unawaited(MotionService.instance.setSensitivity(crashSensitivity));
      return;
    }
    if (smp.crashSeq == _crashSeqSeen) return;
    _crashSeqSeen = smp.crashSeq;
    if (!crashDetectEnabled) return;
    crashAlarm = 'crash';
    crashAlarmKind = smp.crashKind.isEmpty ? 'crash' : smp.crashKind;
    crashAlarmSeq++;
    _log(LogLevel.warn, '生命守护',
        crashAlarmKind == 'fall' ? '检测到疑似摔倒（自由落体后静止）' : '检测到疑似碰撞（冲击后持续静止）');
    _notifyStrongAlarm();
    _notify();
  }

  bool hrAlarmEnabled = true;

  int hrAlarmHigh = 150;
  int hrAlarmLow = 40;

  String emergencyTel = '120';

  void setEmergencyTel(String v) {
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    persist();
    _notify();
  }

  void setHrAlarmEnabled(bool v) {
    hrAlarmEnabled = v;
    if (!v) clearHrAlarm();
    persist();
    _notify();
  }

  void setHrAlarmThresholds({int? high, int? low}) {
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    persist();
    _notify();
  }

  int? hrAlarm;

  int hrAlarmSeq = 0;

  DateTime _lastHrAlarm = DateTime.fromMillisecondsSinceEpoch(0);

  static const Duration _kHrAlarmCooldown = Duration(minutes: 3);

  void clearHrAlarm() {
    if (hrAlarm == null) return;
    hrAlarm = null;
    _notify();
  }

  void _checkHrAlarm() {
    if (!hrAlarmEnabled) return;
    final b = myHr;
    if (b == null || b <= 0) return;
    final bool bad = b >= hrAlarmHigh || b <= hrAlarmLow;
    if (!bad) {
      if (hrAlarm != null) {
        hrAlarm = null;
        _notify();
      }
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastHrAlarm) < _kHrAlarmCooldown) return;
    _lastHrAlarm = now;
    hrAlarm = b;
    hrAlarmSeq++;
    _log(LogLevel.warn, '心率', '心率异常：$b bpm（阈值 $hrAlarmLow~$hrAlarmHigh）');
    _notifyStrongAlarm();
    _notify();
  }

  void _notifyStrongAlarm() {
    final l = l10n;
    final crash = crashAlarm != null && hrAlarm == null;
    final title = crash
        ? (crashAlarmKind == 'fall' ? l.crashFallAlarmTitle : l.crashAlarmTitle)
        : l.hrAlarmTitle;
    final body = crash ? l.crashAlarmBody : l.hrAlarmNotif('${hrAlarm ?? 0}');
    unawaited(loc.showAlarmNotification(title, body));
  }

  List<Station> nearbyStations(double radiusKm, {int limit = 5}) {
    if (!myHasFix || myLat == null || myLng == null) return const [];
    final lat = myLat!, lng = myLng!;
    final out = <Station>[];
    for (final s in stations) {
      if (s.call == myFullCall) continue;
      if (s.distKm(lat, lng) <= radiusKm) out.add(s);
    }
    out.sort((a, b) => a.distKm(lat, lng).compareTo(b.distKm(lat, lng)));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  int nearbyStationCount(double radiusKm) {
    if (!myHasFix || myLat == null || myLng == null) return 0;
    final lat = myLat!, lng = myLng!;
    var n = 0;
    for (final s in stations) {
      if (s.call == myFullCall) continue;
      if (s.distKm(lat, lng) <= radiusKm) n++;
    }
    return n;
  }

  Future<void> _refreshBattery({bool force = false}) async {
    final now = DateTime.now();
    if (!force &&
        _batteryAt != null &&
        now.difference(_batteryAt!).inSeconds < 30) {
      return;
    }
    _batteryAt = now;
    if (!beaconIncludeBattery &&
        !box.config.enabled &&
        notifLiveText != 'batt') {
      return;
    }
    try {
      final v = await loc.getBatteryLevel();
      if (v >= 0) _battery = v;
      final ch = await loc.chargingNow();
      if (ch != null) _charging = ch;
      _checkLowBattery();
    } catch (_) {
    }
  }

  void _checkLowBattery() {
    if (!lowBatteryAsk) return;
    final level = _battery;
    if (level < 0) return;
    if (_charging == true || powerSave || level > 25) {
      _lowBatteryWarned = -1;
      return;
    }
    if (level > 20) return;
    final band = level <= 5 ? 5 : (level <= 10 ? 10 : 20);
    if (_lowBatteryWarned != -1 && band >= _lowBatteryWarned) return;
    _lowBatteryWarned = band;
    onLowBattery?.call(level);
  }

  int? _boxUploadInSec() {
    if (!canAutoBeacon) return -1;
    final since = DateTime.now().difference(_lastBeacon).inSeconds;
    final left = beaconIntervalNow - since;
    return left < 0 ? 0 : left;
  }

  void _pushBoxNearby() {
    if (!myHasFix || myLat == null || myLng == null) {
      box.pushNear(const []);
      return;
    }
    final lat = myLat!, lng = myLng!;
    final list = nearbyStations(filterRadius.toDouble(), limit: 8);
    final rows = <BoxNearRow>[];
    for (final st in list) {
      if (st.call == myFullCall) continue;
      rows.add(BoxNearRow(
        call: st.call,
        distM: (st.distKm(lat, lng) * 1000).round(),
        brg: st.bearingFrom(lat, lng).round(),
        ageSec: DateTime.now().difference(st.lastHeard).inSeconds,
        comment: st.comment ?? '',
      ));
    }
    box.pushNear(rows);
  }

  bool beaconBarDetailed = true;

  void setBeaconBarDetailed(bool v) {
    beaconBarDetailed = v;
    persist();
    _notify();
  }

  bool trackLogOn = false;

  void setTrackLogOn(bool v) {
    if (trackLogOn == v) return;
    trackLogOn = v;
    persist();
    _notify();
  }

  bool closeToTray = true;

  void setCloseToTray(bool v) {
    if (closeToTray == v) return;
    closeToTray = v;
    persist();
    _notify();
  }

  double tripMileageKm = 0;

  double totalMileageKm = 0;

  DateTime _lastMileageSave = DateTime.fromMillisecondsSinceEpoch(0);

  int _battery = -1;

  bool? _charging;

  void Function(int level)? onLowBattery;

  int _lowBatteryWarned = -1;

  int get battery => _battery;

  DateTime? get batteryAt => _batteryAt;

  DateTime? _batteryAt;

  bool beaconForceCoarse = false;

  bool smartBeaconEnabled = false;
  final List<SmartBeaconTier> smartTiers = [];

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

  void setSmartBeaconOn(bool v) {
    smartBeaconEnabled = v;
    _ensureSmartTiers();
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  void resetSmartTiers() {
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    persist();
    _notify();
  }

  void addSmartTier() {
    _ensureSmartTiers();
    var next = 10;
    for (final t in smartTiers) {
      if (t.minSpeed >= next) next = t.minSpeed + 10;
    }
    smartTiers.add(SmartBeaconTier(
        minSpeed: next, intervalSec: 60, symbol: '', minDistM: 400, minTurnDeg: 45));
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  void updateSmartTier(int index, SmartBeaconTier tier) {
    if (index < 0 || index >= smartTiers.length) return;
    smartTiers[index] = tier;
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  void removeSmartTier(int index) {
    if (index <= 0 || index >= smartTiers.length) return;
    smartTiers.removeAt(index);
    _normalizeSmartTiers();
    persist();
    _notify();
  }

  SmartBeaconTier? get activeSmartTier {
    if (!smartBeaconEnabled || smartTiers.isEmpty) return null;
    final speed = mySpeed ?? 0;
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

  int get beaconIntervalNow => locationMode == 'network'
      ? beaconNetInterval
      : (activeSmartTier?.intervalSec ?? beaconInterval);

  int get beaconMinDistNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minDistM ?? 0);

  int get beaconMinTurnNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minTurnDeg ?? 0);

  double get beaconTurnDeg => _turnDot.deviationDeg;

  int get beaconSecsSinceLast {
    final s = DateTime.now().difference(_lastBeacon).inSeconds;
    return s > 0 ? s : 0;
  }

  double get beaconDistToGoM {
    final need = beaconMinDistNow;
    if (need <= 0 || !myHasFix) return 0;
    final d = need - beaconDistMovedM;
    return d > 0 ? d : 0;
  }

  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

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

  String networkSymbol = '';

  void setNetworkSymbol(String v) {
    networkSymbol = v;
    persist();
    _notify();
  }

  String get beaconSymbolNow {
    final tier = activeSmartTier;
    if (tier != null && tier.symbol.isNotEmpty) return tier.symbol;
    if (locationMode == 'network' && networkSymbol.isNotEmpty) {
      return networkSymbol;
    }
    return mySymbol;
  }

  void setBeaconEnabled(bool v) {
    if (v &&
        !ensureConsent(beaconConsentScopes,
            then: () => setBeaconEnabled(true))) {
      return;
    }
    if (v && !beaconEnabled) _resetTripMileage();
    beaconEnabled = v;
    persist();
    _notify();
  }

  void setBeaconInterval(int seconds) {
    beaconInterval = seconds < 5 ? 5 : seconds;
    persist();
    _notify();
  }

  void setBeaconNetInterval(int seconds) {
    beaconNetInterval = seconds < 30 ? 30 : seconds;
    persist();
    _notify();
  }

  void setBeaconIncludeSpeed(bool v) {
    beaconIncludeSpeed = v;
    persist();
    _notify();
  }

  void setBeaconIncludeSats(bool v) {
    beaconIncludeSats = v;
    persist();
    _notify();
  }


  OnAirInfo get onAirInfo =>
      OnAirInfo(freq: onAirFreq, mode: onAirMode, extra: onAirExtra);

  bool get onAirVisible => (aprsIsOn || acnOn) && isValidCallsign(myCall);

  bool get onAirServerUp => isUp(srcAprsIs) || isUp(srcAcn);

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

  void setOnAirOn(bool v) {
    if (onAirOn == v) return;
    onAirOn = v;
    persist();
    _notify();
    if (v) _publishOnAirNow();
  }

  void setOnAirTtlMinutes(int v) {
    final n = v.clamp(1, 1440);
    if (onAirTtlMinutes == n) return;
    onAirTtlMinutes = n;
    persist();
    _notify();
  }

  void setOnAirMaxKm(int v) {
    final n = v.clamp(0, 20000);
    if (onAirMaxKm == n) return;
    onAirMaxKm = n;
    persist();
    _notify();
  }

  void setOnAirLegacyCompat(bool v) {
    if (onAirLegacyCompat == v) return;
    onAirLegacyCompat = v;
    persist();
    _notify();
  }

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
    persist();
    _notify();
    _publishOnAirNow();
    return true;
  }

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
    persist();
    _notify();
    _publishOnAirNow();
    _updateNotification();
    return true;
  }

  bool _publishOnAirNow() {
    if (!onAirOn || onAirFreq.isEmpty) return false;
    if (!canAutoBeacon) return false;
    sendBeacon();
    return true;
  }


  List<Tle> get satTles {
    final all = <String>[for (final c in satCustomTles) c, satTleText].join('\n');
    if (_satTlesOf != all) {
      _satTlesOf = all;
      _satTles = all.trim().isEmpty ? const [] : Tle.parseList(all);
    }
    return _satTles;
  }

  bool addSatCustomTle(String blob) {
    final lines = blob
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trimRight())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    if (lines.length < 3) return false;
    final t = Tle.parse(lines[0], lines[1], lines[2]);
    if (t == null) return false;
    final name = normalizeSatName(t.name);
    if (name.isEmpty) return false;
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != name) c,
      '${t.name}\n${t.line1}\n${t.line2}',
    ];
    _satTlesOf = '';
    persist();
    _notify();
    return true;
  }

  void removeSatCustomTle(String name) {
    final n = normalizeSatName(name);
    final before = satCustomTles.length;
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != n) c,
    ];
    if (satCustomTles.length == before) return;
    if (normalizeSatName(satName) == n) {
      satName = '';
      satPassIndex = 0;
    }
    _satTlesOf = '';
    persist();
    _notify();
  }

  bool satIsCustom(String name) {
    final n = normalizeSatName(name);
    for (final c in satCustomTles) {
      if (normalizeSatName(c.split('\n').first) == n) return true;
    }
    return false;
  }

  Tle? get satSelected {
    if (satName.isEmpty) return null;
    for (final t in satTles) {
      if (normalizeSatName(t.name) == satName) return t;
    }
    return null;
  }

  static const Duration satPassWindow = Duration(days: 3);

  List<SatPass> _satPasses = const [];
  String _satPassesKey = '';

  List<SatPass> satPasses() {
    final t = satSelected;
    if (t == null) return const [];
    final lat = myLat;
    final lng = myLng;
    if (lat == null || lng == null) return const [];
    final now = DateTime.now().toUtc();
    final key = '$satName|${lat.toStringAsFixed(2)}|${lng.toStringAsFixed(2)}'
        '|${now.millisecondsSinceEpoch ~/ 60000}';
    if (key == _satPassesKey) return _satPasses;
    _satPassesKey = key;
    const lookback = Duration(minutes: 20);
    final all = passesWithin(
      t,
      lat,
      lng,
      from: now.subtract(lookback),
      within: satPassWindow + lookback,
      minElevationDeg: 10,
    );
    _satPasses = [
      for (final p in all)
        if (!p.los.isBefore(now)) p,
    ];
    return _satPasses;
  }

  SatPass? get satPickedPass {
    final list = satPasses();
    if (list.isEmpty) return null;
    final i = satPassIndex.clamp(0, list.length - 1);
    return list[i];
  }

  SatPass? satNextPass() => satPickedPass;

  void setSatPassIndex(int i) {
    if (i == satPassIndex) return;
    satPassIndex = i < 0 ? 0 : i;
    persist();
    _notify();
    if (satQsoOn) _publishOnAirNow();
  }

  SatQso? get satQso {
    if (!satQsoOn) return null;
    final p = satPickedPass;
    if (p == null) return null;
    return SatQso.of(satName, p.tca);
  }

  void setSatQsoOn(bool v) {
    if (satQsoOn == v) return;
    satQsoOn = v;
    persist();
    _notify();
    if (v) _publishOnAirNow();
  }

  void setSatelliteMode(bool v) {
    if (satelliteMode == v) return;
    satelliteMode = v;
    if (v) {
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.sheet);
    }
    applySavedTheme();
    persist();
    _notify();
    _updateNotification();
  }

  void setSatPath(String v) {
    final t = v.trim().toUpperCase();
    if (satPath == t) return;
    satPath = t;
    persist();
    _notify();
  }

  void setSatTone(String v) {
    final t = v.trim();
    if (satTone == t) return;
    satTone = t;
    persist();
    _notify();
  }

  void setSatFreqs({double? up, double? down}) {
    bool ok(double? x) => x != null && x > 0 && x <= 6000;
    var changed = false;
    if (ok(up) && satUpMhz != up) {
      satUpMhz = up!;
      changed = true;
    }
    if (ok(down) && satDownMhz != down) {
      satDownMhz = down!;
      changed = true;
    }
    if (!changed) return;
    persist();
    _notify();
  }

  void setSatName(String name) {
    final n = normalizeSatName(name);
    if (n == satName) return;
    satName = n;
    satPassIndex = 0;
    persist();
    _notify();
    if (satQsoOn) _publishOnAirNow();
  }

  static const List<String> satFavoriteDefaults = [
    'ISS',
    'NO-84',
    'PSAT',
    'PCSAT',
    'SO-50',
    'AO-91',
    'AO-92',
    'PO-101',
    'DIWATA',
    'AO-27',
    'FOX-1',
  ];

  bool isSatFavorite(String name) =>
      satFavorites.contains(normalizeSatName(name));

  void toggleSatFavorite(String name) {
    final n = normalizeSatName(name);
    if (n.isEmpty) return;
    if (satFavorites.contains(n)) {
      satFavorites = [
        for (final f in satFavorites)
          if (f != n) f,
      ];
    } else {
      satFavorites = [...satFavorites, n];
    }
    persist();
    _notify();
  }

  void setSatAutoDoppler(bool v) {
    if (satAutoDoppler == v) return;
    satAutoDoppler = v;
    persist();
    _notify();
  }

  void selectSatPass(String name, DateTime aos) {
    setSatName(name);
    final list = satPasses();
    final i = list.indexWhere((p) => p.aos.isAtSameMomentAs(aos));
    if (i >= 0) setSatPassIndex(i);
  }

  Future<bool> syncSatEphemeris() async {
    if (satSyncing) return false;
    satSyncing = true;
    satError = '';
    _notify();
    try {
      final text = await httpSend(
        'GET',
        Uri.parse(
          'https://celestrak.org/NORAD/elements/gp.php?GROUP=amateur&FORMAT=tle',
        ),
        timeout: const Duration(seconds: 25),
      );
      final list = Tle.parseList(text);
      if (list.isEmpty) {
        satError = 'empty';
        return false;
      }
      satTleText = text;
      satSyncedAt = DateTime.now().toUtc().toIso8601String();
      if (satFavorites.isEmpty) {
        final fav = <String>[];
        for (final t in list) {
          final n = normalizeSatName(t.name);
          if (n.isEmpty || fav.contains(n)) continue;
          if (satFavoriteDefaults.any((k) => n.contains(k))) fav.add(n);
        }
        satFavorites = fav;
        if (satName.isEmpty && fav.isNotEmpty) satName = fav.first;
      }
      if (satName.isNotEmpty && satSelected == null) satName = '';
      persist();
      return true;
    } catch (e) {
      satError = '$e';
      return false;
    } finally {
      satSyncing = false;
      _notify();
    }
  }

  void setBeaconIncludeCourse(bool v) {
    beaconIncludeCourse = v;
    persist();
    _notify();
  }

  void setAprsStatusText(String v) {
    aprsStatusText = v;
    persist();
    _notify();
  }

  void setBeaconIncludeBattery(bool v) {
    beaconIncludeBattery = v;
    persist();
    _notify();
  }


  double? beaconPowerW;

  double? beaconAntennaHeightFt;

  double? beaconGainDb;

  double? beaconAltOverrideM;


  void setBeaconAltOverride(double? m) {
    beaconAltOverrideM = m;
    persist();
    _notify();
  }

  void setBeaconPower(double? w) {
    beaconPowerW = w;
    persist();
    _notify();
  }

  void setBeaconAntennaHeight(double? ft) {
    beaconAntennaHeightFt = ft;
    persist();
    _notify();
  }

  void setBeaconGain(double? db) {
    beaconGainDb = db;
    persist();
    _notify();
  }

  bool get hasPhg =>
      beaconPowerW != null ||
      beaconAntennaHeightFt != null ||
      beaconGainDb != null;

  String get phgPreview {
    if (!hasPhg) return '';
    return AprsPhg.encode(
      watts: beaconPowerW ?? 0,
      heightFeet: beaconAntennaHeightFt ?? 0,
      gainDb: beaconGainDb ?? 0,
    );
  }

  double? get effectiveAltM => beaconAltOverrideM ?? myAlt;

  String get autoAltExtension {
    final a = effectiveAltM;
    if (a == null || a < 0) return '';
    final ft = (a / 0.3048).round().clamp(0, 999999);
    return '/A=${ft.toString().padLeft(6, '0')}';
  }

  void setBeaconIncludeHr(bool v) {
    beaconIncludeHr = v;
    persist();
    _notify();
  }

  void setBeaconIncludeTripMileage(bool v) {
    beaconIncludeTripMileage = v;
    persist();
    _notify();
  }

  void setBeaconIncludeTotalMileage(bool v) {
    beaconIncludeTotalMileage = v;
    persist();
    _notify();
  }

  void setBeaconForceCoarse(bool v) {
    beaconForceCoarse = v;
    _log(
      LogLevel.warn,
      '信标',
      v
          ? '已打开「强制接受网络定位自动上报」：粗定位期间也会自动发射'
          : '已关闭「强制接受网络定位自动上报」：粗定位期间自动上报暂停',
    );
    persist();
    _notify();
    _updateNotification();
  }

  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    persist();
    _notify();
  }

  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    bleHr.forget();
    persist();
    _notify();
  }

  Future<bool> setGarminOn(bool v) async {
    if (!v) {
      garmin.stop();
      garminOn = false;
      persist();
      _notify();
      return true;
    }
    final url = extractLiveTrackUrl(garminUrl);
    if (url == null) return false;
    final ok = await garmin.start(url);
    garminOn = ok;
    if (ok) garminUrl = url;
    persist();
    _notify();
    return ok;
  }

  void setFilter(double lat, double lng, int radiusKm) {
    filterLat = lat;
    filterLng = lng;
    filterRadius = radiusKm < 10 ? 10 : radiusKm;
    if (filterRadius >= 5000) AchievementCenter.instance.unlock('bigRadius');
    persist();
    _notify();
    _refreshFilter();
  }

  void _refreshFilter() {
    final newFilter = filterString;
    if (isUp(srcAprsIs) && aprs.connected && _lastFilter != newFilter) {
      aprs.filter = newFilter;
      _log(LogLevel.info, '连接', '过滤规则变更，仅重连 APRS-IS: $newFilter');
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
      unawaited(_connectAprsIs());
    }
    if (acnConnected && acnLink.filter != newFilter) {
      _log(LogLevel.info, 'APRSNETCN', '过滤规则变更，重连: $newFilter');
      unawaited(reconnectAcn());
    }
  }

  void refreshAprsFilter() => _refreshFilter();

  String get filterString {
    var f =
        'r/${filterLat.toStringAsFixed(2)}/${filterLng.toStringAsFixed(2)}/$filterRadius';
    final calls = chatGroups
        .map((g) => g.groupCall.trim().toUpperCase())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    for (var i = 0; i < calls.length; i += 5) {
      final end = i + 5 < calls.length ? i + 5 : calls.length;
      f += ' b/${calls.sublist(i, end).join('/')}';
    }
    if (igateEnabled && igateTwoWay) f += ' t/m';
    return f;
  }

  static const Map<String, List<String>> countryCallPrefixes = {
    'CN': ['B'],
    'KR': ['HL', 'DS', 'D7', '6K', '6L', '6M'],
    'JP': [
      'JA',
      'JB',
      'JC',
      'JD',
      'JE',
      'JF',
      'JG',
      'JH',
      'JI',
      'JJ',
      'JK',
      'JL',
      'JM',
      'JN',
      'JO',
      'JP',
      'JQ',
      'JR',
      'JS',
    ],
    'US': ['K', 'W', 'N', 'A'],
    'CA': ['VE', 'VA', 'VY'],
    'GB': ['G', 'M', '2', 'M6', '2E'],
    'DE': ['D', 'DL'],
    'FR': ['F'],
    'IT': ['I'],
    'ES': ['EA', 'EB', 'EC'],
    'RU': ['R', 'UA', 'UB', 'UC'],
    'AU': ['VK'],
    'NZ': ['ZL', 'ZM'],
    'BR': ['PY'],
    'AR': ['LU'],
    'MX': ['XE'],
    'ZA': ['ZS'],
    'IN': ['VU'],
    'TH': ['HS', 'E2'],
    'SG': ['9V'],
    'MY': ['9M', '9W'],
    'ID': ['YB', 'YC', 'YE'],
    'PH': ['DU', 'DV', '4F', '4G'],
    'TW': ['BV', 'BM', 'BN', 'BO'],
    'HK': ['VR'],
    'MO': ['XX'],
    'CN-UNKNOWN': [],
  };

  static const Map<String, String> countryNames = {
    'CN': '中国',
    'KR': '韩国',
    'JP': '日本',
    'US': '美国',
    'CA': '加拿大',
    'GB': '英国',
    'DE': '德国',
    'FR': '法国',
    'IT': '意大利',
    'ES': '西班牙',
    'RU': '俄罗斯',
    'AU': '澳大利亚',
    'NZ': '新西兰',
    'BR': '巴西',
    'AR': '阿根廷',
    'MX': '墨西哥',
    'ZA': '南非',
    'IN': '印度',
    'TH': '泰国',
    'SG': '新加坡',
    'MY': '马来西亚',
    'ID': '印度尼西亚',
    'PH': '菲律宾',
    'TW': '台湾',
    'HK': '香港',
    'MO': '澳门',
  };

  void _checkStationAchievement() {
    if (stations.length >= 500) {
      AchievementCenter.instance.reach('flowerWorld', stations.length);
    }
  }

  final Set<String> guideSeen = {};

  bool isGuideSeen(String id) => guideSeen.contains(id);

  void markGuideSeen(String id) {
    if (!guideSeen.add(id)) return;
    persist();
  }

  void resetGuides() {
    if (guideSeen.isEmpty) return;
    guideSeen.clear();
    persist();
  }

  static const int historyLimit = 8;

  final List<String> packetSearchHistory = [];

  final List<String> serverHistory = [];

  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? serverHistory : packetSearchHistory;

  void rememberInput(InputHistory which, String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    final list = historyOf(which);
    if (list.isNotEmpty && list.first == v) return;
    list.remove(v);
    list.insert(0, v);
    if (list.length > historyLimit) list.removeRange(historyLimit, list.length);
    persist();
    _notify();
  }

  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    persist();
    _notify();
  }

  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    persist();
    _notify();
  }

  final List<String> receiveCountries = [];

  bool receiveOthers = false;

  void addReceiveCountry(String code) {
    if (receiveCountries.contains(code)) return;
    receiveCountries.add(code);
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion();
    _notify();
  }

  void removeReceiveCountry(String code) {
    receiveCountries.remove(code);
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion();
    _notify();
  }

  void setReceiveOthers(bool v) {
    receiveOthers = v;
    _matchCache.clear();
    persist();
    _refreshFilter();
    _bumpStationsVersion();
    _notify();
  }

  final Map<String, bool> _matchCache = {};
  bool _matchReceiveFilter(String call) {
    if (receiveCountries.isEmpty) return true;
    final up = call.toUpperCase();
    final cached = _matchCache[up];
    if (cached != null) return cached;
    var ok = false;
    for (final code in receiveCountries) {
      final prefixes = countryCallPrefixes[code];
      if (prefixes == null) continue;
      for (final p in prefixes) {
        if (up.startsWith(p)) {
          ok = true;
          break;
        }
      }
      if (ok) break;
    }
    _matchCache[up] = ok;
    return ok;
  }

  void clearMatchCache() => _matchCache.clear();

  static final RegExp _callRe = RegExp(
    r'^(?:\d{1}[A-Z]{1,2}|[A-Z]{1,2}\d{1,2})[A-Z]{1,3}$',
  );
  static final RegExp _hasLetter = RegExp(r'[A-Z]');
  static final RegExp _hasDigit = RegExp(r'\d');
  static final Map<String, bool> _callCache = {};
  static bool isValidCallsign(String raw) {
    final key = raw.toUpperCase();
    final cached = _callCache[key];
    if (cached != null) return cached;
    final base = key.split('-').first.trim();
    if (base.isEmpty || base.length < 3 || base.length > 7) {
      _callCache[key] = false;
      return false;
    }
    const bad = {
      'WIDE',
      'TCPIP',
      'APRS',
      'TRACE',
      'RELAY',
      'BEACON',
      'SAT',
      'CQ',
      'QST',
      'NOCALL',
      'UNKNOWN',
    };
    for (final b in bad) {
      if (base.startsWith(b)) {
        _callCache[key] = false;
        return false;
      }
    }
    if (!_callRe.hasMatch(base)) {
      _callCache[key] = false;
      return false;
    }
    final ok = _hasLetter.hasMatch(base) && _hasDigit.hasMatch(base);
    _callCache[key] = ok;
    return ok;
  }

  bool stationAllowed(String call) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx < 0) return _matchReceiveFilter(call) || receiveOthers;
    return stationAllowedFor(stations[idx]);
  }

  bool stationAllowedFor(Station s) {
    if (s.favorite || s.manual) return true;
    if (_matchReceiveFilter(s.call)) return true;
    if (receiveOthers) {
      final tg = s.typeGroup;
      return tg == TypeGroup.infra ||
          tg == TypeGroup.wx ||
          tg == TypeGroup.fmo ||
          s.isAprslocusStation;
    }
    return false;
  }

  StationFilter stationFilter = const StationFilter();

  bool applyFilterToMap = false;

  final Set<TypeGroup> mapHiddenTypes = <TypeGroup>{};

  void toggleMapHiddenType(TypeGroup g) {
    if (!mapHiddenTypes.remove(g)) mapHiddenTypes.add(g);
    persist();
  }

  void clearMapHiddenTypes() {
    if (mapHiddenTypes.isEmpty) return;
    mapHiddenTypes.clear();
    persist();
  }

  void setStationFilter(StationFilter f) {
    if (f.key == stationFilter.key) return;
    stationFilter = f;
    _bumpStationsVersion();
    persist();
  }

  void setApplyFilterToMap(bool v) {
    if (v == applyFilterToMap) return;
    applyFilterToMap = v;
    _bumpStationsVersion();
    persist();
  }

  bool mapOnlyOnAir = false;

  void setMapOnlyOnAir(bool v) {
    if (v == mapOnlyOnAir) return;
    mapOnlyOnAir = v;
    _bumpStationsVersion();
    persist();
  }

  void setMaxPackets(int n) {
    maxPackets = n < 100 ? 100 : n;
    if (packets.length > maxPackets) {
      packets.removeRange(maxPackets, packets.length);
    }
    persist();
    _notify();
  }

  void setMaxTrackPts(int n) {
    maxTrackPts = n < 20 ? 20 : n;
    for (final s in stations) {
      if (s.track.length > maxTrackPts) {
        s.track = s.track.sublist(s.track.length - maxTrackPts);
      }
    }
    if (myTrack.length > maxTrackPts) {
      myTrack.removeRange(0, myTrack.length - maxTrackPts);
    }
    _bumpStationsVersion();
    persist();
    _notify();
  }

  void setMaxStations(int n) {
    maxStations = n < 50 ? 50 : n;
    if (stations.length > maxStations) {
      stations.sort((a, b) {
        final aKeep = a.favorite || a.manual;
        final bKeep = b.favorite || b.manual;
        if (aKeep != bKeep) return aKeep ? -1 : 1;
        return b.lastHeard.compareTo(a.lastHeard);
      });
      final keepers = stations.where((s) => s.favorite || s.manual).length;
      final needRemove = stations.length - maxStations;
      final canRemove = stations.length - keepers;
      if (needRemove > 0 && canRemove > 0) {
        final doRemove = needRemove < canRemove ? needRemove : canRemove;
        stations.removeRange(stations.length - doRemove, stations.length);
      }
      _bumpStationsVersion();
      _saveStations();
    }
    persist();
    _notify();
  }

  void setStationRetentionDays(int n) {
    stationRetentionDays = n.clamp(0, 3650);
    persist();
    _notify();
  }

  int get prunableStationCount {
    if (stationRetentionDays <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: stationRetentionDays),
      now: DateTime.now(),
    ).length;
  }

  int prunableStationCountFor(int days) {
    if (days <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: days),
      now: DateTime.now(),
    ).length;
  }

  List<Station> _prunableStations(
      {required Duration maxAge, required DateTime now}) {
    final cutoff = now.subtract(maxAge);
    final self = myFullCall.toUpperCase();
    return stations
        .where((s) => !s.favorite && !s.manual)
        .where((s) => s.call.toUpperCase() != self)
        .where((s) => s.lastHeard.isBefore(cutoff))
        .toList();
  }

  int pruneOldStations([int? days]) {
    final d = (days ?? stationRetentionDays);
    if (d <= 0) return 0;
    final doomed = _prunableStations(
      maxAge: Duration(days: d),
      now: DateTime.now(),
    );
    if (doomed.isEmpty) return 0;
    final calls = doomed.map((s) => s.call).toSet();
    stations.removeWhere((s) => calls.contains(s.call));
    _bumpStationsVersion();
    _saveStations();
    _notify();
    return calls.length;
  }

  void _autoPruneStations() {
    if (stationRetentionDays <= 0) return;
    final n = pruneOldStations(stationRetentionDays);
    if (n > 0) {
      _log(LogLevel.info, '数据维护', '自动清理 ${stationRetentionDays} 天前的台站：$n 个');
    }
  }

  bool connected = false;

  bool get msgLinkUp => dataSourceMsg == srcK10
      ? k10GlobalTxReady : isUp(dataSourceMsg);
  bool connecting = false;
  ConnStatus _conn = const ConnStatus(ConnPhase.idle);

  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    _conn = ConnStatus(phase, arg: arg, seconds: seconds);
    _notify();
  }

  String get connInfo => _conn.localized(l10n);
  bool passcodeInvalid = false;
  bool _igateIsVerified = false;

  String dataSource = 'aprsis';

  String dataSourceMsg = 'aprsis';

  List<String> posTxExtra = <String>[];

  bool advChannels = false;

  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    persist();
    _notify();
    _updateNotification();
  }

  bool posTxHas(String src) => posTxTargets.contains(src);

  final Set<String> enabledSources = {srcAprsIs};

  final Map<String, bool> _linkUp = {};

  bool igateEnabled = false;

  bool igateTwoWay = false;

  bool igateAllowOwn = false;

  int igateOwnDropped = 0;

  String igateLastRfReject = '';

  int igateRfSeen = 0;

  final Set<String> _gatedWaypoints = <String>{};


  int igateGated = 0;

  int igateToRf = 0;

  int igateDupDropped = 0;

  final GateDedupe _igateDedupe = GateDedupe();

  final HeardList _heard = HeardList();

  final TncLink tnc = TncLink();

  final K10Link k10 = K10Link();

  final AudioLink audio = AudioLink();

  final PkwdwplLink pkwdwpl = PkwdwplLink();

  final NmeaGpsLink nmeaGps = NmeaGpsLink();

  final BoxLink box = BoxLink();

  bool get usingTnc => dataSource == 'tnc';

  bool get usingAudio => dataSource == 'audio';

  bool get aprsIsOn => enabledSources.contains(srcAprsIs);
  bool get tncOn => enabledSources.contains(srcTnc);
  bool get audioOn => enabledSources.contains(srcAudio);
  bool get pkwdwplOn => enabledSources.contains(srcPkwdwpl);

  bool get nmeaGpsOn => enabledSources.contains(srcNmeaGps);

  bool get icomLanOn => audioOn && audio.config.source == AudioSource.icomLan;

  bool get audioDeviceOn => audioOn && audio.config.source == AudioSource.device;

  bool get isIcomLanTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.icomLan;

  bool get isIcomLanTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.icomLan;

  bool get isAudioDeviceTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.device;

  bool get isAudioDeviceTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.device;

  BlacklistHit? blacklistHit;

  DateTime? _blacklistNext;

  MinVersion? minVersionLimit;

  DateTime? _minVersionNext;

  bool _minVersionFetched = false;

  bool get versionBlocked => minVersionLimit?.blocks(appVersion) ?? false;

  String get minVersionRequired =>
      versionBlocked ? (minVersionLimit?.minVersion ?? '') : '';

  bool dataNoticeAccepted = false;

  bool pendingDataNotice = false;

  void acceptDataNotice() {
    dataNoticeAccepted = true;
    pendingDataNotice = false;
    persist();
    unawaited(toggleConnect());
  }

  void declineDataNotice() {
    pendingDataNotice = false;
    _notify();
  }

  final ConsentStore consent = ConsentStore();

  Set<ConsentScope> pendingConsent = {};

  VoidCallback? _consentThen;

  bool hasConsent(ConsentScope s) => consent.has(s);

  Set<ConsentScope> get beaconConsentScopes {
    final s = <ConsentScope>{};
    if (dataSource == srcK10) return {ConsentScope.rf};
    if (aprsIsOn || acnOn) s.add(ConsentScope.internet);
    if (tncOn || audioOn || _k10GlobalTxArmed) s.add(ConsentScope.rf);
    return s;
  }

  bool get consentSatisfied => consent.hasAll(beaconConsentScopes);

  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then}) {
    final miss = want.where((s) => !consent.has(s)).toSet();
    if (miss.isEmpty) return true;
    pendingConsent = miss;
    _consentThen = then;
    _notify();
    return false;
  }

  bool ensureRfConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.rf}, then: then);

  bool ensureIgateConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.igate, ConsentScope.rf}, then: then);

  Future<void> acceptConsent(Set<ConsentScope> picked) async {
    final want = pendingConsent;
    await consent.grant(picked, kTermsVersion);
    pendingConsent = {};
    final then = _consentThen;
    _consentThen = null;
    _log(LogLevel.info, '同意', '已签署上传/发射单独同意（$kTermsVersion）');
    _notify();
    if (consent.hasAll(want)) then?.call();
  }

  void declineConsent() {
    pendingConsent = {};
    _consentThen = null;
    _notify();
  }

  Future<void> revokeConsent(ConsentScope s) async {
    await consent.revoke(s, kTermsVersion);
    if (s == ConsentScope.rf) k10.stopAutoBeacon();
    if (s == ConsentScope.rf || s == ConsentScope.igate) {
      _clearRfSession();
      igateEnabled = false;
      igateTwoWay = false;
      persist();
    }
    pendingConsent = {};
    _consentThen = null;
    if (!consentSatisfied) beaconArmed = false;
    _log(LogLevel.info, '同意', '已撤回单独同意（${s.id}）');
    _notify();
    _updateNotification();
  }

  Future<void> clearConsentLog() async {
    await consent.clearLog();
    _notify();
  }

  void debugGrantConsent([Iterable<ConsentScope>? scopes]) {
    consent.debugGrant(scopes ?? ConsentScope.values);
    _notify();
  }

  void debugBattery(int level, {bool? charging}) {
    _battery = level;
    _charging = charging;
    _checkLowBattery();
  }

  int connectNoServerSeq = 0;

  bool get connectBlockedNoServer =>
      aprsIsOn &&
      aprs.server.trim().isEmpty &&
      (aprs.wsUrl == null || aprs.wsUrl!.trim().isEmpty);

  void markConnectNoServer() {
    connectNoServerSeq++;
    _notify();
  }

  bool agentNoticeAccepted = false;

  bool pendingAgentNotice = false;

  void acceptAgentNotice() {
    agentNoticeAccepted = true;
    pendingAgentNotice = false;
    persist();
    setAgentEnabled(true);
  }

  void declineAgentNotice() {
    pendingAgentNotice = false;
    _notify();
  }

  bool? agentAllow;
  bool agentAllowed = false;

  bool agentAuthChecking = false;

  bool pendingAgentAuth = false;

  bool _agentAllowFetched = false;

  DateTime? _agentAllowNext;

  Future<void> recheckAgentAllow({bool force = false}) async {
    try {
      final cached = await AgentAllow.cached();
      var al = cached;
      final last = await AgentAllow.lastChecked();
      final due = force ||
          !_agentAllowFetched ||
          last == null ||
          DateTime.now().difference(last) > AgentAllow.kRefresh;
      if (due) {
        final fresh = await AgentAllow.fetch();
        if (fresh != null) {
          al = fresh;
          _agentAllowFetched = true;
        }
      }
      final ok = al?.allows(myFullCall) ?? false;
      agentAllow = al == null ? null : ok;
      final changed = ok != agentAllowed;
      agentAllowed = ok;
      if (changed) {
        _log(LogLevel.info, '智能体',
            ok ? '本机已获智能体授权' : '本机未获智能体授权（呼号不在白名单）');
        _notify();
      }
      if (!ok && AgentService.instance.config.enabled) {
        AgentService.instance.config.enabled = false;
        unawaited(AgentService.instance.saveConfig());
        _notify();
      }
    } catch (_) {
    }
  }

  Future<bool> submitAgentAuthApplication() async {
    agentAuthChecking = true;
    _notify();
    await recheckAgentAllow(force: true);
    agentAuthChecking = false;
    final ok = agentAllowed;
    if (ok) {
      pendingAgentAuth = false;
      setAgentEnabled(true);
    }
    _notify();
    return ok;
  }

  void dismissAgentAuth() {
    pendingAgentAuth = false;
    _notify();
  }

  void setAgentEnabled(bool v) {
    if (v && !agentNoticeAccepted) {
      pendingAgentNotice = true;
      _notify();
      return;
    }
    if (v && !agentAllowed) {
      pendingAgentAuth = true;
      _notify();
      unawaited(recheckAgentAllow(force: true).then((_) {
        if (agentAllowed && pendingAgentAuth) {
          pendingAgentAuth = false;
          setAgentEnabled(true);
        }
      }));
      return;
    }
    AgentService.instance.config.enabled = v;
    unawaited(AgentService.instance.saveConfig());
    _notify();
  }

  bool _blacklistFetched = false;

  Future<void> recheckBlacklist({bool force = false}) async {
    try {
      final cached = await Blacklist.cached();
      final id = await Blacklist.deviceId();
      final exempt = await Blacklist.localExempt();
      var bl = cached;
      final last = await Blacklist.lastChecked();
      final due = force ||
          !_blacklistFetched ||
          last == null ||
          DateTime.now().difference(last) > Blacklist.kRefresh;
      if (due) {
        final fresh = await Blacklist.fetch();
        if (fresh != null) {
          bl = fresh;
          _blacklistFetched = true;
        }
      }
      final hit = bl?.match(myFullCall, id, exemptSoft: exempt);
      final changed = (hit == null) != (blacklistHit == null) ||
          hit?.matched != blacklistHit?.matched;
      blacklistHit = hit;
      if (hit != null && changed) {
        _log(LogLevel.warn, '限制', '本机被远程限制名单命中（${hit.matched}）');
      }
      if (changed) _notify();
    } catch (_) {
    }
  }

  Future<void> recheckMinVersion({bool force = false}) async {
    try {
      final cached = await MinVersion.cached();
      var mv = cached;
      final last = await MinVersion.lastChecked();
      final due = force ||
          !_minVersionFetched ||
          last == null ||
          DateTime.now().difference(last) > MinVersion.kRefresh;
      if (due) {
        final fresh = await MinVersion.fetch();
        if (fresh != null) {
          mv = fresh;
          _minVersionFetched = true;
        }
      }
      final before = versionBlocked;
      final beforeMin = minVersionRequired;
      minVersionLimit = mv;
      if (versionBlocked != before || minVersionRequired != beforeMin) {
        if (versionBlocked) {
          _log(LogLevel.warn, '版本',
              '本机版本 $appVersion 低于官网最低版本 $minVersionRequired');
        }
        _notify();
      }
    } catch (_) {
    }
  }

  bool get boxOn => box.config.enabled;

  bool get k10On => k10.config.enabled;

  bool get canK10Transmit => !_disposed &&
      k10.receivingAprs &&
      blacklistHit == null &&
      !versionBlocked &&
      hasConsent(ConsentScope.rf);

  bool rfDigipeater = false;
  int rfWideLimit = 1;
  String? _rfRelaySource;
  bool _k10AutoRfAck = false;
  bool rfFeedbackEnabled = false;
  Set<String> rfForwardCalls = {};
  RfStatus rfFeedback = RfStatus.idle;
  RfStatus rfMessageFeedback = RfStatus.idle;
  RfStatus rfRelayStatus = RfStatus.idle;
  String? _rfFeedbackGate;
  int _rfEpoch = 0;
  bool _k10ForwardArmed = false;

  String get rfRelaySource => _rfRelaySource ?? activeRfSource ??
      (_k10RfReady ? srcK10 : srcTnc);

  String rfFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfFeedback, _rfFeedbackGate);
  String rfMessageFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfMessageFeedback, _rfAckPeer);
  String rfRelayStatusText(AppLocalizations s) =>
      _rfStatusText(s, rfRelayStatus);

  static String _rfStatusText(AppLocalizations s, RfStatus status,
      [String? peer]) {
    final label = switch (status) {
      RfStatus.idle => '',
      RfStatus.waitingIngress => s.k10RfWaitIngress,
      RfStatus.ingress => s.k10RfIngress,
      RfStatus.noIngress => s.k10RfNoIngress,
      RfStatus.waitingAck => s.k10RfWaitAck,
      RfStatus.ack => s.k10RfAck,
      RfStatus.rej => s.k10RfRej,
      RfStatus.noAck => s.k10RfNoAck,
      RfStatus.txAccepted => s.k10RfTxAccepted,
      RfStatus.txUnconfirmed => s.k10RfTxUnconfirmed,
    };
    return peer != null && label.isNotEmpty ? '$label · $peer' : label;
  }
  final _rfRelayDedupe = GateDedupe();
  final Map<String, HeardList> _rfHeard = {};
  final _internetHeard = HeardList(ttl: const Duration(minutes: 30));
  final _igatePositions = <String, ({String line, DateTime at})>{};
  static const _igatePositionTtl = Duration(minutes: 30);

  void _observeInternetForGate(String line) {
    final src = RfRelay.source(line);
    if (src == null) return;
    if (Igate.directInternet(line)) _internetHeard.heard(src);
    if (!RfRelay.position(line) || Igate.noRfGateMarker(line)) return;
    final now = DateTime.now();
    _igatePositions.remove(src);
    _igatePositions[src] = (line: line, at: now);
    _igatePositions.removeWhere((_, p) => now.difference(p.at) >= _igatePositionTtl);
    while (_igatePositions.length > 256) {
      _igatePositions.remove(_igatePositions.keys.first);
    }
  }
  final Map<String, DateTime> _lastRfRelay = {};
  int get pendingK10AckCount => k10.aprsSettings.pendingAckCount;
  int get pendingK10TxCount => k10.aprsSettings.pendingTxCount;
  final Map<String, int> rfRelayCounts = {};
  String rfRelayLastDecision = '';

  void _recordRfRelay(String reason) {
    if (_disposed) return;
    rfRelayCounts.update(reason, (n) => n + 1, ifAbsent: () => 1);
    rfRelayLastDecision = reason;
    _notify();
  }

  void _clearK10Acks() => k10.aprsSettings.cancelScheduled();

  int _rfGapSeconds(String source, K10AprsSnapshot? snapshot) {
    final gap = source == srcK10
        ? int.tryParse(snapshot?.config.value(K10AprsField.gap) ?? '') ?? 60
        : 15;
    return gap > 15 ? gap : 15;
  }

  String? _rfBeaconKey;
  DateTime? _rfBeaconAt;
  String? _rfAckPeer, _rfAckId;
  DateTime? _rfAckAt;

  bool get rfAutoAck => switch (rfRelaySource) {
    srcTnc => tnc.config.autoAck,
    srcAudio => audio.config.autoAck,
    _ => _k10AutoRfAck,
  };

  void setRfRelaySource(String source) {
    if (!const [srcTnc, srcAudio, srcK10].contains(source) || _rfRelaySource == source) return;
    _clearRfSession();
    _k10WorkMode = K10WorkMode.custom;
    _rfRelaySource = source;
    _notify();
  }

  void setRfOptions({bool? digi, bool? ack, bool? feedback,
      Set<String>? calls, int? wideLimit}) {
    _rfRelaySource ??= rfRelaySource;
    final epoch = _rfEpoch;
    final source = rfRelaySource;
    void resume() {
      if (_disposed || _rfEpoch != epoch || rfRelaySource != source) return;
      setRfOptions(digi: digi, ack: ack, feedback: feedback,
          calls: calls, wideLimit: wideLimit);
    }
    if ((digi == true || (calls?.isNotEmpty ?? false)) &&
        !ensureIgateConsent(resume)) return;
    if (ack == true && !ensureRfConsent(resume)) return;
    if (ack == true && source == srcK10 &&
        k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.autoReply) != '0') {
      _recordRfRelay('native-auto-reply-on');
      return;
    }
    _rfEpoch++;
    _clearK10Acks();
    rfDigipeater = digi ?? rfDigipeater;
    if (wideLimit != null && wideLimit >= 1 && wideLimit <= 7) {
      rfWideLimit = wideLimit;
    }
    if (ack != null) {
      switch (rfRelaySource) {
        case srcTnc:
          tnc.config.autoAck = ack;
          unawaited(tnc.persistConfig());
        case srcAudio:
          audio.config.autoAck = ack;
          unawaited(audio.save());
        default:
          _k10AutoRfAck = ack;
      }
    }
    rfFeedbackEnabled = feedback ?? rfFeedbackEnabled;
    if (calls != null) rfForwardCalls = calls.where(RfRelay.validCall).toSet();
    if (!rfFeedbackEnabled) {
      _rfBeaconKey = null;
      _rfAckId = null;
      _rfAckAt = null;
      _rfAckPeer = null;
      rfFeedback = RfStatus.idle;
      rfMessageFeedback = RfStatus.idle;
      _rfFeedbackGate = null;
    }
    _notify();
  }

  void _clearRfSession() {
    _k10WorkMode = K10WorkMode.custom;
    _disarmK10Global();
    _clearK10Acks();
    rfRelayCounts.clear();
    rfRelayLastDecision = '';
    rfDigipeater = _k10AutoRfAck = rfFeedbackEnabled = false;
    _k10ForwardArmed = false;
    rfForwardCalls = {};
    rfWideLimit = 1;
    _rfHeard.clear();
    _rfRelayDedupe.clear();
    _lastRfRelay.clear();
    _rfBeaconKey = _rfAckId = null;
    _rfBeaconAt = _rfAckAt = null;
    _rfEpoch++;
    _rfFeedbackGate = _rfAckPeer = null;
    rfFeedback = rfMessageFeedback = rfRelayStatus = RfStatus.idle;
  }

  void _rfSessionEnded(String source) {
    if (!const [srcTnc, srcAudio, srcK10].contains(source)) return;
    _rfHeard.remove(source);
    if (rfRelaySource == source) {
      _clearRfSession();
    } else {
      _rfEpoch++;
    }
    if (source == srcK10) {
      _disarmK10Global();
      _k10WorkMode = K10WorkMode.custom;
      _clearK10Acks();
      _k10ForwardArmed = _k10AutoRfAck = false;
    }
  }

  void armK10Forwarding(bool enabled) {
    if (!enabled) {
      _rfSessionEnded(srcK10);
      _k10ForwardArmed = false;
      _notify();
      return;
    }
    final epoch = _rfEpoch;
    if (!k10On || !k10.connected || k10Mode != 'app') return;
    if (!ensureIgateConsent(() {
      if (!_disposed && _rfEpoch == epoch) armK10Forwarding(true);
    }) || !_k10RfReady) return;
    _k10ForwardArmed = true;
    _notify();
  }

  bool get k10ForwardArmed => _k10ForwardArmed;
  bool get canArmK10Forwarding => _k10RfReady;

  List<K10RfBlocker> get k10RfBlockers {
    final out = <K10RfBlocker>[];
    if (k10Mode != 'app') out.add(K10RfBlocker.mode);
    if (!k10.connected || !k10On) out.add(K10RfBlocker.link);
    if (!hasConsent(ConsentScope.rf)) out.add(K10RfBlocker.rfConsent);
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) {
      out.add(K10RfBlocker.noSnapshot);
      return out;
    }
    if (!snapshot.supportsTx) out.add(K10RfBlocker.firmware);
    if (!k10.aprsSettings.isCurrent(snapshot)) {
      out.add(K10RfBlocker.stale);
    }
    if (snapshot.config.value(K10AprsField.interval) != '0') {
      out.add(K10RfBlocker.interval);
    }
    if (_k10LocalCall == null) out.add(K10RfBlocker.call);
    if (k10.aprsSettings.txUncertain) out.add(K10RfBlocker.uncertain);
    return out;
  }
  bool get rfRelayReady => _rfSourceReady(rfRelaySource) &&
      hasConsent(ConsentScope.igate) &&
      (rfRelaySource != srcK10 || _k10ForwardArmed);

  String? get _k10LocalCall {
    final config = k10.aprsSettings.lastSnapshot?.config;
    if (config == null) return null;
    final call = config.value(K10AprsField.localCall).trim().toUpperCase();
    final ssid = int.tryParse(config.value(K10AprsField.localSsid));
    if (ssid == null || ssid < 0 || ssid > 15) return null;
    final full = ssid == 0 ? call : '$call-$ssid';
    return RfRelay.validCall(full) &&
        full == myFullCall.toUpperCase() ? full : null;
  }

  bool get _k10RfReady => k10Mode == 'app' && k10On && canK10Transmit &&
      _k10LocalCall != null &&
      k10.aprsSettings.lastSnapshot?.supportsTx == true &&
      k10.aprsSettings.isCurrent(k10.aprsSettings.lastSnapshot!) &&
      k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.interval) == '0' &&
      K10AprsTx.validPreamble(k10.aprsSettings.lastSnapshot!.config) &&
      !k10.aprsSettings.txUncertain;

  bool _rfSourceReady(String source) => !_disposed &&
      blacklistHit == null && !versionBlocked && hasConsent(ConsentScope.rf) &&
      switch (source) {
        srcTnc => tncOn && isUp(srcTnc) && tnc.connected && tnc.supportsTx,
        srcAudio => audioOn && isUp(srcAudio) && audio.connected && audio.config.txEnabled,
        srcK10 => _k10RfReady,
        _ => false,
      };

  void _relayRf(List<int> frame, String key, String source, bool Function() enabled,
      {bool gate = false, bool ack = false, K10TxPriority? priority,
        VoidCallback? onAccepted, Duration dedupe = const Duration(seconds: 60)}) {
    final now = DateTime.now();
    if (!_rfSourceReady(source) || !enabled()) {
      _recordRfRelay('not-ready');
      return;
    }
    if (frame.length < 16 ||
        frame.length > (source == srcK10 ? K10AprsTx.maxFrameLength : 330)) {
      _recordRfRelay('frame-size');
      return;
    }
    final cps = k10.aprsSettings;
    final snapshot = cps.lastSnapshot;
    if (source != srcK10) {
      final last = _lastRfRelay[source];
      if (last != null && now.difference(last).inSeconds < _rfGapSeconds(source, snapshot)) {
        _recordRfRelay('rate-limit');
        return;
      }
    }
    final dedupeKey = '$source:$key';
    if (!_rfRelayDedupe.accept(dedupeKey, window: dedupe)) {
      _recordRfRelay('duplicate');
      return;
    }
    final epoch = _rfEpoch;
    bool allowed() => _rfEpoch == epoch && _rfSourceReady(source) && enabled();
    unawaited(() async {
      try {
        if (!allowed()) throw K10AprsFailure.txCancelled;
        final String? error;
        if (source == srcK10) {
          final selected = priority ?? (ack ? K10TxPriority.ack :
              (gate ? K10TxPriority.gateMessage : K10TxPriority.digipeat));
          final request = cps.scheduleTransmit(snapshot!, frame,
              allowed: allowed, priority: selected, key: dedupeKey,
              lifetime: Duration(seconds: ack ? 65 :
                  (selected == K10TxPriority.digipeat ? 20 : 65)));
          _recordRfRelay(ack ? 'ack-queued' : 'tx-queued');
          await request;
          error = null;
        } else {
          _lastRfRelay[source] = now;
          error = source == srcTnc ? tnc.sendAx25(frame) :
              audio.sendAx25(frame, allowed: allowed);
        }
        if (error != null) throw StateError(error);
        if (_disposed || _rfEpoch != epoch) return;
        if (gate) {
          igateToRf++;
          igateLastReject = '';
        }
        packetsTx++;
        _lastTx = DateTime.now();
        _lastRfRelay[source] = _lastTx;
        rfRelayStatus = RfStatus.txAccepted;
        _recordRfRelay(ack ? 'ack-accepted' : 'tx-accepted');
        final line = Ax25.decodeToTnc2(frame) ?? key;
        _pushPacket(Packet(line, RfRelay.source(line) ?? myFullCall,
            'APRS', 'relay', _lastTx, source: source, info: l10n.k10RfTxAccepted));
        onAccepted?.call();
      } catch (e) {
        if (_disposed || _rfEpoch != epoch) return;
        if (e == K10AprsFailure.txCancelled || e == K10AprsFailure.busy ||
            e == K10AprsFailure.conflict) {
          _rfRelayDedupe.forget(dedupeKey);
          _recordRfRelay(e == K10AprsFailure.busy ? 'queue-full' : 'tx-cancelled');
        } else {
          rfRelayStatus = RfStatus.txUnconfirmed;
          _recordRfRelay('tx-error');
          _log(LogLevel.warn, _sourceName(source), '${l10n.k10RfTxUnconfirmed}: $e');
        }
      }
      if (!_disposed) _notify();
    }());
  }

  void _digiFrame(List<int> frame, String source) {
    if (!rfDigipeater || source != rfRelaySource) return;
    if (!_rfSourceReady(source) || (source == srcK10 && !_k10ForwardArmed) ||
        !hasConsent(ConsentScope.igate)) {
      _recordRfRelay('not-ready');
      return;
    }
    if (source == srcK10 && _k10AutoRfAck && (_k10ForwardArmed || k10GlobalTxReady)) {
      final line = Ax25.decodeToTnc2(frame);
      final colon = line?.indexOf(':') ?? -1;
      if (line != null && colon >= 0) {
        final info = line.substring(colon + 1);
        if (info.startsWith(':${myFullCall.padRight(9)}:') &&
            _digiAckRe.hasMatch(info)) {
          _recordRfRelay('local-message-ack');
          return;
        }
      }
    }
    final limit = rfWideLimit;
    final out = RfRelay.digipeat(frame, myFullCall.toUpperCase(),
        maxWide: limit,
        maxLength: source == srcK10 ? K10AprsTx.maxFrameLength : 330);
    if (out == null) {
      _recordRfRelay('path-or-frame-rejected');
      return;
    }
    final key = RfRelay.rfKey(frame);
    if (key != null) _relayRf(out, key, source,
        () => rfDigipeater && rfRelaySource == source && rfWideLimit == limit &&
            (source != srcK10 || _k10ForwardArmed) &&
            hasConsent(ConsentScope.igate));
  }

  void _gatePacket(String line, String source, {String? associatedRecipient}) {
    final heard = _rfHeard[source]?.active() ?? <String>{};
    final src = RfRelay.source(line);
    void reject(String reason) {
      igateLastReject = reason;
      _recordRfRelay('gate-$reason');
    }
    if (src == null || Igate.noRfGateMarker(line)) {
      reject('invalid-or-no-rf-gate');
      return;
    }
    if (heard.contains(src)) {
      reject('sender-heard-rf');
      return;
    }
    final position = RfRelay.position(line);
    String? recipient = associatedRecipient;
    if (position) {
      if (recipient == null && (!rfForwardCalls.contains(src) || heard.isEmpty)) {
        reject('position-not-allowed');
        return;
      }
    } else {
      final decision = Igate.toRf(tnc2: line, heardOnRf: heard,
          myFullCall: myFullCall, allowMessages: true);
      if (!decision.ok) {
        reject(decision.reason);
        return;
      }
      recipient = Igate.messageAddressee(line.substring(line.indexOf(':') + 1));
    }
    if (recipient != null &&
        (!heard.contains(recipient) || _internetHeard.contains(recipient))) {
      reject('recipient-not-local-rf-only');
      return;
    }
    final out = RfRelay.thirdParty(line, myFullCall.toUpperCase(),
        rfHeader: source == srcK10 ? 'APALOC' : pathFor(source));
    final key = RfRelay.key(line);
    if (out == null || key == null) {
      reject('invalid-third-party');
      return;
    }
    final frame = Ax25.encodeTnc2(out);
    if (frame == null) {
      reject('invalid-frame');
      return;
    }
    final target = recipient;
    bool stillEligible() {
      final current = _rfHeard[source];
      if (current?.contains(src) == true) return false;
      if (target != null &&
          (current?.contains(target) != true || _internetHeard.contains(target))) {
        return false;
      }
      if (position && target == null &&
          (!rfForwardCalls.contains(src) || (current?.active().isEmpty ?? true))) {
        return false;
      }
      return true;
    }
    _relayRf(frame, key, source, () => igateEnabled && igateTwoWay &&
        _igateIsVerified && !passcodeInvalid &&
        rfRelaySource == source && hasConsent(ConsentScope.igate) &&
        (source != srcK10 || _k10ForwardArmed) && stillEligible(),
        gate: true,
        priority: position ? K10TxPriority.gatePosition : K10TxPriority.gateMessage,
        dedupe: position ? const Duration(minutes: 5) : const Duration(seconds: 60),
        onAccepted: !position && target != null && source == srcK10 ? () {
          final cached = _igatePositions[src];
          if (cached != null &&
              DateTime.now().difference(cached.at) < _igatePositionTtl &&
              stillEligible()) {
            _gatePacket(cached.line, source, associatedRecipient: target);
          }
        } : null);
  }

  void _observeRf(String line, String normalized,
      {required bool rf, required String source}) {
    final local = myFullCall.toUpperCase();
    final src = RfRelay.source(normalized);
    if (src == null) return;
    final now = DateTime.now();
    if (rfFeedbackEnabled && _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds <= 120 &&
        RfRelay.key(line) == _rfBeaconKey) {
      final gate = !rf && source == srcAprsIs
          ? RfRelay.receivingGate(line, local) : null;
      if (gate != null) {
        rfFeedback = RfStatus.ingress;
        _rfFeedbackGate = gate;
        _notify();
      }
    }
    final colon = normalized.indexOf(':');
    if (colon < 0 || _rfAckId == null || _rfAckAt == null ||
        now.difference(_rfAckAt!).inMinutes >= 5 || src != _rfAckPeer ||
        (!rf && source != srcAprsIs)) return;
    final body = normalized.substring(colon + 1);
    final prefix = ':${local.padRight(9)}:';
    if (body == '${prefix}ack$_rfAckId' ||
        body == '${prefix}rej$_rfAckId') {
      rfMessageFeedback = body.contains(':ack') ? RfStatus.ack : RfStatus.rej;
      _rfAckId = null;
      _notify();
    }
  }

  bool k10AutoFollow = false;

  int k10AutoIntervalSec = 300;

  String k10Mode = 'radio';
  K10WorkMode _k10WorkMode = K10WorkMode.custom;
  K10WorkMode get k10WorkMode => _k10WorkMode;
  bool _k10GlobalTxArmed = false;
  bool get k10GlobalTxReady => _k10GlobalTxArmed && _k10RfReady;
  bool get k10ScheduledByApp => _k10GlobalTxArmed &&
      (dataSource == srcK10 || dataSourceMsg == srcK10);
  String? _k10PreviousPos, _k10PreviousMsg;
  List<String>? _k10PreviousExtras;

  void _disarmK10Global({bool restoreRoutes = false}) {
    final wasArmed = _k10GlobalTxArmed;
    _k10GlobalTxArmed = false;
    enabledSources.remove(srcK10);
    if (wasArmed) {
      if (dataSource == srcK10) {
        beaconArmed = false;
        beaconEnabled = false;
      }
      _pendingTx.clear();
      _msgResendStopped.addAll(_msgResend.keys);
      _msgResend.clear();
      connected = dataSource != srcK10 && isUp(dataSource);
    }
    if (restoreRoutes) {
      if (dataSource == srcK10) dataSource = _k10PreviousPos ?? srcAprsIs;
      if (dataSourceMsg == srcK10) dataSourceMsg = _k10PreviousMsg ?? srcAprsIs;
      if (_k10PreviousExtras != null) {
        posTxExtra = _k10PreviousExtras!.where(enabledSources.contains).toList();
      }
      _k10PreviousPos = _k10PreviousMsg = null;
      _k10PreviousExtras = null;
    }
  }

  bool useK10ForMessages() {
    if (_disposed || k10PresetBlockers(K10WorkMode.bluetoothTnc).isNotEmpty ||
        !ensureRfConsent(useK10ForMessages)) return false;
    k10Mode = 'app';
    if (_k10WorkMode == K10WorkMode.radio) _k10WorkMode = K10WorkMode.custom;
    rfFeedbackEnabled = true;
    _routeK10Messages();
    _linkUp[srcK10] = k10.connected;
    _refreshConnected();
    _refreshFilter();
    persist();
    _notify();
    _updateNotification();
    return true;
  }

  void _routeK10Messages() {
    if (dataSourceMsg != srcK10) _k10PreviousMsg = dataSourceMsg;
    _pendingTx.clear();
    _msgResendStopped.addAll(_msgResend.keys);
    _msgResend.clear();
    _k10GlobalTxArmed = true;
    enabledSources.add(srcK10);
    dataSourceMsg = srcK10;
  }

  bool _k10PresetUsesTx(K10WorkMode mode) => const {
    K10WorkMode.bluetoothTnc, K10WorkMode.offlineDigi,
    K10WorkMode.offlineAck, K10WorkMode.twoWayGate,
  }.contains(mode);

  List<String> k10PresetBlockers(K10WorkMode mode) {
    if (mode == K10WorkMode.custom) return const [];
    final out = <String>[];
    if (!k10On || !k10.receivingAprs) out.add('link');
    if (_k10PresetUsesTx(mode)) {
      final snapshot = k10.aprsSettings.lastSnapshot;
      if (snapshot == null) {
        out.add('read-config');
      } else {
        if (!snapshot.supportsTx) out.add('firmware');
        if (!k10.aprsSettings.isCurrent(snapshot)) out.add('stale');
        if (snapshot.config.value(K10AprsField.interval) != '0') {
          out.add('native-interval-0');
        }
        if (_k10LocalCall == null) out.add('callsign-ssid');
        if (!K10AprsTx.validPreamble(snapshot.config)) out.add('preamble');
        if (mode == K10WorkMode.offlineAck &&
            snapshot.config.value(K10AprsField.autoReply) != '0') {
          out.add('native-auto-reply-off');
        }
        try {
          K10AprsTx.raw(snapshot.config, '>TEST');
        } catch (_) {
          out.add('aprs-header');
        }
      }
      if (k10.aprsSettings.txUncertain) out.add('tx-uncertain');
      if (blacklistHit != null || versionBlocked) out.add('blocked');
      if (k10.aprsSettings.busy) out.add('cps-busy');
    }
    return out;
  }

  bool applyK10WorkMode(K10WorkMode mode) {
    if (_disposed) return false;
    if (mode == K10WorkMode.custom) {
      _k10WorkMode = mode;
      _notify();
      return true;
    }
    if (k10PresetBlockers(mode).isNotEmpty) return false;
    final tx = _k10PresetUsesTx(mode);
    final gate = mode == K10WorkMode.receiveGate ||
        mode == K10WorkMode.twoWayGate;
    final forward = mode == K10WorkMode.offlineDigi ||
        mode == K10WorkMode.offlineAck || mode == K10WorkMode.twoWayGate;
    if ((gate || forward) && !ensureIgateConsent()) return false;
    if (tx && !ensureRfConsent()) return false;
    _clearRfSession();
    _disarmK10Global(restoreRoutes: true);
    k10.stopAutoBeacon();
    beaconArmed = false;
    beaconEnabled = false;
    k10Mode = tx ? 'app' : 'radio';
    _rfRelaySource = srcK10;
    _k10ForwardArmed = forward && _k10RfReady;
    rfDigipeater = mode == K10WorkMode.offlineDigi && _k10ForwardArmed;
    _k10AutoRfAck = mode == K10WorkMode.offlineAck && _k10ForwardArmed;
    rfFeedbackEnabled = tx;
    igateEnabled = gate;
    igateTwoWay = mode == K10WorkMode.twoWayGate && _k10ForwardArmed;
    _igateDedupe.clear();
    _heard.clear();
    if (mode == K10WorkMode.bluetoothTnc) {
      _k10PreviousPos = dataSource;
      _k10PreviousExtras = List<String>.of(posTxExtra);
      _routeK10Messages();
      dataSource = srcK10;
      posTxExtra = [];
    }
    _k10WorkMode = mode;
    _linkUp[srcK10] = k10.connected;
    _refreshConnected();
    _refreshFilter();
    persist();
    _notify();
    _updateNotification();
    return true;
  }

  bool k10AutoFeed = true;
  DateTime? _lastK10FeedAt;

  void setK10Mode(String v) {
    final m = v == 'app' ? 'app' : 'radio';
    if (k10Mode == m) return;
    if (rfRelaySource == srcK10) _clearRfSession();
    _disarmK10Global(restoreRoutes: true);
    _clearK10Acks();
    _k10WorkMode = K10WorkMode.custom;
    _k10ForwardArmed = _k10AutoRfAck = false;
    k10Mode = m;
    k10.stopAutoBeacon();
    persist();
    _notify();
  }

  void setK10AutoFeed(bool v) {
    if (k10AutoFeed == v) return;
    k10AutoFeed = v;
    persist();
    _notify();
  }

  void _maybeFeedK10Position() {
    if (k10Mode != 'radio' || !k10AutoFeed || !k10On || !k10.connected) return;
    if (!canK10Transmit) return;
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return;
    final now = DateTime.now();
    final last = _lastK10FeedAt;
    if (last != null && now.difference(last).inSeconds < 30) return;
    final lat = myLat, lng = myLng;
    if (lat == null || lng == null || !myPositionReportable) return;
    _lastK10FeedAt = now;
    unawaited(k10.aprsSettings
        .syncPosition(snapshot, K10AprsPhoneFix(lat, lng, myAlt))
        .catchError((_) {}));
  }

  bool _k10PositionReadyNow() =>
      myPositionReportable &&
      myLat != null &&
      myLng != null &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network');

  bool get _k10PositionReady =>
      myPositionReportable &&
      myLat != null &&
      myLng != null &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network');

  void setK10AutoFollow(bool v) {
    if (k10AutoFollow == v) return;
    k10AutoFollow = v;
    k10.stopAutoBeacon();
    persist();
  }

  void setK10AutoIntervalSec(int v) {
    final n = v.clamp(30, 3600);
    if (k10AutoIntervalSec == n) return;
    k10AutoIntervalSec = n;
    persist();
  }

  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {
    if (_disposed) return;
    final now = DateTime.now();
    _lastRfRelay[srcK10] = now;
    _noteRfTx(tnc2);
    _lastTx = now;
    packetsTx++;
    _pushPacket(Packet(
      tnc2,
      myFullCall,
      'APRS',
      kind,
      now,
      source: srcK10,
      info: info ?? '蓝牙 APRS 发射',
    ));
    _log(LogLevel.info, 'K10', '${l10n.k10RfTxAccepted}：${_trunc(tnc2)}');
    _notify();
  }

  void _noteRfTx(String line) {
    if (!rfFeedbackEnabled) return;
    final now = DateTime.now();
    if (RfRelay.position(line)) {
      _rfBeaconKey = RfRelay.key(line);
      _rfBeaconAt = now;
      rfFeedback = RfStatus.waitingIngress;
      _rfFeedbackGate = null;
    }
    final colon = line.indexOf(':');
    if (colon >= 0) {
      final message =
          _rfAckMsgRe.firstMatch(line.substring(colon + 1));
      if (message != null) {
        _rfAckPeer = message.group(1)!.trim();
        _rfAckId = message.group(2);
        _rfAckAt = now;
        rfMessageFeedback = RfStatus.waitingAck;
      }
    }
  }

  bool get _k10BackgroundTxClear {
    final cps = k10.aprsSettings;
    final last = _lastRfRelay[srcK10];
    return !cps.scheduledTxBusy && !cps.busy &&
        (last == null || DateTime.now().difference(last).inSeconds >=
            _rfGapSeconds(srcK10, cps.lastSnapshot));
  }

  void _tickK10Beacon() {
    final now = DateTime.now();
    if (_rfBeaconKey != null && _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds > 120) {
      _rfBeaconKey = null;
      if (rfFeedback == RfStatus.waitingIngress) {
        rfFeedback = RfStatus.noIngress;
        _notify();
      }
    }
    if (_rfAckId != null && _rfAckAt != null &&
        now.difference(_rfAckAt!).inMinutes >= 5) {
      _rfAckId = null;
      rfMessageFeedback = RfStatus.noAck;
      _notify();
    }
    if (k10ScheduledByApp || !k10.autoBeaconEnabled || k10AutoFollow ||
        !_k10BackgroundTxClear) return;
    unawaited(k10.tickAutoBeacon(
      DateTime.now(),
      intervalSeconds: k10AutoIntervalSec,
      allowed: () => k10On && canK10Transmit && !k10ScheduledByApp,
      positionReady: _k10PositionReadyNow,
      packet: (config) => K10AprsTx.beacon(
        config,
        myLat!,
        myLng!,
        ambiguity: beaconAmbiguity,
      ),
      onSent: (packet) => noteK10Tx(packet.preview),
    ));
  }

  void _k10FollowBeacon() {
    if (k10ScheduledByApp || !k10AutoFollow || !k10.autoBeaconEnabled || usingRf ||
        !_k10BackgroundTxClear) return;
    if (!k10On || !canK10Transmit || !_k10PositionReadyNow()) return;
    final snapshot = k10.autoBeaconSnapshot;
    if (snapshot == null) return;
    final K10AprsPacket packet;
    try {
      packet = K10AprsTx.beacon(
        snapshot.config,
        myLat!,
        myLng!,
        ambiguity: beaconAmbiguity,
      );
    } on FormatException {
      k10.stopAutoBeacon(failure: K10AprsFailure.txInvalid);
      return;
    }
    unawaited(() async {
      try {
        final sent = await k10.followBeacon(
          snapshot,
          packet,
          allowed: () => k10On && canK10Transmit && _k10PositionReadyNow() &&
              !k10ScheduledByApp,
        );
        if (sent) noteK10Tx(packet.preview);
      } catch (_) {}
    }());
  }

  bool get multiSource => enabledSources.length > 1;

  bool isUp(String src) => _linkUp[src] == true;

  bool get txSourceUp => isUp(dataSource);

  bool _rxSourceUp(String source) =>
      source == srcK10 ? k10On && k10.receivingAprs : isUp(source);

  bool get rxActive => _rxSourceUp(srcK10) || enabledSources.any(_rxSourceUp);

  String get rxSourceLabel {
    for (final s in [srcTnc, srcAudio, srcPkwdwpl, srcK10, srcAprsIs]) {
      if (s != dataSource && _rxSourceUp(s)) return _sourceName(s);
    }
    for (final s in [srcAprsIs, srcTnc, srcAudio, srcPkwdwpl, srcK10]) {
      if (_rxSourceUp(s)) return _sourceName(s);
    }
    return '—';
  }

  bool get readOnlyMode => !enabledSources.any(canTransmit);


  String? deviceBoundBy(String? deviceId) {
    if (deviceId == null || deviceId.isEmpty) return null;
    if (tnc.device?.id == deviceId) return srcTnc;
    if (pkwdwpl.device?.id == deviceId) return srcPkwdwpl;
    if (nmeaGps.device?.id == deviceId) return srcNmeaGps;
    if (box.device?.id == deviceId) return srcBox;
    if (k10.device?.id == deviceId) return srcK10;
    return null;
  }

  bool get tncPkwdwplConflict {
    final a = tnc.device?.id;
    return a != null && a.isNotEmpty && a == pkwdwpl.device?.id;
  }

  bool get anyLinkUp => enabledSources.any(isUp);

  String? get activeRfSource {
    if (usingRf && isUp(dataSource)) return dataSource;
    if (tncOn && isUp(srcTnc)) return srcTnc;
    if (audioOn && isUp(srcAudio)) return srcAudio;
    return null;
  }

  bool get igateReady => tncOn || audioOn || k10On || pkwdwplOn;

  bool get igateRfUp =>
      (tncOn && isUp(srcTnc)) ||
      (audioOn && isUp(srcAudio)) ||
      _rxSourceUp(srcK10) ||
      (pkwdwplOn && isUp(srcPkwdwpl));

  bool get igateActive => igateEnabled && igateRfUp && isUp(srcAprsIs) &&
      _igateIsVerified && !passcodeInvalid &&
      hasConsent(ConsentScope.igate) && hasConsent(ConsentScope.rf);

  String get igateIdleReason {
    if (!igateEnabled) return '';
    if (igateActive) {
      return (igateRfSeen > 0 && igateGated == 0 && igateBlocked > 0)
          ? 'all-rejected'
          : '';
    }
    if (!igateReady) return 'no-rf-source';
    if (!igateRfUp) return 'rf-down';
    if (!isUp(srcAprsIs)) return 'is-down';
    if (!_igateIsVerified || passcodeInvalid) return 'is-unverified';
    return 'consent-required';
  }

  String rfPathOf(String src) => src == srcK10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == srcAudio ? audio.config.path : tnc.config.path);

  bool get usingK10 => dataSource == srcK10;
  bool get usingRf => usingTnc || usingAudio || usingK10;

  bool get usingRfMsg =>
      dataSourceMsg == srcTnc || dataSourceMsg == srcAudio || dataSourceMsg == srcK10;

  String _sourceName(String s) => s == srcTnc
      ? 'TNC（电台）'
      : (s == srcAudio
          ? '音频（声卡）'
          : (s == srcAcn
              ? 'APRSNETCN'
              : (s == srcPkwdwpl
                  ? 'PKWDWPL（Kenwood）'
                  : (s == srcNmeaGps
                      ? '外接 GPS（蓝牙）'
                      : (s == srcK10 ? '泉盛 K10 Pro（BLE）' : 'APRS-IS')))));

  static const String srcAprsIs = 'aprsis';
  static const String srcTnc = 'tnc';
  static const String srcAudio = 'audio';

  static const String srcPkwdwpl = 'pkwdwpl';

  static const String srcK10 = 'k10';

  static const String srcNmeaGps = 'spp';

  static const String srcBox = 'box';

  static const String srcAcn = 'acn';

  static const Set<String> txCapableSources = {
    srcAprsIs,
    srcAcn,
    srcTnc,
    srcAudio,
    srcK10,
  };

  static bool canTransmit(String src) => txCapableSources.contains(src);

  String get txPath => pathFor(dataSource);

  String pathFor(String src) {
    final s0 = _normalizeSrc(src);
    if (s0 == srcK10) {
      final cfg = k10.aprsSettings.lastSnapshot?.config;
      if (cfg == null) return apalocToCall;
      final call = cfg.value(K10AprsField.destination).trim().toUpperCase();
      final ssid = int.tryParse(cfg.value(K10AprsField.destinationSsid)) ?? 0;
      final dest = ssid == 0 ? call : '$call-$ssid';
      final path = cfg.value(K10AprsField.path).trim().toUpperCase();
      return path.isEmpty ? dest : '$dest,$path';
    }
    if (s0 != srcTnc && s0 != srcAudio) return '$apalocToCall,TCPIP*';
    final p = (satelliteMode && satPath.trim().isNotEmpty)
        ? satPath.trim()
        : rfPathOf(s0).trim();
    final rawToCall = s0 == srcTnc ? tnc.config.toCall : audio.config.toCall;
    final toCall = normalizeToCall(rawToCall) ?? apalocToCall;
    final cleaned = p.replaceAll(_leadingCommaSpaceRe, '');
    return cleaned.isEmpty ? toCall : '$toCall,$cleaned';
  }

  String get txPathMsg => pathFor(dataSourceMsg);

  String lineForLink(String src, String raw) {
    final gt = raw.indexOf('>');
    if (gt <= 0) return raw;
    final colon = raw.indexOf(':', gt);
    if (colon < 0) return raw;
    if (raw.substring(0, gt).trim() != myFullCall) return raw;
    final want = pathFor(src);
    if (raw.substring(gt + 1, colon) == want) return raw;
    return '${raw.substring(0, gt)}>$want${raw.substring(colon)}';
  }

  void _notePosTxLink(String src) {
    if (advChannels || !canTransmit(src) || posTxExtra.contains(src)) return;
    posTxExtra = <String>[...posTxExtra, src];
  }

  Future<void> toggleSource(String src, bool on) async {
    final s0 = _normalizeSrc(src);
    if (s0 == srcK10) {
      if (!on) { _disarmK10Global(); _clearK10Acks(); }
      _refreshConnected();
      _notify();
      return;
    }
    if (on) {
      if (enabledSources.contains(s0)) return;
      enabledSources.add(s0);
      _notePosTxLink(s0);
    } else {
      if (!enabledSources.contains(s0)) return;
      if (enabledSources.length <= 1) {
        _log(LogLevel.warn, '连接', '至少要保留一个数据来源');
        return;
      }
      enabledSources.remove(s0);
      if (dataSource == s0) {
        dataSource =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSource);
      }
      if (dataSourceMsg == s0) {
        dataSourceMsg =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSourceMsg);
      }
      if (posTxExtra.contains(s0)) {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    }
    if (s0 == srcTnc || s0 == srcAudio) {
      _igateDedupe.clear();
      _heard.clear();
    }
    _reconcileSources();
    persist();
    _notify();
    _updateNotification();
  }

  Future<void> toggleIcomLan(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.icomLan;
      audio.config.source = AudioSource.icomLan;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!_userDisconnected) await _connectAudio();
      }
    } else {
      if (icomLanOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  Future<void> toggleAudioDevice(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.device;
      audio.config.source = AudioSource.device;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!_userDisconnected) await _connectAudio();
      }
    } else {
      if (audioDeviceOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  Future<void> setTxIcomLan({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.icomLan;
    audio.config.source = AudioSource.icomLan;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!_userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.device;
    audio.config.source = AudioSource.device;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!_userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  void ensureSourceEnabled(String src) {
    final s0 = _normalizeSrc(src);
    if (enabledSources.contains(s0)) return;
    enabledSources.add(s0);
    _notePosTxLink(s0);
    _log(LogLevel.info, '连接', '${_sourceName(s0)} 已加入数据来源（设备页手动连接）');
    persist();
    _notify();
    _updateNotification();
  }


  void adoptDeviceLink(String src, bool up) {
    final s0 = _normalizeSrc(src);
    if (!up) _rfSessionEnded(s0);
    if (up) ensureSourceEnabled(s0);
    _setLinkUp(s0, up);
    _notify();
    _updateNotification();
  }

  void adoptBoxLink(bool up) {
    _setLinkUp(srcBox, up);
    _notify();
  }

  void adoptK10Link(bool up) {
    if (up) _stopK10Reconnect();
    if (!up) _rfSessionEnded(srcK10);
    _setLinkUp(srcK10, up);
    _notify();
    _updateNotification();
  }

  Future<String?> guardDeviceConnect(String src) async {
    final s0 = _normalizeSrc(src);
    final wantId = _targetDeviceId(s0);
    if (s0 != srcBox &&
        wantId != null &&
        box.connected &&
        box.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '盒子正占用 ${box.device?.label}：已先断开盒子，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await box.disconnect(manual: false);
      _setLinkUp(srcBox, false);
    }
    if (s0 != srcNmeaGps &&
        wantId != null &&
        nmeaGps.connected &&
        nmeaGps.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '外接 GPS 正占用 ${nmeaGps.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await nmeaGps.disconnect(manual: false);
      _setLinkUp(srcNmeaGps, false);
    }
    if (s0 != srcK10 &&
        wantId != null &&
        k10.connected &&
        k10.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        'K10 Pro 正占用 ${k10.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await k10.disconnect(manual: false);
      _setLinkUp(srcK10, false);
    }
    if (s0 == srcK10) {
      final owner = deviceBoundBy(k10.device?.id);
      if (owner != null && owner != srcK10) {
        k10.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcBox) {
      final owner = deviceBoundBy(box.device?.id);
      if (owner != null && owner != srcBox) {
        box.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcNmeaGps) {
      final owner = deviceBoundBy(nmeaGps.device?.id);
      if (owner != null && owner != srcNmeaGps) {
        nmeaGps.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (!tncPkwdwplConflict) return null;
    if (s0 == srcTnc) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
      return null;
    }
    if (s0 == srcPkwdwpl) {
      pkwdwpl.lastError = 'device-in-use';
      return 'device-in-use';
    }
    return null;
  }

  bool takeOverDeviceBinding(String src, TncDevice? device) {
    if (device == null || device.id.isEmpty) return false;
    final s0 = _normalizeSrc(src);
    final owner = deviceBoundBy(device.id);
    if (owner == null || owner == s0) return true;
    final radioPorts = (s0 == srcTnc && owner == srcPkwdwpl) ||
        (s0 == srcPkwdwpl && owner == srcTnc);
    final ownerBusy = owner == srcTnc ? tnc.connected : pkwdwpl.connected;
    if (!radioPorts || ownerBusy) return false;
    if (owner == srcTnc) {
      tnc.bind(null);
    } else {
      pkwdwpl.bind(null);
    }
    _log(
      LogLevel.info,
      '设备',
      '${_sourceName(owner)} 已断开：${device.label} 的绑定转给 '
          '${_sourceName(s0)}（无需手动解绑）',
    );
    _notify();
    return true;
  }

  void setTxSource(String src) {
    final s0 = _normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSource == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSource == srcK10 && s0 != srcK10) {
      _clearK10Acks();
      beaconArmed = false;
      beaconEnabled = false;
      _k10WorkMode = K10WorkMode.custom;
    }
    dataSource = s0;
    _log(LogLevel.info, '连接', '发射来源切换为 ${_sourceName(s0)}');
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  void togglePosTx(String src) {
    final s0 = _normalizeSrc(src);
    if (usingK10 || s0 == srcK10) return;
    if (posTxHas(s0)) {
      if (s0 == dataSource) {
        if (posTxExtra.isEmpty) return;
        dataSource = posTxExtra.removeAt(0);
      } else {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    } else {
      if (!enabledSources.contains(s0) || !canTransmit(s0)) return;
      posTxExtra = [...posTxExtra, s0];
    }
    _log(LogLevel.info, '连接',
        '位置/状态报文发射链路：${posTxTargets.map(_sourceName).join(' + ')}');
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  List<String> get posTxTargets {
    if (dataSource == srcK10) return [srcK10];
    if (advChannels) {
      return <String>[
        dataSource,
        ...posTxExtra.where((s) => s != dataSource && s != srcK10),
      ];
    }
    final out = <String>[
      if (isUp(dataSource)) dataSource,
      for (final s in enabledSources)
        if (s != dataSource && s != srcK10 && canTransmit(s) && isUp(s)) s,
    ];
    return out.isEmpty ? <String>[dataSource] : out;
  }

  void setTxMsgSource(String src) {
    final s0 = _normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSourceMsg == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSourceMsg == srcK10 || s0 == srcK10) {
      _clearK10Acks();
      _pendingTx.clear();
      _msgResendStopped.addAll(_msgResend.keys);
      _msgResend.clear();
      _k10WorkMode = K10WorkMode.custom;
    }
    dataSourceMsg = s0;
    _log(LogLevel.info, '连接', '消息发射来源切换为 ${_sourceName(s0)}');
    persist();
    _notify();
    _updateNotification();
  }

  String _normalizeSrc(String src) {
    if (src == srcAcn) return srcAcn;
    if (src == srcTnc) return srcTnc;
    if (src == srcAudio) return srcAudio;
    if (src == srcPkwdwpl) return srcPkwdwpl;
    if (src == srcNmeaGps) return srcNmeaGps;
    if (src == srcBox) return srcBox;
    if (src == srcK10) return srcK10;
    return srcAprsIs;
  }

  String? _targetDeviceId(String src) {
    switch (src) {
      case srcTnc:
        return tnc.device?.id;
      case srcPkwdwpl:
        return pkwdwpl.device?.id;
      case srcNmeaGps:
        return nmeaGps.device?.id;
      case srcBox:
        return box.device?.id;
      case srcK10:
        return k10.device?.id;
      default:
        return null;
    }
  }

  Future<void> _reconcileSources() async {
    final wasActive = anyLinkUp || _connectingAll;
    if (!aprsIsOn && isUp(srcAprsIs)) {
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
    }
    if (!tncOn && isUp(srcTnc)) await tnc.disconnect(manual: false);
    if (!audioOn && isUp(srcAudio)) await audio.disconnect(manual: false);
    if (!pkwdwplOn && isUp(srcPkwdwpl)) {
      await pkwdwpl.disconnect(manual: false);
    }
    if (!nmeaGpsOn && isUp(srcNmeaGps)) {
      await nmeaGps.disconnect(manual: false);
    }
    if (!k10On && isUp(srcK10)) {
      await k10.disconnect(manual: false);
    }
    if (!acnOn && isUp(srcAcn)) _dropAcn();
    _setLinkUp(srcTnc, tnc.connected);
    _setLinkUp(srcAudio, audio.connected);
    _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    _setLinkUp(srcNmeaGps, nmeaGps.connected);
    _setLinkUp(srcK10, k10.connected);
    if (wasActive && !_userDisconnected) await _connect();
  }

  void _refreshConnected() {
    final sourceStale = !enabledSources.contains(dataSource) ||
        (dataSource == srcAprsIs && !aprsIsOn);
    if (dataSource != srcK10 && !isUp(dataSource) && sourceStale) {
      final alt = _firstUpTxSource(exclude: dataSource);
      if (alt != null) dataSource = alt;
    }
    final msgStale = !enabledSources.contains(dataSourceMsg) ||
        (dataSourceMsg == srcAprsIs && !aprsIsOn);
    if (dataSourceMsg != srcK10 && !isUp(dataSourceMsg) && msgStale) {
      final alt = _firstUpTxSource(exclude: dataSourceMsg);
      if (alt != null) dataSourceMsg = alt;
    }
    connected = dataSource == srcK10 ? k10GlobalTxReady : isUp(dataSource);
  }

  String? _firstUpTxSource({required String exclude}) {
    for (final s in enabledSources) {
      if (s == exclude || s == srcK10 || !canTransmit(s) || !isUp(s)) continue;
      return s;
    }
    return null;
  }

  @visibleForTesting
  void debugSetLinkUp(String src, bool up) => _setLinkUp(src, up);

  @visibleForTesting
  void debugPlannedLinkChange({required bool disconnecting}) =>
      _plannedLinkChange(disconnecting: disconnecting);

  @visibleForTesting
  void debugSetFreshFix() => _pendingSavedPos = false;

  @visibleForTesting
  void debugFeedLine(String line) =>
      _onAprsLine(line, rf: false, source: srcAprsIs);

  @visibleForTesting
  void debugAgeSubNotify(String ruleId, Duration ago) {
    if (!_subNotifiedAt.containsKey(ruleId)) return;
    _subNotifiedAt[ruleId] = DateTime.now().subtract(ago);
  }

  @visibleForTesting
  void debugSetSavedPosPending() => _pendingSavedPos = true;

  @visibleForTesting
  void debugSyncSteps() => _syncSteps();

  void _plannedLinkChange({required bool disconnecting}) {
    _userDisconnected = disconnecting;
    beaconArmed = false;
    if (disconnecting) {
      _stopK10Reconnect();
      _clearRfSession();
    }
  }

  void _setLinkUp(String src, bool up) {
    if (src == srcAprsIs && !up) _igateIsVerified = false;
    if (!up) _rfSessionEnded(src);
    final wasConnected = connected;
    _linkUp[src] = up;
    _refreshConnected();
    if (connected != wasConnected) _notify();
  }

  bool blockedByConflict(String src) =>
      _normalizeSrc(src) == srcPkwdwpl && tncPkwdwplConflict;

  bool _permanentlyDown(String src) {
    switch (_normalizeSrc(src)) {
      case srcTnc:
        return tnc.device == null ||
            tnc.lastError == TncStatus.noDevice ||
            tnc.lastError == TncStatus.unsupported;
      case srcAudio:
        return audio.lastError == 'unsupported';
      case srcPkwdwpl:
        return blockedByConflict(srcPkwdwpl) ||
            pkwdwpl.device == null ||
            pkwdwpl.lastError == 'no-device' ||
            pkwdwpl.lastError == 'unsupported' ||
            pkwdwpl.lastError == 'device-in-use';
      case srcBox:
        return box.device == null ||
            box.lastError == BoxStatus.noDevice ||
            box.lastError == BoxStatus.unsupported ||
            box.lastError == 'device-in-use';
      case srcNmeaGps:
        return nmeaGps.device == null ||
            nmeaGps.lastError == NmeaGpsStatus.noDevice ||
            nmeaGps.lastError == NmeaGpsStatus.unsupported ||
            nmeaGps.lastError == 'device-in-use';
      case srcK10:
        return k10.device == null ||
            k10.lastError == K10Status.noDevice ||
            k10.lastError == K10Status.unsupported ||
            k10.lastError == 'device-in-use';
      default:
        return false;
    }
  }

  bool get _allExpectedLinksUp {
    if (boxOn && !box.connected && !_permanentlyDown(srcBox)) return false;
    return enabledSources.where((s) => s != srcK10).every(
        (s) => isUp(s) || blockedByConflict(s) || _permanentlyDown(s));
  }

  void _scheduleReconnectIfNeeded() {
    if (_disposed || _userDisconnected) return;
    if (_allExpectedLinksUp) return;
    _scheduleReconnect();
  }

  String coordDatum = 'wgs84';

  String coordFormat = 'dec';

  CoordFormat get coordFmt => coordFormatOf(coordFormat);

  void setCoordFormat(String v) {
    final n = coordFormatName(coordFormatOf(v));
    if (n == coordFormat) return;
    coordFormat = n;
    notifyListeners();
    persist();
  }

  bool mapCenterCoord = false;

  void setMapCenterCoord(bool v) {
    if (v == mapCenterCoord) return;
    mapCenterCoord = v;
    notifyListeners();
    persist();
  }

  bool darkMode = false;

  bool weatherEnabled = true;

  bool noticeBanner = true;

  void setWeatherEnabled(bool v) {
    weatherEnabled = v;
    persist();
    _notify();
  }


  String locale = '';

  String uiMaterial = '';

  void setUiMaterial(String v) {
    final n = uiMaterialOf(v);
    uiMaterial = uiMaterialName(n);
    applySavedTheme();
    persist();
    _notify();
  }

  UiMaterial get uiMaterialValue => uiMaterialOf(uiMaterial);

  String uiLayout = '';

  void setUiLayout(String v) {
    uiLayout = uiLayoutName(uiLayoutOf(v));
    satelliteMode = false;
    liteMode = false;
    lightMode = false;
    applySavedTheme();
    persist();
    _notify();
  }

  UiLayout get uiLayoutValue => uiLayoutOf(uiLayout);

  AppMode get appMode {
    if (satelliteMode) return AppMode.satellite;
    if (liteMode) return AppMode.lite;
    if (lightMode) return AppMode.light;
    return uiLayoutValue == UiLayout.sheet ? AppMode.sheet : AppMode.classic;
  }

  void setAppMode(AppMode m) {
    if (m == appMode) return;
    if (m == AppMode.classic) {
      satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.classic);
    } else if (m == AppMode.sheet) {
      satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else if (m == AppMode.lite) {
      satelliteMode = false;
      lightMode = false;
      liteMode = true;
    } else if (m == AppMode.light) {
      satelliteMode = false;
      liteMode = false;
      lightMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else {
      liteMode = false;
      lightMode = false;
      satelliteMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    }
    applySavedTheme();
    persist();
    _notify();
    _updateNotification();
  }

  bool liteMode = false;

  bool lightMode = false;

  final Set<String> featuresOff = <String>{};

  bool featureOn(String id) =>
      !liteMode && !lightMode && !featuresOff.contains(id);

  bool featureEnabled(AppFeature f) => featureOn(f.id);

  bool get cloudSyncOn => featureEnabled(AppFeature.cloudSync);

  void setFeature(String id, bool on) {
    if (appFeatureById(id) == null) return;
    final changed = on ? featuresOff.remove(id) : featuresOff.add(id);
    if (!changed) return;
    persist();
    _notify();
  }

  void setLiteMode(bool v) {
    if (liteMode == v) return;
    liteMode = v;
    if (v) {
      satelliteMode = false;
      lightMode = false;
    }
    applySavedTheme();
    persist();
    _notify();
  }

  void setLocale(String lang) {
    locale = lang;
    TranslateService.instance.setUiLocale(lang);
    persist();
    _notify();
  }

  double uiScale = 1.0;

  String settingsLayout = 'list';

  void setSettingsLayout(String v) {
    final t = v == 'classic' ? 'classic' : 'list';
    if (settingsLayout == t) return;
    settingsLayout = t;
    persist();
    _notify();
  }

  void setUiScale(double v) {
    uiScale = v.clamp(0.85, 1.3);
    persist();
    _notify();
  }

  int reloadTick = 0;

  void reloadUi() {
    reloadTick++;
    persist();
    _notify();
  }

  String themeColor = '';

  void setDarkMode(bool v) {
    darkMode = v;
    applySavedTheme();
    persist();
    _notify();
  }

  void setHeatLevel(int v) {
    heatLevel = v.clamp(0, 2);
    persist();
    _notify();
  }

  void setMapLabelsAlways(bool v) {
    mapLabelsAlways = v;
    persist();
    _notify();
  }

  void setMapRecentHours(int v) {
    final n = v < 0 ? 0 : (v > 72 ? 72 : v);
    if (mapRecentHours == n) return;
    mapRecentHours = n;
    persist();
    _notify();
  }

  void setMapFollowMode(int v) {
    final n = v.clamp(0, 2);
    if (n == mapFollowMode) return;
    mapFollowMode = n;
    persist();
  }

  void setStationSort(String v) {
    if (!stationSorts.contains(v) || v == stationSort) return;
    stationSort = v;
    persist();
    _notify();
  }

  void setThemeColor(String hex) {
    final v = hex.trim().replaceAll('#', '').toUpperCase();
    themeColor = v;
    final tc = ThemeController.instance;
    final a = tc.active;
    if (a.overridesColor('primary') && !a.builtin) {
      a.colors['primary'] = v;
      tc.upsert(a);
    }
    applySavedTheme();
    persist();
    _notify();
  }

  Color? get themeColorValue {
    final h = themeColor.trim().replaceAll('#', '');
    if (h.length != 6) return null;
    final v = int.tryParse(h, radix: 16);
    if (v == null) return null;
    return Color(0xFF000000 | v);
  }

  void applySavedTheme() {
    C.material = uiMaterialValue;
    C.layout = uiLayoutValue;
    C.liteMode = liteMode;
    C.lightMode = lightMode;
    ThemeController.instance.applyColors(
      isDark: darkMode,
      legacyPrimary: themeColorValue,
    );
  }

  int get themeRevision => ThemeController.instance.revision;

  bool useSimLocation = false;

  void setUseSimLocation(bool v) {
    useSimLocation = v;
    if (v) {
      unawaited(MotionService.instance.stop());
      unawaited(startTracking());
      if (myLat == null || myLng == null) {
        setMyPosition(39.9042, 116.4074);
      } else {
        myHasFix = true;
        _pendingSavedPos = false;
        locStatus = '模拟位置';
        _syncFilterToPosition();
      }
    } else {
      locStatus = '未定位';
      startTracking();
    }
    persist();
    _notify();
  }

  String locationMode = 'gps_network';

  int gpsIntervalSec = 1;
  static const gpsSampleChoices = <int>[1, 2, 3, 5, 10, 30];

  bool gpsAdaptive = true;

  void setGpsIntervalSec(int v) {
    if (!gpsSampleChoices.contains(v)) return;
    gpsIntervalSec = v;
    _gpsAdaptive.reset();
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    persist();
    _notify();
  }

  void setGpsAdaptive(bool v) {
    if (gpsAdaptive == v) return;
    gpsAdaptive = v;
    _gpsAdaptive.reset();
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    persist();
    _notify();
  }

  void _adaptGpsSampling({
    required double lat,
    required double lng,
    required double speed,
    required double accuracy,
  }) {
    if (!gpsAdaptive || powerSave || locationMode == 'network') return;
    if (nmeaGpsSupplying || (garmin.on && garmin.fresh)) return;
    final ms = _gpsAdaptive.update(
      at: DateTime.now(),
      lat: lat,
      lng: lng,
      speedMps: speed.isFinite && speed >= 0 ? speed : null,
      accuracyM: accuracy > 0 ? accuracy : null,
      userSec: gpsIntervalSec,
    );
    if (ms != null) unawaited(loc.setSampling(ms));
  }

  static const int powerSaveGpsSec = 30;

  bool powerSave = false;

  bool powerSaveNotice = true;

  bool lowBatteryAsk = true;

  void setLowBatteryAsk(bool v) {
    if (lowBatteryAsk == v) return;
    lowBatteryAsk = v;
    if (v) _lowBatteryWarned = -1;
    persist();
    _notify();
  }

  void setPowerSaveNotice(bool v) {
    if (powerSaveNotice == v) return;
    powerSaveNotice = v;
    persist();
    _notify();
  }

  int get effectiveGpsIntervalSec =>
      powerSave && gpsIntervalSec < powerSaveGpsSec
          ? powerSaveGpsSec
          : gpsIntervalSec;

  void setPowerSave(bool v) {
    if (powerSave == v) return;
    powerSave = v;
    _gpsAdaptive.reset();
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    if (v) _lowBatteryWarned = -1;
    persist();
    _notify();
  }

  static const syncModes = ['off', 'manual', 'auto'];

  static const syncAutoChoices = [5, 15, 60];
  int syncAutoMinutes = 5;

  String syncMode = 'off';
  String syncAccount = '';
  String syncPassword = '';

  String syncToken = '';
  String syncDeviceId = '';
  String syncCall = '';

  bool syncMessagesOn = true;
  bool syncTracksOn = true;

  int syncMsgAt = 0;
  int syncPullAt = 0;
  int syncTrackAt = 0;

  bool syncMsgAllDone = false;

  String syncTrackSig = '{}';

  String syncServerSig = '{}';

  bool _syncBusy = false;
  DateTime _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool get syncBusy => _syncBusy;

  String get syncBase => SyncApi.baseFor(acnServer, acnHttpPort);

  SyncApi get syncApi => SyncApi(base: syncBase, token: syncToken);

  bool get syncReady => syncMode != 'off' && syncToken.isNotEmpty;

  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) {
    if (syncToken.isEmpty && syncCall.isEmpty) return;
    if (SyncApi.baseFor(oldServer, oldPort ?? acnHttpPort) == syncBase) return;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _notify();
    persist();
  }

  void setSyncMode(String v) {
    if (!syncModes.contains(v)) return;
    syncMode = v;
    persist();
    _notify();
  }

  void setSyncAutoMinutes(int v) {
    if (!syncAutoChoices.contains(v)) return;
    syncAutoMinutes = v;
    _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);
    persist();
    _notify();
  }

  void setSyncMessagesOn(bool v) {
    if (syncMessagesOn == v) return;
    syncMessagesOn = v;
    persist();
    _notify();
  }

  void setSyncTracksOn(bool v) {
    if (syncTracksOn == v) return;
    syncTracksOn = v;
    persist();
    _notify();
  }

  void setSyncAccount(String v) {
    syncAccount = v.trim();
    persist();
  }

  void setSyncPassword(String v) {
    syncPassword = v;
    persist();
  }

  Future<String> syncLogin() async {
    if (!cloudSyncOn) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (syncAccount.isEmpty || syncPassword.isEmpty) return 'missing-account';
    if (!await isHttpAvailable()) return 'no-http';
    final device =
        syncDeviceId.isNotEmpty ? syncDeviceId : await Blacklist.deviceId();
    syncDeviceId = device;
    try {
      final result = await SyncApi(base: syncBase).login(
        account: syncAccount.toLowerCase(),
        password: syncPassword,
        device: device,
        ver: appVersion,
        platform: _platformName(),
      );
      syncToken = result.token;
      syncCall = result.call;
      syncPassword = '';
      persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<void> syncLogout() async {
    if (syncToken.isNotEmpty) {
      try {
        await syncApi.logout();
      } catch (_) {}
    }
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncMsgAllDone = false;
    persist();
    _notify();
  }

  Future<Map<String, dynamic>> syncState() async {
    if (!cloudSyncOn) throw const SyncException('disabled');
    if (syncToken.isEmpty) throw const SyncException('need-login');
    return syncApi.state();
  }

  Future<String> syncPushMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final since = all ? 0 : syncMsgAt;
    final pending = <Map<String, dynamic>>[];
    for (final m in messages) {
      if (m.system) continue;
      if (!all && m.time.millisecondsSinceEpoch <= since) continue;
      pending.add(syncMessagePayload(m));
    }
    if (pending.isEmpty) return '';
    pending.sort((a, b) => (a['ts'] as int).compareTo(b['ts'] as int));
    try {
      final api = syncApi;
      for (var i = 0; i < pending.length; i += 400) {
        final end = math.min(i + 400, pending.length);
        final batch = pending.sublist(i, end);
        await api.pushMessages(batch);
        syncMsgAt = batch.last['ts'] as int;
        persist();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPullMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    try {
      final rows = await syncApi.pullMessages(all ? 0 : syncPullAt);
      if (rows.isEmpty) {
        if (all && !syncMsgAllDone) {
          syncMsgAllDone = true;
          persist();
        }
        return '';
      }
      final seen = {for (final m in messages) syncMessageId(m)};
      var newest = syncPullAt;
      var touched = false;
      for (final row in rows) {
        final stamp = (row['ts'] as num?)?.toInt() ?? 0;
        if (stamp > newest) newest = stamp;
        final mid = (row['mid'] as String?) ?? '';
        if (mid.isEmpty) continue;
        if (seen.contains(mid)) {
          final at = messages.indexWhere((m) => syncMessageId(m) == mid);
          if (at >= 0 && row['acked'] == true && !messages[at].acked) {
            messages[at].acked = true;
            touched = true;
          }
          continue;
        }
        seen.add(mid);
        final sent = (row['dir'] as String?) == 'out';
        final peer = (row['peer'] as String?) ?? '';
        messages.add(AprsMsg(
          sent ? myBaseCall : peer,
          sent ? peer : myFullCall,
          (row['text'] as String?) ?? '',
          DateTime.fromMillisecondsSinceEpoch(stamp),
          sent: sent,
          acked: row['acked'] == true,
          groupId: ((row['grp'] as String?) ?? '').isEmpty
              ? null
              : row['grp'] as String,
        ));
        touched = true;
      }
      syncPullAt = newest;
      if (all) syncMsgAllDone = true;
      persist();
      if (touched) {
        messages.sort((a, b) => b.time.compareTo(a.time));
        if (messages.length > 500) {
          messages.removeRange(500, messages.length);
        }
        await _saveMessagesNow();
        _notify();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPushTracks({bool all = false}) async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    final days = await store.loadAll();
    if (days.isEmpty) return '';
    final sig = _jsonMap(syncTrackSig);
    final today = TrackLogStore.dayKey(DateTime.now());
    final api = syncApi;
    try {
      final remote = <String, int>{};
      for (final row in await api.trackDays()) {
        final day = (row['day'] as String?) ?? '';
        if (day.isNotEmpty) {
          remote[day] = (row['points'] as num?)?.toInt() ?? 0;
        }
      }
      for (final day in days) {
        final count = day.points.length;
        if (count == 0) continue;
        if (!all &&
            day.day != today &&
            sig[day.day] == count &&
            (remote[day.day] ?? 0) >= count) {
          continue;
        }
        await api.pushTrack(
          day.day,
          [for (final point in day.points) point.toJson()],
        );
        sig[day.day] = count;
      }
      syncTrackSig = jsonEncode(sig);
      syncTrackAt = DateTime.now().millisecondsSinceEpoch;
      persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPullTracks() async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    try {
      final remote = await syncApi.trackDays();
      final sig = _jsonMap(syncServerSig);
      final mine = await store.dayKeys();
      final api = syncApi;
      for (final row in remote) {
        final day = (row['day'] as String?) ?? '';
        if (day.isEmpty) continue;
        final count = (row['points'] as num?)?.toInt() ?? 0;
        if (count == 0) continue;
        if (sig[day] == count && mine.contains(day)) continue;
        final local = await store.loadDay(day);
        if ((local?.points.length ?? 0) >= count) {
          sig[day] = count;
          continue;
        }
        final points = await api.pullTrack(day);
        if (points.isEmpty) continue;
        await store.mergeDayPoints(day, points);
        sig[day] = count;
      }
      syncServerSig = jsonEncode(sig);
      persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncNow() async {
    if (!cloudSyncOn) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (_syncBusy) return 'busy';
    _syncBusy = true;
    _notify();
    try {
      final steps = <Future<String> Function()>[
        syncPushMessages,
        () => syncPullMessages(all: !syncMsgAllDone),
        syncPushTracks,
        syncPullTracks,
      ];
      for (final step in steps) {
        final code = await step();
        if (code.isNotEmpty) return code;
      }
      return '';
    } finally {
      _syncBusy = false;
      _notify();
    }
  }

  void _syncAutoTick() {
    if (!cloudSyncOn) return;
    if (syncMode != 'auto' || syncToken.isEmpty || _syncBusy) return;
    final now = DateTime.now();
    if (now.isBefore(_syncNextAt)) return;
    _syncNextAt = now.add(Duration(minutes: syncAutoMinutes));
    unawaited(syncNow());
  }

  Future<String> syncUploadBackup(String text, String label) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final id = await syncApi.pushBackup(text, label);
      return id.isEmpty ? 'bad-response' : '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncDownloadBackup(String id) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final doc = await syncApi.pullBackup(id);
      return jsonEncode(doc);
    } on SyncException catch (error) {
      return 'error:${error.code}';
    } catch (_) {
      return 'error:network';
    }
  }

  Future<String> syncClearCloud() async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      await syncApi.clearAll();
      syncMsgAt = 0;
      syncPullAt = 0;
      syncMsgAllDone = false;
      syncTrackSig = '{}';
      syncServerSig = '{}';
      persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Map<String, int> _jsonMap(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is Map) {
        return {
          for (final entry in data.entries)
            if (entry.value is num)
              '${entry.key}': (entry.value as num).toInt(),
        };
      }
    } catch (_) {}
    return <String, int>{};
  }

  String _platformName() {
    const names = <TargetPlatform, String>{
      TargetPlatform.android: 'android',
      TargetPlatform.iOS: 'ios',
      TargetPlatform.windows: 'windows',
      TargetPlatform.macOS: 'macos',
      TargetPlatform.linux: 'linux',
      TargetPlatform.fuchsia: 'fuchsia',
    };
    return names[defaultTargetPlatform] ?? 'other';
  }

  void setLocationMode(String v) {
    if (v != 'gps' && v != 'gps_network' && v != 'network') return;
    locationMode = v;
    loc.setMode(v);
    persist();
    _notify();
  }

  String mapType = 'gaode';

  void setMapType(String t) {
    mapType = t;
    persist();
    _notify();
  }

  bool tileCacheOn = true;

  void setTileCacheOn(bool v) {
    tileCacheOn = v;
    persist();
    _notify();
  }

  bool offlineOnly = false;

  void setOfflineOnly(bool v) {
    offlineOnly = v;
    persist();
    _notify();
  }

  String updateChannel = kFallbackChannelId;

  String updateChannelsJson = '';
  int updateChannelsAt = 0;

  static const int updateChannelsTtlMs = 6 * 60 * 60 * 1000;

  UpdateChannelConfig? _channelCfg;

  UpdateChannelConfig get updateChannels =>
      _channelCfg ??= UpdateChannelConfig.parse(updateChannelsJson);

  String get updateChannelId {
    final cfg = updateChannels;
    return cfg.byId(updateChannel) != null ? updateChannel : cfg.resolvedDefault;
  }

  UpdateChannel? get updateChannelNow => updateChannels.byId(updateChannelId);

  String get updateChannelBase =>
      updateChannelNow?.base ?? kFallbackChannels.first.base;

  String get updateChannelName => updateChannelNow?.name ?? updateChannelId;

  Future<void> refreshUpdateChannels({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && updateChannelsAt > 0 &&
        now - updateChannelsAt < updateChannelsTtlMs) {
      return;
    }
    final text = await fetchUpdateChannelsJson(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (text == null || text.trim().isEmpty) return;
    if (UpdateChannelConfig.parse(text).channels.isEmpty) return;
    updateChannelsAt = now;
    if (updateChannelsJson == text) {
      persist();
      return;
    }
    updateChannelsJson = text;
    _channelCfg = null;
    persist();
    _notify();
  }

  void setUpdateChannel(String c) {
    updateChannel = c;
    persist();
    _notify();
  }

  String strongNoticeJson = '';
  int strongNoticeAt = 0;

  String strongNoticeSeen = '';
  bool _strongNoticeFetched = false;

  static const int strongNoticeTtlMs = 10 * 60 * 1000;

  Set<String> get strongNoticeSeenIds => strongNoticeSeen.isEmpty
      ? const <String>{}
      : strongNoticeSeen.split(',').where((e) => e.isNotEmpty).toSet();

  final Set<String> _strongNoticeShownNow = <String>{};

  StrongNotice? get strongNoticeNow {
    final n = StrongNotice.pick(strongNoticeJson, locale, strongNoticeSeenIds);
    if (n == null) return null;
    if (_strongNoticeShownNow.contains(n.key)) return null;
    return n;
  }

  void dismissStrongNotice(StrongNotice n) {
    if (n.id.isEmpty) return;
    _strongNoticeShownNow.add(n.key);
    final ids = strongNoticeSeenIds.toList();
    if (!ids.contains(n.key)) {
      ids.add(n.key);
      while (ids.length > 20) {
        ids.removeAt(0);
      }
      strongNoticeSeen = ids.join(',');
      persist();
    }
    _notify();
  }

  Future<void> refreshStrongNotice({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force &&
        _strongNoticeFetched &&
        strongNoticeAt > 0 &&
        now - strongNoticeAt < strongNoticeTtlMs) {
      return;
    }
    final text = await fetchStrongNoticeJson(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (text == null || text.trim().isEmpty) return;
    strongNoticeAt = now;
    _strongNoticeFetched = true;
    _log(LogLevel.info, '强提醒',
        '拉到一份，本次可用 ${StrongNotice.parseAll(text, locale).where((e) => e.worthShowing(strongNoticeSeenIds)).length} 条');
    if (strongNoticeJson == text) {
      persist();
      return;
    }
    if (StrongNotice.parseAll(text, locale).isEmpty) return;
    strongNoticeJson = text;
    persist();
    _notify();
  }

  static const updatePkgActions = ['ask', 'delete', 'keep'];

  String updatePkgAction = 'ask';
  String updatePkgJson = '';
  String updatePkgAsked = '';

  String updatePkgWelcomeSeen = '';

  Map<String, dynamic> get updatePkg {
    if (updatePkgJson.isEmpty) return const {};
    try {
      final j = jsonDecode(updatePkgJson);
      if (j is Map) return j.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {}
    return const {};
  }

  String get updatePkgTag => (updatePkg['tag'] ?? '').toString();
  String get updatePkgName => (updatePkg['name'] ?? '').toString();
  String get updatePkgPath => (updatePkg['path'] ?? '').toString();
  int get updatePkgSize => ((updatePkg['size'] as num?) ?? 0).toInt();

  List<String> get updatePkgNotes {
    final raw = updatePkg['notes'];
    if (raw is List) {
      return [for (final e in raw) e.toString()];
    }
    return const [];
  }

  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  }) {
    updatePkgJson = jsonEncode({
      'tag': tag,
      'name': name,
      'path': path,
      'size': size,
      if (notes.isNotEmpty) 'notes': notes,
    });
    persist();
    _notify();
  }

  void forgetUpdatePackage() {
    if (updatePkgJson.isEmpty) return;
    updatePkgJson = '';
    persist();
    _notify();
  }

  void markUpdatePkgWelcomeSeen(String tag) {
    if (tag.isEmpty || updatePkgWelcomeSeen == tag) return;
    updatePkgWelcomeSeen = tag;
    persist();
  }

  void markUpdatePkgAsked(String tag) {
    if (tag.isEmpty || updatePkgAsked == tag) return;
    updatePkgAsked = tag;
    persist();
    _notify();
  }

  void setUpdatePkgAction(String v) {
    if (!updatePkgActions.contains(v) || updatePkgAction == v) return;
    updatePkgAction = v;
    persist();
    _notify();
  }

  String noticeIdentity = '';

  String _noticeDismissedIdentity = '';

  void setNoticeBanner(bool v) {
    noticeBanner = v;
    if (!v) _noticeDismissedIdentity = noticeIdentity;
    persist();
    _notify();
  }

  void onNoticeLoaded(String body) {
    if (body.trim().isEmpty) return;
    noticeIdentity = _noticeIdentityOf(body);
    if (noticeIdentity == _noticeDismissedIdentity) return;
    if (!noticeBanner) {
      noticeBanner = true;
      _log(LogLevel.info, '公告', '公告已更新，横幅重新显示');
    }
    persist();
    _notify();
  }

  static String _noticeIdentityOf(String body) {
    var h = 0x811c9dc5;
    final t = body.trim();
    for (final b in utf8.encode(t)) {
      h = ((h ^ b) * 0x01000193) & 0xffffffff;
    }
    return '${t.length}-${h.toRadixString(16)}';
  }

  String adifMode = 'PKT';
  bool adifSubMode = true;
  String adifBand = '';
  String adifFreq = '';
  bool adifStripSsid = false;

  AdifOptions get adifOptions => AdifOptions(
    mode: adifMode.isEmpty ? null : adifMode,
    subModeAprs: adifSubMode,
    band: adifBand.isEmpty ? null : adifBand,
    freq: adifFreq.isEmpty ? null : adifFreq,
    stripSsid: adifStripSsid,
  );

  void setAdifOptions(AdifOptions o) {
    adifMode = o.mode ?? '';
    adifSubMode = o.subModeAprs;
    adifBand = o.band ?? '';
    adifFreq = o.freq ?? '';
    adifStripSsid = o.stripSsid;
    persist();
    _notify();
  }

  double filterLat = 39.9042;
  double filterLng = 116.4074;
  int filterRadius = 300;

  int heatLevel = 1;

  bool mapLabelsAlways = false;

  int mapRecentHours = 6;

  int mapFollowMode = 0;

  String stationSort = 'call';

  static const List<String> stationSorts = [
    'call',
    'recent',
    'distance',
    'status',
  ];

  String get myBaseCall => _baseCall(myCall);

  int maxStations = 100000;

  int maxPackets = 2000;

  int maxTrackPts = 300;

  int stationRetentionDays = 0;
  bool filterFollow = true;

  final List<String> _pendingTx = [];

  DateTime _lastTx = DateTime.now();
  Timer? _keepaliveTimer;
  Timer? _reconnectTimer;
  Timer? _k10ReconnectTimer;
  Timer? _k10ReconnectWindow;
  bool _userDisconnected = false;

  bool get userDisconnected => _userDisconnected;

  bool _customStatusLost = false;

  DateTime? _lastBoxFeed;

  DateTime? _lastBoxPushApp;
  DateTime? _lastBoxPushNear;

  bool devMode = false;
  final Set<String> _demoCalls = {};

  bool labLandscape = false;

  bool sensorAssist = true;

  void setLabLandscape(bool v) {
    labLandscape = v;
    persist();
    _applyOrientation();
    _notify();
  }

  bool get _needMotion => sensorAssist || crashDetectEnabled;

  void setSensorAssist(bool v) {
    if (sensorAssist == v) return;
    sensorAssist = v;
    if (loc.running) {
      unawaited(MotionService.instance.start(motion: _needMotion));
    }
    persist();
    _notify();
  }

  Future<void> _applyOrientation() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations(
        labLandscape
            ? [
                DeviceOrientation.portraitUp,
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : [DeviceOrientation.portraitUp],
      );
    } catch (_) {}
  }

  Future<void> unlockLandscape() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (_) {}
  }

  Future<void> restoreOrientation() => _applyOrientation();

  bool oobeDone = false;

  void completeOobe() {
    oobeDone = true;
    persist();
    _notify();
    unawaited(_requestLocationAfterOobe());
  }

  void restartOobe() {
    oobeDone = false;
    persist();
    _notify();
  }

  Future<void> factoryReset() async {
    _plannedLinkChange(disconnecting: true);
    try {
      aprs.disconnect();
    } catch (_) {}
    try {
      acnLink.disconnect();
    } catch (_) {}
    try {
      await tnc.disconnect(manual: false);
    } catch (_) {}
    try {
      await audio.disconnect(manual: false);
    } catch (_) {}
    try {
      await pkwdwpl.disconnect(manual: false);
    } catch (_) {}
    try {
      await k10.disconnect(manual: false);
    } catch (_) {}
    try {
      await k10.resetHistory();
    } catch (_) {}
    try {
      await nmeaGps.disconnect(manual: false);
    } catch (_) {}
    try {
      await box.disconnect(manual: false);
    } catch (_) {}
    try {
      loc.stop();
    } catch (_) {}
    try {
      await bleHr.disconnect();
    } catch (_) {}
    try {
      garmin.stop();
    } catch (_) {}
    garminOn = false;

    myCall = 'BV2AAA';
    mySsid = '';
    mySymbol = '>';
    myComment = '';
    aprsStatusText = '';
    beaconEnabled = true;
    beaconAutoAsked = false;
    beaconArmed = false;
    dataNoticeAccepted = false;
    consent.reset();
    pendingConsent = {};
    _consentThen = null;
    pendingDataNotice = false;
    agentNoticeAccepted = false;
    pendingAgentNotice = false;
    pendingAgentAuth = false;
    agentAuthChecking = false;
    agentAllowed = false;
    agentAllow = null;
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
    trackLogOn = false;
    closeToTray = true;
    networkSymbol = '';
    extGpsStandby = true;
    hrAlarmEnabled = true;
    hrAlarmHigh = 150;
    hrAlarmLow = 40;
    crashDetectEnabled = true;
    crashSensitivity = 'standard';
    emergencyTel = '120';
    beaconIncludeSteps = false;
    beaconIncludeSats = false;
    beaconIncludeDeskLoad = false;
    acceptOtherSsidMsgs = true;
    msgResend = true;
    msgResendGapSec = 30;
    msgResendTimes = 2;
    _msgResend.clear();
    _msgResendStopped.clear();
    installMarkSent = false;
    subsNotify = true;
    beaconAmbiguity = 0;
    notifStyle = 'plain';
    notifLiveText = 'default';
    _stepsBaseline = -1;
    _stepsDayKey = '';
    _stepsCarry = 0;
    stepsToday = 0;
    beaconIncludeTripMileage = false;
    beaconIncludeTotalMileage = false;
    totalMileageKm = 0;
    beaconForceCoarse = false;
    autoStartMode = 0;
    bleHrId = '';
    bleHrName = '';
    bleHr.deviceId = '';
    bleHr.deviceName = '';
    garminUrl = '';
    coordDatum = 'wgs84';
    coordFormat = 'dec';
    mapCenterCoord = false;
    darkMode = false;
    weatherEnabled = true;
    noticeBanner = true;
    locale = '';
    themeColor = '';
    uiScale = 1.0;
    settingsLayout = 'list';
    uiMaterial = '';
    uiLayout = '';
    liteMode = false;
    lightMode = false;
    featuresOff.clear();
    mapType = 'gaode';
    tileCacheOn = true;
    offlineOnly = false;
    updateChannel = kFallbackChannelId;
    updateChannelsJson = '';
    updateChannelsAt = 0;
    _channelCfg = null;
    updatePkgAction = 'ask';
    updatePkgJson = '';
    updatePkgAsked = '';
    updatePkgWelcomeSeen = '';
    strongNoticeJson = '';
    strongNoticeAt = 0;
    strongNoticeSeen = '';
    adifMode = 'PKT';
    adifSubMode = true;
    adifBand = '';
    adifFreq = '';
    adifStripSsid = false;
    locationMode = 'gps_network';
    loc.mode = locationMode;
    gpsIntervalSec = 1;
    gpsAdaptive = true;
    autoPerfMode = true;
    clockMode = const ClockModeConfig();
    k10AutoFollow = false;
    k10AutoIntervalSec = 300;
    k10Mode = 'radio';
    k10AutoFeed = true;
    powerSave = false;
    powerSaveNotice = true;
    lowBatteryAsk = true;
    syncMode = 'off';
    syncAccount = '';
    syncPassword = '';
    syncAutoMinutes = 5;
    syncMessagesOn = true;
    syncTracksOn = true;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _lowBatteryWarned = -1;
    loc.samplingMs = 1000;
    useSimLocation = false;
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    heatLevel = 1;
    mapLabelsAlways = false;
    mapRecentHours = 6;
    mapFollowMode = 0;
    stationFilter = const StationFilter();
    applyFilterToMap = false;
    mapOnlyOnAir = false;
    mapHiddenTypes.clear();
    stationSort = 'call';
    maxStations = 100000;
    maxPackets = 2000;
    onlineWindowMin = 5;
    _applyOnlineWindow();
    maxTrackPts = 300;
    stationRetentionDays = 0;
    filterFollow = true;
    receiveCountries.clear();
    receiveOthers = false;
    guideSeen.clear();
    packetSearchHistory.clear();
    serverHistory.clear();
    labLandscape = false;
    sensorAssist = true;
    aprs.server = '';
    aprs.port = 14580;
    aprs.passcode = '-1';
    aprs.account = '';
    aprs.password = '';
    acnServer = '';
    acnPort = kAcnServerPort;
    acnHttpPort = kAcnHttpPort;
    acnPasscode = '';
    _acnConfWarned = false;
    acnAccount = '';
    rigOn = false;
    rigHost = '';
    rigPort = 0;
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    rigError = '';
    _rigPollAt = null;
    _rigAutoAt = null;
    rigKeyTx = true;
    rigTxFreqHz = 0;
    onAirOn = false;
    onAirFreq = '';
    onAirMode = 'FM';
    onAirExtra = '';
    onAirTtlMinutes = 30;
    onAirMaxKm = 0;
    satQsoOn = false;
    satName = '';
    satPassIndex = 0;
    satTleText = '';
    satCustomTles = [];
    satSyncedAt = '';
    _satPassesKey = '';
    _satPasses = const [];
    unawaited(rigDaemon.stop());
    rigLocalOn = false;
    rigLocalModel = 0;
    rigLocalDevice = '';
    rigLocalBaud = 0;
    rigLocalPttType = 'RIG';
    rigLocalPort = 0;
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    acnPassword = '';
    acnLogin = null;
    _acnRetryAt = null;
    _acnAttempt = 0;
    acnLast = null;
    dataSource = srcAprsIs;
    dataSourceMsg = srcAprsIs;
    posTxExtra = <String>[];
    advChannels = false;
    enabledSources
      ..clear()
      ..add(srcAprsIs);
    igateEnabled = false;
    igateTwoWay = false;
    igateAllowOwn = false;
    _lastFilter = '';

    stations.clear();
    myTrack.clear();
    beaconMarks.clear();
    messages.clear();
    chatGroups.clear();
    logs.clear();
    packets.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    packetsRx = 0;
    packetsTx = 0;
    acnRx = 0;
    unreadMessages = 0;
    myLat = null;
    myLng = null;
    myHasFix = false;
    myHr = null;
    myFixAt = null;
    myHrAt = null;
    ignoredStations.clear();
    subscriptions.clear();
    subHits.clear();
    subUnread = 0;
    _subJson = null;
    _resetSelfFix();
    _bumpStationsVersion();
    _reconnectAttempt = 0;
    _customStatusLost = false;
    pendingDataNotice = false;

    ThemeController.instance.resetToDefaults();
    AchievementCenter.instance.resetToDefaults();
    TranslateService.instance.resetToDefaults();
    AgentService.instance.resetToDefaults();
    try {
      await resetHonorSeen();
    } catch (_) {}

    applySavedTheme();

    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      await p.clear();
      await p.withNativePreferences(ThemeController.instance.saveTo);
    } catch (_) {}
    try {
      await TrackLogStore.instance.clearAll();
    } catch (_) {}
    try {
      await TileCache.clear();
      TileMem.clear();
    } catch (_) {}

    _userDisconnected = false;
    oobeDone = false;
    reloadTick++;
    _log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
    _notify();
  }

  bool initialized = false;

  final List<Station> stations;
  final List<Packet> packets = [];

  final Map<String, AprsTelemetry> _telemetry = {};

  AprsTelemetry? telemetryFor(String call) =>
      _telemetry[call.trim().toUpperCase()];

  void _trimTelemetry() {
    if (_telemetry.length <= 500) return;
    String? oldestKey;
    DateTime? oldest;
    for (final e in _telemetry.entries) {
      final t = e.value.at;
      if (oldest == null || (t != null && t.isBefore(oldest))) {
        oldest = t;
        oldestKey = e.key;
      }
    }
    if (oldestKey != null) _telemetry.remove(oldestKey);
  }

  bool _applyTelemetryMeta(String body) {
    if (!body.startsWith(':')) return false;
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return false;
    final to = rest.substring(0, colon).trim().toUpperCase();
    final text = rest.substring(colon + 1).trim();
    if (to.isEmpty) return false;
    if (!_telemetryMetaRe.hasMatch(text)) {
      return false;
    }
    final t = _telemetry.putIfAbsent(to, () => AprsTelemetry(to));
    t.applyMetadata(text);
    _trimTelemetry();
    _log(LogLevel.info, '遥测', '收到 $to 的遥测定义：${text.split(',').first}');
    _notify();
    return true;
  }

  String _rxSource = 'local';
  final List<AprsMsg> messages;
  final List<ChatGroup> chatGroups = [];

  final Map<String, StrategyItem> strategyItems = {};

  final Map<String, Map<int, List<(double, double)>>> _lineParts = {};

  final Map<String, int> _linePartsColor = {};

  final Map<String, int> _strategySeq = {};

  final Map<String, (DateTime, String, String)> _strategyAckWait = {};

  int strategyAckPending(String groupCall) {
    _pruneStrategyAckWait();
    final gc = groupCall.toUpperCase();
    return _strategyAckWait.values.where((v) => v.$3 == gc).length;
  }

  static const Duration _ackWindow = Duration(seconds: 90);

  bool _stationsDirty = false;
  final List<LogEntry> logs = [];
  int unreadMessages = 0;


  List<String> quickTexts = <String>['73'];

  static const int kQuickTextMax = 12;

  static const int kQuickTextMaxLen = 67;

  bool addQuickText(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return false;
    final clipped =
        t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
    if (quickTexts.contains(clipped)) return false;
    if (quickTexts.length >= kQuickTextMax) return false;
    quickTexts.add(clipped);
    persist();
    return true;
  }

  bool removeQuickText(String t) {
    if (!quickTexts.remove(t)) return false;
    persist();
    return true;
  }
  final Map<String, DateTime> _readAt = {};
  final Map<String, DateTime> _groupReadAt = {};

  final Map<String, DateTime> _seenProtoMsgs = {};
  static const int _maxLogs = 500;
  int packetsRx = 0;
  int packetsTx = 0;
  final List<DateTime> _rxTimes = [];

  int get rxPerMin => _rxTimes.length;

  bool agentQuiet = false;

  void _log(LogLevel level, String source, String message) {
    if (agentQuiet && level.index < LogLevel.warn.index) return;
    logs.insert(0, LogEntry(DateTime.now(), level, source, message));
    if (logs.length > _maxLogs) logs.removeLast();
  }

  void logLine(LogLevel level, String source, String message) =>
      _log(level, source, message);

  void clearLogs() {
    logs.clear();
    _notify();
  }

  int get packetsPerMin {
    final now = DateTime.now();
    _rxTimes.removeWhere((t) => now.difference(t).inSeconds > 60);
    return _rxTimes.length;
  }

  final List<TrackPt> myTrack = [];

  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  static const double _kTurnMinSpeedKmh = 5;

  static const double _kTurnMinGapSec = 20;

  Station? get myStation => myHasFix
      ? Station(
          call: myCall,
          symbol: beaconSymbolNow,
          alias: '我的位置',
          lat: myLat!,
          lng: myLng!,
          alt: myAlt,
          speed: mySpeed,
          course: myCourse,
          comment: myComment,
          lastHeard: DateTime.now(),
          status: St.moving,
        )
      : null;

  final LocService loc = LocService();
  final GpsAdaptiveSampling _gpsAdaptive = GpsAdaptiveSampling();
  final AprsConnector aprs = createAprs();

  AcnClient? _acnHttp;
  AcnClient get acn {
    final base = acnHttpBaseHost(acnServer, acnHttpPort);
    final client = _acnHttp;
    if (client != null && client.base == base) return client;
    final fresh = AcnClient(base: base);
    _acnHttp = fresh;
    return fresh;
  }

  AcnInfo? acnInfo;

  Future<void> fetchAcnInfo() async {
    if (acnServer.trim().isEmpty) return;
    try {
      final info = await acn.info();
      acnInfo = info;
      _notify();
    } catch (e) {
      _log(LogLevel.warn, 'APRSNETCN', '服务器信息没取到：$e');
    }
  }

  AcnSyncResult? acnLast;
  bool _acnSyncing = false;

  bool get acnSyncing => _acnSyncing;

  final AprsConnector acnLink = createAprs();

  bool get acnOn => enabledSources.contains(srcAcn);

  String acnServer = '';
  int acnPort = kAcnServerPort;
  int acnHttpPort = kAcnHttpPort;

  bool get acnConnected => isUp(srcAcn);

  int acnRx = 0;
  bool _acnConnecting = false;
  int _acnAttempt = 0;
  bool _acnConfWarned = false;

  DateTime? _acnRetryAt;

  String acnAccount = '';
  String acnPassword = '';

  String acnPasscode = '';

  String? acnLogin;

  final RigLink rigLink = createRigLink();
  bool rigOn = false;
  String rigHost = '';
  int rigPort = 0;
  bool rigConnected = false;
  bool rigBusy = false;
  String rigError = '';
  String rigInfo = '';
  int? rigFreqHz;
  String rigMode = '';
  bool rigPtt = false;

  final RigDaemon rigDaemon = createRigDaemon();
  bool rigLocalOn = false;

  bool rigReuseExisting = true;

  int rigLocalModel = 0;

  String rigLocalDevice = '';

  int rigLocalBaud = 0;

  String rigLocalPttType = 'RIG';

  int rigLocalPort = 0;

  bool rigDaemonBusy = false;

  RigDaemonError rigDaemonError = RigDaemonError.none;

  bool rigKeyTx = true;

  int rigTxFreqHz = 0;

  String rigTxMode = '';

  int? _rigPreTxFreq;
  String _rigPreTxMode = '';

  DateTime? _rigPollAt;

  DateTime? _rigAutoAt;

  bool onAirOn = false;

  String onAirFreq = '';

  String onAirMode = 'FM';

  String onAirExtra = '';

  bool onAirLegacyCompat = true;

  int onAirTtlMinutes = 30;

  int onAirMaxKm = 0;

  bool satQsoOn = false;

  String satName = '';

  int satPassIndex = 0;

  String satTleText = '';

  bool isRfHeard(Station s) =>
      s.heardVia == srcTnc || s.heardVia == srcAudio;

  List<String> satCustomTles = [];

  String satSyncedAt = '';

  bool satSyncing = false;

  String satError = '';

  bool satelliteMode = false;

  String satPath = 'ARISS';

  String satTone = '';


  List<String> miniItems = <String>['speed', 'beaconIn'];

  String miniStyle = 'standard';

  static const List<String> kMiniItemIds = <String>[
    'speed',
    'course',
    'alt',
    'grid',
    'batt',
    'hr',
    'beaconIn',
  ];

  static const List<String> kMiniStyles = <String>[
    'standard',
    'compact',
    'large',
  ];

  bool miniHas(String id) => miniItems.contains(id);

  void toggleMiniItem(String id) {
    if (!kMiniItemIds.contains(id)) return;
    if (miniItems.contains(id)) {
      miniItems.remove(id);
    } else {
      miniItems.add(id);
      miniItems.sort((a, b) =>
          kMiniItemIds.indexOf(a).compareTo(kMiniItemIds.indexOf(b)));
    }
    persist();
  }

  void setMiniStyle(String v) {
    if (!kMiniStyles.contains(v) || miniStyle == v) return;
    miniStyle = v;
    persist();
  }

  int _miniItemOrder(String id) => kMiniItemIds.indexOf(id);

  double satUpMhz = 145.825;
  double satDownMhz = 145.825;

  List<String> satFavorites = [];

  bool satAutoDoppler = false;

  List<Tle> _satTles = const [];
  String _satTlesOf = '';

  final Map<String, DateTime> _mainLines = {};

  bool _isMainMirror(String line) {
    final at = _mainLines[line];
    return at != null && DateTime.now().difference(at).inSeconds < 60;
  }

  static final RegExp _acnReject = RegExp(r'not authorized \(([^)]*)\)');
  static final RegExp _acnLogresp =
      RegExp(r'logresp\s+(\S+)\s+(unverified|verified)');

  void _noteAcnServerLine(String line) {
    final rejected = _acnReject.firstMatch(line);
    if (rejected != null) {
      final why = rejected.group(1) ?? 'rejected';
      if (acnLogin == why) return;
      acnLogin = why;
      _log(LogLevel.warn, 'APRSNETCN', '被服务器拒绝：$why');
      _notify();
      return;
    }
    final m = _acnLogresp.firstMatch(line);
    if (m == null) return;
    final unverified = m.group(2)!.toLowerCase() == 'unverified';
    final value = unverified ? 'unverified' : '';
    if (acnLogin == value) return;
    acnLogin = value;
    _log(LogLevel.info, 'APRSNETCN',
        unverified ? '登录未验证（只按 passcode 收报文）' : '登录已验证');
    _notify();
  }

  void _noteMainLine(String line) {
    final now = DateTime.now();
    _mainLines[line] = now;
    if (_mainLines.length > 400) {
      _mainLines.removeWhere((_, t) => now.difference(t).inSeconds >= 60);
    }
  }

  Timer? _simTimer;
  Timer? _tickTimer;

  final ValueNotifier<int> tick = ValueNotifier<int>(0);

  Future<void> _loadPrefs() async {

    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;

      myCall = p.getString('myCall') ?? myCall;
      final rawSsid = p.get('mySsid');
      if (rawSsid is int) {
        mySsid = rawSsid == 0 ? '' : '$rawSsid';
      } else if (rawSsid is String) {
        mySsid = normalizeSsid(rawSsid) ?? mySsid;
      }
      mySymbol = p.getString('mySymbol') ?? mySymbol;
      myComment = p.getString('myComment') ?? myComment;
      if (myComment == _legacyDefaultComment) myComment = '';
      beaconEnabled = p.getBool('beacon') ?? beaconEnabled;
      beaconAutoAsked = p.getBool('beaconAutoAsked') ?? beaconAutoAsked;
    dataNoticeAccepted = p.getBool('dataNoticeAccepted') ?? false;
    await consent.load();

    agentNoticeAccepted = p.getBool('agentNoticeAccepted') ?? false;
      beaconInterval = p.getInt('beaconInterval') ?? beaconInterval;
      beaconNetInterval =
          p.getInt('beaconNetInterval') ?? beaconNetInterval;
      smartBeaconEnabled =
          p.getBool('smartBeaconOn') ?? smartBeaconEnabled;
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
      aprsStatusText = p.getString('aprsStatusText') ?? aprsStatusText;
      beaconIncludeHr = p.getBool('beaconIncludeHr') ?? beaconIncludeHr;
      beaconBarDetailed =
          p.getBool('beaconBarDetailed') ?? beaconBarDetailed;
      trackLogOn = p.getBool('trackLogOn') ?? trackLogOn;
      closeToTray = p.getBool('closeToTray') ?? closeToTray;
      networkSymbol = p.getString('networkSymbol') ?? networkSymbol;
      extGpsStandby = p.getBool('extGpsStandby') ?? extGpsStandby;
      hrAlarmEnabled = p.getBool('hrAlarmEnabled') ?? hrAlarmEnabled;
      hrAlarmHigh = p.getInt('hrAlarmHigh') ?? hrAlarmHigh;
      hrAlarmLow = p.getInt('hrAlarmLow') ?? hrAlarmLow;
      crashDetectEnabled =
          p.getBool('crashDetectEnabled') ?? crashDetectEnabled;
      crashSensitivity =
          p.getString('crashSensitivity') ?? crashSensitivity;
      emergencyTel = p.getString('emergencyTel') ?? emergencyTel;
      beaconIncludeSteps =
          p.getBool('beaconIncludeSteps') ?? beaconIncludeSteps;
      beaconIncludeSats =
          p.getBool('beaconIncludeSats') ?? beaconIncludeSats;
      beaconIncludeDeskLoad =
          p.getBool('beaconIncludeDeskLoad') ?? beaconIncludeDeskLoad;
      beaconAmbiguity =
          (p.getInt('beaconAmbiguity') ?? beaconAmbiguity).clamp(0, 3);
      notifStyle = p.getString('notifStyle') == 'live' ? 'live' : 'plain';
      final liveText = p.getString('notifLiveText');
      notifLiveText =
          _notifLiveTexts.contains(liveText) ? liveText! : 'default';
      loc.setLiveUpdates(notifLiveUpdates);
      _stepsBaseline = p.getInt('stepsBaseline') ?? _stepsBaseline;
      _stepsDayKey = p.getString('stepsDayKey') ?? _stepsDayKey;
      _stepsCarry = p.getInt('stepsCarry') ?? _stepsCarry;
      final savedToday = p.getInt('stepsToday');
      if (savedToday != null) stepsToday = savedToday;
      beaconIncludeTripMileage =
          p.getBool('beaconIncludeTripMileage') ?? beaconIncludeTripMileage;
      beaconIncludeTotalMileage = p.getBool('beaconIncludeTotalMileage') ??
          beaconIncludeTotalMileage;
      totalMileageKm = p.getDouble('totalMileageKm') ?? totalMileageKm;
      beaconForceCoarse =
          p.getBool('beaconForceCoarse') ?? beaconForceCoarse;
      autoStartMode = (p.getInt('autoStartMode') ?? autoStartMode).clamp(0, 2);
      acceptOtherSsidMsgs =
          p.getBool('acceptOtherSsidMsgs') ?? acceptOtherSsidMsgs;
      msgResend = p.getBool('msgResend') ?? msgResend;
      msgResendGapSec = p.getInt('msgResendGapSec') ?? msgResendGapSec;
      installMarkSent = p.getBool('installMarkSent') ?? installMarkSent;
      if (!msgResendGapChoices.contains(msgResendGapSec)) msgResendGapSec = 30;
      msgResendTimes = p.getInt('msgResendTimes') ?? msgResendTimes;
      if (!msgResendTimesChoices.contains(msgResendTimes)) msgResendTimes = 2;
      subsNotify = p.getBool('subsNotify') ?? subsNotify;
      bleHrId = p.getString('bleHrId') ?? bleHrId;
      bleHrName = p.getString('bleHrName') ?? bleHrName;
      if (bleHrId.isNotEmpty) {
        bleHr.deviceId = bleHrId;
        bleHr.deviceName = bleHrName;
      }
      garminUrl = p.getString('garminUrl') ?? garminUrl;
      garminOn = false;
      coordDatum = p.getString('coordDatum') ?? coordDatum;
      coordFormat =
          coordFormatName(coordFormatOf(p.getString('coordFormat') ?? coordFormat));
      mapCenterCoord = p.getBool('mapCenterCoord') ?? mapCenterCoord;
      darkMode = p.getBool('darkMode') ?? darkMode;
      weatherEnabled = p.getBool('weatherEnabled') ?? weatherEnabled;
      noticeBanner = p.getBool('noticeBanner') ?? noticeBanner;
      locale = p.getString('locale') ?? locale;
      themeColor = p.getString('themeColor') ?? themeColor;
      uiScale = p.getDouble('uiScale') ?? uiScale;
      settingsLayout =
          (p.getString('settingsLayout') == 'classic') ? 'classic' : 'list';
      uiMaterial = uiMaterialName(
        uiMaterialOf(p.getString('uiMaterial') ?? uiMaterial),
      );
      uiLayout = uiLayoutName(
        uiLayoutOf(p.getString('uiLayout') ?? uiLayout),
      );
      liteMode = p.getBool('liteMode') ?? liteMode;
      lightMode = p.getBool('lightMode') ?? lightMode;
      featuresOff
        ..clear()
        ..addAll(
          (p.getStringList('featuresOff') ?? const <String>[])
              .where((id) => appFeatureById(id) != null),
        );
      mapType = p.getString('mapType') ?? mapType;
      tileCacheOn = p.getBool('tileCacheOn') ?? tileCacheOn;
      offlineOnly = p.getBool('offlineOnly') ?? offlineOnly;
      updateChannel = p.getString('updateChannel') ?? updateChannel;
      updateChannelsJson = p.getString('updateChannelsJson') ?? updateChannelsJson;
      updateChannelsAt = p.getInt('updateChannelsAt') ?? updateChannelsAt;
      _channelCfg = null;
      updatePkgAction = p.getString('updatePkgAction') ?? updatePkgAction;
      if (!updatePkgActions.contains(updatePkgAction)) updatePkgAction = 'ask';
      updatePkgJson = p.getString('updatePkgJson') ?? updatePkgJson;
      updatePkgAsked = p.getString('updatePkgAsked') ?? updatePkgAsked;
      updatePkgWelcomeSeen =
          p.getString('updatePkgWelcomeSeen') ?? updatePkgWelcomeSeen;
      strongNoticeJson = p.getString('strongNoticeJson') ?? strongNoticeJson;
      strongNoticeAt = p.getInt('strongNoticeAt') ?? strongNoticeAt;
      strongNoticeSeen = p.getString('strongNoticeSeen') ?? strongNoticeSeen;
      adifMode = p.getString('adifMode') ?? adifMode;
      adifSubMode = p.getBool('adifSubMode') ?? adifSubMode;
      adifBand = p.getString('adifBand') ?? adifBand;
      adifFreq = p.getString('adifFreq') ?? adifFreq;
      adifStripSsid = p.getBool('adifStripSsid') ?? adifStripSsid;
      locationMode = p.getString('locationMode') ?? locationMode;
      loc.mode = locationMode;
      gpsIntervalSec = p.getInt('gpsIntervalSec') ?? gpsIntervalSec;
      k10AutoFollow = p.getBool('k10AutoFollow') ?? k10AutoFollow;
      final mode = p.getString('k10Mode');
      k10Mode = mode == 'app' ? 'app' : 'radio';
      k10AutoFeed = p.getBool('k10AutoFeed') ?? k10AutoFeed;
      k10AutoIntervalSec =
          (p.getInt('k10AutoIntervalSec') ?? k10AutoIntervalSec).clamp(30, 3600);
      gpsAdaptive = p.getBool('gpsAdaptive') ?? gpsAdaptive;
      autoPerfMode = p.getBool('autoPerfMode') ?? autoPerfMode;
      clockMode = ClockModeConfig.fromJson(p.getString('clockModeJson'));
      if (!autoPerfMode) {
        _perfGuard.reset();
        C.perfMode = false;
      }
      if (!gpsSampleChoices.contains(gpsIntervalSec)) gpsIntervalSec = 1;
      powerSave = p.getBool('powerSave') ?? powerSave;
      powerSaveNotice = p.getBool('powerSaveNotice') ?? powerSaveNotice;
      lowBatteryAsk = p.getBool('lowBatteryAsk') ?? lowBatteryAsk;
      loc.samplingMs = effectiveGpsIntervalSec * 1000;
      syncMode = p.getString('syncMode') ?? syncMode;
      if (!syncModes.contains(syncMode)) syncMode = 'off';
      syncAccount = p.getString('syncAccount') ?? syncAccount;
      syncPassword = p.getString('syncPassword') ?? syncPassword;
      syncToken = p.getString('syncToken') ?? syncToken;
      syncDeviceId = p.getString('syncDeviceId') ?? syncDeviceId;
      syncCall = p.getString('syncCall') ?? syncCall;
      syncMsgAt = p.getInt('syncMsgAt') ?? syncMsgAt;
      syncPullAt = p.getInt('syncPullAt') ?? syncPullAt;
      syncTrackAt = p.getInt('syncTrackAt') ?? syncTrackAt;
      syncMsgAllDone = p.getBool('syncMsgAllDone') ?? syncMsgAllDone;
      syncTrackSig = p.getString('syncTrackSig') ?? syncTrackSig;
      syncServerSig = p.getString('syncServerSig') ?? syncServerSig;
      syncAutoMinutes = p.getInt('syncAutoMinutes') ?? syncAutoMinutes;
      if (!syncAutoChoices.contains(syncAutoMinutes)) syncAutoMinutes = 5;
      syncMessagesOn = p.getBool('syncMessagesOn') ?? syncMessagesOn;
      syncTracksOn = p.getBool('syncTracksOn') ?? syncTracksOn;
      useSimLocation = p.getBool('useSimLocation') ?? useSimLocation;
      filterLat = p.getDouble('filterLat') ?? filterLat;
      filterLng = p.getDouble('filterLng') ?? filterLng;
      filterRadius = p.getInt('filterRadius') ?? filterRadius;
      heatLevel = (p.getInt('heatLevel') ?? heatLevel).clamp(0, 2);
      mapLabelsAlways = p.getBool('mapLabelsAlways') ?? mapLabelsAlways;
      mapRecentHours = p.getInt('mapRecentHours') ?? mapRecentHours;
      mapFollowMode = (p.getInt('mapFollowMode') ?? mapFollowMode).clamp(0, 2);
      try {
        final sf = p.getString('stationFilterJson');
        if (sf != null && sf.isNotEmpty) {
          stationFilter = StationFilter.fromJson(jsonDecode(sf));
        }
      } catch (_) {}
      applyFilterToMap = p.getBool('applyFilterToMap') ?? applyFilterToMap;
      mapOnlyOnAir = p.getBool('mapOnlyOnAir') ?? mapOnlyOnAir;
      try {
        final hid = p.getStringList('mapHiddenTypes');
        if (hid != null) {
          mapHiddenTypes
            ..clear()
            ..addAll(hid.map(typeGroupByName).whereType<TypeGroup>());
        }
      } catch (_) {}
      final savedSort = p.getString('stationSort');
      if (savedSort != null && stationSorts.contains(savedSort)) {
        stationSort = savedSort;
      }
      maxStations = p.getInt('maxStations') ?? maxStations;
      maxPackets = p.getInt('maxPackets') ?? maxPackets;
      final quick = p.getStringList('quickTexts');
      if (quick != null) {
        final out = <String>[];
        for (final raw in quick) {
          final t = raw.trim();
          if (t.isEmpty) continue;
          final clipped =
              t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
          if (out.contains(clipped)) continue;
          out.add(clipped);
          if (out.length >= kQuickTextMax) break;
        }
        quickTexts = out;
      }
      onlineWindowMin = p.getInt('onlineWindowMin') ?? onlineWindowMin;
      _applyOnlineWindow();
      maxTrackPts = p.getInt('maxTrackPts') ?? maxTrackPts;
      stationRetentionDays =
          p.getInt('stationRetentionDays') ?? stationRetentionDays;
      filterFollow = p.getBool('filterFollow') ?? filterFollow;
      try {
        final ctr = p.getStringList('receiveCountries');
        if (ctr != null)
          receiveCountries
            ..clear()
            ..addAll(ctr);
      } catch (_) {}
      receiveOthers = p.getBool('receiveOthers') ?? receiveOthers;
      try {
        final gseen = p.getStringList('guideSeen');
        if (gseen != null) guideSeen..clear()..addAll(gseen);
      } catch (_) {}
      try {
        final ps = p.getStringList('packetSearchHistory');
        if (ps != null) packetSearchHistory..clear()..addAll(ps);
      } catch (_) {}
      try {
        final sh = p.getStringList('serverHistory');
        if (sh != null) serverHistory..clear()..addAll(sh);
      } catch (_) {}
      labLandscape = p.getBool('labLandscape') ?? labLandscape;
      sensorAssist = p.getBool('sensorAssist') ?? sensorAssist;
      oobeDone = p.getBool('oobeDone') ?? oobeDone;
      aprs.server = p.getString('server') ?? aprs.server;
      aprs.port = p.getInt('port') ?? aprs.port;
      aprs.passcode = p.getString('passcode') ?? aprs.passcode;
      aprs.account = p.getString('aprsAccount') ?? aprs.account;
      aprs.password = p.getString('aprsPassword') ?? aprs.password;
      final legacyAcnOn = p.getBool('acnOn') ?? false;
      acnServer = p.getString('acnServer') ?? acnServer;
      acnPort = p.getInt('acnPort') ?? acnPort;
      rigOn = p.getBool('rigOn') ?? rigOn;
      rigHost = p.getString('rigHost') ?? rigHost;
      rigPort = p.getInt('rigPort') ?? rigPort;
      rigKeyTx = p.getBool('rigKeyTx') ?? rigKeyTx;
      rigTxFreqHz = p.getInt('rigTxFreqHz') ?? rigTxFreqHz;
      rigTxMode = p.getString('rigTxMode') ?? rigTxMode;
      rigLocalOn = p.getBool('rigLocalOn') ?? rigLocalOn;
    rigReuseExisting = p.getBool('rigReuseExisting') ?? rigReuseExisting;
      rigLocalModel = p.getInt('rigLocalModel') ?? rigLocalModel;
      rigLocalDevice = p.getString('rigLocalDevice') ?? rigLocalDevice;
      rigLocalBaud = p.getInt('rigLocalBaud') ?? rigLocalBaud;
      rigLocalPttType = p.getString('rigLocalPttType') ?? rigLocalPttType;
      rigLocalPort = p.getInt('rigLocalPort') ?? rigLocalPort;
      onAirOn = p.getBool('onAirOn') ?? onAirOn;
      onAirFreq = p.getString('onAirFreq') ?? onAirFreq;
      onAirMode = p.getString('onAirMode') ?? onAirMode;
      onAirExtra = p.getString('onAirExtra') ?? onAirExtra;
      onAirLegacyCompat =
          p.getBool('onAirLegacyCompat') ?? onAirLegacyCompat;
      onAirTtlMinutes = p.getInt('onAirTtlMinutes') ?? onAirTtlMinutes;
      onAirMaxKm = p.getInt('onAirMaxKm') ?? onAirMaxKm;
      satQsoOn = p.getBool('satQsoOn') ?? satQsoOn;
      satName = p.getString('satName') ?? satName;
      satPassIndex = p.getInt('satPassIndex') ?? satPassIndex;
      satTleText = p.getString('satTleText') ?? satTleText;
      satCustomTles = p.getStringList('satCustomTles') ?? satCustomTles;
      satSyncedAt = p.getString('satSyncedAt') ?? satSyncedAt;
      satelliteMode = p.getBool('satelliteMode') ?? satelliteMode;
      satPath = p.getString('satPath') ?? satPath;
      satTone = p.getString('satTone') ?? satTone;
      satUpMhz = p.getDouble('satUpMhz') ?? satUpMhz;
      satDownMhz = p.getDouble('satDownMhz') ?? satDownMhz;
      satFavorites = p.getStringList('satFavorites') ?? satFavorites;
      satAutoDoppler = p.getBool('satAutoDoppler') ?? satAutoDoppler;
      final miniRaw = p.getStringList('miniItems');
      if (miniRaw != null) {
        final seen = <String>{};
        miniItems = <String>[];
        for (final id in miniRaw) {
          if (!kMiniItemIds.contains(id) || !seen.add(id)) continue;
          miniItems.add(id);
        }
        miniItems.sort(
            (a, b) => _miniItemOrder(a).compareTo(_miniItemOrder(b)));
      }
      final miniSt = p.getString('miniStyle');
      if (miniSt != null && kMiniStyles.contains(miniSt)) miniStyle = miniSt;
      final httpPort = p.getInt('acnHttpPort') ?? acnHttpPort;
      if (httpPort > 0 && httpPort <= 65535) acnHttpPort = httpPort;
      acnPasscode = p.getString('acnPasscode') ?? acnPasscode;
      acnAccount = p.getString('acnAccount') ??
          (aprs.server.trim() == kAcnServerHost ? aprs.account : '');
      acnPassword = p.getString('acnPassword') ??
          (aprs.server.trim() == kAcnServerHost ? aprs.password : '');
      dataSource = p.getString('dataSource') ?? dataSource;
      dataSourceMsg = p.getString('dataSourceMsg') ?? dataSource;
      if (dataSource == srcK10 || !canTransmit(dataSource)) {
        dataSource = srcAprsIs;
      }
      if (dataSourceMsg == srcK10 || !canTransmit(dataSourceMsg)) {
        dataSourceMsg = dataSource;
      }
      final savedSrcs = p.getStringList('enabledSources');
      enabledSources.clear();
      if (savedSrcs != null && savedSrcs.isNotEmpty) {
        for (final v in savedSrcs) {
          final n = _normalizeSrc(v);
          if (n != srcK10) enabledSources.add(n);
        }
      } else {
        enabledSources.add(dataSource);
      }
      if (legacyAcnOn) enabledSources.add(srcAcn);
      if (enabledSources.isEmpty) enabledSources.add(srcAprsIs);
      if (!enabledSources.contains(dataSource)) {
        dataSource = enabledSources.firstWhere(
          canTransmit,
          orElse: () => srcAprsIs,
        );
      }
      if (!enabledSources.contains(dataSourceMsg)) {
        dataSourceMsg = dataSource;
      }
      posTxExtra = (p.getStringList('posTxExtra') ?? <String>[])
          .map(_normalizeSrc)
          .where((s) =>
              s != dataSource && enabledSources.contains(s) && canTransmit(s))
          .toSet()
          .toList();
      advChannels = p.getBool('advChannels') ?? advChannels;
      igateEnabled = p.getBool('igateEnabled') ?? igateEnabled;
      igateTwoWay = p.getBool('igateTwoWay') ?? igateTwoWay;
      igateAllowOwn = p.getBool('igateAllowOwn') ?? igateAllowOwn;
      await tnc.load();
      await audio.load();
      await pkwdwpl.load();
      await nmeaGps.load();
      await box.load();
      await k10.load();
      await recheckBlacklist()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      await recheckMinVersion()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      await recheckAgentAllow()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      await refreshUpdateChannels()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});
      await refreshStrongNotice()
          .timeout(const Duration(milliseconds: 400), onTimeout: () {});

      final savedLat = p.getDouble('myLat');
      final savedLng = p.getDouble('myLng');
      if (savedLat != null && savedLng != null) {
        myLat = savedLat;
        myLng = savedLng;
        myHasFix = true;
        _pendingSavedPos = true;
        locStatus = '已保存位置';
      }
      if (useSimLocation && savedLat != null && savedLng != null) {
        _pendingSavedPos = false;
        locStatus = '模拟位置';
        _syncFilterToPosition();
      }
      final msgsJson = p.getString('messages');
      if (msgsJson != null && msgsJson.isNotEmpty) {
        try {
          final list = jsonDecode(msgsJson) as List;
          messages.clear();
          messages.addAll(
            list.map((j) => AprsMsg.fromJson(j as Map<String, dynamic>)),
          );
        } catch (_) {}
      }
      final groupsJson = p.getString('chatGroups');
      if (groupsJson != null && groupsJson.isNotEmpty) {
        try {
          final list = jsonDecode(groupsJson) as List;
          chatGroups.clear();
          chatGroups.addAll(
            list.map((j) => ChatGroup.fromJson(j as Map<String, dynamic>)),
          );
        } catch (_) {}
      }
      final stratJson = p.getString('strategyItems');
      if (stratJson != null && stratJson.isNotEmpty) {
        try {
          final list = jsonDecode(stratJson) as List;
          strategyItems.clear();
          for (final j in list) {
            final it = StrategyItem.fromJson(j as Map<String, dynamic>);
            strategyItems[it.key] = it;
          }
        } catch (_) {}
      }
      final readJson = p.getString('readAt');
      if (readJson != null && readJson.isNotEmpty) {
        try {
          final map = jsonDecode(readJson) as Map<String, dynamic>;
          _readAt.clear();
          map.forEach((k, v) {
            _readAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
          });
        } catch (_) {}
      }
      final groupReadJson = p.getString('groupReadAt');
      if (groupReadJson != null && groupReadJson.isNotEmpty) {
        try {
          final map = jsonDecode(groupReadJson) as Map<String, dynamic>;
          _groupReadAt.clear();
          map.forEach((k, v) {
            _groupReadAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
          });
        } catch (_) {}
      }
      _recalcUnread();
      ignoredStations
        ..clear()
        ..addAll(p.getStringList('ignoredStations') ?? const []);
      final subRaw = p.getString('subscriptions');
      if (subRaw != null && subRaw.isNotEmpty) {
        final d = decodeSubscriptions(subRaw);
        subscriptions
          ..clear()
          ..addAll(d.rules);
        subHits
          ..clear()
          ..addAll(d.hits);
        _subJson = subRaw;
      }
      try {
        await p.withNativePreferences(ThemeController.instance.load);
      } catch (_) {}

      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
      unawaited(_loadStationsSoon(p));
      if (rigLocalOn) unawaited(startRigDaemon());
    } catch (_) {
      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
    }
  }

  Future<void> _loadStationsSoon(KeyValueStore p) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (_disposed) return;
    await _loadStations(p);
    _autoPruneStations();
    _bumpStationsVersion();
    _notify();
  }

  void persist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 100), () {
      _persistTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
    _notify();
  }

  Future<void> persistNow() async {
    try {
      await preferencesDao.ensureReady();
      await _writePrefs(preferencesDao);
    } catch (_) {}
  }

  Future<void> _writePrefs(PreferencesDao p) async {
    await p.setString('myCall', myCall);
    await p.setString('mySsid', mySsid);
    await p.setString('mySymbol', mySymbol);
    await p.setString('myComment', myComment);
    await p.setBool('beacon', beaconEnabled);
    await p.setBool('beaconAutoAsked', beaconAutoAsked);
    await p.setBool('dataNoticeAccepted', dataNoticeAccepted);
    await p.setBool('agentNoticeAccepted', agentNoticeAccepted);
    await p.setInt('beaconInterval', beaconInterval);
    await p.setInt('beaconNetInterval', beaconNetInterval);
    _ensureSmartTiers();
    await p.setBool('smartBeaconOn', smartBeaconEnabled);
    await p.setString(
        'smartTiers',
        jsonEncode(smartTiers.map((t) => t.toJson()).toList()));
    await p.setBool('beaconIncludeSpeed', beaconIncludeSpeed);
    await p.setBool('beaconIncludeCourse', beaconIncludeCourse);
    await p.setBool('beaconIncludeBattery', beaconIncludeBattery);
    if (beaconPowerW != null) {
      await p.setDouble('beaconPowerW', beaconPowerW!);
    } else {
      await p.remove('beaconPowerW');
    }
    if (beaconAntennaHeightFt != null) {
      await p.setDouble('beaconAntennaHeightFt', beaconAntennaHeightFt!);
    } else {
      await p.remove('beaconAntennaHeightFt');
    }
    if (beaconGainDb != null) {
      await p.setDouble('beaconGainDb', beaconGainDb!);
    } else {
      await p.remove('beaconGainDb');
    }
    if (beaconAltOverrideM != null) {
      await p.setDouble('beaconAltOverrideM', beaconAltOverrideM!);
    } else {
      await p.remove('beaconAltOverrideM');
    }
    await p.setString('aprsStatusText', aprsStatusText);
    await p.setBool('beaconIncludeHr', beaconIncludeHr);
    await p.setBool('beaconBarDetailed', beaconBarDetailed);
    await p.setBool('trackLogOn', trackLogOn);
    await p.setBool('closeToTray', closeToTray);
    await p.setString('networkSymbol', networkSymbol);
    await p.setBool('extGpsStandby', extGpsStandby);
    await p.setBool('hrAlarmEnabled', hrAlarmEnabled);
    await p.setInt('hrAlarmHigh', hrAlarmHigh);
    await p.setInt('hrAlarmLow', hrAlarmLow);
    await p.setBool('crashDetectEnabled', crashDetectEnabled);
    await p.setString('crashSensitivity', crashSensitivity);
    await p.setString('emergencyTel', emergencyTel);
    await p.setBool('beaconIncludeSteps', beaconIncludeSteps);
    await p.setBool('beaconIncludeSats', beaconIncludeSats);
    await p.setBool('beaconIncludeDeskLoad', beaconIncludeDeskLoad);
    await p.setBool('acceptOtherSsidMsgs', acceptOtherSsidMsgs);
    await p.setBool('msgResend', msgResend);
    await p.setInt('msgResendGapSec', msgResendGapSec);
    await p.setInt('msgResendTimes', msgResendTimes);
    await p.setBool('subsNotify', subsNotify);
    await p.setInt('beaconAmbiguity', beaconAmbiguity);
    await p.setString('notifStyle', notifStyle);
    await p.setString('notifLiveText', notifLiveText);
    await p.setBool('installMarkSent', installMarkSent);
    await p.setInt('stepsBaseline', _stepsBaseline);
    await p.setString('stepsDayKey', _stepsDayKey);
    await p.setInt('stepsCarry', _stepsCarry);
    await p.setInt('stepsToday', stepsToday);
    await p.setBool('beaconIncludeTripMileage', beaconIncludeTripMileage);
    await p.setBool('beaconIncludeTotalMileage', beaconIncludeTotalMileage);
    await p.setDouble('totalMileageKm', totalMileageKm);
    await p.setBool('beaconForceCoarse', beaconForceCoarse);
    await p.setInt('autoStartMode', autoStartMode);
    await p.setString('bleHrId', bleHrId);
    await p.setString('bleHrName', bleHrName);
    await p.setString('garminUrl', garminUrl);
    await p.setString('coordDatum', coordDatum);
    await p.setString('coordFormat', coordFormat);
    await p.setBool('mapCenterCoord', mapCenterCoord);
    await p.setBool('darkMode', darkMode);
    await p.setBool('weatherEnabled', weatherEnabled);
    await p.setBool('noticeBanner', noticeBanner);
    await p.setString('locale', locale);
    await p.setString('themeColor', themeColor);
    await p.setDouble('uiScale', uiScale);
    await p.setString('settingsLayout', settingsLayout);
    await p.setString('uiMaterial', uiMaterial);
    await p.setString('uiLayout', uiLayout);
    await p.setBool('liteMode', liteMode);
    await p.setBool('lightMode', lightMode);
    await p.setStringList('featuresOff', featuresOff.toList()..sort());
    await p.setString('mapType', mapType);
    await p.setBool('tileCacheOn', tileCacheOn);
    await p.setBool('offlineOnly', offlineOnly);
    await p.setString('updateChannel', updateChannel);
    await p.setString('updateChannelsJson', updateChannelsJson);
    await p.setInt('updateChannelsAt', updateChannelsAt);
    await p.setString('updatePkgAction', updatePkgAction);
    await p.setString('updatePkgJson', updatePkgJson);
    await p.setString('updatePkgAsked', updatePkgAsked);
    await p.setString('updatePkgWelcomeSeen', updatePkgWelcomeSeen);
    await p.setString('strongNoticeJson', strongNoticeJson);
    await p.setInt('strongNoticeAt', strongNoticeAt);
    await p.setString('strongNoticeSeen', strongNoticeSeen);
    await p.setString('adifMode', adifMode);
    await p.setBool('adifSubMode', adifSubMode);
    await p.setString('adifBand', adifBand);
    await p.setString('adifFreq', adifFreq);
    await p.setBool('adifStripSsid', adifStripSsid);
    await p.setString('locationMode', locationMode);
    await p.setInt('gpsIntervalSec', gpsIntervalSec);
    await p.setBool('gpsAdaptive', gpsAdaptive);
    await p.setBool('autoPerfMode', autoPerfMode);
    await p.setString('clockModeJson', jsonEncode(clockMode.toJson()));
    await p.setBool('k10AutoFollow', k10AutoFollow);
    await p.setString('k10Mode', k10Mode);
    await p.setBool('k10AutoFeed', k10AutoFeed);
    await p.setInt('k10AutoIntervalSec', k10AutoIntervalSec);
    await p.setBool('powerSave', powerSave);
    await p.setBool('powerSaveNotice', powerSaveNotice);
    await p.setBool('lowBatteryAsk', lowBatteryAsk);
    await p.setString('syncMode', syncMode);
    await p.setString('syncAccount', syncAccount);
    await p.setString('syncPassword', syncPassword);
    await p.setString('syncToken', syncToken);
    await p.setString('syncDeviceId', syncDeviceId);
    await p.setString('syncCall', syncCall);
    await p.setInt('syncMsgAt', syncMsgAt);
    await p.setInt('syncPullAt', syncPullAt);
    await p.setInt('syncTrackAt', syncTrackAt);
    await p.setBool('syncMsgAllDone', syncMsgAllDone);
    await p.setString('syncTrackSig', syncTrackSig);
    await p.setString('syncServerSig', syncServerSig);
    await p.setInt('syncAutoMinutes', syncAutoMinutes);
    await p.setBool('syncMessagesOn', syncMessagesOn);
    await p.setBool('syncTracksOn', syncTracksOn);
    await p.setBool('useSimLocation', useSimLocation);
    await p.setDouble('filterLat', filterLat);
    await p.setDouble('filterLng', filterLng);
    await p.setInt('filterRadius', filterRadius);
    await p.setInt('heatLevel', heatLevel);
    await p.setBool('mapLabelsAlways', mapLabelsAlways);
    await p.setInt('mapRecentHours', mapRecentHours);
    await p.setInt('mapFollowMode', mapFollowMode);
    await p.setString('stationFilterJson', jsonEncode(stationFilter.toJson()));
    await p.setBool('applyFilterToMap', applyFilterToMap);
    await p.setBool('mapOnlyOnAir', mapOnlyOnAir);
    await p.setStringList(
        'mapHiddenTypes', mapHiddenTypes.map((g) => g.name).toList());
    await p.setString('stationSort', stationSort);
    await p.setInt('maxStations', maxStations);
    await p.setInt('maxPackets', maxPackets);
    await p.setStringList('quickTexts', quickTexts);
    await p.setInt('onlineWindowMin', onlineWindowMin);
    await p.setInt('maxTrackPts', maxTrackPts);
    await p.setInt('stationRetentionDays', stationRetentionDays);
    await p.setBool('filterFollow', filterFollow);
    await p.setStringList('receiveCountries', receiveCountries);
    await p.setStringList('guideSeen', guideSeen.toList());
    await p.setStringList('packetSearchHistory', packetSearchHistory);
    await p.setString(
        'subscriptions',
        _subJson ??= encodeSubscriptions(subscriptions, subHits));
    await p.setStringList('serverHistory', serverHistory);
    await p.setBool('receiveOthers', receiveOthers);
    await p.setBool('labLandscape', labLandscape);
    await p.setBool('sensorAssist', sensorAssist);
    await p.setBool('oobeDone', oobeDone);
    await p.setString('server', aprs.server);
    await p.setInt('port', aprs.port);
    await p.setString('passcode', aprs.passcode);
    await p.setString('aprsAccount', aprs.account);
    await p.setString('aprsPassword', aprs.password);
    await p.setString('acnPasscode', acnPasscode);
    await p.setString('acnServer', acnServer);
    await p.setInt('acnPort', acnPort);
    await p.setInt('acnHttpPort', acnHttpPort);
    await p.setString('acnAccount', acnAccount);
    await p.setString('acnPassword', acnPassword);
    await p.setString('dataSource', dataSource == srcK10 ? _k10PreviousPos ?? srcAprsIs : dataSource);
    await p.setString('dataSourceMsg', dataSourceMsg == srcK10 ? _k10PreviousMsg ?? srcAprsIs : dataSourceMsg);
    await p.setStringList('posTxExtra', (dataSource == srcK10 ? _k10PreviousExtras ?? <String>[] : posTxExtra).where((s) => s != srcK10).toList());
    await p.setBool('advChannels', advChannels);
    await p.setStringList('enabledSources', enabledSources.where((s) => s != srcK10).toList());
    await p.setBool('acnOn', acnOn);
    await p.setBool('rigOn', rigOn);
    await p.setString('rigHost', rigHost);
    await p.setInt('rigPort', rigPort);
    await p.setBool('rigKeyTx', rigKeyTx);
    await p.setInt('rigTxFreqHz', rigTxFreqHz);
    await p.setString('rigTxMode', rigTxMode);
    await p.setBool('rigLocalOn', rigLocalOn);
    await p.setBool('rigReuseExisting', rigReuseExisting);
    await p.setInt('rigLocalModel', rigLocalModel);
    await p.setString('rigLocalDevice', rigLocalDevice);
    await p.setInt('rigLocalBaud', rigLocalBaud);
    await p.setString('rigLocalPttType', rigLocalPttType);
    await p.setInt('rigLocalPort', rigLocalPort);
    await p.setBool('onAirOn', onAirOn);
    await p.setString('onAirFreq', onAirFreq);
    await p.setString('onAirMode', onAirMode);
    await p.setString('onAirExtra', onAirExtra);
    await p.setBool('onAirLegacyCompat', onAirLegacyCompat);
    await p.setInt('onAirTtlMinutes', onAirTtlMinutes);
    await p.setInt('onAirMaxKm', onAirMaxKm);
    await p.setBool('satQsoOn', satQsoOn);
    await p.setString('satName', satName);
    await p.setInt('satPassIndex', satPassIndex);
    await p.setString('satTleText', satTleText);
    await p.setStringList('satCustomTles', satCustomTles);
    await p.setString('satSyncedAt', satSyncedAt);
    await p.setBool('satelliteMode', satelliteMode);
    await p.setString('satPath', satPath);
    await p.setString('satTone', satTone);
    await p.setDouble('satUpMhz', satUpMhz);
    await p.setDouble('satDownMhz', satDownMhz);
    await p.setStringList('satFavorites', satFavorites);
    await p.setBool('satAutoDoppler', satAutoDoppler);
    await p.setStringList('miniItems', miniItems);
    await p.setString('miniStyle', miniStyle);
    await p.setBool('igateEnabled', igateEnabled);
    await p.setBool('igateTwoWay', igateTwoWay);
    await p.setBool('igateAllowOwn', igateAllowOwn);
    if (myHasFix && myLat != null && myLng != null) {
      await p.setDouble('myLat', myLat!);
      await p.setDouble('myLng', myLng!);
    }
    final msgsJson = jsonEncode(messages.map((m) => m.toJson()).toList());
    await p.setString('messages', msgsJson);
    final groupsJson = jsonEncode(
      chatGroups.map((g) => g.toJson()).toList(),
    );
    await p.setString('chatGroups', groupsJson);
    final stratJson = jsonEncode(
      strategyItems.values.map((e) => e.toJson()).toList(),
    );
    await p.setString('strategyItems', stratJson);
    try {
      await p.withNativePreferences(ThemeController.instance.saveTo);
    } catch (_) {}
  }

  void _saveMessages() {
    unawaited(_saveMessagesNow());
  }

  Future<void> _saveMessagesNow() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      final json = jsonEncode(messages.map((m) => m.toJson()).toList());
      await p.setString('messages', json);
      final readJson = jsonEncode(
        _readAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await p.setString('readAt', readJson);
      final groupReadJson = jsonEncode(
        _groupReadAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await p.setString('groupReadAt', groupReadJson);
    } catch (_) {}
  }

  void _initDeviceDb() {
    AprsDevice.instance.onReady = () {
      if (_disposed) return;
      _bumpStationsVersion();
      _notify();
    };
    unawaited(AprsDevice.instance.ensureLoaded());
  }

  final PreferencesDao preferencesDao;

  AppState({
    PacketRepository? packetRepository,
    PreferencesDao? preferencesDao,
  })  : stations = <Station>[],
        messages = <AprsMsg>[],
        packetRepository =
            packetRepository ?? PacketRepositoryImpl(createPacketDao()),
        preferencesDao = preferencesDao ?? PreferencesDao() {
    _initDeviceDb();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) unawaited(_initPacketHistory());
    });
    _startPerfGuard();
    unawaited(TranslateService.instance.load());
    unawaited(AgentService.instance.load().then((_) {
      if (!_disposed) unawaited(recheckAgentAllow());
    }));
    TranslateService.instance.setUiLocale(locale);
    unawaited(ensureMembersLoaded());
    unawaited(AchievementCenter.instance.ensureLoaded());
    _loadPrefs();
    loc.onFix = _onFix;
    loc.onStatus = (s) {
      if (_disposed) return;
      locStatus = s;
      _notify();
    };
    loc.onToggleConnect = () {
      if (_disposed) return;
      toggleConnect();
    };
    aprs.onLine = (l) => _onAprsLine(l, rf: false, source: srcAprsIs);
    aprs.onDisconnected = () {
      if (_disposed) return;
      _setLinkUp(srcAprsIs, false);
      final manual = _userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostServer,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开连接' : '连接意外断开，8 秒后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected) _scheduleReconnect();
    };
    _wireTnc();
    _wireAudio();
    _wirePkwdwpl();
    _wireBox();
    _wireK10();
    _wireNmeaGps();
    _wireAcnLink();
    bleHr.onChanged = () {
      if (_disposed) return;
      final b = bleHr.bpm;
      if (b != null && b > 0) {
        myHr = b;
        myHrAt = DateTime.now();
      } else if (!bleHr.connected && !(garmin.on && garmin.fresh)) {
        myHr = null;
      }
      _checkHrAlarm();
      _checkCrash();
      _notify();
    };
    _bleHrCallback = bleHr.onChanged;
    garmin.onPoint = _onGarminPoint;
    garmin.onChanged = _onGarminChanged;
    shareIn.onShared = _onSharedIncoming;
    unawaited(shareIn.ensureInit());
    _simTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (devMode) _simTick();
    });
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      nmeaGps.heartbeat();
      _tickK10Beacon();
      _tickMsgResend(DateTime.now());
      _tickRig();
      if (canAutoBeacon && myPositionReportable) {
        final sinceSec =
            DateTime.now().difference(_lastBeacon).inSeconds.toDouble();
        final dueByTime = sinceSec >= beaconIntervalNow;
        final minDistM = beaconMinDistNow;
        final dueByDist = minDistM > 0 && beaconDistMovedM >= minDistM;
        final minTurn = beaconMinTurnNow;
        final dueByTurn = minTurn > 0 &&
            sinceSec >= _kTurnMinGapSec &&
            (mySpeed ?? 0) >= _kTurnMinSpeedKmh &&
            beaconTurnDeg >= minTurn;
        if (dueByTime || dueByDist || dueByTurn) _sendBeaconNow();
      }
      if (_bumpStatusVersionIfChanged()) _notify();
      if (notifLiveUpdates &&
          notifLiveText == 'beacon' &&
          (beaconPhase == BeaconPhase.counting ||
              beaconPhase == BeaconPhase.coarseForced) &&
          beaconSecondsLeft > 0 &&
          beaconSecondsLeft % 5 == 0) {
        _updateNotification();
      }
      if (++_notifPollTick >= 5) {
        _notifPollTick = 0;
        if (notifLiveUpdates &&
            notifLiveText != 'default' &&
            notifLiveText != 'beacon') {
          if (notifLiveText == 'batt') {
            unawaited(_refreshBattery().then((_) {
              if (!_disposed) _updateNotification();
            }));
          } else {
            _updateNotification();
          }
        }
      }
      _checkStationAchievement();
      if (crashDetectEnabled) {
        if (!MotionService.instance.running) {
          unawaited(MotionService.instance.start(motion: true));
        }
        if (++_crashPollTick >= 2) {
          _crashPollTick = 0;
          unawaited(MotionService.instance.refresh().then((_) {
            if (!_disposed) _checkCrash();
          }));
        }
      }
      if (_blacklistNext == null || DateTime.now().isAfter(_blacklistNext!)) {
        _blacklistNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckBlacklist());
      }
      if (_minVersionNext == null || DateTime.now().isAfter(_minVersionNext!)) {
        _minVersionNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckMinVersion());
      }
      if (_agentAllowNext == null || DateTime.now().isAfter(_agentAllowNext!)) {
        _agentAllowNext = DateTime.now().add(const Duration(minutes: 30));
        unawaited(recheckAgentAllow());
      }
      unawaited(_refreshBattery());
      _syncPhoneGps();
      if (boxOn && box.config.pushStatus && box.connected) {
        final now = DateTime.now();
        if (_lastBoxPushApp == null ||
            now.difference(_lastBoxPushApp!).inSeconds >= 5) {
          _lastBoxPushApp = now;
          box.pushApp(
            fix: myHasFix,
            isUp: isUp(srcAprsIs),
            unread: unreadMessages,
            speedKmh: mySpeed,
            courseDeg: myCourse,
            altM: myAlt,
          );
          box.pushTel(
            hr: myHr,
            bat: _battery >= 0 ? _battery : null,
            tripKm: tripMileageKm,
            odoKm: totalMileageKm,
            nextSec: _boxUploadInSec(),
            ivalSec: beaconIntervalNow,
            steps: stepsToday > 0 ? stepsToday : null,
            accM: myAccuracy > 0 ? myAccuracy : null,
            guard: crashDetectEnabled,
          );
        }
        if (_lastBoxPushNear == null ||
            now.difference(_lastBoxPushNear!).inSeconds >= 15) {
          _lastBoxPushNear = now;
          _pushBoxNearby();
        }
      }
      if (boxOn && box.config.feedPos && box.connected && myPositionReportable) {
        final now = DateTime.now();
        if (_lastBoxFeed == null ||
            now.difference(_lastBoxFeed!).inSeconds >= 15) {
          _lastBoxFeed = now;
          box.feedPos(
            lat: myLat!,
            lon: myLng!,
            altM: myAlt,
            speedMps: (mySpeed ?? 0) / 3.6,
            courseDeg: myCourse,
          );
        }
      }
      if (acnOn && !acnConnected && !_acnConnecting && !_userDisconnected) {
        final due = _acnRetryAt;
        if (due != null && DateTime.now().isAfter(due)) {
          _acnRetryAt = null;
          unawaited(_connectAcn());
        }
      }
      if (beaconIncludeDeskLoad) {
        unawaited(
            DesktopMetrics.refresh(minGap: const Duration(seconds: 60)));
      }
      _syncAutoTick();
      tick.value++;
    });
    _keepaliveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!aprsIsOn) return;
      if (!connected || _userDisconnected) return;
      final lost = _customStatusLost;
      if (!lost && DateTime.now().difference(_lastTx).inSeconds < 25) return;
      if (lost) {
        final re = _customStatusFrame();
        if (re == null) {
          _customStatusLost = false;
        } else if (_sendAprs(re)) {
          _customStatusLost = false;
          _lastTx = DateTime.now();
          _updateNotification();
          return;
        } else {
          return;
        }
      }
      final frame = _customStatusFrame();
      if (frame != null) {
        _customStatusLost = !_sendAprs(frame);
      } else {
        _sendAprs(_defaultStatusFrame());
      }
      _lastTx = DateTime.now();
      _updateNotification();
    });
    Future.delayed(const Duration(milliseconds: 900), () async {
      if (_disposed) return;
      await _waitInitialized();
      if (_disposed) return;
      if (!initialized) return;
      if (!oobeDone) return;
      if (useSimLocation) {
        await startTracking();
        if (_disposed) return;
        _updateNotification();
        return;
      }
      for (int i = 0; i < 15; i++) {
        if (_disposed) return;
        final ok = await startTracking();
        if (_disposed) return;
        if (ok) break;
        await Future.delayed(const Duration(seconds: 1));
      }
      _updateNotification();
    });
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (_disposed) return;
      unawaited(autoStartOnLaunch());
    });
  }

  Future<void> _waitInitialized() async {
    for (var i = 0; i < 300; i++) {
      if (_disposed || initialized) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> ensureLocationRunning() async {
    if (_disposed || !initialized || !oobeDone) return;
    if (useSimLocation) return;
    if (_phoneGpsPaused) return;
    if (loc.running) {
      if (defaultTargetPlatform == TargetPlatform.android &&
          !await loc.serviceAlive()) {
        _log(LogLevel.warn, '定位', '前台服务已不在，回到前台时重新启动');
        loc.stop();
        await startTracking();
      }
      return;
    }
    await startTracking();
  }

  Future<void> _requestLocationAfterOobe() async {
    if (_disposed || useSimLocation) return;
    for (int i = 0; i < 6; i++) {
      final ok = await startTracking();
      if (ok) break;
      await Future.delayed(const Duration(seconds: 1));
    }
  }


  void maybeAskBeaconAuto() {
    if (_disposed) return;
    if (beaconAutoAsked) return;
    if (!connected) return;
    if (!beaconEnabled) return;
    onAskBeaconAuto?.call();
  }

  void beaconAutoAnswered() {
    beaconAutoAsked = true;
    persist();
  }

  void setDevMode(bool v) {
    devMode = v;
    if (v) {
      final demo = makeStations();
      for (final s in demo) {
        if (!stations.any((x) => x.call == s.call)) {
          stations.add(s);
        }
        _demoCalls.add(s.call);
      }
      if (messages.isEmpty) {
        messages.addAll(makeMessages());
      }
    } else {
      stations.removeWhere((s) => _demoCalls.contains(s.call));
      _demoCalls.clear();
    }
    _bumpStationsVersion();
    persist();
    _notify();
  }

  Future<void> shutdownForExit() async {
    if (_disposed) return;
    _disposed = true;
    _clearRfSession();
    _cancelTimers();
    _detachCallbacks();
    _msgResend.clear();
    _msgResendStopped.clear();
    _pendingTx.clear();
    k10.stopAutoBeacon();
    final persistFuture = persistNow();
    final stationsFuture = _stationsDirty ? _saveStationsNow() : null;
    loc.stop();
    aprs.disconnect();
    acnLink.disconnect();
    unawaited(k10.disconnect(manual: false));
    unawaited(pkwdwpl.disconnect(manual: false));
    unawaited(nmeaGps.disconnect(manual: false));
    unawaited(box.disconnect(manual: false));
    unawaited(tnc.disconnect(manual: false));
    unawaited(audio.disconnect(manual: false));
    unawaited(rigDaemon.stop());
    rigLink.disconnect();
    _disposeConnections();
    _disposeSharedServices();
    await TrackLogStore.instance.flush();
    await persistFuture;
    if (stationsFuture != null) await stationsFuture;
    await Future.delayed(const Duration(milliseconds: 400));
  }

  bool _finalized = false;

  void _cancelTimers() {
    _simTimer?.cancel();
    _simTimer = null;
    _tickTimer?.cancel();
    _tickTimer = null;
    _keepaliveTimer?.cancel();
    _keepaliveTimer = null;
    _stopK10Reconnect();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _rxNotifyTimer?.cancel();
    _rxNotifyTimer = null;
    _rxNotifyPending = false;
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
    _persistTimer?.cancel();
    _persistTimer = null;
  }

  void _detachCallbacks() {
    loc.onFix = null;
    loc.onStatus = null;
    loc.onToggleConnect = null;
    aprs.onLine = null;
    aprs.onDisconnected = null;
    acnLink.onLine = null;
    acnLink.onDisconnected = null;
    tnc.onRawAprsFrame = null;
    tnc.onSessionEnded = null;
    tnc.onLine = null;
    tnc.onClosed = null;
    tnc.onStateChanged = null;
    audio.onRawAprsFrame = null;
    audio.onSessionEnded = null;
    audio.onLine = null;
    audio.onClosed = null;
    audio.onStateChanged = null;
    audio.onTxKey = null;
    audio.onTxUnkey = null;
    box.onClosed = null;
    box.onStateChanged = null;
    box.onEvent = null;
    k10.onRawAprsFrame = null;
    k10.onSessionEnded = null;
    k10.onLine = null;
    k10.onTextLine = null;
    k10.onClosed = null;
    k10.onStateChanged = null;
    pkwdwpl.onFix = null;
    pkwdwpl.onClosed = null;
    pkwdwpl.onStateChanged = null;
    nmeaGps.onFix = null;
    nmeaGps.onClosed = null;
    nmeaGps.onStateChanged = null;
    _newMessageListeners.clear();
    onInviteReceived = null;
    onGroupEvent = null;
    onAskBeaconAuto = null;
    onGarminShared = null;
    onGarminShareNoLink = null;
  }

  void _disposeConnections() {
    tnc.dispose();
    box.dispose();
    pkwdwpl.dispose();
    k10.dispose();
    nmeaGps.dispose();
    audio.dispose();
  }

  void _disposeSharedServices() {
    if (bleHr.onChanged != null && bleHr.onChanged == _bleHrCallback) {
      bleHr.onChanged = null;
      if (bleHr.connected || bleHr.connecting) {
        unawaited(bleHr.disconnect());
      }
    }
    if (garmin.onPoint == _onGarminPoint) {
      garmin.dispose();
    }
    if (shareIn.onShared == _onSharedIncoming) {
      shareIn.onShared = null;
    }
    if (MotionService.instance.running) {
      unawaited(MotionService.instance.stop());
    }
  }

  @override
  void dispose() {
    if (_finalized) return;
    _finalized = true;
    final timings = _timingsCallback;
    if (timings != null) {
      SchedulerBinding.instance.removeTimingsCallback(timings);
      _timingsCallback = null;
    }
    C.perfMode = false;
    unawaited(packetRepository.close());
    _disposed = true;
    _clearRfSession();
    _cancelTimers();
    _detachCallbacks();
    unawaited(persistNow());
    _msgResend.clear();
    _msgResendStopped.clear();
    _pendingTx.clear();
    tick.dispose();
    _stationsCtrl.close();
    loc.stop();
    unawaited(TrackLogStore.instance.flush());
    aprs.disconnect();
    acnLink.disconnect();
    unawaited(k10.disconnect(manual: false));
    unawaited(pkwdwpl.disconnect(manual: false));
    unawaited(nmeaGps.disconnect(manual: false));
    unawaited(box.disconnect(manual: false));
    unawaited(tnc.disconnect(manual: false));
    unawaited(audio.disconnect(manual: false));
    unawaited(rigDaemon.stop());
    rigLink.disconnect();
    _disposeConnections();
    _disposeSharedServices();
    if (_stationsDirty) unawaited(_saveStationsNow());
    super.dispose();
  }

  int _reconnectAttempt = 0;

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
    _reconnectAttempt++;
    _reconnectTimer = Timer(Duration(seconds: backoff), () {
      if (_disposed || _userDisconnected) return;
      if (_allExpectedLinksUp) return;
      _connect(autoRetry: true);
    });
  }

  bool get _canRetryK10 => !_disposed && !_userDisconnected &&
      k10On && k10.config.autoReconnect && !k10.connected &&
      !_permanentlyDown(srcK10);

  void _stopK10Reconnect() {
    _k10ReconnectTimer?.cancel();
    _k10ReconnectTimer = null;
    _k10ReconnectWindow?.cancel();
    _k10ReconnectWindow = null;
  }

  void _startK10Reconnect() {
    if (!_canRetryK10 || _k10ReconnectWindow != null) return;
    final device = k10.device;
    final window = Timer(const Duration(minutes: 2), _stopK10Reconnect);
    _k10ReconnectWindow = window;

    bool eligible() => identical(_k10ReconnectWindow, window) &&
        _canRetryK10 && identical(k10.device, device);

    void schedule(int attempt) {
      if (!identical(_k10ReconnectWindow, window)) return;
      if (!eligible()) {
        _stopK10Reconnect();
        return;
      }
      final seconds = [8, 16, 32][attempt.clamp(0, 2)];
      _k10ReconnectTimer = Timer(Duration(seconds: seconds), () async {
        if (eligible() && !_connectingAll && !k10.connecting) {
          try {
            await _connectK10(allowed: eligible);
          } catch (error) {
            if (eligible()) _log(LogLevel.warn, 'K10', '重连失败：$error');
          }
        }
        schedule(attempt + 1);
      });
    }

    schedule(0);
  }

  void _wireTnc() {
    tnc.onRawAprsFrame = (frame) => _digiFrame(frame, srcTnc);
    tnc.onSessionEnded = () => _rfSessionEnded(srcTnc);
    tnc.onLine = (l) => _onAprsLine(l, rf: true, source: srcTnc);
    tnc.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcTnc);
      _setLinkUp(srcTnc, false);
      final manual = _userDisconnected;
      final bannerRelevant = usingTnc || multiSource;
      if (bannerRelevant) {
        setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostTnc,
            seconds: 8);
        _log(
          manual ? LogLevel.info : LogLevel.warn,
          '连接',
          manual ? '已手动断开 TNC' : 'TNC 链路断开，稍后自动重连',
        );
      } else if (!manual) {
        _log(LogLevel.warn, '连接', 'TNC 链路断开（当前不是发射来源），稍后自动重连');
      }
      final ack = tnc.lastTxAckAt;
      if (!manual && ack != null) {
        final gap = DateTime.now().difference(ack);
        if (gap.inSeconds <= 5) {
          _log(LogLevel.warn, '连接',
              '链路在发射后 ${gap.inMilliseconds}ms 断开'
              '（累计发 ${tnc.txFrames} 帧 / 确认写出 ${tnc.txAckedBytes} 字节'
              '${tnc.txErrors > 0 ? ' / 写失败 ${tnc.txErrors} 次' : ''}'
              '${tnc.lastTxError.isEmpty ? '' : ' / 最后错误：${tnc.lastTxError}'}）');
        }
      }
      _notify();
      _updateNotification();
      if (!_userDisconnected && tnc.config.autoReconnect) _scheduleReconnect();
    };
    tnc.onStateChanged = () {
      if (_disposed) return;
      if (usingTnc) _notifyRx();
    };
  }


  bool _gateRfToIs(String line, {String? source}) {
    if (_disposed || !igateRfUp) return false;
    igateRfSeen++;
    if (!igateEnabled || !isUp(srcAprsIs) ||
        !hasConsent(ConsentScope.igate) || !hasConsent(ConsentScope.rf)) {
      return false;
    }
    if (!_igateIsVerified || passcodeInvalid) {
      igateLastRfReject = 'is-unverified';
      return false;
    }
    final d = Igate.toIs(
      tnc2: line,
      myFullCall: myFullCall,
      allowOwn: igateAllowOwn,
    );
    if (!d.ok) {
      igateLastRfReject = d.reason;
      if (d.reason == 'from-is' || d.reason == 'has-q-construct') {
        if (igateBlocked++ % 20 == 1) {
          _log(LogLevel.debug, '网关', '拒绝转递（${d.reason}）：${_trunc(line)}');
        }
      } else if (d.reason == 'own-packet') {
        igateOwnDropped++;
        if (igateOwnDropped == 1 || igateOwnDropped % 10 == 0) {
          _log(
            LogLevel.warn,
            '网关',
            '未转递（own-packet）· 源呼号等于本机呼号 $myFullCall，'
            '射频已收 $igateRfSeen 条：${_trunc(line)}',
          );
        }
      } else if (_igateRejectLog++ % 50 == 1) {
        _log(LogLevel.debug, '网关',
            '未转递（${d.reason}）· 射频已收 $igateRfSeen 条：${_trunc(line)}');
      }
      return false;
    }
    final out = Igate.toIsLine(
      tnc2: line,
      myFullCall: myFullCall,
      twoWay: igateTwoWay && rfRelayReady && source == rfRelaySource,
    );
    if (out == null) return false;
    final key = Igate.dedupeKey(out);
    if (!_igateDedupe.accept(key, window: Igate.dedupeWindow)) {
      igateDupDropped++;
      return false;
    }
    if (!_sendAprs(out)) {
      _igateDedupe.forget(key);
      igateLastRfReject = 'send-failed';
      return false;
    }
    igateLastRfReject = '';
    igateGated++;
    _lastTx = DateTime.now();
    if (_packetsGatedLog++ % 10 == 1) {
      _log(LogLevel.info, '网关', '已转递 $igateGated 条 → APRS-IS');
    }
    return true;
  }

  int igateBlocked = 0;
  int _packetsGatedLog = 0;

  int _igateRejectLog = 0;

  String igateLastReject = '';

  int get igateHeardCount => _heardActive().length;

  Set<String> _heardCache = {};
  DateTime _heardCacheAt = DateTime.fromMillisecondsSinceEpoch(0);

  Set<String> _heardActive() {
    final now = DateTime.now();
    if (now.difference(_heardCacheAt).inMilliseconds > 1000) {
      _heardCache = _heard.active();
      _heardCacheAt = now;
    }
    return _heardCache;
  }

  void _gateIsToRf(String line) {
    if (!igateEnabled || !igateTwoWay || !_igateIsVerified || passcodeInvalid ||
        !hasConsent(ConsentScope.igate)) return;
    final source = rfRelaySource;
    if (!rfRelayReady) {
      igateLastReject = 'no-rf-link';
      return;
    }
    _gatePacket(line, source);
  }

  void _noteHeard(String line, [String? source]) {
    final gt = line.indexOf('>');
    if (gt <= 0) return;
    final call = line.substring(0, gt).trim();
    _heard.heard(call);
    final internetGate = Igate.internetThirdParty(line) || Igate.directInternet(line);
    if (internetGate) _internetHeard.heard(call);
    if (!internetGate && Igate.rfHops(line) <= 1 && source != null &&
        RfRelay.validCall(call.toUpperCase())) {
      (_rfHeard[source] ??= HeardList(ttl: const Duration(minutes: 30)))
          .heard(call);
    }
    _heardCache.add(call.toUpperCase());
    _heardCacheAt = DateTime.now();
  }

  void setIgateEnabled(bool v) {
    if (v && !ensureIgateConsent(() => setIgateEnabled(true))) return;
    igateEnabled = v;
    if (!v) _rfEpoch++;
    if (!v) igateTwoWay = false;
    if (v) {
      if (!igateReady) {
        _log(LogLevel.warn, '网关',
            '未启用射频来源（TNC / 音频），网关没有可转递的射频链路');
      } else if (!igateRfUp) {
        _log(LogLevel.warn, '网关',
            '射频来源已勾选但链路未连上（TNC / 音频），网关暂时转递不了任何报文');
      }
      if (!aprsIsOn) {
        _log(LogLevel.warn, '网关', '未启用 APRS-IS，网关没有可转递的目标网络');
      } else if (!isUp(srcAprsIs)) {
        _log(LogLevel.warn, '网关',
            'APRS-IS 未连上，网关暂时没有可转递的目标网络');
      }
      if (igateActive) {
        _log(LogLevel.info, '网关', '网关条件已齐：射频接收 → APRS-IS 开始转递');
      }
      _igateDedupe.clear();
      _heard.clear();
    }
    _log(LogLevel.info, '网关', v ? '已启用网关' : '已停用网关');
    persist();
    _notify();
    _updateNotification();
    _refreshFilter();
  }

  void setIgateTwoWay(bool v) {
    if (v && !ensureIgateConsent(() => setIgateTwoWay(true))) return;
    igateTwoWay = v;
    if (!v) _rfEpoch++;
    if (v && !igateEnabled) igateEnabled = true;
    _log(LogLevel.info, '网关',
        v ? '已启用双向网关（会向射频转递消息）' : '已关闭双向网关（仅 RF→IS）');
    persist();
    _notify();
    _updateNotification();
    _refreshFilter();
  }

  void setIgateAllowOwn(bool v) {
    if (igateAllowOwn == v) return;
    igateAllowOwn = v;
    _log(
      LogLevel.info,
      '网关',
      v
          ? '已允许源呼号为本机呼号（$myFullCall）的射频报文上传 APRS-IS'
          : '已恢复：源呼号等于本机呼号的射频报文不再上传（own-packet）',
    );
    persist();
    _notify();
    _updateNotification();
  }

  void resetIgateStats() {
    igateGated = 0;
    igateToRf = 0;
    igateDupDropped = 0;
    igateRfSeen = 0;
    igateBlocked = 0;
    igateOwnDropped = 0;
    igateLastReject = '';
    igateLastRfReject = '';
    _igateDedupe.clear();
    _notify();
  }

  void _wireAudio() {
    audio.onRawAprsFrame = (frame) => _digiFrame(frame, srcAudio);
    audio.onSessionEnded = () => _rfSessionEnded(srcAudio);
    audio.onLine = (l) => _onAprsLine(l, rf: true, source: srcAudio);
    audio.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcAudio);
      _setLinkUp(srcAudio, false);
      if (!usingAudio && !multiSource) return;
      final manual = _userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostAudio,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开音频链路' : '音频采集被中断，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && audio.config.autoReconnect) _scheduleReconnect();
    };
    audio.onStateChanged = () {
      if (_disposed) return;
      if (usingAudio) _notifyRx();
    };
    audio.onTxKey = _rigKeyForTx;
    audio.onTxUnkey = _rigUnkey;
  }

  void _wireBox() {
    box.onClosed = () {
      _setLinkUp(srcBox, false);
      if (!_userDisconnected && box.config.autoReconnect) {
        _scheduleReconnectIfNeeded();
      }
    };
    box.onStateChanged = () {
      if (boxOn) _notifyRx();
    };
    box.onEvent = (kind, text) {
      if (kind == 'ERR') _log(LogLevel.warn, '盒子', 'ERR $text');
    };
  }

  void _wireK10() {
    k10.onRawAprsFrame = (frame) => _digiFrame(frame, srcK10);
    k10.onSessionEnded = () => _rfSessionEnded(srcK10);
    k10.onLine = (line) {
      if (_disposed) return;
      _onAprsLine(line, rf: true, source: srcK10);
    };
    k10.onTextLine = (line) {
      if (_disposed) return;
      _onAprsLine(line, rf: false, source: srcK10);
    };
    k10.onClosed = () {
      if (_disposed) return;
      _rfSessionEnded(srcK10);
      _setLinkUp(srcK10, false);
      final retry = _canRetryK10;
      _log(
        _userDisconnected ? LogLevel.info : LogLevel.warn,
        'K10',
        retry ? 'K10 Pro 链路断开，稍后自动重连' : 'K10 Pro 链路断开',
      );
      _notify();
      _updateNotification();
      if (retry) _startK10Reconnect();
    };
    k10.onStateChanged = () {
      if (_disposed) return;
      if (usingK10) _refreshConnected();
      if (k10On) _notifyRx();
    };
  }

  void _wirePkwdwpl() {
    pkwdwpl.onFix = (fix) {
      if (_disposed) return;
      _onPkwdwplFix(fix);
    };
    pkwdwpl.onClosed = () {
      if (_disposed) return;
      _setLinkUp(srcPkwdwpl, false);
      final manual = _userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开航点链路' : '航点链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && pkwdwpl.config.autoReconnect) {
        _scheduleReconnectIfNeeded();
      }
    };
    pkwdwpl.onStateChanged = () {
      if (_disposed) return;
      if (pkwdwplOn) _notifyRx();
    };
  }

  void _wireNmeaGps() {
    nmeaGps.onFix = (fix) {
      if (_disposed) return;
      _onNmeaGpsFix(fix);
    };
    nmeaGps.onClosed = () {
      if (_disposed) return;
      _setLinkUp(srcNmeaGps, false);
      final manual = _userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开外接 GPS 链路' : '外接 GPS 链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!_userDisconnected && nmeaGps.config.autoReconnect) {
        _scheduleReconnectIfNeeded();
      }
    };
    nmeaGps.onStateChanged = () {
      if (_disposed) return;
      if (nmeaGpsOn) _notifyRx();
    };
  }

  void _onNmeaGpsFix(NmeaFix fix) {
    final prev = _lastNmeaFix;
    _lastNmeaFix = fix;
    final first = _ingestExternalFix(
      fix.lat,
      fix.lng,
      status: '外接 GPS（蓝牙）',
      altM: fix.altM,
      speedKmh: fix.speedKmh,
      courseDeg: fix.courseDeg,
      prevLat: prev?.lat,
      prevLng: prev?.lng,
      accuracyM: fix.accuracyM ?? 0,
      satellites: fix.satellites,
    );
    if (first || nmeaGps.fixes == 1) {
      _log(
        LogLevel.info,
        '外接 GPS',
        '收到定位：${fix.lat.toStringAsFixed(5)}, '
            '${fix.lng.toStringAsFixed(5)}'
            '${fix.satellites == null ? '' : ' · ${fix.satellites} 颗星'}'
            '${fix.accuracyM == null ? '' : ' · ±${fix.accuracyM!.toStringAsFixed(0)}m'}',
      );
    }
  }

  void _onPkwdwplFix(PkwdwplFix fix) {
    final p = ParsedPos(
      lat: fix.latitude,
      lng: fix.longitude,
      symbol: fix.symbolCode,
      symbolTable: fix.symbolTable,
      comment: fix.comment,
      course: fix.courseDegrees,
      alt: fix.altitudeMeters,
      format: 'pkwdwpl',
    );
    _upsertStation(
      fix.callsign,
      p,
      raw: fix.raw,
      path: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      toCall: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      via: srcPkwdwpl,
    );
    _pushPacket(Packet(
      fix.raw,
      fix.callsign,
      'WPL',
      'position',
      DateTime.now(),
      source: srcPkwdwpl,
      info: '${fix.latitude.toStringAsFixed(4)}, '
          '${fix.longitude.toStringAsFixed(4)}'
          '${fix.courseDegrees == null ? '' : ' · ${fix.courseDegrees!.toStringAsFixed(0)}°'}'
          '${fix.checksumValid ? '' : ' · 校验不符'}',
    ));
    if (fix.statusValid && igateEnabled) {
      final key = '${fix.callsign}|${fix.latitude.toStringAsFixed(5)}|'
          '${fix.longitude.toStringAsFixed(5)}';
      if (!_gatedWaypoints.contains(key)) {
        final line = Igate.waypointTnc2(
          callsign: fix.callsign,
          lat: fix.latitude,
          lng: fix.longitude,
          symbolTable: fix.symbolTable,
          symbolCode: fix.symbolCode,
        );
        if (line != null && _gateRfToIs(line)) {
          if (_gatedWaypoints.length > 2000) _gatedWaypoints.clear();
          _gatedWaypoints.add(key);
        }
      }
    }
    if (!fix.statusValid) {
      _log(LogLevel.debug, '航点', '${fix.callsign} 状态为 V（GPS 未定位）');
    }
    _notify();
  }

  bool get rfBeaconEnabled => usingK10 ? k10GlobalTxReady :
      (!usingRf || (usingTnc ? tnc.config.rfBeacon : audio.config.rfBeacon));

  bool get beaconNeedsRfEnable => beaconEnabled && usingRf && !rfBeaconEnabled;

  Future<void> enableRfBeacon() async {
    if (!ensureRfConsent(() => unawaited(enableRfBeacon()))) return;
    if (usingTnc) {
      tnc.config.rfBeacon = true;
      await tnc.persistConfig();
    } else if (usingAudio) {
      audio.config.rfBeacon = true;
      await audio.save();
    }
    _log(LogLevel.info, '信标', '已打开射频信标（${_sourceName(dataSource)}）');
    _notify();
    _updateNotification();
  }

  Future<AutoReportResult> toggleAutoReport() async {
    if (beaconEnabled) {
      setBeaconEnabled(false);
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    if (!ensureConsent(beaconConsentScopes,
        then: () => unawaited(toggleAutoReport()))) {
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    setBeaconEnabled(true);
    final needRf = beaconNeedsRfEnable;
    if (needRf) await enableRfBeacon();
    if (myPositionReportable) sendBeacon();
    return AutoReportResult(on: true, rfEnabled: needRf);
  }

  bool get canAutoBeacon => connected &&
      beaconEnabled &&
      myPositionReportable &&
      beaconArmed &&
      consentSatisfied &&
      (!myFixCoarse || beaconForceCoarse || locationMode == 'network') &&
      rfBeaconEnabled;

  Future<void> _connect({bool autoRetry = false}) async {
    if (_connectingAll) return;
    _connectingAll = true;
    try {
      if (aprsIsOn && !isUp(srcAprsIs)) await _connectAprsIs();
      if (acnOn && !acnConnected) await _connectAcn();
      if (tncOn && !isUp(srcTnc)) await _connectTnc();
      if (audioOn && !isUp(srcAudio)) await _connectAudio();
      if (pkwdwplOn && !isUp(srcPkwdwpl)) await _connectPkwdwpl();
      if (nmeaGpsOn && !isUp(srcNmeaGps)) await _connectNmeaGps();
      if (boxOn && !box.connected) await _connectBox();
      if (!autoRetry && k10On && !k10.connected) await _connectK10();
    } finally {
      _connectingAll = false;
    }
  }

  bool _connectingAll = false;

  void _wireAcnLink() {
    acnLink.onLine =
        (l) => _onAprsLine(l, rf: false, source: srcAcn, fromAcn: true);
    acnLink.onDisconnected = () {
      if (_disposed) return;
      _setLinkUp(srcAcn, false);
      acnLogin = null;
      _log(LogLevel.warn, 'APRSNETCN', '链路断开，稍后自动重连');
      _scheduleAcnRetry();
      _notify();
    };
  }

  Future<void> _connectAcn() async {
    if (kIsWeb) return;
    if (!acnOn || acnConnected || _acnConnecting || _disposed) return;
    if (_userDisconnected) return;
    final host = acnServer.trim();
    if (host.isEmpty || acnPort <= 0) {
      if (!_acnConfWarned) {
        _acnConfWarned = true;
        _log(LogLevel.error, 'APRSNETCN', '没有填服务器地址，先填好再连');
        _notify();
      }
      return;
    }
    _acnConfWarned = false;
    _acnConnecting = true;
    acnLogin = null;
    _log(LogLevel.info, 'APRSNETCN', '正在连接 $host:$acnPort…');
    _notify();
    acnLink.server = host;
    acnLink.port = acnPort;
    acnLink.callsign = myFullCall;
    acnLink.passcode =
        acnPasscode.trim().isEmpty ? aprs.passcode : acnPasscode.trim();
    acnLink.account = acnAccount.trim();
    acnLink.password = acnPassword;
    acnLink.filter = filterString;
    final markText = await _installMarkPreview();
    final ok = await acnLink.connect();
    _acnConnecting = false;
    _setLinkUp(srcAcn, ok);
    if (ok) {
      _acnAttempt = 0;
      _acnRetryAt = null;
      _log(LogLevel.info, 'APRSNETCN', '第二条链路已连接');
      if (markText != null &&
          acnLink.send('$myFullCall>APALOC,TCPIP*:>$markText')) {
        _commitInstallMark(markText);
      }
    } else {
      _log(LogLevel.error, 'APRSNETCN', '连接失败，稍后重试');
      _scheduleAcnRetry();
    }
    _notify();
  }

  void _scheduleAcnRetry() {
    if (!acnOn || _userDisconnected || _disposed) return;
    final backoff = [8, 16, 32, 60][_acnAttempt.clamp(0, 3)];
    _acnAttempt++;
    _acnRetryAt = DateTime.now().add(Duration(seconds: backoff));
  }

  void setAcnOn(bool v) {
    if (acnOn == v) return;
    unawaited(toggleSource(srcAcn, v));
  }

  void _dropAcn() {
    _setLinkUp(srcAcn, false);
    acnLogin = null;
    _acnRetryAt = null;
    _acnAttempt = 0;
    acnLink.disconnect();
  }

  Future<void> reconnectAcn() async {
    if (!acnOn || _disposed) return;
    _setLinkUp(srcAcn, false);
    _acnAttempt = 0;
    _acnRetryAt = null;
    await persistNow();
    acnLink.disconnect();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed || !acnOn) return;
    await _connectAcn();
  }


  static const int kRigDefaultPort = 4532;

  int get rigListenPort => rigLocalPort > 0 ? rigLocalPort : kRigDefaultPort;

  String get rigEffHost => rigLocalOn ? '127.0.0.1' : rigHost.trim();

  int get rigEffPort => rigLocalOn ? rigListenPort : rigPort;

  String get rigAddr {
    final h = rigEffHost;
    final port = rigEffPort;
    return h.isEmpty || port <= 0 ? '' : '$h:$port';
  }

  void setRigHost(String v) {
    final t = v.trim();
    if (rigHost == t) return;
    rigHost = t;
    persist();
    _notify();
  }

  void setRigPort(int v) {
    if (rigPort == v) return;
    rigPort = v;
    persist();
    _notify();
  }

  void setRigLocalModel(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalModel == n) return;
    rigLocalModel = n;
    persist();
    _notify();
    _maybeStartRigDaemon();
  }

  void setRigLocalDevice(String v) {
    final t = v.trim();
    if (rigLocalDevice == t) return;
    rigLocalDevice = t;
    persist();
    _notify();
    _maybeStartRigDaemon();
  }

  void setRigLocalBaud(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalBaud == n) return;
    rigLocalBaud = n;
    persist();
    _notify();
  }

  void setRigLocalPttType(String v) {
    final t = v.trim().toUpperCase();
    if (rigLocalPttType == t) return;
    rigLocalPttType = t.isEmpty ? 'RIG' : t;
    persist();
    _notify();
  }

  void setRigLocalPort(int v) {
    final n = v > 65535 ? 0 : (v < 0 ? 0 : v);
    if (rigLocalPort == n) return;
    rigLocalPort = n;
    persist();
    _notify();
  }

  bool get _rigLocalReady =>
      rigLocalModel > 0 &&
      (rigLocalDevice.trim().isNotEmpty || rigLocalModel == 1);

  void _maybeStartRigDaemon() {
    if (!rigLocalOn || rigDaemon.running || !_rigLocalReady || _disposed) return;
    unawaited(startRigDaemon(connect: rigOn));
  }

  Future<void> setRigLocalOn(bool v) async {
    if (rigLocalOn == v) return;
    rigLocalOn = v;
    rigDaemonError = RigDaemonError.none;
    persist();
    _notify();
    if (v) {
      if (_rigLocalReady) await startRigDaemon();
      return;
    }
    await rigDaemon.stop();
    rigDaemonError = RigDaemonError.none;
    if (rigOn) await reconnectRig();
    _notify();
  }

  Future<bool> startRigDaemon({bool connect = true}) async {
    if (kIsWeb || _disposed) return false;
    if (rigDaemon.running) return true;
    if (!rigDaemon.supported) {
      rigDaemonError = RigDaemonError.unsupported;
      _notify();
      return false;
    }
    if (rigLocalModel <= 0) {
      rigDaemonError = RigDaemonError.noModel;
      _notify();
      return false;
    }
    rigDaemonBusy = true;
    rigDaemonError = RigDaemonError.none;
    _notify();
    final cfg = RigDaemonConfig(
      model: rigLocalModel,
      device: rigLocalDevice,
      baud: rigLocalBaud,
      port: rigListenPort,
      pttType: rigLocalPttType,
    );
    final ok = await rigDaemon.start(cfg, reuseExisting: rigReuseExisting);
    if (_disposed) return ok;
    rigDaemonBusy = false;
    rigDaemonError = ok ? RigDaemonError.none : rigDaemon.error;
    _log(
      ok ? LogLevel.info : LogLevel.warn,
      '电台控制',
      ok
          ? '已起本机 rigctld（型号 $rigLocalModel，端口 $rigListenPort）'
          : '起不来本机 rigctld：${rigDaemon.error.name}'
              '${rigDaemon.log.isEmpty ? '' : ' ${rigDaemon.log}'}',
    );
    _notify();
    if (ok && connect && rigOn) await _connectRig();
    return ok;
  }

  Future<void> stopRigDaemon() async {
    rigDaemonBusy = true;
    _notify();
    await rigDaemon.stop();
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    _notify();
  }

  Future<void> setRigReuseExisting(bool v) async {
    if (rigReuseExisting == v) return;
    rigReuseExisting = v;
    persist();
    _notify();
    if (v) {
      if (rigLocalOn && !rigDaemon.running) {
        await startRigDaemon(connect: rigOn);
      }
    } else if (rigDaemon.reused) {
      await stopRigDaemon();
      if (rigOn) await reconnectRig();
    }
  }

  Future<void> setRigOn(bool v) async {
    if (rigOn == v) return;
    rigOn = v;
    persist();
    if (v) {
      if (rigLocalOn && !rigDaemon.running) await startRigDaemon(connect: false);
      await _connectRig();
    } else {
      _dropRig('');
    }
    _notify();
  }

  Future<void> reconnectRig() async {
    _dropRig('');
    if (!rigOn) return;
    await _connectRig();
  }

  void _dropRig(String why) {
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (why.isNotEmpty) rigError = why;
    _notify();
  }

  Future<void> _connectRig() async {
    if (kIsWeb || _disposed) return;
    final host = rigEffHost;
    final port = rigEffPort;
    if (host.isEmpty || port <= 0) {
      rigConnected = false;
      rigError = 'no-address';
      _notify();
      return;
    }
    rigBusy = true;
    rigError = '';
    _notify();
    final ok = await rigLink.connect(host, port);
    if (_disposed) return;
    rigBusy = false;
    rigConnected = ok;
    if (ok) {
      rigError = '';
      _log(LogLevel.info, '电台控制', '已连上 rigctld $host:$port');
      await _refreshRig();
    } else {
      rigError = rigLink.lastError;
      _log(LogLevel.warn, '电台控制', '连不上 rigctld：${rigLink.lastError}');
    }
    _notify();
  }

  Future<void> _refreshRig() async {
    if (!rigConnected || _disposed) return;
    final beforeF = rigFreqHz;
    final beforeM = rigMode;
    final beforeI = rigInfo;
    final st = await rigLink.status();
    if (_disposed || !rigConnected) return;
    if (st != null) {
      if (st.freqHz != null) rigFreqHz = st.freqHz;
      if (st.mode.isNotEmpty) rigMode = st.mode;
      if (st.info.isNotEmpty) rigInfo = st.info;
    }
    if (beforeF != rigFreqHz || beforeM != rigMode || beforeI != rigInfo) {
      _notify();
    }
  }

  Future<void> rigSetFreq(int hz) async {
    final ok = await rigLink.setFreq(hz);
    if (ok) rigFreqHz = hz;
    _notify();
  }

  Future<void> rigSetMode(String mode) async {
    final ok = await rigLink.setMode(mode);
    if (ok) rigMode = mode;
    _notify();
  }

  Future<void> rigSetPtt(bool on) async {
    final ok = await rigLink.setPtt(on);
    rigPtt = ok && on;
    _notify();
  }

  void setRigKeyTx(bool v) {
    if (rigKeyTx == v) return;
    rigKeyTx = v;
    persist();
    _notify();
  }

  void setRigTxFreq(int hz) {
    final v = hz < 0 ? 0 : hz;
    if (rigTxFreqHz == v) return;
    rigTxFreqHz = v;
    persist();
    _notify();
  }

  void setRigTxMode(String mode) {
    final v = mode.trim().toUpperCase();
    if (rigTxMode == v) return;
    rigTxMode = v;
    persist();
    _notify();
  }

  Future<bool> _rigKeyForTx() async {
    if (!rigKeyTx || !rigOn || !rigConnected) return true;
    _rigPreTxFreq = rigFreqHz;
    _rigPreTxMode = rigMode;
    var changed = false;
    if (rigTxFreqHz > 0 && rigFreqHz != rigTxFreqHz) {
      if (await rigLink.setFreq(rigTxFreqHz)) {
        rigFreqHz = rigTxFreqHz;
        changed = true;
      }
    }
    var txMode = rigTxMode.trim().toUpperCase();
    if (txMode.isEmpty && rigTxFreqHz > 0) txMode = 'FM';
    if (txMode.isNotEmpty && rigMode.toUpperCase() != txMode) {
      if (await rigLink.setMode(txMode)) {
        rigMode = txMode;
        changed = true;
      }
    }
    if (!changed) {
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
    }
    if (_disposed || !rigConnected) return false;
    final ok = await rigLink.setPtt(true);
    rigPtt = ok;
    if (!ok) {
      rigError = rigLink.lastError;
      _log(LogLevel.warn, '电台控制',
          'PTT 没按下去（${rigLink.lastError}），这条没有发');
      await _rigRestoreRx();
    }
    _notify();
    return ok;
  }

  Future<void> _rigRestoreRx() async {
    final f = _rigPreTxFreq;
    final m = _rigPreTxMode;
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (!rigConnected) return;
    if (f != null && rigFreqHz != f) {
      if (await rigLink.setFreq(f)) rigFreqHz = f;
    }
    if (m.isNotEmpty && rigMode.toUpperCase() != m.toUpperCase()) {
      if (await rigLink.setMode(m)) rigMode = m;
    }
    _notify();
  }

  Future<void> _rigUnkey() async {
    if (!rigPtt) return;
    if (!rigConnected) {
      rigPtt = false;
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
      return;
    }
    final ok = await rigLink.setPtt(false);
    rigPtt = false;
    if (!ok) {
      _log(LogLevel.warn, '电台控制', '放开 PTT 失败（${rigLink.lastError}）');
    }
    await _rigRestoreRx();
    _notify();
  }

  Future<bool> debugRigKeyForTx() => _rigKeyForTx();

  Future<void> debugRigUnkey() => _rigUnkey();


  Future<void> _connectAprsIs() async {
    if (isUp(srcAprsIs)) return;
    if (connecting) return;
    connecting = true;
    setConnStatus(ConnPhase.connectingServer,
        arg: '${aprs.server}:${aprs.port}');
    _log(LogLevel.info, '连接', '正在连接 ${aprs.server}:${aprs.port}…');
    _notify();
    _updateNotification();
    aprs.callsign = myFullCall;
    aprs.filter = filterString;
    final markText = await _installMarkPreview();
    _igateIsVerified = false;
    final ok = await aprs.connect();
    connecting = false;
    _setLinkUp(srcAprsIs, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      _lastTx = DateTime.now();
      _lastFilter = aprs.filter;
      setConnStatus(ConnPhase.online, arg: myCall);
      _log(LogLevel.info, '连接', '已连接 · $myCall 在线 (过滤: $filterString)');
      if (markText != null &&
          _sendAprs('$myFullCall>APALOC,TCPIP*:>$markText')) {
        _commitInstallMark(markText);
      }
      _sendAprs(_defaultStatusFrame());
      _flushPendingTx();
      final customFrame = _customStatusFrame();
      if (customFrame != null) _customStatusLost = !_sendAprs(customFrame);
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryServer, seconds: backoff);
      _log(LogLevel.error, '连接', '连接失败，${backoff} 秒后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  Future<void> _connectTnc() async {
    if (tncPkwdwplConflict) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
    }
    connecting = true;
    final name = tnc.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingTnc, arg: name);
    _log(LogLevel.info, '连接', '正在连接 TNC：$name');
    _notify();
    _updateNotification();
    final ok = await tnc.connect();
    connecting = false;
    _setLinkUp(srcTnc, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      _lastTx = DateTime.now();
      setConnStatus(ConnPhase.tncConnected, arg: name);
      _log(LogLevel.info, '连接', 'TNC 已连接 · $name（KISS 参数已下发）');
      _flushPendingTx();
      if (beaconEnabled && !tnc.config.rfBeacon) {
        _log(LogLevel.warn, '信标',
            'TNC 模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）');
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryTnc,
          arg: tnc.lastError, seconds: backoff);
      _log(LogLevel.error, '连接',
          'TNC 连接失败（${tnc.lastError}），${backoff} 秒后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  Future<void> _connectAudio() async {
    final isIcom = audio.config.source == AudioSource.icomLan;
    final radioName = audio.config.icomLan.model.id;
    connecting = true;
    setConnStatus(ConnPhase.connectingAudio,
        arg: isIcom ? '$radioName 直连' : audio.backendName);
    _log(
      LogLevel.info,
      '连接',
      isIcom
          ? '正在连接 $radioName 电台（${audio.config.icomLan.host.isNotEmpty ? audio.config.icomLan.host : "未配IP"}）…'
          : '正在打开音频采集（${audio.backendName}）…',
    );
    _notify();
    _updateNotification();
    final ok = await audio.connect();
    connecting = false;
    _setLinkUp(srcAudio, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      _lastTx = DateTime.now();
      final rate = audio.config.afsk.sampleRate;
      setConnStatus(ConnPhase.audioConnected,
          arg: isIcom ? '$radioName 直连' : '${rate}Hz');
      _log(
        LogLevel.info,
        '连接',
        isIcom
            ? '$radioName 直连链路已建立（${audio.config.icomLan.host}:${audio.config.icomLan.controlPort}）'
            : '音频链路已建立 · AFSK 1200 @${rate}Hz（${audio.backendName}）',
      );
      _flushPendingTx();
      if (beaconEnabled && !audio.config.rfBeacon) {
        _log(LogLevel.warn, '信标',
            '${isIcom ? radioName : "音频"}模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）');
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryAudio,
          arg: audio.lastError, seconds: backoff);
      _log(
        LogLevel.error,
        '连接',
        isIcom
            ? '$radioName 连接失败（${audio.lastError}），$backoff 秒后自动重试'
            : '音频链路打开失败（${audio.lastError}），$backoff 秒后自动重试',
      );
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  Future<void> _connectBox() async {
    if (box.connected) return;
    final conflict = await guardDeviceConnect(srcBox);
    if (conflict != null) {
      box.lastError = conflict;
      _log(LogLevel.warn, '盒子', '设备被别的链路占用，盒子暂不连接。');
      return;
    }
    final ok = await box.connect();
    _setLinkUp(srcBox, ok);
    if (ok) {
      _log(LogLevel.info, '盒子', '已连接 ${box.device?.label ?? ''}');
    }
  }

  Future<void> _connectK10({bool Function()? allowed}) async {
    if (k10.connected || k10.connecting) return;
    final conflict = await guardDeviceConnect(srcK10);
    if (_disposed || allowed?.call() == false) return;
    if (conflict != null) {
      k10.lastError = conflict;
      k10.lastDetail = conflict;
      _setLinkUp(srcK10, false);
      _log(LogLevel.warn, 'K10', '设备被其它链路占用，暂时不连接 K10 Pro');
      return;
    }
    final ok = await k10.connect();
    if (_disposed) return;
    _setLinkUp(srcK10, ok);
    if (ok) {
      _log(LogLevel.info, 'K10', '已连接 ${k10.device?.label ?? ''}，只读接收 APRS');
    } else {
      _log(LogLevel.warn, 'K10', '连接失败：${k10.lastError}');
    }
    _notify();
  }

  Future<void> _connectPkwdwpl() async {
    if (tncPkwdwplConflict) {
      pkwdwpl.lastError = 'device-in-use';
      pkwdwpl.lastDetail = 'device-in-use';
      _setLinkUp(srcPkwdwpl, false);
      _log(
        LogLevel.warn,
        '连接',
        '航点链路与 TNC 绑定了同一台设备（${tnc.device?.label}），已拒绝连接：'
            '两条链路同时连会互相抢走接收数据（发送正常、收不到报文）。'
            '请到设备页给航点链路换一台设备。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = pkwdwpl.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingPkwdwpl, arg: name);
    _log(LogLevel.info, '连接', '正在连接航点链路：$name');
    _notify();
    _updateNotification();
    final ok = await pkwdwpl.connect();
    connecting = false;
    _setLinkUp(srcPkwdwpl, ok);
    if (ok) {
      _userDisconnected = false;
      _reconnectAttempt = 0;
      setConnStatus(ConnPhase.pkwdwplConnected, arg: name);
      _log(LogLevel.info, '连接', '航点链路已建立 · $name（只收不发）');
    } else {
      _log(LogLevel.error, '连接',
          '航点连接失败（${pkwdwpl.lastError}），稍后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  Future<void> _connectNmeaGps() async {
    if (nmeaGps.connected) return;
    final owner = deviceBoundBy(nmeaGps.device?.id);
    if (owner != null && owner != srcNmeaGps) {
      nmeaGps.lastError = 'device-in-use';
      nmeaGps.lastDetail = 'device-in-use';
      _setLinkUp(srcNmeaGps, false);
      _log(
        LogLevel.warn,
        '连接',
        '${nmeaGps.device?.label} 正被 ${_sourceName(owner)} 占用，'
            '外接 GPS 暂不连接（两条链路同时连会互相抢走接收数据）。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = nmeaGps.device?.label ?? '未绑定设备';
    _log(LogLevel.info, '连接', '正在连接外接 GPS：$name');
    _notify();
    _updateNotification();
    final ok = await nmeaGps.connect();
    connecting = false;
    _setLinkUp(srcNmeaGps, ok);
    if (ok) {
      _log(LogLevel.info, '连接', '外接 GPS 链路已建立 · $name（只收定位）');
    } else {
      _log(LogLevel.error, '连接',
          '外接 GPS 连接失败（${nmeaGps.lastError}），稍后自动重试');
    }
    _notify();
    _updateNotification();
    _scheduleReconnectIfNeeded();
  }

  bool _sendAprs(String raw) {
    final ok = aprs.send(raw);
    if (!ok) {
      _log(LogLevel.warn, '连接', 'APRS-IS 没有发出：${_trunc(raw)}');
    }
    return ok;
  }

  void _sendRaw(String raw) {
    for (final src in posTxTargets) {
      if (_sendVia(src, lineForLink(src, raw)) == null && src != srcK10) packetsTx++;
    }
  }

  String? _sendRawMsg(String raw, {void Function(bool)? onK10Result}) =>
      _sendVia(dataSourceMsg, lineForLink(dataSourceMsg, raw),
          onK10Result: onK10Result);

  String? _sendVia(String src, String raw, {void Function(bool)? onK10Result}) {
    if (!canTransmit(src)) {
      _log(LogLevel.warn, _sourceName(src), '该链路为只读，已拒绝发送：${_trunc(raw)}');
      return 'read-only';
    }
    if (src == srcK10) {
      if (!k10GlobalTxReady) return 'not-connected';
      final snapshot = k10.aprsSettings.lastSnapshot!;
      final colon = raw.indexOf(':');
      if (colon < 0 || RfRelay.source(raw) != myFullCall.toUpperCase() ||
          raw.contains('\r') || raw.contains('\n')) return 'bad-format';
      final info = raw.substring(colon + 1);
      if (info.isEmpty || info.startsWith('}')) return 'bad-format';
      if (info.startsWith(':')) {
        if (info.length < 11 || info[10] != ':' ||
            utf8.encode(info.substring(11).split('{').first).length > tncMaxMsgLen) {
          return 'too-long';
        }
      }
      try {
        final packet = K10AprsTx.raw(snapshot.config, info);
        final position = RfRelay.position(packet.preview);
        final epoch = _rfEpoch;
        final future = k10.aprsSettings.scheduleTransmit(
          snapshot, packet.bytes,
          priority: position ? K10TxPriority.beacon :
              (info.startsWith(':') ? K10TxPriority.message : K10TxPriority.manual),
          lifetime: Duration(seconds: position ? 15 : 65),
          key: position ? 'beacon' : packet.preview,
          allowed: () => k10GlobalTxReady && _rfEpoch == epoch &&
              (position ? dataSource == srcK10 :
                  (dataSource == srcK10 || dataSourceMsg == srcK10)),
        );
        _recordRfRelay('tx-queued');
        unawaited(future.then((_) {
          if (_disposed) return;
          onK10Result?.call(true);
          noteK10Tx(packet.preview,
              kind: position ? 'position' : (info.startsWith(':') ? 'message' : 'status'),
              info: l10n.k10RfTxAccepted);
          _recordRfRelay('tx-accepted');
          if (position) beaconsSent++;
        }).catchError((Object error) {
          if (_disposed) return;
          onK10Result?.call(false);
          _recordRfRelay('tx-error');
          _log(LogLevel.warn, 'K10', '${l10n.k10RfTxUnconfirmed}: $error');
        }));
        return null;
      } on K10AprsFailure catch (error) {
        _log(LogLevel.warn, 'K10', 'TX: ${error.name}');
        return error == K10AprsFailure.busy ? 'busy' : 'send-failed';
      } on K10AprsInputError {
        return 'bad-format';
      } on FormatException {
        return 'too-long';
      }
    }
    if (src == srcTnc) {
      final err = tnc.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, 'TNC', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _noteRfTx(raw);
      }
      return err;
    }
    if (src == srcAudio) {
      final err = audio.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, '音频', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _noteRfTx(raw);
      }
      return err;
    }
    if (src == srcAcn) {
      if (!acnConnected || !acnLink.connected) {
        _log(LogLevel.warn, 'APRSNETCN', '链路没在线，这条没有发：${_trunc(raw)}');
        return 'not-connected';
      }
      final ok = acnLink.send(raw);
      if (!ok) {
        _log(LogLevel.warn, 'APRSNETCN', '发送失败：${_trunc(raw)}');
        return 'send-failed';
      }
      return null;
    }
    if (!_sendAprs(raw)) return 'send-failed';
    return null;
  }

  String? sendTestFrame() {
    if (!connected) return 'not-connected';
    final raw = LinkDiag.testFrame(myFullCall, txPath, appVersion);
    if (usingK10) return _sendVia(srcK10, raw);
    final err = _sendVia(dataSource, raw);
    if (err != null) return err;
    _lastTx = DateTime.now();
    _log(LogLevel.info, '测试', '已发出测试帧：${_trunc(raw)}');
    _pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: dataSource,
      info: '链路测试',
    ));
    _notify();
    return null;
  }

  String get _destHeader {
    final p = txPath;
    final comma = p.indexOf(',');
    return comma < 0 ? p : p.substring(0, comma);
  }

  String sendStatus() {
    var text = aprsStatusText.trim();
    if (text.isEmpty) {
      text = _defaultStatusText;
    }
    if (text.length > statusMaxLen) {
      text = text.substring(0, statusMaxLen);
    }
    text = text.replaceAll(_lineBreaksRe, ' ').trim();
    final raw = '$myFullCall>$_destHeader:>$text';
    if (usingK10) {
      _sendVia(srcK10, raw);
      return raw;
    }
    _pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: dataSource,
      info: text,
    ));
    _sendRaw(raw);
    _lastTx = DateTime.now();
    _log(LogLevel.info, '状态', '已发出状态报文：${_trunc(text)}');
    setConnStatus(
      usingTnc
          ? ConnPhase.statusSentTnc
          : (usingAudio ? ConnPhase.statusSentAudio : ConnPhase.statusSent),
      arg: myCall,
    );
    _notify();
    _updateNotification();
    return raw;
  }

  static String get _defaultStatusText =>
      'APRSlocus CONNECT v$appVersion $platformTag';

  String _defaultStatusFrame() =>
      '$myFullCall>APALOC,TCPIP*:>$_defaultStatusText';

  Future<String?> _installMarkPreview() async {
    if (installMarkSent) return null;
    final mark = InstallMark.of(await Blacklist.deviceId());
    if (mark == null) return null;
    return InstallMark.text('APRSlocus', mark, max: statusMaxLen);
  }

  bool _commitInstallMark(String text) {
    if (installMarkSent) return false;
    installMarkSent = true;
    persist();
    _log(LogLevel.info, '连接', '首次上线：单独发一帧注册帧 $text');
    return true;
  }

  Future<String?> _installMarkStatusText() async {
    final text = await _installMarkPreview();
    if (text == null) return null;
    return _commitInstallMark(text) ? text : null;
  }

  @visibleForTesting
  Future<String?> debugInstallMarkPreview() => _installMarkPreview();

  @visibleForTesting
  Future<String?> debugInstallMarkText() => _installMarkStatusText();

  String? _customStatusFrame() {
    final custom = aprsStatusText.trim();
    if (custom.isEmpty) return null;
    var txt = custom.replaceAll(_lineBreaksRe, ' ').trim();
    if (txt.length > statusMaxLen) txt = txt.substring(0, statusMaxLen);
    return '$myFullCall>$_destHeader:>$txt';
  }

  bool get _autoAckEnabled => dataSourceMsg == srcK10 ? false :
      !usingRfMsg || (dataSourceMsg == srcTnc ? tnc.config.autoAck : audio.config.autoAck);


  static const int tncMaxMsgLen = 67;

  int get msgLenLimit => usingRfMsg ? tncMaxMsgLen : 0;

  int get k10MessageByteLimit {
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return tncMaxMsgLen;
    try {
      final overhead = K10AprsTx.raw(snapshot.config, ':N0CALL   :{00000').bytes.length;
      return math.min(tncMaxMsgLen, K10AprsTx.maxFrameLength - overhead);
    } on K10AprsInputError {
      return tncMaxMsgLen;
    } on FormatException {
      return tncMaxMsgLen;
    }
  }

  int get rfMaxFrame => usingK10 ? K10AprsTx.maxFrameLength :
      (usingTnc ? tnc.config.maxFrame : audio.config.maxFrame);

  bool get groupChatAllowed => true;

  bool get rfActive => usingRf && connected;

  bool _disposed = false;

  bool get isDisposed => _disposed;

  final PerfGuard _perfGuard = PerfGuard();

  bool autoPerfMode = true;

  TimingsCallback? _timingsCallback;

  void _startPerfGuard() {
    if (_timingsCallback != null) return;
    _timingsCallback = _onFrameTimings;
    SchedulerBinding.instance.addTimingsCallback(_timingsCallback!);
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (_disposed || !autoPerfMode) return;
    var changed = false;
    final now = DateTime.now();
    for (final t in timings) {
      final ms = t.totalSpan.inMicroseconds / 1000.0;
      if (_perfGuard.add(ms, now)) changed = true;
    }
    if (!changed) return;
    C.perfMode = _perfGuard.bad;
    _log(
      LogLevel.info,
      '性能',
      C.perfMode ? '掉帧偏多，已关闭磨砂与脉冲动画' : '帧率恢复，已回到常规渲染',
    );
    _notify();
  }

  void setAutoPerfMode(bool v) {
    if (autoPerfMode == v) return;
    autoPerfMode = v;
    if (!v) {
      _perfGuard.reset();
      C.perfMode = false;
    }
    persist();
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    super.notifyListeners();
  }

  bool _rxNotifyPending = false;
  Timer? _rxNotifyTimer;

  void _notifyRx() {
    if (_disposed) return;
    if (_rxNotifyPending) return;
    _rxNotifyPending = true;
    _rxNotifyTimer?.cancel();
    final desktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    _rxNotifyTimer = Timer(
      Duration(milliseconds: desktop ? 800 : 250),
      () {
        _rxNotifyPending = false;
        if (!_disposed) super.notifyListeners();
      },
    );
  }

  int stationsVersion = 0;

  final StreamController<int> _stationsCtrl = StreamController<int>.broadcast();
  Stream<int> get stationsStream => _stationsCtrl.stream;

  void _bumpStationsVersion() {
    stationsVersion++;
    if (!_stationsCtrl.isClosed && _stationsCtrl.hasListener) {
      _stationsCtrl.add(stationsVersion);
    }
  }

  int _statusSig = 0;
  bool _statusSigInit = false;
  int _statusSigCache = 0;
  bool _statusSigCacheValid = false;
  int _statusSigVersion = -1;
  int _statusSigWindowSec = -1;
  DateTime? _statusSigExpiry;

  int _computeStatusSig() {
    final now = DateTime.now();
    final window = Station.onlineWindowSec;
    final expiry = _statusSigExpiry;
    if (_statusSigCacheValid &&
        _statusSigVersion == stationsVersion &&
        _statusSigWindowSec == window &&
        (expiry == null || now.isBefore(expiry))) {
      return _statusSigCache;
    }
    var h = 0;
    DateTime? nextExpiry;
    for (final s in stations) {
      final st = s.effectiveStatus;
      h = h * 31 + st.index;
      if (st != St.offline) {
        final exp = s.lastHeard.add(Duration(seconds: window));
        if (nextExpiry == null || exp.isBefore(nextExpiry)) nextExpiry = exp;
      }
    }
    _statusSigCache = h;
    _statusSigCacheValid = true;
    _statusSigVersion = stationsVersion;
    _statusSigWindowSec = window;
    _statusSigExpiry = nextExpiry;
    return h;
  }

  bool _bumpStatusVersionIfChanged() {
    final sig = _computeStatusSig();
    if (!_statusSigInit) {
      _statusSigInit = true;
      _statusSig = sig;
      return false;
    }
    if (sig != _statusSig) {
      _statusSig = sig;
      _bumpStationsVersion();
      return true;
    }
    return false;
  }

  int _statVersion = -1;
  int _onlineCount = 0, _movingCount = 0, _stoppedCount = 0;
  void _refreshStats() {
    if (_statVersion == stationsVersion) return;
    _statVersion = stationsVersion;
    var o = 0, m = 0, s = 0;
    for (final x in stations) {
      switch (x.effectiveStatus) {
        case St.moving:
          m++;
          o++;
          break;
        case St.stopped:
          s++;
          o++;
          break;
        case St.online:
          o++;
          break;
        default:
          break;
      }
    }
    _onlineCount = o;
    _movingCount = m;
    _stoppedCount = s;
  }

  int get online {
    _refreshStats();
    return _onlineCount;
  }

  int get moving {
    _refreshStats();
    return _movingCount;
  }

  int get stoppedCount {
    _refreshStats();
    return _stoppedCount;
  }

  Future<bool> startTracking() async {
    if (useSimLocation) {
      final alive = await loc.startKeepAlive();
      locStatus = alive ? '模拟位置 · 后台保活' : '模拟位置';
      _notify();
      return true;
    }
    final ok = await loc.start();
    if (!ok) {
      locStatus = '定位失败';
      _log(LogLevel.error, '定位', '定位启动失败');
      _notify();
    } else {
      _log(LogLevel.info, '定位', '定位服务已启动');
      _verifyServiceUp();
      unawaited(MotionService.instance.start(motion: _needMotion));
      unawaited(MotionService.instance.refresh().then((_) {
        if (!_disposed) _syncSteps();
      }));
    }
    return ok;
  }

  int _serviceUpRetry = 0;

  void _verifyServiceUp() {
    Future.delayed(const Duration(seconds: 3), () async {
      if (_disposed || !loc.running) return;
      if (await loc.serviceAlive()) {
        _serviceUpRetry = 0;
        return;
      }
      if (_serviceUpRetry >= 3) {
        locStatus = '定位失败';
        _log(LogLevel.error, '定位', '前台服务三次都没起来');
        _notify();
        return;
      }
      _serviceUpRetry++;
      _log(LogLevel.error, '定位', '前台服务没起来，第 $_serviceUpRetry 次重试');
      _notify();
      await startTracking();
    });
  }

  void stopTracking() {
    loc.stop();
    if (crashDetectEnabled) {
      unawaited(MotionService.instance.start(motion: true));
    } else {
      unawaited(MotionService.instance.stop());
    }
    myHasFix = false;
    _resetSelfFix();
    locStatus = '定位已停止';
    _log(LogLevel.info, '定位', '定位已停止');
    _notify();
  }

  Future<void> _onFix(
    double lat,
    double lng,
    double alt,
    double speed,
    double bearing,
    bool lastKnown,
    double accuracy,
    String source,
    int? satellites,
  ) async {
    if (_disposed) return;
    if (useSimLocation) return;
    if (nmeaGpsOn && nmeaGps.fresh) return;
    if (garmin.on && garmin.fresh) return;

    final coarse = !lastKnown && (source == 'network' || source == 'passive');
    if (coarse && garmin.on) return;
    if (coarse) {
      final gapSec = _lastFixTime == null
          ? 1 << 30
          : DateTime.now().difference(_lastFixTime!).inSeconds;
      final jumpKm = _lastFixLat == null
          ? 0.0
          : haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      if (gapSec < _kCoarseHoldSec || jumpKm > _kCoarseJumpKm) {
        _log(
          LogLevel.debug,
          '定位',
          '忽略粗定位点（来源 $source）：'
          '距上次 GPS ${gapSec}s / 位移 ${jumpKm.toStringAsFixed(2)}km',
        );
        _notify();
        return;
      }
    }

    if (!coarse && !lastKnown) {
      _adaptGpsSampling(
        lat: lat,
        lng: lng,
        speed: speed,
        accuracy: accuracy,
      );
      _maybeFeedK10Position();
    }

    final motion = sensorAssist
        ? await MotionService.instance.refresh()
        : MotionSample.unknown;
    if (!sensorAssist) await MotionService.instance.refresh();
    if (_disposed) return;
    _syncSteps();

    if (!lastKnown && !coarse && _lastFixLat != null) {
      final dKm = haversine(_lastFixLat!, _lastFixLng!, lat, lng);
      final gapSec = DateTime.now().difference(_lastFixTime!).inSeconds;
      if (dKm > _kFixJumpKm && gapSec < _kFixJumpWindowSec) {
        final nearPending = _pendingFixLat != null &&
            haversine(_pendingFixLat!, _pendingFixLng!, lat, lng) < _kFixConfirmKm;
        if (nearPending) {
          _pendingFixCount++;
        } else {
          _pendingFixLat = lat;
          _pendingFixLng = lng;
          _pendingFixCount = 1;
        }
        if (_pendingFixCount < _kFixConfirmNeed) {
          _log(
            LogLevel.info,
            '定位',
            '疑似跳变，暂不记录：距上次可信位置 ${dKm.toStringAsFixed(1)}km'
                '（第 $_pendingFixCount 次，连续 $_kFixConfirmNeed 次一致才接受）',
          );
          _notify();
          return;
        }
        _log(
          LogLevel.info,
          '定位',
          '位置确认已变化（${_pendingFixCount} 次一致）：轨迹从新位置重新开始',
        );
        myTrack.clear();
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
      _log(LogLevel.debug, '定位', '已有实时定位，忽略系统缓存位置');
      return;
    }

    final out = (lastKnown || coarse)
        ? (lat, lng, false)
        : _selfFilter.feed(
            lat,
            lng,
            speed * 3.6,
            accuracy,
            sensorMoving: motion.moving,
          );
    final outLat = out.$1;
    final outLng = out.$2;
    final still = out.$3;

    final first = !myHasFix;
    myLat = outLat;
    myLng = outLng;
    myAlt = alt;
    myHasFix = true;
    if (!lastKnown) myFixAt = DateTime.now();
    if (!lastKnown) _pendingSavedPos = false;
    myFixCoarse = coarse;
    myAccuracy = coarse
        ? (accuracy > _kCoarseAccuracyFloorM ? accuracy : _kCoarseAccuracyFloorM)
        : (accuracy > 0 ? accuracy : 0);
    if (!lastKnown) mySats = satellites;
    if (!lastKnown && !coarse) {
      _lastFixLat = outLat;
      _lastFixLng = outLng;
      _lastFixTime = DateTime.now();
      _hadLiveFix = true;
    }
    if (!coarse) {
      mySpeed = speed * 3.6;
      if (bearing >= 0) myCourse = bearing;
      if (motion.hasCompass &&
          motion.heading >= 0 &&
          motion.moving &&
          mySpeed! < 3.0) {
        myCourse = motion.heading;
      }
      if ((mySpeed ?? 0) >= _kTurnMinSpeedKmh) {
        _turnDot.onCourse(myCourse, DateTime.now());
      }
    }
    locStatus = coarse ? '网络定位（粗）' : (still ? '静止' : '已定位');
    final last = myTrack.isEmpty ? null : myTrack.last;
    final weak = PosQuality.weakFix(sats: satellites, accuracyM: accuracy);
    final weakGate = weak && !beaconForceCoarse;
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
      final keepAlive =
          gapSec >= gapNeed && movedM >= PosQuality.trackMinMoveM;
      if (last == null || movedM > minDistM || keepAlive) {
        myTrack.add(TrackPt(outLat, outLng, DateTime.now()));
        if (myTrack.length > maxTrackPts) {
          myTrack.removeRange(0, myTrack.length - maxTrackPts);
        }
        if (trackLogOn) {
          TrackLogStore.instance.record(
            lat: outLat,
            lng: outLng,
            speedKmh: speed * 3.6,
            course: myCourse,
            alt: alt,
            accuracyM: accuracy,
            hr: myHr,
          );
        }
        if (last != null) _addMileage(movedM / 1000.0);
      }
    }
    if (filterFollow && !coarse) {
      filterLat = outLat;
      filterLng = outLng;
    }
    if (first) {
      _log(
        LogLevel.info,
        '定位',
        '首次定位 ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} 网格 $myGrid',
      );
    }
    _notify();
    _updateNotification();
    unawaited(_refreshBattery());
  }

  String get beaconAttachedDetail {
    final l = l10n;
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      return l.beaconAttachedHr('$myHr bpm');
    }
    return l.beaconAttachedNone;
  }

  void sendBeacon() {
    _sendBeaconNow(force: true);
  }

  void _sendBeaconNow({bool force = false}) {
    if (!myPositionReportable) return;
    if (!force && !beaconEnabled) return;
    if (!consentSatisfied) {
      ensureConsent(beaconConsentScopes);
      return;
    }
    final lat = myLat!;
    final lng = myLng!;
    final raw = AprsFmt.position(
      myFullCall,
      lat,
      lng,
      beaconSymbolNow,
      ambiguity: beaconAmbiguity,
      comment: _beaconComment(),
      path: txPath,
    );
    if (usingK10) {
      if (_sendVia(srcK10, raw) == null) {
        _lastBeacon = DateTime.now();
        _lastBeaconLat = lat;
        _lastBeaconLng = lng;
        _turnDot.markSent();
      }
      _notify();
      return;
    }
    _pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'position',
        DateTime.now(),
        source: dataSource,
        info: '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} · 手动上报',
      ),
    );
    if (connected) {
      _sendRaw(raw);
      _lastTx = DateTime.now();
      _k10FollowBeacon();
      final mark = TrackPt(lat, lng, DateTime.now());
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
      setConnStatus(
        usingTnc
            ? ConnPhase.positionSentTnc
            : (usingAudio
                ? ConnPhase.positionSentAudio
                : ConnPhase.positionSent),
        arg: myCall,
      );
    } else {
      setConnStatus(ConnPhase.demoBeacon);
    }
    beaconsSent++;
    _lastBeacon = DateTime.now();
    _lastBeaconLat = lat;
    _lastBeaconLng = lng;
    _turnDot.markSent();
    AchievementCenter.instance.bump('sendCoord');
    _log(
      LogLevel.info,
      '信标',
      '已上报位置 网格 $myGrid'
          '${mySpeed != null && mySpeed! > 0 ? ' ${mySpeed!.toStringAsFixed(0)}km/h' : ''}'
          '${connected ? ' · 已发送' : ' · 未连接，仅本地记录'}',
    );
    _notify();
    _updateNotification();
  }

  void _addMileage(double dKm) {
    if (!dKm.isFinite || dKm <= 0) return;
    tripMileageKm += dKm;
    totalMileageKm += dKm;
    _saveMileageThrottled();
  }

  void _saveMileageThrottled() {
    final now = DateTime.now();
    if (now.difference(_lastMileageSave).inSeconds < 20) return;
    _lastMileageSave = now;
    unawaited(_persistTotalMileage());
  }

  Future<void> _persistTotalMileage() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      await p.setDouble('totalMileageKm', totalMileageKm);
    } catch (_) {}
  }

  void _resetTripMileage() {
    tripMileageKm = 0;
  }

  String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }

  String _beaconComment() {
    final ext = StringBuffer();
    String? cst;
    if (beaconIncludeSpeed &&
        beaconIncludeCourse &&
        myCourse != null &&
        mySpeed != null) {
      final crs = myCourse!.round().clamp(0, 359).toString().padLeft(3, '0');
      final kt = (mySpeed! * 0.539957)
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
    if (beaconIncludeBattery && _battery >= 0) {
      parts.add('Bat:$_battery%');
    }
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      parts.add('HR=$myHr');
    }
    if (beaconIncludeTripMileage) {
      parts.add('TRV:${_fmtMileageField(tripMileageKm)}');
    }
    if (beaconIncludeTotalMileage) {
      parts.add('ODO:${_fmtMileageField(totalMileageKm)}');
    }
    if (beaconIncludeSteps && stepsToday > 0) {
      parts.add('STEPS=$stepsToday');
    }
    if (beaconIncludeSats && (mySats ?? 0) > 0) {
      parts.add('SAT=$mySats');
    }
    if (beaconIncludeDeskLoad) {
      final u = DesktopMetrics.latest;
      final cpu = u?.cpu;
      final mem = u?.mem;
      if (cpu != null && cpu >= 0) parts.add('CPU=$cpu%');
      if (mem != null && mem >= 0) parts.add('MEM=$mem%');
    }
    if (myComment.trim().isNotEmpty) {
      parts.add(myComment.trim());
    }
    final sat = satQso;
    if (sat != null) parts.add(sat.encode());
    return parts.join(' ');
  }

  Future<void> reconnect() async {
    _userDisconnected = false;
    _reconnectTimer?.cancel();
    _lastFilter = '';
    if (audioOn) {
      await audio.restart();
      _setLinkUp(srcAudio, audio.connected);
      if (audio.connected) {
        setConnStatus(ConnPhase.audioConnected,
            arg: '${audio.config.afsk.sampleRate}Hz');
      }
    }
    if (tncOn) {
      await tnc.restart();
      _setLinkUp(srcTnc, tnc.connected);
      if (tnc.connected) {
        setConnStatus(ConnPhase.tncConnected,
            arg: tnc.device?.label ?? '');
      }
    }
    if (pkwdwplOn) {
      await pkwdwpl.restart();
      _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    }
    if (nmeaGpsOn) {
      await nmeaGps.restart();
      _setLinkUp(srcNmeaGps, nmeaGps.connected);
    }
    if (boxOn) {
      await box.restart();
      _setLinkUp(srcBox, box.connected);
    }
    if (k10On) {
      await k10.restart();
      _setLinkUp(srcK10, k10.connected);
    }
    if (!aprsIsOn) {
      _notify();
      _updateNotification();
      return;
    }
    aprs.disconnect();
    connected = false;
    _notify();
    _updateNotification();
    await _connect();
  }

  Future<void> toggleConnect() async {
    if (anyLinkUp) {
      _plannedLinkChange(disconnecting: true);
      _reconnectAttempt = 0;
      k10.stopAutoBeacon();
      _reconnectTimer?.cancel();
      if (aprsIsOn) aprs.disconnect();
      if (acnOn || isUp(srcAcn)) _dropAcn();
      if (tncOn || isUp(srcTnc)) await tnc.disconnect();
      if (audioOn || isUp(srcAudio)) await audio.disconnect();
      if (pkwdwplOn || isUp(srcPkwdwpl)) await pkwdwpl.disconnect();
      _linkUp.clear();
      _refreshConnected();
      setConnStatus(ConnPhase.manual);
      _notify();
      _updateNotification();
      return;
    }
    if (!dataNoticeAccepted) {
      pendingDataNotice = true;
      _notify();
      return;
    }
    if (connectBlockedNoServer) {
      markConnectNoServer();
      return;
    }
    _plannedLinkChange(disconnecting: false);
    await _connect();
  }

  void _onAprsLine(String line,
      {required bool rf, String source = 'local', bool fromAcn = false}) {
    _rxSource = source;
    if (fromAcn && _isMainMirror(line)) return;
    if (fromAcn && !line.startsWith('#')) acnRx++;
    if (!fromAcn) _noteMainLine(line);
    if (!fromAcn) {
      if (rf) {
        _gateRfToIs(line, source: source);
      } else if (source == srcAprsIs) {
        if (_igateIsVerified && !passcodeInvalid) _observeInternetForGate(line);
        _gateIsToRf(line);
      }
    }
    try {
      if (line.startsWith('#')) {
        if (fromAcn) {
          _noteAcnServerLine(line);
          return;
        }
        final lm = _isLogRespRe.firstMatch(line);
        if (lm != null) {
          final status = lm.group(2)!.toLowerCase();
          if (!rf && source == srcAprsIs) {
            _igateIsVerified = status == 'verified' &&
                lm.group(1)!.toUpperCase() == myFullCall.toUpperCase();
          }
          if (status == 'unverified') {
            passcodeInvalid = true;
            _log(LogLevel.warn, '连接', '登录未验证：passcode 或账号口令可能不对（unverified）');
            if (connected) {
              setConnStatus(ConnPhase.unverified);
              _notify();
              _updateNotification();
            }
          } else {
            passcodeInvalid = false;
            _log(LogLevel.info, '连接', '登录已通过服务器验证');
          }
        }
        return;
      }
      final outer = _splitTnc2Header(line);
      final hdr = _unwrapThirdParty(outer);
      if (hdr.src.isEmpty) return;
      final src = hdr.src;
      final body = hdr.body;
      final path = hdr.path;
      final toCall = hdr.toCall;
      final relay = hdr.relay;
      if (!fromAcn) {
        _observeRf(line, '${hdr.src}>${outer.toCall}:${hdr.body}',
            rf: rf, source: source);
      }
      if (rf) _noteHeard(line, source);
      final type = _packetType(body);
      var info = body;
      if (path.isNotEmpty &&
          path.toUpperCase() != 'APRS' &&
          path.toUpperCase() != 'TCPIP*') {
        info = '$info  ·  [via $path]';
      }

      if (body.startsWith('>')) {
        int? si;
        final stText = _statusTextOf(body);
        if (stText != null) {
          si = stations.indexWhere((s) => s.call == src);
          if (si >= 0) {
            stations[si].statusText = stText;
            _stationsDirty = true;
          }
        }
        _mergeApStatus(src, body, stationIndex: si);
      }

      if (body.startsWith('>') && line.contains('APFMO')) {
        final fmo = _parseFmoStatus(body);
        if (fmo != null) {
          _upsertFmoStatus(src, fmo);
          info = fmo.entries.map((e) => '${e.key}:${e.value}').join(' · ');
        }
      }

      if (body.startsWith('T#')) {
        final t = parseTelemetryReport(body, call: src);
        if (t != null) {
          final cur = _telemetry.putIfAbsent(src.toUpperCase(), () => t);
          if (!identical(cur, t)) cur.copyReport(t);
          _trimTelemetry();
          info = '遥测 T#${t.sequence}';
          _notify();
        }
      }

      final telemetryMeta = body.startsWith(':') && _applyTelemetryMeta(body);
      if (telemetryMeta) info = '遥测定义';

      if (!telemetryMeta && body.startsWith(':')) {
        final parsed = _parseIncomingMessage(src, body);
        if (parsed != null) {
          info = parsed.$1;
          _log(LogLevel.info, '消息', '收到 $src：${_trunc(parsed.$1)}');
          final state = WidgetsBinding.instance.lifecycleState;
          if (state == AppLifecycleState.paused ||
              state == AppLifecycleState.inactive) {
            String? groupName;
            final colon = body.indexOf(':');
            if (colon > 1) {
              final addressee = body.substring(1, colon).trim();
              for (final g in chatGroups) {
                if (g.groupCall.toUpperCase() == addressee.toUpperCase()) {
                  groupName = g.name;
                  break;
                }
              }
            }
            if (groupName != null) {
              loc.showMessageNotification('群·$groupName', parsed.$1);
            } else {
              loc.showMessageNotification(src, parsed.$1);
            }
          }
          final ackId = parsed.$2;
          if (ackId != null && rf &&
              const [srcTnc, srcAudio, srcK10].contains(source)) {
            bool enabled() => switch (source) {
              srcTnc => tnc.config.autoAck,
              srcAudio => audio.config.autoAck,
              _ => _k10AutoRfAck && (_k10ForwardArmed || k10GlobalTxReady) &&
                  k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.autoReply) == '0',
            };
            if (enabled() &&
                body.startsWith(':${myFullCall.padRight(9)}:') &&
                RfRelay.validCall(src) &&
                _ackIdRe.hasMatch(ackId)) {
              final ack = '$myFullCall>APALOC::${src.padRight(9)}:ack$ackId';
              final frame = Ax25.encodeTnc2(ack);
              if (frame != null) _relayRf(frame, ack, source, enabled, ack: true,
                  dedupe: const Duration(seconds: 15));
            }
          } else if (ackId != null && source != srcK10 && msgLinkUp && _autoAckEnabled) {
            final ack = '$myFullCall>$_destHeader::${src.padRight(9)}:ack$ackId';
            _sendRawMsg(ack);
            _pushPacket(
              Packet(
                ack,
                myFullCall,
                'APRS',
                'message',
                DateTime.now(),
                source: dataSourceMsg,
                info: '自动 ack → $src ($ackId)',
              ),
            );
          }
        }
      }

      if (_isPositionBody(body)) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          _upsertStation(
            src,
            p,
            raw: line,
            path: path.isEmpty ? null : path,
            toCall: toCall,
            fromServer: fromAcn,
            via: fromAcn ? srcAcn : source,
          );
          info =
              '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
              '${p.speed != null ? ' · ${p.speed!.toStringAsFixed(0)}km/h' : ''}'
              '${path.isNotEmpty ? ' · [via $path]' : ''}';
        } else {
          info = '位置包(未解析: 压缩格式或异常)';
          _log(LogLevel.debug, '解析', '位置包解析失败: $src ${_trunc(body)}');
        }
      }

      if (relay.isNotEmpty) info = '$info  ·  [转递 $relay]';

      _pushPacket(
        Packet(
          line.trim(),
          src,
          'APRS',
          type,
          DateTime.now(),
          source: _rxSource,
          info: info.length > 80 ? info.substring(0, 80) : info,
        ),
      );
    } catch (e) {
      _log(LogLevel.debug, '解析', '数据包处理异常: $e');
    }
  }

  static bool _isPositionBody(String body) =>
      body.startsWith('!') ||
      body.startsWith('=') ||
      body.startsWith('/') ||
      body.startsWith('@') ||
      body.startsWith("'") ||
      body.startsWith('`');

  static String _packetType(String body) {
    if (body.startsWith(':')) return 'message';
    if (body.startsWith('_')) return 'weather';
    if (body.startsWith('>')) return 'status';
    if (body.startsWith('T#')) return 'telemetry';
    if (body.startsWith(';')) return 'object';
    return 'position';
  }

  static final RegExp _statusTimeRe = RegExp(r'^\d{6}[zZhH/]');

  static String? _statusTextOf(String body) {
    var t = body.substring(1);
    if (_statusTimeRe.hasMatch(t)) t = t.substring(7);
    t = t.trim();
    if (t.isEmpty) return null;
    return t.replaceAll(_lineBreaksRe, ' ').trim();
  }

  ({String src, String body, String path, String toCall}) _splitTnc2Header(
    String line,
  ) {
    final sep = line.indexOf('>');
    final bodySep = line.indexOf(':');
    if (sep <= 0 || bodySep < sep) {
      return (src: '', body: '', path: '', toCall: '');
    }
    final src = line.substring(0, sep).trim();
    final body = line.substring(bodySep + 1);
    var path = '';
    var toCall = '';
    if (bodySep > sep + 1) {
      path = line.substring(sep + 1, bodySep).trim();
      final first = path.split(_pathSepRe).first.trim().toUpperCase();
      if (first.isNotEmpty &&
          first != 'APRS' &&
          first != 'TCPIP*' &&
          first != 'BEACON' &&
          first != 'MAIL') {
        toCall = first;
      }
    }
    return (src: src, body: body, path: path, toCall: toCall);
  }

  static const int _maxThirdPartyDepth = 3;

  ({String src, String body, String path, String toCall, String relay})
      _unwrapThirdParty(
    ({String src, String body, String path, String toCall}) outer,
  ) {
    var h = outer;
    var relay = '';
    for (var depth = 0; depth < _maxThirdPartyDepth; depth++) {
      if (!h.body.startsWith('}')) break;
      final inner = _splitTnc2Header(h.body.substring(1).trim());
      if (inner.src.isEmpty || inner.body.isEmpty) break;
      relay = relay.isEmpty ? h.src : relay;
      h = inner;
    }
    return (
      src: h.src,
      body: h.body,
      path: h.path,
      toCall: h.toCall,
      relay: relay,
    );
  }

  (String, String?)? _parseIncomingMessage(String src, String body) {
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    final addressee = rest.substring(0, colon).trim();
    var text = rest.substring(colon + 1);
    String? groupId;
    bool isGroupMsg = false;
    if (addressee == myFullCall) {
      isGroupMsg = false;
    } else {
      for (final g in chatGroups) {
        if (g.groupCall.toUpperCase() == addressee.toUpperCase()) {
          groupId = g.id;
          isGroupMsg = true;
          _log(LogLevel.debug, '消息', '匹配群聊: $addressee → ${g.name}');
          break;
        }
      }
      if (!isGroupMsg) {
        if (addressee.isEmpty ||
            _baseCall(addressee.toUpperCase()) !=
                _baseCall(myFullCall.toUpperCase())) {
          return null;
        }
        if (!acceptOtherSsidMsgs) return null;
      }
    }
    String? ackId;
    final brace = text.indexOf('{');
    if (brace >= 0) {
      final suffix = text.substring(brace + 1);
      text = text.substring(0, brace).trim();
      final match = _ackSuffixRe.firstMatch(suffix);
      if (match != null && match.group(2)!.isEmpty) ackId = match.group(1);
    }
    text = text.trim();
    if (text.isEmpty) return null;
    if (text.startsWith('ack')) {
      final ackedId = text.substring(3).trim();
      for (final m in messages) {
        if (m.sent && m.id == ackedId &&
            (m.k10Tx == null || (m.to.toUpperCase() == src.toUpperCase() &&
                m.from.toUpperCase() == addressee.toUpperCase()))) {
          m.acked = true;
        }
      }
      _msgResend.remove(ackedId);
      _msgResendStopped.remove(ackedId);
      final sf = _strategyAckWait.remove(ackedId);
      if (sf != null) {
        _log(LogLevel.info, '策略地图', '$src 已确认收到：${sf.$2}');
      }
      _saveMessages();
      _notify();
      return null;
    }
    _maybeSsidCommand(src, text);
    final strat = StrategyProto.parse(text);
    if (strat != null) {
      final skey = 'S|${src.toUpperCase()}|${text.toUpperCase()}';
      final snow = DateTime.now();
      final sSeen = _seenProtoMsgs[skey];
      if (sSeen != null && snow.difference(sSeen).inSeconds < 120) return null;
      _seenProtoMsgs[skey] = snow;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      if (isGroupMsg && groupId != null) {
        if (strat.op != 'Q') _ingestStrategy(src, groupId, strat);
        return null;
      }
      if (strat.op == 'Q') _ingestPrivateLocation(src, strat);
      return null;
    }
    final proto = GroupProto.parse(text);
    if (proto != null) {
      final key = '${src.toUpperCase()}|${text.toUpperCase()}';
      final now = DateTime.now();
      final seen = _seenProtoMsgs[key];
      if (seen != null && now.difference(seen).inSeconds < 120) {
        return null;
      }
      _seenProtoMsgs[key] = now;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      final handled = _handleGroupProtocol(src, groupId, proto);
      if (handled) return null;
    }
    final msg = AprsMsg(
      src,
      isGroupMsg ? addressee : (addressee.isEmpty ? myFullCall : addressee),
      text,
      DateTime.now(),
      groupId: groupId,
    );
    if (acnOn && acnConnected) {
      final mk = 'MSG|${src.toUpperCase()}|${text.toUpperCase()}';
      final mn = DateTime.now();
      final ms = _seenProtoMsgs[mk];
      if (ms != null && mn.difference(ms).inSeconds < 20) return null;
      _seenProtoMsgs[mk] = mn;
      if (_seenProtoMsgs.length > 400) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
    }
    messages.insert(0, msg);
    if (messages.length > 500) messages.removeLast();
    if (isGroupMsg && groupId != null) {
      final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
      if (g != null && !g.isOwner(src)) {
        g.activeMembers.add(src.toUpperCase());
        _saveChatGroups();
      }
    }
    _recalcUnread();
    _saveMessages();
    AchievementCenter.instance.bump('receiveMsg');
    _emitNewMessage(src, text, groupId);
    return (text, ackId);
  }

  void _addGroupSystemMsg(String groupId, String text, {String? type}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    messages.insert(
      0,
      AprsMsg(
        '系统',
        g.groupCall,
        text,
        DateTime.now(),
        groupId: groupId,
        system: true,
        type: type,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _saveMessages();
    _notify();
  }

  bool _handleGroupProtocol(String src, String? groupId, GroupMsg proto) {
    final s = l10n;
    switch (proto.kind) {
      case GroupKind.memberJoined:
      case GroupKind.memberLeft:
        if (groupId == null) return false;
        final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
        if (g == null) return false;
        final who = proto.name;
        if (who.isEmpty) return true;
        final joined = proto.kind == GroupKind.memberJoined;
        if (joined) {
          g.activeMembers.add(who);
          g.memberStatus[who] = GroupMemberStatus.joined;
        } else {
          g.activeMembers.remove(who);
          g.memberStatus[who] = GroupMemberStatus.left;
        }
        _saveChatGroups();
        _log(LogLevel.info, '群聊',
            '${g.name}：$who ${joined ? '加入' : '离开'}');
        _addGroupSystemMsg(groupId,
            joined ? s.grpSysJoined(who) : s.grpSysLeft(who));
        _notify();
        return true;

      case GroupKind.invite:
        _processInvite(src, proto.groupCall, proto.name);
        return true;

      case GroupKind.joinConfirm:
        _processJoinConfirm(src, proto.groupCall);
        return true;
      case GroupKind.decline:
        _processDecline(src, proto.groupCall);
        return true;
      case GroupKind.joinRequest:
        _processJoinReq(src, proto.groupCall);
        return true;
      case GroupKind.leave:
        _processMemberLeft(src, proto.groupCall);
        return true;
    }
  }

  void _processInvite(String from, String groupCall, String name) {
    if (GroupProto.validateGroupCall(groupCall) != null) {
      _log(LogLevel.warn, '群聊', '忽略非法邀请：群呼号 $groupCall');
      return;
    }
    var g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    final isNew = g == null;
    if (g == null) {
      g = createGroup(
        name,
        {from, myCall},
        groupCall: groupCall,
        owner: from,
      );
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.joined;
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.joined;
      _saveChatGroups();
    }
    _log(LogLevel.info, '群聊', '收到 ${from} 的邀请：${g.name}');
    if (isNew) {
      loc.showGroupNotification(l10n.grpInviteTitle, l10n.grpInviteBody(from, g.name));
      onInviteReceived?.call(from, groupCall, name);
    }
    _notify();
  }

  void _processJoinConfirm(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      final who = from.toUpperCase();
      final changed =
          g.memberStatus[who] != GroupMemberStatus.joined || !g.activeMembers.contains(who);
      g.memberStatus[who] = GroupMemberStatus.joined;
      g.activeMembers.add(who);
      if (!changed) return;
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 确认加入');
      _addGroupSystemMsg(g.id, '$from 加入了群聊');
      onGroupEvent?.call(groupCall, '${from} 已加入群组');
      loc.showGroupNotification('群聊·${g.name}', '$from 加入了群组');
      _notify();
    }
  }

  void _processDecline(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.declined;
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 拒绝加入');
      _addGroupSystemMsg(g.id, '$from 拒绝了邀请');
      onGroupEvent?.call(groupCall, '${from} 拒绝了邀请');
      loc.showGroupNotification('群聊·${g.name}', '$from 拒绝了邀请');
      _notify();
    }
  }

  void _processMemberLeft(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(from.toUpperCase());
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 离开');
      _addGroupSystemMsg(g.id, '$from 离开了群聊');
      onGroupEvent?.call(groupCall, '${from} 已退出群组');
      loc.showGroupNotification('群聊·${g.name}', '$from 已退出群组');
      _notify();
    }
  }

  void _processJoinReq(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(myCall)) {
      g.memberStatus.putIfAbsent(
        from.toUpperCase(),
        () => GroupMemberStatus.pending,
      );
      _saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：${from} 申请加入');
      _addGroupSystemMsg(g.id, '$from 申请加入群聊');
      _notify();
    }
  }

  final Map<String, Map<String, String>> _pendingFmo = {};

  final Map<String, Map<String, String>> _apStatusCache = {};

  void _mergeApStatus(String call, String body, {int? stationIndex}) {
    final up = body.toUpperCase();
    if (!up.contains('APRSLOCUS') && !up.contains('APOLOCUS')) return;
    final info = <String, String>{'软件': 'APRSlocus'};
    final vm = _aprsLocusVerRe.firstMatch(body);
    if (vm != null) info['版本'] = 'v${vm.group(1)}';
    final pm = _aprsLocusPlatformRe.firstMatch(body);
    if (pm != null) {
      final raw = pm.group(1)!;
      info['平台'] = raw.toLowerCase() == 'ios'
          ? 'iOS'
          : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
    _apStatusCache[call] = info;
    final idx = stationIndex ?? stations.indexWhere((s) => s.call == call);
    if (idx >= 0) {
      stations[idx].aprslocus = {...?stations[idx].aprslocus, ...info};
    }
  }

  Map<String, String>? _parseFmoStatus(String body) {
    final text = body.substring(1).trim();
    if (text.isEmpty) return null;
    final parts = text.split(',').map((e) => e.trim()).toList();
    final info = <String, String>{};
    if (parts.isNotEmpty && parts[0].isNotEmpty) info['地区'] = parts[0];
    if (parts.length > 1 && parts[1].isNotEmpty) info['状态'] = parts[1];
    if (parts.length > 2 && parts[2].isNotEmpty) {
      final m = _fmoOnlineRe.firstMatch(parts[2]);
      if (m != null) {
        info['在线'] = m.group(1)!;
        info['峰值'] = m.group(2)!;
      }
    }
    if (parts.length > 3 && parts[3].isNotEmpty) info['描述'] = parts[3];
    return info;
  }

  void _parseFmoPosInfo(String comment, Map<String, String> info) {
    final vm = _fmoVerRe.firstMatch(comment);
    if (vm != null) info['版本'] = 'FMO-V${vm.group(1)}';
    final cn = _cnRe.firstMatch(comment);
    if (cn != null) info['地区'] = cn.group(1)!.trim();
    final ip = _ipRe.firstMatch(comment);
    if (ip != null) {
      final pm = _fmoPortRe.firstMatch(comment);
      info['服务器'] = pm != null ? '${ip.group(0)}:${pm.group(1)}' : ip.group(0)!;
    }
    final rng =
        _fmoRangeRe.firstMatch(comment) ?? _fmoRangeCnRe.firstMatch(comment);
    if (rng != null) info['接收范围'] = '${rng.group(1)}km';
    final um = _fmoUsersRe.firstMatch(comment);
    if (um != null) info['用户'] = '${um.group(1)}/${um.group(2)}';
  }

  void _upsertFmoStatus(String call, Map<String, String> info) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx < 0) {
      _pendingFmo[call] = info;
      return;
    }
    final s = stations[idx];
    s.lastHeard = DateTime.now();
    s.fmo = {...?s.fmo, ...info};
    if (info['地区'] != null) s.comment = info['地区'];
    stations[idx] = s;
    _bumpStationsVersion();
    _notifyRx();
  }

  void _upsertStation(String call, ParsedPos p,
      {String? raw,
      String? path,
      String? toCall,
      bool fromServer = false,
      String? via}) {
    if (isStationIgnored(call)) return;
    final idx = stations.indexWhere((s) => s.call == call);
    final rawUp = raw?.toUpperCase() ?? '';
    if (receiveCountries.isNotEmpty) {
      final matched = _matchReceiveFilter(call);
      final special =
          receiveOthers &&
          (rawUp.contains('APFMO') ||
              rawUp.contains('APRSLOCUS') ||
              rawUp.contains('APALOC') ||
              p.symbol == 'i' ||
              p.symbol == 'R' ||
              p.symbol == '#' ||
              p.symbol == 'W' ||
              p.symbol == 'w');
      if (!matched && !special) {
        if (idx >= 0 &&
            (stations[idx].favorite || stations[idx].manual)) {
        } else {
          return;
        }
      }
    }
    final isFmo =
        (raw?.contains('APFMO') ?? false) ||
        p.symbol == 'i' ||
        (p.comment?.contains('FMO') ?? false) ||
        (p.comment?.contains('CERT:') ?? false) ||
        (p.comment?.contains('STATION') ?? false);
    final isAprslocus =
        rawUp.contains('APALOC') ||
        rawUp.contains('APOLOCUS') ||
        rawUp.contains('APRSLOCUS') ||
        (p.comment?.toUpperCase().contains('APRSLOCUS') ?? false) ||
        (p.comment?.toUpperCase().contains('APOLOCUS') ?? false);
    final symbol = p.symbol;
    final symbolTable = p.symbolTable;
    final comment = isFmo ? _cleanFmoComment(p.comment) : p.comment;
    Map<String, String>? apInfo;
    if (isAprslocus && p.comment != null) {
      apInfo = <String, String>{};
      final vm = _aprsLocusVerRe.firstMatch(p.comment!);
      if (vm != null) apInfo['版本'] = 'v${vm.group(1)}';
      apInfo['软件'] = 'APRSlocus';
      final pm = _aprsLocusPlatformRe.firstMatch(p.comment!);
      if (pm != null) {
        final raw = pm.group(1)!;
        apInfo['平台'] = raw.toLowerCase() == 'ios'
            ? 'iOS'
            : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
      }
      if (p.alt != null) apInfo['高度'] = '${p.alt!.toStringAsFixed(0)}m';
      if (p.speed != null) apInfo['速度'] = '${p.speed!.toStringAsFixed(0)}km/h';
      final bm = _aprsLocusBatRe.firstMatch(p.comment!);
      if (bm != null) apInfo['电量'] = '${bm.group(1)}%';
    }
    Map<String, String>? fmoInfo;
    if (isFmo && p.comment != null) {
      fmoInfo = <String, String>{};
      _parseFmoPosInfo(p.comment!, fmoInfo);
      final pending = _pendingFmo.remove(call);
      if (pending != null) fmoInfo.addAll(pending);
      if (fmoInfo.isEmpty) fmoInfo['类型'] = 'FMO';
    } else if (_pendingFmo.containsKey(call)) {
      fmoInfo = _pendingFmo.remove(call);
    } else if (isFmo) {
      fmoInfo = <String, String>{'类型': 'FMO'};
    }
    final cachedAp = _apStatusCache[call];
    if (cachedAp != null) apInfo = {...?apInfo, ...cachedAp};
    final now = DateTime.now();
    if (idx >= 0) {
      final s = stations[idx];
      final moved =
          (s.lat - p.lat).abs() > 1e-6 || (s.lng - p.lng).abs() > 1e-6;
      s.remote = fromServer;
      if (via != null) s.heardVia = via;
      final oldStatus = s.status;
      final oldSym = s.symbol;
      final oldSymT = s.symbolTable;
      final wasOffline = oldStatus == St.offline ||
          now.difference(s.lastHeard).inSeconds >= Station.onlineWindowSec;
      s.lat = p.lat;
      s.lng = p.lng;
      s.lastHeard = now;
      s.symbolTable = symbolTable;
      s.symbol = symbol;
      if (path != null) s.path = path;
      if (toCall != null && toCall.isNotEmpty) s.toCall = toCall;
      if (fmoInfo != null) s.fmo = {...?s.fmo, ...fmoInfo};
      if (apInfo != null) s.aprslocus = {...?s.aprslocus, ...apInfo};
      if (comment != null) s.comment = comment;
      if (p.speed != null) s.speed = p.speed;
      if (p.course != null) s.course = p.course;
      if (p.alt != null) s.alt = p.alt;
      if (s.status == St.offline) s.status = St.online;
      if (p.speed != null) {
        s.status = p.speed! > 1.0 ? St.moving : St.stopped;
      }
      if (s.track.isEmpty ||
          haversine(s.track.last.lat, s.track.last.lng, p.lat, p.lng) > 0.02) {
        s.track = [...s.track, TrackPt(p.lat, p.lng, now)];
        if (s.track.length > maxTrackPts) {
          s.track = s.track.sublist(s.track.length - maxTrackPts);
        }
      }
      s.telemetry = [
        ...s.telemetry,
        TelemetryPt(now, speed: p.speed, alt: p.alt),
      ];
      if (s.telemetry.length > 200) {
        s.telemetry = s.telemetry.sublist(s.telemetry.length - 200);
      }
      stations[idx] = s;
      if (moved ||
          wasOffline ||
          s.status != oldStatus ||
          s.symbol != oldSym ||
          s.symbolTable != oldSymT) {
        _bumpStationsVersion();
      }
      _stationsDirty = true;
    } else {
      if (stations.length >= maxStations) {
        var victim = -1;
        for (var i = 0; i < stations.length; i++) {
          final s = stations[i];
          if (s.favorite || s.manual) continue;
          if (victim < 0 ||
              s.lastHeard.isBefore(stations[victim].lastHeard)) {
            victim = i;
          }
        }
        if (victim >= 0) stations.removeAt(victim);
      }
      _bumpStationsVersion();
      stations.add(
        Station(
          call: call,
          symbol: symbol,
          symbolTable: symbolTable,
          lat: p.lat,
          lng: p.lng,
          alt: p.alt,
          speed: p.speed,
          course: p.course,
          comment: comment ?? '在线',
          lastHeard: now,
          status: St.online,
          track: [TrackPt(p.lat, p.lng, now)],
          telemetry: [TelemetryPt(now, speed: p.speed, alt: p.alt)],
          fmo: fmoInfo,
          aprslocus: apInfo,
          path: path,
          toCall: toCall,
          remote: fromServer,
          heardVia: via,
        ),
      );
      _stationsDirty = true;
    }
    _notifyRx();
    if (_stationsDirty) {
      _stationsDirty = false;
      _scheduleStationsSave();
    }
  }
  static const double _kFixJumpKm = 30.0;

  static const int _kCoarseHoldSec = 300;

  static const double _kCoarseJumpKm = 3.0;

  static const double _kCoarseAccuracyFloorM = 300.0;
  static const int _kFixJumpWindowSec = 600;
  static const double _kFixConfirmKm = 1.0;
  static const int _kFixConfirmNeed = 3;
  double? _pendingFixLat;
  double? _pendingFixLng;
  int _pendingFixCount = 0;

  final SelfFixFilter _selfFilter = SelfFixFilter();

  bool _hadLiveFix = false;

  double? _lastFixLat, _lastFixLng;
  DateTime? _lastFixTime;

  void _resetSelfFix() {
    _selfFilter.reset();
    _hadLiveFix = false;
    _lastFixLat = null;
    _lastFixLng = null;
    _lastFixTime = null;
    _pendingFixLat = null;
    _pendingFixLng = null;
    _pendingFixCount = 0;
    myAccuracy = 0;
    myFixCoarse = false;
    mySats = null;
    _pendingSavedPos = true;
  }


  DateTime? _lastStationsSave;
  bool _saveQueued = false;

  void _scheduleStationsSave() {
    final now = DateTime.now();
    if (_lastStationsSave == null ||
        now.difference(_lastStationsSave!).inSeconds >= 10) {
      _lastStationsSave = now;
      _saveStations();
    } else if (!_saveQueued) {
      _saveQueued = true;
      Future.delayed(const Duration(seconds: 10), () {
        _saveQueued = false;
        if (!_disposed) _saveStations();
      });
    }
  }

  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  String? _cleanFmoComment(String? c) {
    if (c == null) return null;
    final cn = _cnRe.firstMatch(c);
    if (cn != null) {
      final region = cn.group(1)!.trim();
      if (region.isNotEmpty) return region;
    }
    return 'FMO 台站';
  }

  ClockModeConfig clockMode = const ClockModeConfig();

  void setClockMode(ClockModeConfig v) {
    clockMode = v;
    persist();
    _notify();
  }

  final PacketRepository packetRepository;

  String? packetHistoryError;

  int packetHistoryLoaded = 0;

  Future<void> _initPacketHistory() async {
    try {
      await packetRepository.init();
      final rows = await packetRepository.recent(
          limit: maxPackets > 300 ? 300 : maxPackets);
      if (_disposed || rows.isEmpty) return;
      final seen = packets
          .map((p) => '${p.time.millisecondsSinceEpoch}|${p.raw}')
          .toSet();
      final add = rows
          .where((p) => !seen.contains('${p.time.millisecondsSinceEpoch}|${p.raw}'))
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      packets.addAll(add);
      packetHistoryLoaded = add.length;
      if (packets.length > maxPackets) {
        packets.removeRange(maxPackets, packets.length);
      }
      _notifyRx();
    } catch (e) {
      packetHistoryError = '$e';
      _log(LogLevel.warn, '数据包历史', '打开失败：$e');
    }
  }

  void _pushPacket(Packet p) {
    packets.insert(0, p);
    unawaited(packetRepository.insert(p));
    packetsRx++;
    _noteSubscriptions(p);
    AchievementCenter.instance.bump('worldListener');
    _rxTimes.add(DateTime.now());
    final now = DateTime.now();
    _rxTimes.removeWhere((t) => now.difference(t).inSeconds > 60);
    if (packets.length > maxPackets) packets.removeLast();
    _notifyRx();
  }

  void toggleFavorite(String call) {
    final idx = stations.indexWhere((s) => s.call == call);
    if (idx >= 0) {
      stations[idx].favorite = !stations[idx].favorite;
      _bumpStationsVersion();
      _notify();
      _saveStations();
    }
  }

  void setFavorite(String call, bool on) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    final idx = stations.indexWhere((s) => s.call == c);
    if (idx >= 0) {
      if (stations[idx].favorite == on) return;
      stations[idx].favorite = on;
      _bumpStationsVersion();
      _notify();
      _saveStations();
      return;
    }
    if (on) addManualStation(c);
  }

  final List<SubRule> subscriptions = [];
  final List<SubHit> subHits = [];

  int subUnread = 0;
  static const int subHitMax = 200;
  Timer? _subSaveTimer;
  Timer? _persistTimer;

  String? _subJson;

  bool subsNotify = true;

  static const Duration subNotifyGap = Duration(seconds: 30);

  final Map<String, DateTime> _subNotifiedAt = {};
  final Map<String, int> _subMutedCount = {};

  void setSubsNotify(bool v) {
    if (subsNotify == v) return;
    subsNotify = v;
    if (!v) {
      _subNotifiedAt.clear();
      _subMutedCount.clear();
    }
    persist();
    _notify();
  }

  int get subHitCount => subHits.length;

  bool isSubscribedStation(String call) => subscriptions.any((r) =>
      (r.kind == SubKind.station || r.kind == SubKind.digi) &&
      r.asSource &&
      subBaseCall(r.value.replaceAll('*', '')) == subBaseCall(call));

  bool addSubscription(
    SubKind kind,
    String value, {
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final v = value.trim();
    if (v.isEmpty) return false;
    final exists = subscriptions.any((r) =>
        r.kind == kind && r.value.toLowerCase() == v.toLowerCase());
    if (exists) return false;
    subscriptions.insert(
      0,
      SubRule(
        id: 's${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        value: v,
        asSource: asSource,
        asPath: asPath,
        packet: packet,
      ),
    );
    _saveSubscriptions();
    persist();
    _notify();
    return true;
  }

  bool updateSubscription(
    String id, {
    SubKind? kind,
    String? value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0) return false;
    final r = subscriptions[i];
    final v = (value ?? r.value).trim();
    if (v.isEmpty) return false;
    final k = kind ?? r.kind;
    var src = asSource ?? (k == r.kind ? r.asSource : k != SubKind.digi);
    var path = asPath ?? (k == r.kind ? r.asPath : k == SubKind.digi);
    if (k == SubKind.keyword) {
      src = true;
      path = false;
    }
    if (!src && !path) src = true;
    subscriptions[i] = SubRule(
      id: r.id,
      kind: k,
      value: v,
      asSource: src,
      asPath: path,
      packet: packet ?? r.packet,
      enabled: r.enabled,
      hits: r.hits,
      createdAt: r.createdAt,
    );
    _saveSubscriptions();
    persist();
    _notify();
    return true;
  }

  void removeSubscription(String id) {
    subscriptions.removeWhere((r) => r.id == id);
    subHits.removeWhere((h) => h.ruleId == id);
    _subNotifiedAt.remove(id);
    _subMutedCount.remove(id);
    _saveSubscriptions();
    persist();
    _notify();
  }

  void setSubscriptionEnabled(String id, bool on) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0 || subscriptions[i].enabled == on) return;
    subscriptions[i].enabled = on;
    _saveSubscriptions();
    persist();
    _notify();
  }

  bool toggleStationSubscription(String call) {
    final base = subBaseCall(call);
    final i = subscriptions.indexWhere((r) =>
        r.kind == SubKind.station && subBaseCall(r.value) == base);
    if (i >= 0) {
      removeSubscription(subscriptions[i].id);
      return false;
    }
    addSubscription(SubKind.station, base);
    return true;
  }

  void clearSubHits() {
    subHits.clear();
    for (final r in subscriptions) {
      r.hits = 0;
    }
    subUnread = 0;
    _saveSubscriptions();
    persist();
    _notify();
  }

  void markSubscriptionsRead() {
    if (subUnread == 0) return;
    subUnread = 0;
    _notify();
  }

  void _saveSubscriptions() {
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
    _subJson = encodeSubscriptions(subscriptions, subHits);
  }

  void _noteSubscriptions(Packet p) {
    if (subscriptions.isEmpty) return;
    final mine = myFullCall.toUpperCase();
    if (p.src.toUpperCase() == mine) return;
    var hit = false;
    final matched = <SubRule>[];
    final pk = subPacketKindOf(p);
    for (final r in subscriptions) {
      final role = subMatch(r, p);
      if (role == null) continue;
      r.hits++;
      matched.add(r);
      subHits.insert(
        0,
        SubHit(
          ruleId: r.id,
          call: p.src,
          raw: p.raw,
          info: p.info,
          time: p.time,
          role: role,
          packet: pk,
        ),
      );
      hit = true;
    }
    if (!hit) return;
    if (subHits.length > subHitMax) {
      subHits.removeRange(subHitMax, subHits.length);
    }
    subUnread++;
    _subJson = null;
    _subSaveTimer?.cancel();
    _subSaveTimer = Timer(const Duration(seconds: 8), () {
      _subSaveTimer = null;
      _subJson ??= encodeSubscriptions(subscriptions, subHits);
      persist();
    });
    _notifySubscriptions(matched, p);
    _notifyRx();
  }

  void _notifySubscriptions(List<SubRule> matched, Packet p) {
    if (!subsNotify || matched.isEmpty) return;
    final l = l10n;
    final now = DateTime.now();
    final body = _subNotifyBody(p);
    for (final r in matched) {
      final last = _subNotifiedAt[r.id];
      if (last != null && now.difference(last) < subNotifyGap) {
        _subMutedCount[r.id] = (_subMutedCount[r.id] ?? 0) + 1;
        continue;
      }
      _subNotifiedAt[r.id] = now;
      final muted = _subMutedCount.remove(r.id) ?? 0;
      final text = muted > 0 ? '${l.subsNotifyMore('$muted')} · $body' : body;
      unawaited(loc.showSubscriptionNotification(
          l.subsNotifyTitle(r.value), text, r.id));
    }
  }

  String _subNotifyBody(Packet p) {
    final info = (p.info ?? '').trim();
    final line = info.isEmpty ? p.raw.trim() : '${p.src} $info';
    return line.length > 140 ? '${line.substring(0, 140)}…' : line;
  }

  final Set<String> ignoredStations = {};

  bool isStationIgnored(String call) =>
      ignoredStations.contains(call.toUpperCase());

  void setStationIgnored(String call, bool ignored) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    if (ignored) {
      ignoredStations.add(c);
    } else {
      ignoredStations.remove(c);
    }
    _bumpStationsVersion();
    _notify();
    _saveIgnored();
  }

  void _saveIgnored() {
    unawaited(preferencesDao
        .setStringList('ignoredStations', ignoredStations.toList())
        .catchError((_) {}));
  }

  bool addManualStation(String call) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return false;
    final idx = stations.indexWhere((s) => s.call == c);
    if (idx >= 0) {
      stations[idx].favorite = true;
      _bumpStationsVersion();
      _notify();
      _saveStations();
      return true;
    }
    stations.add(
      Station(
        call: c,
        symbol: '/',
        lat: 0,
        lng: 0,
        lastHeard: DateTime.now(),
        status: St.offline,
        comment: '手动添加',
        manual: true,
        favorite: true,
      ),
    );
    _bumpStationsVersion();
    _notify();
    _saveStations();
    return true;
  }

  int mergeAcnStations(List<AcnStation> rows) {
    final mine = myFullCall.toUpperCase();
    var added = 0;
    for (final r in rows) {
      if (isStationIgnored(r.call)) continue;
      if (!_matchReceiveFilter(r.call)) continue;
      if (mine.isNotEmpty && r.call == mine) continue;
      final idx = stations.indexWhere((s) => s.call == r.call);
      if (idx >= 0) {
        final s = stations[idx];
        if (!r.lastSeen.isAfter(s.lastHeard)) continue;
        final moved =
            (s.lat - r.lat).abs() > 1e-6 || (s.lng - r.lng).abs() > 1e-6;
        s.lat = r.lat;
        s.lng = r.lng;
        s.alt = r.alt ?? s.alt;
        s.speed = r.speed ?? s.speed;
        s.course = r.course ?? s.course;
        if (r.comment.isNotEmpty) s.comment = r.comment;
        final wasOffline = DateTime.now().difference(s.lastHeard).inSeconds >=
            Station.onlineWindowSec;
        s.lastHeard = r.lastSeen;
        s.remote = true;
        if (moved &&
            (s.track.isEmpty ||
                haversine(s.track.last.lat, s.track.last.lng, r.lat, r.lng) >
                    0.02)) {
          s.track = [...s.track, TrackPt(r.lat, r.lng, r.lastSeen)];
          if (s.track.length > maxTrackPts) {
            s.track = s.track.sublist(s.track.length - maxTrackPts);
          }
        }
        if (moved || wasOffline) _bumpStationsVersion();
        continue;
      }
      if (stations.length >= maxStations) break;
      final speed = r.speed;
      stations.add(
        Station(
          call: r.call,
          symbol: r.symbol.isEmpty ? '/' : r.symbol,
          symbolTable: r.symbolTable.isEmpty ? '/' : r.symbolTable,
          lat: r.lat,
          lng: r.lng,
          alt: r.alt,
          speed: speed,
          course: r.course,
          comment: r.comment.isEmpty ? null : r.comment,
          lastHeard: r.lastSeen,
          status: speed == null
              ? St.online
              : (speed > 1.0 ? St.moving : St.stopped),
          track: [TrackPt(r.lat, r.lng, r.lastSeen)],
          remote: true,
        ),
      );
      added++;
    }
    if (added > 0) {
      _bumpStationsVersion();
      _notify();
      _saveStations();
    }
    return added;
  }

  Future<AcnSyncResult> syncAcnStations() async {
    if (_acnSyncing) return acnLast ?? const AcnSyncResult(added: 0, total: 0);
    if (acnServer.trim().isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-server');
      acnLast = r;
      _notify();
      return r;
    }
    final account = acnAccount.trim();
    final password = acnPassword;
    if (account.isEmpty || password.isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-account');
      acnLast = r;
      _notify();
      return r;
    }
    _acnSyncing = true;
    _notify();
    AcnSyncResult result;
    try {
      final rows = await acn.stations(account: account, password: password);
      final added = mergeAcnStations(rows);
      result = AcnSyncResult(added: added, total: rows.length);
      _log(LogLevel.info, 'APRSNETCN', '台站同步：${rows.length} 台，新增 $added');
    } catch (e) {
      result = AcnSyncResult(added: 0, total: 0, error: _acnError(e));
      _log(LogLevel.error, 'APRSNETCN', '台站同步失败：${result.error}');
    } finally {
      _acnSyncing = false;
    }
    acnLast = result;
    _notify();
    return result;
  }

  String _acnError(Object e) {
    if (e is HttpStatusError) {
      if (e.status == 401) return '账号或口令不对';
      if (e.status == 403) return '这个账号没有权限';
      if (e.status == 429) return '请求太频繁';
      return '服务器返回 ${e.status}';
    }
    if (e is TimeoutException) return '服务器没响应';
    return '同步出错';
  }

  void _saveStations() {
    unawaited(_saveStationsNow());
  }

  Future<void> _saveStationsNow() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      final json = stations
          .map(
            (s) => {
              'call': s.call,
              'symbol': s.symbol,
              'lat': s.lat,
              'lng': s.lng,
              'lastHeard': s.lastHeard.millisecondsSinceEpoch,
              'status': s.status.index,
              'comment': s.comment,
              'favorite': s.favorite,
              'manual': s.manual,
              if (s.remote) 'remote': true,
              if (s.heardVia != null) 'via': s.heardVia,
              if (s.path != null) 'path': s.path,
              if (s.toCall != null && s.toCall!.isNotEmpty) 'toCall': s.toCall,
              if (s.fmo != null) 'fmo': s.fmo,
              if (s.aprslocus != null) 'aprslocus': s.aprslocus,
            },
          )
          .toList();
      await p.setString('stations', jsonEncode(json));
    } catch (_) {}
  }

  Future<void> _loadStations(KeyValueStore p) async {
    final json = p.getString('stations');
    if (json == null || json.isEmpty) return;
    List<Station> parsed;
    try {
      parsed = await compute(_parseSavedStations, json);
    } catch (_) {
      return;
    }
    for (final saved in parsed) {
      final idx = stations.indexWhere((s) => s.call == saved.call);
      if (idx >= 0) {
        final s = stations[idx];
        s.favorite = saved.favorite;
        s.manual = saved.manual;
        s.remote = saved.remote;
        s.heardVia = saved.heardVia;
        s.path = saved.path;
        if (saved.toCall != null) s.toCall = saved.toCall;
        s.aprslocus = saved.aprslocus;
      } else {
        final sym = saved.symbol;
        final special = receiveOthers &&
            (sym == 'R' ||
                sym == '#' ||
                sym == 'W' ||
                sym == 'w' ||
                sym == 'i');
        if (!saved.favorite &&
            !saved.manual &&
            !_matchReceiveFilter(saved.call) &&
            !special) {
          continue;
        }
        stations.add(saved);
      }
    }
  }

  Future<void> flushForBackup() async {
    await persistNow();
    await _saveMessagesNow();
    await _saveStationsNow();
    await _saveChatGroupsNow();
  }

  Future<void> reloadFromPrefs() async {
    messages.clear();
    chatGroups.clear();
    stations.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    await _loadPrefs();
    _recalcUnread();
    _bumpStationsVersion();
    _notify();
  }

  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) {
    final s = <String>{};
    for (final m in messages) {
      if (m.groupId != null) continue;
      final isGroupCall = groups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroupCall) continue;
      s.add(m.sent ? m.to : m.from);
    }
    for (final st in stations) {
      if (st.favorite || st.manual) s.add(st.call);
    }
    return s.toList();
  }

  void clearMessages() {
    messages.clear();
    unreadMessages = 0;
    _readAt.clear();
    _saveMessages();
    _notify();
  }

  void _clearContactFlags(Set<String> targets) {
    if (targets.isEmpty) return;
    var touched = false;
    for (final s in stations) {
      if (targets.contains(s.call.toUpperCase()) && (s.favorite || s.manual)) {
        s.favorite = false;
        s.manual = false;
        touched = true;
      }
    }
    if (touched) {
      _bumpStationsVersion();
      _saveStations();
    }
  }

  void deleteConversation(String call) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return;
    messages.removeWhere((m) =>
        m.from.toUpperCase() == target || m.to.toUpperCase() == target);
    _readAt.remove(call);
    _readAt.remove(target);
    _clearContactFlags({target});
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(LogLevel.info, '消息', '已删除与 $target 的聊天记录');
  }

  void clearGroupConversation(String groupId) {
    if (groupId.isEmpty) return;
    messages.removeWhere((m) => m.groupId == groupId);
    _groupReadAt.remove(groupId);
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(LogLevel.info, '消息', '已清空群聊聊天记录');
  }

  void deleteConversations(Iterable<String> calls, Iterable<String> groupIds) {
    final cs = calls
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final gs = groupIds.where((e) => e.isNotEmpty).toSet();
    if (cs.isEmpty && gs.isEmpty) return;
    messages.removeWhere((m) {
      if (m.groupId != null) return gs.contains(m.groupId);
      return cs.contains(m.from.toUpperCase()) ||
          cs.contains(m.to.toUpperCase());
    });
    _readAt.removeWhere((k, _) => cs.contains(k.toUpperCase()));
    for (final g in gs) {
      _groupReadAt.remove(g);
    }
    _clearContactFlags(cs);
    _recalcUnread();
    _saveMessages();
    _notify();
    _log(
      LogLevel.info,
      '消息',
      '已删除 ${cs.length} 个单聊、${gs.length} 个群聊的聊天记录',
    );
  }

  static String normCall(String call) => call.trim().toUpperCase();

  static String convKeyOfMsg(AprsMsg m) => m.groupId != null
      ? 'g:${m.groupId}'
      : 'c:${normCall(m.from)}';

  String? _activeConvKey;

  void setActiveConversation({String? call, String? groupId}) {
    final String? k;
    if (groupId != null) {
      k = 'g:$groupId';
    } else if (call != null && call.trim().isNotEmpty) {
      k = 'c:${normCall(call)}';
    } else {
      k = null;
    }
    if (k == _activeConvKey) return;
    _activeConvKey = k;
    _recalcUnread();
  }

  int conversationUnread(String call) {
    final key = normCall(call);
    final readAt = _readAt[key];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && m.groupId == null && normCall(m.from) == key) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markConversationRead(String call) {
    _readAt[normCall(call)] = DateTime.now();
    _recalcUnread();
    _saveMessages();
  }

  int groupUnreadCount(String groupId) {
    final readAt = _groupReadAt[groupId];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && !m.system && m.groupId == groupId) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markGroupRead(String groupId) {
    _groupReadAt[groupId] = DateTime.now();
    _recalcUnread();
    _saveMessages();
  }

  @visibleForTesting
  void recalcUnreadForTest() => _recalcUnread();

  void _recalcUnread() {
    int n = 0;
    for (final m in messages) {
      if (m.sent || m.system) continue;
      if (_activeConvKey != null && convKeyOfMsg(m) == _activeConvKey) continue;
      final readAt = m.groupId != null
          ? _groupReadAt[m.groupId]
          : _readAt[normCall(m.from)];
      if (readAt == null || m.time.isAfter(readAt)) n++;
    }
    if (n != unreadMessages) {
      unreadMessages = n;
      _notify();
    }
  }

  void clearUnread() {
    if (unreadMessages == 0) return;
    final now = DateTime.now();
    for (final m in messages) {
      if (!m.sent) {
        if (m.groupId != null) {
          _groupReadAt[m.groupId!] = now;
        } else {
          _readAt[normCall(m.from)] = now;
        }
      }
    }
    unreadMessages = 0;
    _recalcUnread();
    _notify();
  }

  void removeContact(String call) {
    stations.removeWhere((s) => s.call == call);
    _bumpStationsVersion();
    _saveStations();
    _notify();
  }


  List<Station> get myOtherSsidStations {
    final me = myFullCall.toUpperCase();
    final base = _baseCall(me);
    final list = stations
        .where((s) =>
            s.call.toUpperCase() != me &&
            _baseCall(s.call.toUpperCase()) == base)
        .toList()
      ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
    return list.length > 12 ? list.sublist(0, 12) : list;
  }

  bool sendSsidCommand(String call, SsidCmd cmd) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!msgLinkUp) return false;
    sendMessage(target, ssidCmdText(cmd), fromCall: myFullCall);
    _log(LogLevel.info, '远程', '已向 $target 发送指令 ${ssidCmdCode(cmd)}');
    return true;
  }

  void applySsidCommand(SsidCmd cmd) {
    switch (cmd) {
      case SsidCmd.activate:
        unawaited(ensureLocationRunning());
        sendBeacon();
        _log(LogLevel.info, '远程', '收到激活指令');
      case SsidCmd.beacon:
        sendBeacon();
        _log(LogLevel.info, '远程', '收到发信标指令');
      case SsidCmd.stop:
        setBeaconEnabled(false);
        _log(LogLevel.info, '远程', '收到停止上报指令');
    }
    _notify();
  }

  bool _maybeSsidCommand(String src, String text) {
    final cmd = parseSsidCommand(text);
    if (cmd == null) return false;
    final me = myFullCall.toUpperCase();
    final from = src.trim().toUpperCase();
    if (from == me) return false;
    if (_baseCall(from) != _baseCall(me)) {
      _log(LogLevel.warn, '远程', '忽略外人发来的指令：$from ${ssidCmdCode(cmd)}');
      return false;
    }
    applySsidCommand(cmd);
    return true;
  }

  bool acceptOtherSsidMsgs = true;

  void setAcceptOtherSsidMsgs(bool v) {
    if (acceptOtherSsidMsgs == v) return;
    acceptOtherSsidMsgs = v;
    persist();
    _notify();
  }

  String? msgSendAs;

  void setMsgSendAs(String? call) {
    final v = (call == null || call.trim().isEmpty)
        ? null
        : call.trim().toUpperCase();
    if (v == msgSendAs) return;
    msgSendAs = v;
    _notify();
  }

  String get msgSendCall => dataSourceMsg == srcK10 ? myFullCall : (msgSendAs ?? myFullCall);

  bool msgResend = true;

  static const msgResendGapChoices = [15, 30, 60, 120];

  int msgResendGapSec = 30;

  static const msgResendTimesChoices = [1, 2, 3, 5];

  int msgResendTimes = 2;

  final Map<String, MsgResend> _msgResend = {};

  final Set<String> _msgResendStopped = {};

  void setMsgResend(bool v) {
    if (msgResend == v) return;
    msgResend = v;
    if (!v) {
      _msgResend.clear();
      _msgResendStopped.clear();
    }
    persist();
    _notify();
  }

  void setMsgResendGap(int sec) {
    final v = msgResendGapChoices.contains(sec) ? sec : 30;
    if (msgResendGapSec == v) return;
    msgResendGapSec = v;
    persist();
    _notify();
  }

  void setMsgResendTimes(int n) {
    final v = msgResendTimesChoices.contains(n) ? n : 2;
    if (msgResendTimes == v) return;
    msgResendTimes = v;
    persist();
    _notify();
  }

  MsgResend? msgResendOf(String? id) =>
      id == null ? null : _msgResend[id];

  int? msgResendInSec(String? id) {
    final t = msgResendOf(id);
    if (t == null) return null;
    final left = t.dueAt.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  bool msgResendCounting(AprsMsg m) => msgResendOf(m.id) != null;

  bool cancelMsgResend(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return false;
    final had = _msgResend.remove(id) != null;
    _msgResendStopped.add(id);
    if (had) {
      _log(LogLevel.info, '消息', '取消发给 ${m.to} 的重发（编号 $id）');
    }
    _notify();
    return had;
  }

  bool msgResendCancelled(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.id != null &&
      _msgResendStopped.contains(m.id) &&
      _msgResend[m.id] == null;

  void _armMsgResend(String id, String raw, String to) {
    if (dataSourceMsg == srcK10 || !msgResend) return;
    _msgResendStopped.remove(id);
    _msgResend[id] = MsgResend(
      id,
      raw,
      to,
      DateTime.now().add(Duration(seconds: msgResendGapSec)),
    );
  }

  void _noteMsgTries(String id) {
    for (final m in messages) {
      if (m.id == id && m.sent) {
        m.tries += 1;
        break;
      }
    }
    _saveMessages();
  }

  void _tickRig() {
    if (_disposed || kIsWeb) return;
    final now = DateTime.now();
    if (rigOn &&
        !rigConnected &&
        !rigBusy &&
        rigEffHost.isNotEmpty &&
        rigEffPort > 0) {
      final last = _rigAutoAt;
      if (last == null || now.difference(last).inSeconds >= 8) {
        _rigAutoAt = now;
        unawaited(_connectRig());
      }
      return;
    }
    if (!rigConnected) return;
    final last = _rigPollAt;
    if (last != null && now.difference(last).inSeconds < 3) return;
    _rigPollAt = now;
    unawaited(_refreshRig());
  }

  void _tickMsgResend(DateTime now) {
    if (_msgResend.isEmpty) return;
    var changed = false;
    var counting = false;
    for (final t in _msgResend.values.toList()) {
      if (now.difference(t.startedAt) > const Duration(minutes: 15)) {
        _msgResend.remove(t.id);
        _log(LogLevel.warn, '消息',
            '等了 15 分钟没能重发 ${t.to} 这一条，放弃（编号 ${t.id}）');
        changed = true;
        continue;
      }
      if (now.isBefore(t.dueAt)) {
        if (msgLinkUp) counting = true;
        continue;
      }
      if (t.tries >= msgResendTimes) {
        _msgResend.remove(t.id);
        _log(LogLevel.warn, '消息',
            '重发 ${t.tries} 次仍未收到 ${t.to} 的回执（编号 ${t.id}）');
        changed = true;
        continue;
      }
      if (!msgLinkUp) {
        t.dueAt = now.add(const Duration(seconds: 2));
        continue;
      }
      _sendRawMsg(t.raw);
      t.tries += 1;
      t.dueAt = now.add(Duration(seconds: msgResendGapSec));
      _noteMsgTries(t.id);
      _log(LogLevel.info, '消息',
          '${t.to} 没有回执，第 ${t.tries} 次重发（编号 ${t.id}）');
      changed = true;
      counting = true;
    }
    if (changed || counting) _notify();
  }

  bool msgResendGaveUp(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.tries > 0 &&
      _msgResend[m.id] == null;

  String? _frameFor(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return null;
    var text = m.sentAs ?? m.text;
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      final station = (m.stationCall ?? '').trim().toUpperCase();
      text = StrategyProto.encodeLocation(
        StrategyProto.makeId(myCall, 0),
        m.lat!,
        m.lng!,
        label: station.isEmpty ? '' : 'S:$station',
      );
    }
    return AprsFmt.message(m.from, m.to, text, id, path: txPathMsg);
  }

  bool resendMessage(AprsMsg m) {
    if (!m.sent || m.acked || m.groupId != null) return false;
    if (!msgLinkUp) return false;
    final raw = _frameFor(m);
    if (raw == null) return false;
    if (dataSourceMsg == srcK10) {
      if (_sendRawMsg(raw, onK10Result: (ok) => _noteK10MessageTx(m, ok)) != null) {
        return false;
      }
      m.k10Tx = K10MessageTx.queued;
      _saveMessages();
      _notify();
      return true;
    }
    if (m.k10Tx != null) return false;
    _sendRawMsg(raw);
    m.tries = 0;
    _msgResendStopped.remove(m.id);
    if (msgResend && m.id != null) {
      _msgResend[m.id!] = MsgResend(
        m.id!,
        raw,
        m.to,
        DateTime.now().add(Duration(seconds: msgResendGapSec)),
      );
    }
    _saveMessages();
    _log(LogLevel.info, '消息', '手动重发给 ${m.to}（编号 ${m.id}）');
    _notify();
    return true;
  }

  @visibleForTesting
  void debugTickMsgResend(DateTime now) => _tickMsgResend(now);

  void _noteK10MessageTx(AprsMsg message, bool accepted) {
    message.k10Tx = accepted ? K10MessageTx.accepted : K10MessageTx.unconfirmed;
    _saveMessages();
    _notify();
  }

  String? _k10MessageId() {
    const idSpace = 100000;
    final used = {
      for (final message in messages)
        if (message.sent && message.id != null) message.id!,
    };
    final start = DateTime.now().millisecondsSinceEpoch % idSpace;
    for (var offset = 0; offset < idSpace && offset <= used.length; offset++) {
      final id = ((start + offset) % idSpace).toString().padLeft(5, '0');
      if (!used.contains(id)) return id;
    }
    return null;
  }

  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    if (text.trim().isEmpty) return 'bad-format';
    for (final g in chatGroups) {
      if (g.groupCall.toUpperCase() == to.toUpperCase()) {
        sendGroupMessage(g.groupCall, text, groupId: g.id);
        return null;
      }
    }
    final from = fromCall ?? msgSendCall;
    final wire = (sentAs ?? text).trim();
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued) {
      to = to.trim().toUpperCase();
      if (!RfRelay.validCall(to) || wire.contains('{')) return 'bad-format';
      if (utf8.encode(wire).length > k10MessageByteLimit) return 'too-long';
    }
    if (usingRfMsg && wire.length > tncMaxMsgLen) {
      _log(LogLevel.warn, '消息',
          '射频模式下单条消息限 $tncMaxMsgLen 字符，已中止发送（${wire.length} 字符）');
      _notify();
      return 'too-long';
    }
    final id = k10Queued ? _k10MessageId() : AprsFmt.randId();
    if (id == null) return 'busy';
    final raw = AprsFmt.message(from, to, wire, id, path: txPathMsg);
    final message = AprsMsg(from, to, text.trim(), DateTime.now(),
        sent: true, id: id, sentAs: sentAs == null ? null : wire,
        k10Tx: k10Queued ? K10MessageTx.queued : null);
    if (k10Queued) {
      final error = _sendRawMsg(raw, onK10Result: (accepted) {
        _noteK10MessageTx(message, accepted);
        if (accepted) AchievementCenter.instance.bump('sendMsg');
      });
      if (error != null) return error;
    }
    messages.insert(0, message);
    _saveMessages();
    if (k10Queued) {
      _notify();
      return null;
    }
    packetsTx++;
    AchievementCenter.instance.bump('sendMsg');
    if (msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      _armMsgResend(id, raw, to);
    }
    _log(LogLevel.info, '消息', '发送给 $to：$text');
    _pushPacket(
      Packet(
        raw,
        from,
        'APRS',
        'message',
        DateTime.now(),
        source: dataSourceMsg,
        info: '发给 $to：$text',
      ),
    );
    _notify();
    return null;
  }


  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    final target = to.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!StrategyProto.validLocation(
        StrategyFrame(op: 'Q', lat: lat, lng: lng))) {
      _log(LogLevel.warn, '消息', '位置点坐标非法（$lat,$lng），已中止');
      return false;
    }
    final station = (asStation ?? '').trim().toUpperCase();
    final label = station.isEmpty ? '' : 'S:$station';
    final frame = StrategyProto.encodeLocation(
      StrategyProto.makeId(myCall, 0),
      lat,
      lng,
      label: label,
    );
    final id = AprsFmt.randId();
    final raw = AprsFmt.message(myFullCall, target, frame, id, path: txPathMsg);
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued && _sendRawMsg(raw) != null) return false;
    messages.insert(
      0,
      AprsMsg(
        myFullCall,
        target,
        station.isEmpty ? l10n.msgLocation : station,
        DateTime.now(),
        sent: true,
        id: id,
        type: 'location',
        lat: lat,
        lng: lng,
        stationCall: station.isEmpty ? null : station,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _saveMessages();
    if (!k10Queued) packetsTx++;
    AchievementCenter.instance.bump('sendMsg');
    if (!k10Queued && msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      _armMsgResend(id, raw, target);
    }
    _log(LogLevel.info, '消息', '发送位置点给 $target：${frame}');
    _pushPacket(
      Packet(raw, myFullCall, 'APRS', 'message', DateTime.now(),
          source: dataSourceMsg, info: '发给 $target 位置点：${frame}'),
    );
    _notify();
    return true;
  }

  void _ingestPrivateLocation(String src, StrategyFrame frame) {
    final st = _stationFromLabel(frame.label);
    messages.insert(
      0,
      AprsMsg(
        src,
        myFullCall,
        st ?? l10n.msgLocation,
        DateTime.now(),
        type: 'location',
        lat: frame.lat,
        lng: frame.lng,
        stationCall: st,
      ),
    );
    if (messages.length > 500) messages.removeLast();
    _recalcUnread();
    _saveMessages();
    AchievementCenter.instance.bump('receiveMsg');
    _emitNewMessage(src, l10n.msgLocation, null);
    _notify();
  }

  static String? _stationFromLabel(String label) {
    final t = label.trim().toUpperCase();
    if (!t.startsWith('S:')) return null;
    final call = t.substring(2).trim();
    return AppState.isValidCallsign(call) ? call : null;
  }

  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    if (text.trim().isEmpty || groupCall.isEmpty) return 0;
    final id = AprsFmt.randId();
    final raw = AprsFmt.messageNoAck(
        myFullCall, groupCall, text.trim(), id, path: txPathMsg);
    final k10Queued = dataSourceMsg == srcK10;
    if (k10Queued && _sendRawMsg(raw) != null) return 0;
    AchievementCenter.instance.bump('sendMsg');
    messages.insert(
      0,
      AprsMsg(
        myFullCall,
        groupCall,
        text.trim(),
        DateTime.now(),
        sent: true,
        id: id,
        groupId: groupId,
      ),
    );
    _saveMessages();
    if (!k10Queued) packetsTx++;
    if (!k10Queued && msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
    }
    _log(LogLevel.info, '群发', '发送到 $groupCall：$text');
    _pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'message',
        DateTime.now(),
        source: dataSourceMsg,
        info: '群发到 $groupCall：$text',
      ),
    );
    _notify();
    return 1;
  }

  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) {
    final gc = groupCall ?? _generateGroupCall(owner ?? myCall);
    final g = ChatGroup(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      groupCall: gc,
      owner: owner ?? myCall,
    );
    g.memberStatus[g.owner.toUpperCase()] = GroupMemberStatus.joined;
    for (final m in members) {
      final who = m.toUpperCase();
      if (who == g.owner.toUpperCase()) continue;
      g.memberStatus[who] = GroupMemberStatus.pending;
    }
    chatGroups.add(g);
    _saveChatGroups();
    AchievementCenter.instance.bump('gather');
    _log(LogLevel.info, '群聊', '创建群组 ${g.name} ($gc)');
    _notify();
    return g;
  }

  String _generateGroupCall(String ownerCall) {
    final base = ownerCall.replaceAll(_baseSuffixRe, '');
    int maxIdx = 0;
    for (final g in chatGroups) {
      if (g.owner.toUpperCase() == ownerCall.toUpperCase()) {
        final m = _groupSsidRe.firstMatch(g.groupCall);
        if (m != null) {
          final idx = int.tryParse(m.group(1)!) ?? 0;
          if (idx > maxIdx) maxIdx = idx;
        }
      }
    }
    final nextIdx = maxIdx + 1;
    final call = '$base-G$nextIdx';
    return call.length > 9 ? call.substring(0, 9) : call;
  }

  void sendInvite(String groupCall, String memberCall, String groupName) {
    final raw = AprsFmt.message(
      myFullCall,
      memberCall,
      'INVITE $groupCall $groupName',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    _log(LogLevel.info, '群聊', '发送邀请给 $memberCall：$groupCall $groupName');
  }

  void sendJoinConfirm(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      myFullCall,
      ownerCall,
      'JOIN_CONFIRM $groupCall',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.joined;
      _saveChatGroups();
      _addGroupSystemMsg(g.id, l10n.grpSysJoined(myCall.toUpperCase()));
      _notify();
    }
    _log(LogLevel.info, '群聊', '确认加入 $groupCall');
  }

  void sendLeave(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      myFullCall,
      ownerCall,
      'LEFT $groupCall',
      AprsFmt.randId(),
      path: txPathMsg,
    );
    _trySend(raw);
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[myCall.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(myCall.toUpperCase());
      _saveChatGroups();
      _addGroupSystemMsg(g.id, l10n.grpSysLeft(myCall.toUpperCase()));
      _notify();
    }
    _log(LogLevel.info, '群聊', '离开 $groupCall');
  }

  void _trySend(String raw) {
    if (dataSourceMsg == srcK10) {
      _sendRawMsg(raw);
      return;
    }
    if (msgLinkUp) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      packetsTx++;
    } else {
      _pendingTx.add(raw);
      _log(LogLevel.debug, '消息', '未连接，加入待发队列');
    }
  }

  void _flushPendingTx() {
    if (_pendingTx.isEmpty || dataSourceMsg == srcK10) return;
    final list = List<String>.from(_pendingTx);
    _pendingTx.clear();
    for (final raw in list) {
      _sendRawMsg(raw);
      _lastTx = DateTime.now();
      packetsTx++;
    }
    _log(LogLevel.info, '消息', '补发 ${list.length} 条待发消息');
    _notify();
  }

  void updateGroup(String groupId,
      {String? name, Set<String>? members, Set<String>? remove}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    if (name != null) g.name = name;
    if (members != null) {
      for (final m in members) {
        g.memberStatus.putIfAbsent(
          m.toUpperCase(),
          () => GroupMemberStatus.pending,
        );
      }
    }
    if (remove != null) {
      for (final m in remove) {
        final who = m.toUpperCase();
        g.memberStatus.remove(who);
        g.activeMembers.remove(who);
      }
    }
    _saveChatGroups();
    _notify();
  }

  ChatGroup? findGroup(String query) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) return null;
    return chatGroups
        .where((g) =>
            g.groupCall.toUpperCase() == q || g.name.toUpperCase() == q)
        .firstOrNull;
  }

  String? setMyGroupMembership(String groupId, bool joined) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return null;
    final me = myCall.toUpperCase();
    if (joined) {
      g.memberStatus[me] = GroupMemberStatus.joined;
      g.activeMembers.add(me);
    } else {
      g.memberStatus[me] = GroupMemberStatus.left;
      g.activeMembers.remove(me);
    }
    _saveChatGroups();
    _notify();
    return g.name;
  }

  void deleteGroup(String groupId) {
    chatGroups.removeWhere((g) => g.id == groupId);
    _saveChatGroups();
    _notify();
  }

  String _lastFilter = '';

  void _saveChatGroups() {
    unawaited(_saveChatGroupsNow());
    if (connected) {
      final newFilter = filterString;
      if (_lastFilter != newFilter) {
        aprs.filter = newFilter;
        _log(LogLevel.info, '连接', '群组变更，更新过滤器: $newFilter');
        reconnect();
      }
    }
  }

  Future<void> _saveChatGroupsNow() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      final json = jsonEncode(chatGroups.map((g) => g.toJson()).toList());
      await p.setString('chatGroups', json);
    } catch (_) {}
  }


  List<StrategyItem> strategyOf(String groupCall) => strategyItems.values
      .where((e) => e.groupCall == groupCall.toUpperCase())
      .toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  List<StrategyItem> get allStrategy =>
      strategyItems.values.toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  String _strategyKindLabel(StrategyKind k) => switch (k) {
    StrategyKind.point => l10n.strategyAddPoint,
    StrategyKind.line => l10n.strategyAddLine,
    StrategyKind.circle => l10n.strategyAddCircle,
    StrategyKind.rally => l10n.strategyAddRally,
  };

  void _strategyNotice(
    String groupId,
    String owner,
    StrategyKind? kind, {
    String action = 'add',
  }) {
    final String text;
    if (action == 'clear') {
      text = l10n.strategyClearedMsg(owner);
    } else {
      final k = _strategyKindLabel(kind ?? StrategyKind.point);
      text = switch (action) {
        'delete' => l10n.strategyDeletedItem(owner, k),
        'update' => l10n.strategyUpdatedItem(owner, k),
        _ => l10n.strategySharedItem(owner, k),
      };
    }
    _addGroupSystemMsg(groupId, text, type: 'strategy');
  }

  List<Station> strategyTeammates(ChatGroup g) {
    final out = <Station>[];
    final seen = <String>{};
    final me = _baseCall(myCall);
    for (final member in {...g.allMemberCalls, ...g.activeMembers}) {
      final mb = _baseCall(member);
      if (mb == me) continue;
      for (final s in stations) {
        if (s.baseCall.toUpperCase() != mb) continue;
        if (s.lat == 0 && s.lng == 0) continue;
        if (!seen.add(s.call)) continue;
        out.add(s);
      }
    }
    return out;
  }

  ChatGroup? _groupByCall(String groupCall) => chatGroups
      .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
      .firstOrNull;

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  String _nextStrategyId(String groupCall) {
    final gc = groupCall.toUpperCase();
    var seq = (_strategySeq[gc] ?? 0) + 1;
    while (strategyItems.containsKey('$gc|${StrategyProto.makeId(myCall, seq)}')) {
      seq++;
    }
    _strategySeq[gc] = seq;
    return StrategyProto.makeId(myCall, seq);
  }

  bool _sendStrategyFrame(String groupCall, String frame) {
    if (frame.isEmpty || groupCall.isEmpty) return false;
    final gc = groupCall.toUpperCase();
    if (frame.length > StrategyProto.maxFrameLen) {
      _log(LogLevel.warn, '策略地图', '单帧超长（${frame.length}），已中止');
      return false;
    }
    final id = AprsFmt.randId();
    final raw = usingRfMsg
        ? AprsFmt.message(myFullCall, gc, frame, id, path: txPathMsg)
        : AprsFmt.messageNoAck(myFullCall, gc, frame, id, path: txPathMsg);
    _trySend(raw);
    if (usingRfMsg) {
      _strategyAckWait[id] = (DateTime.now(), frame, gc);
      _pruneStrategyAckWait();
    }
    _log(LogLevel.info, '策略地图',
        '发送到 $groupCall（${usingRfMsg ? '射频' : '网络'}）：$frame');
    _pushPacket(
      Packet(raw, myFullCall, 'APRS', 'message', DateTime.now(),
          source: dataSourceMsg, info: '策略地图 → $groupCall：$frame'),
    );
    return true;
  }

  void _pruneStrategyAckWait() {
    final cut = DateTime.now().subtract(_ackWindow);
    _strategyAckWait.removeWhere((_, v) => v.$1.isBefore(cut));
  }

  bool putStrategy(
    String groupCall,
    StrategyKind kind, {
    required double lat,
    required double lng,
    String id = '',
    int radiusM = 0,
    List<(double, double)> path = const [],
    String label = '',
    int colorIndex = -1,
  }) {
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return false;
    final eid = id.isEmpty ? _nextStrategyId(gc) : id;
    final prev = strategyItems['$gc|$eid'];
    final item = StrategyItem(
      id: eid,
      kind: kind,
      owner: _baseCall(myCall),
      groupCall: gc,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      lat: lat,
      lng: lng,
      radiusM: radiusM,
      path: path,
      label: label,
      colorIndex: colorIndex >= 0 ? colorIndex : (prev?.colorIndex ?? -1),
    );
    strategyItems[item.key] = item;
    unawaited(_saveStrategyNow());
    final frames = StrategyProto.encode(item);
    if (frames.isEmpty) {
      _log(LogLevel.warn, '策略地图', '元素过长，未发送（$eid）');
      _notify();
      return false;
    }
    var ok = true;
    for (final f in frames) {
      ok = _sendStrategyFrame(gc, f) && ok;
    }
    final g = _groupByCall(gc);
    if (g != null && (id.isEmpty || !_sameStrategyContent(prev, item))) {
      _strategyNotice(g.id, _baseCall(myCall), kind,
          action: id.isEmpty ? 'add' : 'update');
    }
    _notify();
    return ok;
  }

  void deleteStrategy(String groupCall, String id) {
    final gc = groupCall.toUpperCase();
    final key = '$gc|$id';
    final it = strategyItems[key];
    if (it == null) return;
    strategyItems.remove(key);
    unawaited(_saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} D $id');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(g.id, _baseCall(myCall), it.kind, action: 'delete');
    }
    _notify();
  }

  void requestStrategySnapshot(String groupCall) {
    _sendStrategyFrame(
      groupCall.toUpperCase(),
      '\$M${StrategyProto.version} S',
    );
  }

  void clearStrategy(String groupCall) {
    final gc = groupCall.toUpperCase();
    strategyItems.removeWhere((k, v) => v.groupCall == gc);
    _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
    unawaited(_saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} X');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(g.id, _baseCall(myCall), null, action: 'clear');
    }
    _notify();
  }

  int retryStrategy(String groupCall, {bool all = false}) {
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return 0;
    final frames = <String>[];
    if (all) {
      for (final it in strategyOf(gc)) {
        frames.addAll(StrategyProto.encode(it));
      }
      frames.add('\$M${StrategyProto.version} S');
    } else {
      for (final v in _strategyAckWait.values) {
        if (v.$3 == gc) frames.add(v.$2);
      }
    }
    var n = 0;
    for (final f in frames) {
      if (_sendStrategyFrame(gc, f)) n++;
    }
    _log(LogLevel.info, '策略地图', '重发 $n 帧到 $gc');
    _notify();
    return n;
  }

  void _replySnapshot(String groupCall) {
    final gc = groupCall.toUpperCase();
    for (final it in strategyOf(gc)) {
      if (it.owner != _baseCall(myCall)) continue;
      for (final f in StrategyProto.encode(it)) {
        _sendStrategyFrame(gc, f);
      }
    }
  }

  void _ingestStrategy(String src, String groupId, StrategyFrame frame) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final gc = g.groupCall.toUpperCase();
    final key = '$gc|${frame.id}';
    final now = DateTime.now().millisecondsSinceEpoch;

    switch (frame.op) {
      case 'X':
        if (strategyItems.values.any((v) => v.groupCall == gc)) {
          strategyItems.removeWhere((k, v) => v.groupCall == gc);
          _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
          _log(LogLevel.info, '策略地图', '$gc 图层被 ${src.toUpperCase()} 清空');
          unawaited(_saveStrategyNow());
          _strategyNotice(g.id, _baseCall(src), null, action: 'clear');
        }
        _notify();
        return;
      case 'S':
        _replySnapshot(gc);
        _log(LogLevel.info, '策略地图', '${src.toUpperCase()} 请求快照，已重播本群元素');
        return;
      case 'D':
        final removed = strategyItems.remove(key);
        if (removed != null) {
          _lineParts.remove(key);
          unawaited(_saveStrategyNow());
          _strategyNotice(g.id, _baseCall(src), removed.kind,
              action: 'delete');
          _notify();
        }
        return;
      case 'P':
      case 'R':
      case 'C':
        final kind = frame.kind!;
        final radius = kind == StrategyKind.circle ? frame.radiusM : 0;
        _upsertStrategy(
          StrategyItem(
            id: frame.id,
            kind: kind,
            owner: _baseCall(src),
            groupCall: gc,
            updatedAt: now,
            lat: frame.lat,
            lng: frame.lng,
            radiusM: radius,
            label: frame.label,
            colorIndex: frame.colorIndex,
          ),
          notifyChat: true,
        );
        return;
      case 'L':
        _ingestLine(src, gc, frame, now);
        return;
    }
  }

  void _ingestLine(String src, String gc, StrategyFrame frame, int now) {
    final key = '$gc|${frame.id}';
    if (frame.partTotal <= 1) {
      _upsertStrategy(StrategyItem(
        id: frame.id,
        kind: StrategyKind.line,
        owner: _baseCall(src),
        groupCall: gc,
        updatedAt: now,
        lat: frame.path.first.$1,
        lng: frame.path.first.$2,
        path: frame.path,
        label: frame.label,
        colorIndex: frame.colorIndex,
      ), notifyChat: true);
      return;
    }
    final parts = _lineParts.putIfAbsent(key, () => {});
    parts[frame.partIndex] = frame.path;
    if (frame.colorIndex >= 0) _linePartsColor[key] = frame.colorIndex;
    if (parts.length < frame.partTotal) return;
    final merged = <(double, double)>[];
    for (var i = 1; i <= frame.partTotal; i++) {
      final seg = parts[i];
      if (seg == null) return;
      merged.addAll(seg);
    }
    _lineParts.remove(key);
    final ci = _linePartsColor.remove(key) ?? -1;
    _upsertStrategy(StrategyItem(
      id: frame.id,
      kind: StrategyKind.line,
      owner: _baseCall(src),
      groupCall: gc,
      updatedAt: now,
      lat: merged.first.$1,
      lng: merged.first.$2,
      path: merged,
      colorIndex: ci,
    ), notifyChat: true);
  }

  void _upsertStrategy(StrategyItem it, {bool notifyChat = false}) {
    final prev = strategyItems[it.key];
    final isNew = prev == null;
    strategyItems[it.key] = it;
    if (strategyItems.length > 500) {
      final oldest = strategyItems.values
          .reduce((a, b) => a.updatedAt <= b.updatedAt ? a : b);
      strategyItems.remove(oldest.key);
    }
    unawaited(_saveStrategyNow());
    if (notifyChat && (isNew || !_sameStrategyContent(prev, it))) {
      final g = _groupByCall(it.groupCall);
      if (g != null) {
        _strategyNotice(g.id, it.owner, it.kind,
            action: isNew ? 'add' : 'update');
      }
    }
    _notify();
  }

  bool _sameStrategyContent(StrategyItem? a, StrategyItem b) {
    if (a == null) return false;
    if (a.kind != b.kind ||
        a.lat != b.lat ||
        a.lng != b.lng ||
        a.radiusM != b.radiusM ||
        a.label != b.label ||
        a.colorIndex != b.colorIndex ||
        a.path.length != b.path.length) {
      return false;
    }
    for (var i = 0; i < a.path.length; i++) {
      if (a.path[i].$1 != b.path[i].$1 || a.path[i].$2 != b.path[i].$2) {
        return false;
      }
    }
    return true;
  }

  Future<void> _saveStrategyNow() async {
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      final json = jsonEncode(
        strategyItems.values.map((e) => e.toJson()).toList(),
      );
      await p.setString('strategyItems', json);
    } catch (_) {}
  }

  void saveGroupNow() {
    _saveChatGroups();
    _notify();
  }

  String? validateTnc2(String raw) {
    final line = raw.trim();
    if (line.isEmpty) return 'bad-format';
    final gt = line.indexOf('>');
    if (gt <= 0) return 'bad-format';
    final rest = line.substring(gt + 1);
    final colon = rest.indexOf(':');
    if (colon < 0) return 'bad-format';
    if (rest.substring(0, colon).trim().isEmpty) return 'bad-format';
    return null;
  }

  String? sendPacket(String raw) {
    final line = raw.trim();
    final bad = validateTnc2(line);
    if (bad != null) {
      _log(LogLevel.warn, '发送',
          '手动注入被拒绝（格式应为 SRC>DEST,PATH:info）：${_trunc(line)}');
      return bad;
    }
    if (usingRf && line.toUpperCase().contains('TCPIP')) {
      _log(LogLevel.warn, '发送', '报文含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）');
    }
    if (!connected) {
      _log(LogLevel.warn, '发送',
          '未连接（${_sourceName(dataSource)}），未发送：${_trunc(line)}');
      return 'not-connected';
    }
    if (usingK10) return _sendVia(srcK10, line);
    final src = line.substring(0, line.indexOf('>')).trim();
    packets.insert(
      0,
      Packet(line, src.isEmpty ? myCall : src, 'APRS', 'unknown',
          DateTime.now(), info: line),
    );
    if (packets.length > maxPackets) packets.removeLast();
    final err = _sendVia(dataSource, line);
    if (err == null) {
      packetsTx++;
      _lastTx = DateTime.now();
      _log(LogLevel.info, '发送', '手动注入已发出：${_trunc(line)}');
    } else {
      _log(LogLevel.warn, '发送', '手动注入发送失败（$err）：${_trunc(line)}');
    }
    _notify();
    return err;
  }


  String injectRawPacket(String raw) {
    if (raw.trim().isEmpty) return '输入为空';
    try {
      final hdr = _unwrapThirdParty(_splitTnc2Header(raw));
      if (hdr.src.isEmpty) {
        _pushPacket(
          Packet(
            raw.trim(),
            '?',
            'APRS',
            'unknown',
            DateTime.now(),
            source: 'local',
            info: raw.trim(),
          ),
        );
        _notify();
        return '格式异常：缺少 > 或 :';
      }
      final src = hdr.src;
      final body = hdr.body;
      final toCall = hdr.toCall;
      if (body.startsWith('!') ||
          body.startsWith('=') ||
          body.startsWith('/') ||
          body.startsWith('@') ||
          body.startsWith("'") ||
          body.startsWith('`')) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          _upsertStation(src, p, raw: raw, toCall: toCall);
          _pushPacket(
            Packet(
              raw.trim(),
              src,
              'APRS',
              'position',
              DateTime.now(),
              info:
                  '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
                  ' · ${maidenhead(p.lat, p.lng)}',
            ),
          );
          _notify();
          return '已解析台站 $src：'
              '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}'
              ' 网格 ${maidenhead(p.lat, p.lng)}';
        }
      }
      final type = _packetType(body);
      var info = body;
      if (body.startsWith(':')) {
        final parsed = _parseIncomingMessage(src, body);
        if (parsed != null) info = parsed.$1;
      }
      if (hdr.relay.isNotEmpty) info = '$info  ·  [转递 ${hdr.relay}]';
      _pushPacket(
        Packet(raw.trim(), src, 'APRS', type, DateTime.now(),
            source: 'local', info: info),
      );
      _notify();
      return '已加入数据包（$src · $type）';
    } catch (e) {
      return '解析异常：$e';
    }
  }

  void clearPackets() {
    packets.clear();
    packetsRx = 0;
    acnRx = 0;
    _notify();
  }

  void clearStations() {
    stations.clear();
    _bumpStationsVersion();
    _saveStations();
    _notify();
  }

  void clearAllData() {
    stations.clear();
    myTrack.clear();
    beaconMarks.clear();
    _resetSelfFix();
    _bumpStationsVersion();
    messages.clear();
    chatGroups.clear();
    logs.clear();
    packets.clear();
    _telemetry.clear();
    _readAt.clear();
    _groupReadAt.clear();
    packetsTx = 0;
    packetsRx = 0;
    acnRx = 0;
    unreadMessages = 0;
    _saveStations();
    _saveMessages();
    _saveChatGroups();
    clearLogs();
    _notify();
  }

  void _simTick() {
    final moving = stations.where((s) => s.status == St.moving).toList();
    if (moving.isNotEmpty) {
      final s = moving[math.Random().nextInt(moving.length)];
      s.lat += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lng += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lastHeard = DateTime.now();
      s.track = [...s.track, TrackPt(s.lat, s.lng, DateTime.now())];
      if (s.track.length > maxTrackPts) {
        s.track = s.track.sublist(s.track.length - maxTrackPts);
      }
    }
    _bumpStationsVersion();
    _notify();
  }

  late final UiIntentController _uiIntent =
      UiIntentController(onChanged: _notify);

  Station? get mapFocus => _uiIntent.mapFocus;

  int get mapFocusSeq => _uiIntent.mapFocusSeq;

  void focusOnMap(Station s) => _uiIntent.focusOnMap(s);

  int get strategyJumpSeq => _uiIntent.strategyJumpSeq;

  String get strategyJumpGroupCall => _uiIntent.strategyJumpGroupCall;

  void openStrategyMap([String groupCall = '']) =>
      _uiIntent.openStrategyMap(groupCall);

  int get sheetExpandSeq => _uiIntent.sheetExpandSeq;

  void requestSheetExpand() => _uiIntent.requestSheetExpand();

  int get tabJumpSeq => _uiIntent.tabJumpSeq;

  int get tabJumpIndex => _uiIntent.tabJumpIndex;

  void requestTab(int index) => _uiIntent.requestTab(index);

  bool get pickMode => _uiIntent.pickMode;

  int get pickSeq => _uiIntent.pickSeq;

  void startPick() => _uiIntent.startPick();

  void finishPick() => _uiIntent.finishPick();

  String get myPosStr => myHasFix
      ? '${myLat!.toStringAsFixed(4)}, ${myLng!.toStringAsFixed(4)}'
      : '--';

  String get myGrid => myHasFix ? maidenhead(myLat!, myLng!) : '--';

  AppLocalizations get l10n {
    switch (locale) {
      case 'en':
        return AppLocalizationsEn();
      case 'es':
        return AppLocalizationsEs();
      case 'ja':
        return AppLocalizationsJa();
      case 'id':
        return AppLocalizationsId();
      case 'zh_TW':
      case 'zh-TW':
        return AppLocalizationsZhTw();
      default:
        return AppLocalizationsZh();
    }
  }

  int get beaconSecondsLeft {
    final remain =
        beaconIntervalNow - DateTime.now().difference(_lastBeacon).inSeconds;
    return remain > 0 ? remain : 0;
  }

  BeaconPhase get beaconPhase {
    if (!beaconEnabled) return BeaconPhase.off;
    if (!connected) return BeaconPhase.disconnected;
    if (!rfBeaconEnabled) return BeaconPhase.rfDisabled;
    if (!beaconArmed) return BeaconPhase.needConfirm;
    if (nmeaGpsSupplying) return BeaconPhase.spp;
    if (garmin.on && garmin.fresh) return BeaconPhase.garmin;
    if (myFixCoarse && locationMode != 'network') {
      return beaconForceCoarse
          ? BeaconPhase.coarseForced
          : BeaconPhase.coarseFix;
    }
    if (!myPositionReportable) return BeaconPhase.waitingFix;
    return beaconSecondsLeft > 0 ? BeaconPhase.counting : BeaconPhase.imminent;
  }

  String get nextBeaconIn {
    final l = l10n;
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

  void _updateNotification() {
    final l = l10n;
    final parts = <String>[];
    final hr = hrAlarm;
    if (hr != null) parts.add('⚠ ${l.hrAlarmNotif('$hr')}');
    if (crashAlarm != null) parts.add('⚠ ${l.crashNotif}');
    if (notifExtra.isNotEmpty) parts.add(notifExtra);
    if (connected) {
      final radioName = audio.config.icomLan.model.id;
      parts.add(usingTnc
          ? l.notifTncConnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 已连接' : l.notifAudioConnected)
              : l.notifConnected));
    } else if (connecting) {
      parts.add(l.notifConnecting);
    } else if (readOnlyMode) {
      parts.add(l.pkwdwplReadOnly);
    } else {
      final radioName = audio.config.icomLan.model.id;
      parts.add(usingTnc
          ? l.notifTncDisconnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 未连接' : l.notifAudioDisconnected)
              : l.notifDisconnected));
    }
    if (myHasFix) {
      parts.add('GPS·$myGrid');
    }
    if (usingTnc) {
      parts.add('RF·${tnc.rxFrames}/${tnc.txFrames}');
    } else if (usingAudio) {
      final radioName = audio.config.icomLan.model.id;
      parts.add('${isIcomLanTx ? radioName : "AFSK"}·${audio.rxFrames}/${audio.txFrames}');
    }
    if (aprsIsOn) {
      parts.add(l.notifOnline('$online'));
      parts.add(l.notifRx('$packetsRx'));
    }
    if (pkwdwplOn) {
      parts.add('PKWDWPL·${pkwdwpl.rxFrames}');
    }
    if (beaconEnabled &&
        !readOnlyMode &&
        rfBeaconEnabled) {
      parts.add(l.notifBeacon(nextBeaconIn));
    }
    var short = '';
    var countdown = 0;
    final counting = beaconPhase == BeaconPhase.counting ||
        beaconPhase == BeaconPhase.coarseForced;
    switch (notifLiveText) {
      case 'counts':
        short = usingTnc
            ? '${tnc.rxFrames}/${tnc.txFrames}'
            : (usingAudio
                ? '${audio.rxFrames}/${audio.txFrames}'
                : (aprsIsOn ? '$packetsRx/$packetsTx' : ''));
        break;
      case 'msgs':
        short = '✉$unreadMessages';
        break;
      case 'near':
        short = (myHasFix && myLat != null && myLng != null)
            ? l.notifLiveNearShort(
                '${nearbyStationCount(filterRadius.toDouble())}')
            : l.notifLiveNearShort('--');
        break;
      case 'speed':
        final sp = mySpeed;
        short = sp == null ? '--km/h' : '${sp.round()}km/h';
        break;
      case 'alt':
        final al = myAlt;
        short = al == null ? '--m' : '${al.round()}m';
        break;
      case 'hr':
        final bp = myHr;
        final hat = myHrAt;
        final hrFresh = bp != null &&
            bp > 0 &&
            hat != null &&
            DateTime.now().difference(hat).inMinutes < 5;
        short = hrFresh ? '❤$bp' : '❤--';
        break;
      case 'batt':
        short = _battery >= 0 ? '$_battery%' : '--';
        break;
      case 'trip':
        short = '${tripMileageKm.toStringAsFixed(1)}km';
        break;
      case 'grid':
        short = myHasFix ? myGrid : '--';
        break;
      case 'course':
        final c = myCourse;
        short = c == null ? '--°' : '${c.round()}°';
        break;
      case 'beacon':
        if (counting) {
          countdown = beaconSecondsLeft;
          short = '${beaconSecondsLeft}s';
        } else if (beaconPhase == BeaconPhase.imminent) {
          short = l.beaconSoon;
        }
        break;
      default:
        break;
    }
    loc.updateNotification(parts.join(' · '),
        live: notifLiveUpdates, short: short, countdown: countdown);
    if (notifLiveUpdates) {
      unawaited(LiveActivity.update(
        call: myFullCall,
        line: parts.join(' · '),
        short: short,
        endsAt: counting
            ? DateTime.now().add(Duration(seconds: beaconSecondsLeft))
            : null,
      ));
    } else {
      unawaited(LiveActivity.end());
    }
  }
}

enum PositionSourceNow { sim, spp, garmin, phone, none }

enum InputHistory {
  packetSearch,

  server,
}

enum StepsStatus {
  unsupported,

  needPermission,

  waiting,

  ok,
}

class AutoReportResult {
  final bool on;

  final bool rfEnabled;

  const AutoReportResult({required this.on, required this.rfEnabled});
}

enum BeaconPhase {
  off,
  disconnected,

  rfDisabled,
  needConfirm,
  coarseFix,
  coarseForced,
  garmin,
  spp,
  waitingFix,
  counting,
  imminent,
}

enum ConnPhase {
  idle,
  connectingServer,
  connectingTnc,
  connectingAudio,

  connectingPkwdwpl,
  online,
  tncConnected,
  audioConnected,
  pkwdwplConnected,
  unverified,
  retryServer,
  retryTnc,
  retryAudio,
  linkLostServer,
  linkLostTnc,
  linkLostAudio,
  manual,

  positionSent,
  positionSentTnc,
  positionSentAudio,

  statusSent,
  statusSentTnc,
  statusSentAudio,

  demoBeacon,
}

String linkErrorText(AppLocalizations l, String code) {
  final c = code.toLowerCase();
  if (c.contains('no-device')) return l.tncErrNoDevice;
  if (c.contains('no-permission')) return l.audioNeedPermission;
  if (c.contains('tx-disabled')) return l.tncErrNotConnected;
  if (c.contains('read-only')) return l.pkwdwplErrReadOnly;
  if (c.contains('unsupported')) return l.tncErrUnsupported;
  if (c.contains('not-connected')) return l.tncErrNotConnected;
  if (c.contains('open-read')) return l.tncErrOpenRead;
  if (c.contains('open-write')) return l.tncErrOpenWrite;
  if (c.contains('bad-format')) return l.tncErrBadFormat;
  if (c.contains('frame-too-long')) return l.tncErrFrameTooLong;
  if (c.contains('timeout')) return l.tncErrTimeout;
  return code;
}

class ConnStatus {
  final ConnPhase phase;

  final String arg;
  final int seconds;

  const ConnStatus(this.phase, {this.arg = '', this.seconds = 0});

  String localized(AppLocalizations l) {
    switch (phase) {
      case ConnPhase.idle:
        return l.connTapToConnect;
      case ConnPhase.connectingServer:
        return l.connConnectingTarget(arg);
      case ConnPhase.connectingTnc:
        return l.connectingToTnc(arg);
      case ConnPhase.connectingAudio:
        return l.connConnectingAudio(arg);
      case ConnPhase.connectingPkwdwpl:
        return l.connConnectingPkwdwpl(arg);
      case ConnPhase.online:
        return l.connOnline(arg);
      case ConnPhase.tncConnected:
        return l.connTncConnected(arg);
      case ConnPhase.audioConnected:
        return l.connAudioConnected(arg);
      case ConnPhase.pkwdwplConnected:
        return l.connPkwdwplConnected(arg);
      case ConnPhase.unverified:
        return l.connPasscodeInvalid;
      case ConnPhase.retryServer:
        return l.connRetry(seconds);
      case ConnPhase.retryAudio:
        return arg.isEmpty
            ? l.connRetryAudio(seconds)
            : l.connRetryAudioDetail(linkErrorText(l, arg), seconds);
      case ConnPhase.retryTnc:
        return arg.isEmpty
            ? l.connRetryTnc(seconds)
            : l.connRetryTncDetail(linkErrorText(l, arg), seconds);
      case ConnPhase.linkLostServer:
        return l.connAutoReconnect(seconds);
      case ConnPhase.linkLostTnc:
        return l.connTncLinkLost(seconds);
      case ConnPhase.linkLostAudio:
        return l.connAudioLinkLost(seconds);
      case ConnPhase.manual:
        return l.connManuallyDisconnected;
      case ConnPhase.positionSent:
        return l.connPositionSent(arg);
      case ConnPhase.positionSentTnc:
        return l.connTncPositionSent(arg);
      case ConnPhase.positionSentAudio:
        return l.connAudioPositionSent(arg);
      case ConnPhase.statusSent:
        return l.connStatusSent(arg);
      case ConnPhase.statusSentTnc:
        return l.connTncStatusSent(arg);
      case ConnPhase.statusSentAudio:
        return l.connAudioStatusSent(arg);
      case ConnPhase.demoBeacon:
        return l.connDemoBeacon;
    }
  }
}

List<Station> _parseSavedStations(String json) {
  final out = <Station>[];
  final list = jsonDecode(json) as List;
  for (final j in list) {
    final m = j as Map<String, dynamic>;
    final apMap = m['aprslocus'];
    final toCall = m['toCall'] as String?;
    out.add(Station(
      call: m['call'] as String,
      symbol: m['symbol'] as String? ?? '/',
      lat: (m['lat'] as num?)?.toDouble() ?? 0,
      lng: (m['lng'] as num?)?.toDouble() ?? 0,
      lastHeard: DateTime.fromMillisecondsSinceEpoch(
        m['lastHeard'] as int? ?? 0,
      ),
      status: St.values[m['status'] as int? ?? 0],
      comment: m['comment'] as String?,
      favorite: m['favorite'] as bool? ?? false,
      manual: m['manual'] as bool? ?? false,
      remote: m['remote'] as bool? ?? false,
      heardVia: m['via'] as String?,
      path: m['path'] as String?,
      toCall: (toCall != null && toCall.isNotEmpty) ? toCall : null,
      aprslocus: apMap is Map
          ? apMap.map((k, v) => MapEntry(k.toString(), v.toString()))
          : null,
    ));
  }
  return out;
}
