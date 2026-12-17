import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform, compute;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'model/app_info.dart';
import 'model/station.dart';
import 'model/station_filter.dart';
import 'model/track_point.dart';
import 'model/aprs_message.dart';
import 'model/chat_group.dart';
import 'model/packet.dart';
import 'model/log_entry.dart';
import 'utils/geo.dart';
import 'utils/ssid.dart' as ssid_util;



import 'model/install_mark.dart';

import 'utils/coord_format.dart';

import 'utils/features.dart';
import 'domain/simulation/mock_data.dart';



import 'data/sources/device_registry.dart';
import 'data/repositories/guide_repository_impl.dart';
import 'data/repositories/notice_repository_impl.dart';
import 'data/repositories/map_settings_repository_impl.dart';
import 'data/repositories/power_save_repository_impl.dart';
import 'data/repositories/clock_mode_repository_impl.dart';
import 'data/repositories/adif_export_repository_impl.dart';
import 'data/repositories/link_test_repository_impl.dart';
import 'utils/pos_quality.dart';

import 'data/platform/desktop_metrics.dart';
import 'model/ssid_remote.dart';



import 'l10n/app_localizations.dart';
import 'l10n/app_localizations_en.dart';
import 'l10n/app_localizations_es.dart';
import 'l10n/app_localizations_id.dart';
import 'l10n/app_localizations_ja.dart';
import 'l10n/app_localizations_zh.dart';
import 'data/radio/aprs/aprs_link.dart';
import 'data/network/http_send.dart';
import 'data/radio/rig/rig_daemon.dart';
import 'data/radio/rig/rig_link.dart';
import 'data/radio/tnc/tnc_link.dart';

import 'data/devices/audio_link.dart';
import 'model/device/audio_config.dart';
import 'data/devices/box_link.dart';
import 'model/device/box_config.dart';
import 'model/clock_mode_config.dart';
import 'utils/gps_adaptive.dart';
import 'data/sources/packet_dao_factory.dart';
import 'data/sources/preferences_dao.dart';
import 'data/contracts/key_value_store.dart';
import 'data/contracts/packet_repository.dart';
import 'data/repositories/packet_repository_impl.dart';
import 'data/repositories/satellite_settings_repository.dart';
import 'data/sources/pref_write_cache.dart';
import 'domain/navigation/ui_intent_controller.dart';
import 'domain/notifications/domain_signal.dart';
import 'domain/system/update_service.dart';
import 'domain/system/cloud_sync_service.dart';
import 'domain/satellite/satellite_coordinator.dart';
import 'domain/station/station_coordinator.dart';
import 'domain/device/device_sources.dart';
import 'domain/repositories/adif_export_repository.dart';
import 'domain/repositories/app_lifecycle_repository.dart';
import 'domain/repositories/app_theme_repository.dart';
import 'domain/repositories/device_control_repository.dart';
import 'domain/repositories/device_links_repository.dart';
import 'domain/repositories/gate_repository.dart';
import 'domain/repositories/guide_repository.dart';
import 'domain/repositories/health_repository.dart';
import 'domain/repositories/identity_repository.dart';
import 'domain/radio/link_error_text.dart';
export 'domain/radio/link_error_text.dart' show linkErrorText;
import 'domain/repositories/k10_repository.dart';
import 'domain/repositories/k10_usage_repository.dart';
import 'domain/repositories/k10_device_repository.dart';
import 'domain/repositories/clock_mode_repository.dart';
import 'domain/repositories/box_device_repository.dart';
import 'domain/repositories/ic705_device_repository.dart';
import 'domain/repositories/tnc_device_repository.dart';
import 'domain/repositories/audio_device_repository.dart';
import 'domain/repositories/k10_aprs_settings_repository.dart';
import 'domain/repositories/location_picker_repository.dart';
import 'domain/repositories/widget_sync_repository.dart';
import 'domain/repositories/station_stats_repository.dart';
import 'domain/repositories/acn_repository.dart';
import 'domain/repositories/aprs_is_repository.dart';
import 'domain/radio/input_history.dart';
import 'domain/radio/rf_to_call.dart';
import 'domain/device/k10_work_mode.dart';
import 'domain/device/k10_rf_blocker.dart';
import 'domain/repositories/k10_tx_repository.dart';
import 'domain/repositories/hr_alarm_repository.dart';
import 'ui/theme/app_theme_repository_impl.dart';
import 'domain/repositories/sport_rank_repository.dart';
import 'domain/health/steps_status.dart';
import 'domain/beacon/beacon_phase.dart';
import 'domain/repositories/beacon_repository.dart';
import 'domain/repositories/station_detail_repository.dart';
import 'domain/repositories/power_save_repository.dart';
import 'domain/radio/tnc/conn_phase.dart';
import 'domain/settings/app_mode.dart';
import 'domain/settings/mini_overlay_catalog.dart';
import 'domain/repositories/feature_settings_repository.dart';
import 'domain/repositories/link_test_repository.dart';
import 'domain/repositories/track_group_repository.dart';
import 'domain/repositories/log_repository.dart';
import 'domain/repositories/notice_repository.dart';
import 'domain/repositories/map_settings_repository.dart';
import 'domain/repositories/position_repository.dart';
import 'domain/repositories/subscription_repository.dart';

export 'domain/device/k10_work_mode.dart';
export 'domain/device/k10_rf_blocker.dart';
export 'domain/radio/tnc/conn_phase.dart';
export 'domain/radio/input_history.dart';
export 'domain/health/steps_status.dart';
export 'domain/beacon/beacon_phase.dart';
export 'domain/settings/app_mode.dart';
import 'data/repositories/subscription_repository_impl.dart';
import 'domain/services/acn_port.dart';
import 'domain/services/coordinator_store.dart';
import 'domain/services/group_chat_event_sink.dart';
import 'domain/services/group_chat_strings.dart';
import 'domain/services/messaging_event_sink.dart';
import 'domain/services/messaging_host.dart';
import 'domain/services/cloud_sync_host.dart';
import 'domain/services/satellite_event_sink.dart';
import 'domain/services/station_directory.dart';
import 'domain/services/station_event_sink.dart';
import 'domain/services/station_gate_port.dart';
import 'domain/services/strategy_event_sink.dart';
import 'domain/services/strategy_strings.dart';
import 'domain/services/subscription_host.dart';
import 'domain/services/tle_fetcher.dart';
import 'domain/services/transport_service.dart';
import 'domain/system/log_store.dart';
import 'domain/messaging/messaging_coordinator.dart';
import 'domain/messaging/group_chat_coordinator.dart';
import 'domain/messaging/strategy_coordinator.dart';
export 'domain/messaging/messaging_coordinator.dart' show MsgResend;
import 'utils/perf_guard.dart';
import 'data/devices/k10/k10_link.dart';
import 'model/device/k10_config.dart';
import 'data/devices/k10/k10_aprs_cps.dart';
import 'model/device/k10_aprs_config.dart';
import 'data/devices/k10/k10_aprs_tx.dart';


import 'data/devices/pkwdwpl_link.dart';
import 'model/device/pkwdwpl_config.dart';

import 'data/devices/nmea_gps_link.dart';
import 'model/device/nmea_gps_config.dart';





import 'data/platform/live_activity.dart';
import 'model/terms_version.dart';
import 'data/devices/tnc_link.dart';
import 'model/device/tnc_config.dart';


import 'data/sources/honor_store.dart';

import 'ui/theme/theme.dart';
import 'ui/theme/theme_backdrop.dart';
import 'domain/theme/theme_controller.dart';









import 'utils/turn_dot.dart';
import 'data/sources/achievements_store.dart';
import 'model/adif.dart';
import 'data/sources/agent_service.dart';
import 'data/sources/agent_allow_store.dart';
import 'model/parsed_position.dart';
import 'domain/radio/aprs_position_parser.dart';
import 'model/aprs_telemetry.dart';
import 'model/acn.dart';
import 'data/network/aprsnetcn_client.dart';
import 'model/blacklist.dart';
import 'data/sources/blacklist_store.dart';
import 'data/platform/ble_hr_service.dart';
import 'data/network/cloud_sync_api.dart';
import 'model/consent.dart';
import 'data/sources/consent_store.dart';
import 'data/platform/link_diag.dart';
import 'model/garmin.dart';
import 'data/network/garmin_track_service.dart';
import 'domain/radio/igate_controller.dart';
import 'domain/radio/kiss_codec.dart';
import 'data/sources/min_version_store.dart';
import 'model/motion_sample.dart';
import 'data/platform/motion_service.dart';
import 'model/nmea_fix.dart';
import 'data/sources/offline_map_store.dart';
import 'model/onair.dart';
import 'domain/radio/rf_relay_controller.dart';
import 'ui/scenes/satellite/satellite_overlay_controller.dart';
import 'model/satellite.dart';
import 'utils/aprs_format.dart';
import 'data/platform/location_service.dart';
import 'data/platform/share_in_service.dart';
import 'model/strategy_map.dart';
import 'model/strong_notice.dart';
import 'model/subscriptions.dart';
import 'data/cache/tile_cache.dart';
import 'data/sources/track_log_store.dart';
import 'data/sources/translate_service.dart';
import 'model/update_channel.dart';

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


class AppState extends ChangeNotifier
    implements IdentityRepository, PositionRepository,
        GateRepository, AppLifecycleRepository,
        HealthRepository,
        K10Repository,
        DeviceLinksRepository, DeviceControlRepository, TrackGroupRepository,
        K10UsageRepository,
        FeatureSettingsRepository, K10DeviceRepository, BoxDeviceRepository,
        Ic705DeviceRepository, TncDeviceRepository, AudioDeviceRepository,
        K10AprsSettingsRepository, LocationPickerRepository,
        WidgetSyncRepository, StationStatsRepository, AcnRepository,
        AprsIsRepository, K10TxRepository, HrAlarmRepository,
        SportRankRepository, BeaconRepository, StationDetailRepository {
  static const appVersion = AppInfo.version;
  @override
  String myCall = 'BV2AAA';

  String mySsid = '';

  static final RegExp ssidPattern = ssid_util.ssidPattern;

  static String? normalizeSsid(String raw) => ssid_util.normalizeSsid(raw);

  static final RegExp toCallPattern =
      RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');
  static final RegExp _wsRe = RegExp(r'\s+');
  static final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _stepsRe = RegExp(r'STEPS=(\d+)');
  static final RegExp _digiAckRe = RegExp(r'\{[A-Za-z0-9]{1,5}$');
  static final RegExp _rfAckMsgRe =
      RegExp(r'^:([^:]{9}):.*\{([A-Za-z0-9]{1,5})$');
  static final RegExp _leadingCommaSpaceRe = RegExp(r'^[,\s]+');
  static final RegExp _isLogRespRe = RegExp(
      r'#\s*logresp[:\s]*(\S+)\s+(unverified|verified)',
      caseSensitive: false);
  static final RegExp _ackIdRe = RegExp(r'^[A-Za-z0-9]{1,5}$');

  static String? normalizeToCall(String raw) => RfToCall.normalize(raw);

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
  @override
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

  @override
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

  @override
  bool myHasFix = false;

  bool _pendingSavedPos = false;

  @override
  bool get myPositionReportable => myHasFix && !_pendingSavedPos;

  @override
  double? myLat, myLng, myAlt;

  @override
  double? mySpeed, myCourse;
  String locStatus = '未定位';

  double myAccuracy = 0;

  int? mySats;

  bool myFixCoarse = false;

  @override
  int? myHr;

  DateTime? myFixAt;

  DateTime? myHrAt;

  @override
  final BleHrService bleHr = BleHrService.instance;

  @override
  final GarminTrackService garmin = GarminTrackService.instance;

  final ShareInService shareIn = ShareInService.instance;

  void Function()? _bleHrCallback;

  @override
  String bleHrId = '';
  @override
  String bleHrName = '';

  GarminPoint? _lastGarminPoint;

  NmeaFix? _lastNmeaFix;

  @override
  String garminUrl = '';
  @override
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

  @override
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

  @override
  bool beaconArmed = false;

  @override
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
  @override
  bool beaconIncludeHr = true;

  bool beaconIncludeTripMileage = false;

  bool beaconIncludeTotalMileage = false;

  static const String apalocToCall = 'APALOC';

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

  @override
  bool beaconIncludeSteps = false;

  bool beaconIncludeSats = false;

  bool beaconIncludeDeskLoad = false;

  void setBeaconIncludeDeskLoad(bool v) {
    beaconIncludeDeskLoad = v;
    persist();
    _notify();
  }

  @override
  int beaconAmbiguity = 0;

  void setBeaconAmbiguity(int n) {
    final v = n.clamp(0, 3);
    if (v == beaconAmbiguity) return;
    beaconAmbiguity = v;
    persist();
    _notify();
  }

  @override
  int stepsToday = 0;

  int _stepsCarry = 0;

  int _stepsBaseline = -1;

  String _stepsDayKey = '';

  @override
  int stepsRaw = -1;

  @override
  bool hasStepSensor = false;

  bool stepsPermission = false;

  @override
  StepsStatus get stepsStatus {
    if (!hasStepSensor) return StepsStatus.unsupported;
    if (!stepsPermission) return StepsStatus.needPermission;
    if (stepsRaw < 0) return StepsStatus.waiting;
    return StepsStatus.ok;
  }

  @override
  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    persist();
    _notify();
  }

  @override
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

  int _crashPollTick = 0;

  int _notifPollTick = 0;

  bool _crashSeqInited = false;

  @override
  void setCrashDetectEnabled(bool v) {
    crashDetectEnabled = v;
    if (!v) clearCrashAlarm();
    if (loc.running) {
      unawaited(MotionService.instance.start(motion: _needMotion));
    }
    persist();
    _notify();
  }

  @override
  void setCrashSensitivity(String v) {
    if (v != 'gentle' && v != 'standard' && v != 'firm') v = 'standard';
    if (v == crashSensitivity) return;
    crashSensitivity = v;
    unawaited(MotionService.instance.setSensitivity(v));
    persist();
    _notify();
  }

  @override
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

  @override
  bool hrAlarmEnabled = true;

  @override
  int hrAlarmHigh = 150;
  @override
  int hrAlarmLow = 40;

  @override
  String emergencyTel = '120';

  @override
  void setEmergencyTel(String v) {
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    persist();
    _notify();
  }

  @override
  void setHrAlarmEnabled(bool v) {
    hrAlarmEnabled = v;
    if (!v) clearHrAlarm();
    persist();
    _notify();
  }

  @override
  void setHrAlarmThresholds({int? high, int? low}) {
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    persist();
    _notify();
  }

  @override
  int? hrAlarm;

  @override
  int hrAlarmSeq = 0;

  DateTime _lastHrAlarm = DateTime.fromMillisecondsSinceEpoch(0);

  static const Duration _kHrAlarmCooldown = Duration(minutes: 3);

  @override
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

  @override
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

  late final MapSettingsRepositoryImpl mapSettings;

  bool get trackLogOn => mapSettings.trackLogOn;

  void setTrackLogOn(bool v) => mapSettings.setTrackLogOn(v);

  void _onMapSettingsChanged() {
    persist();
    _notify();
  }

  @override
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

  @override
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

  @override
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

  @override
  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    persist();
    _notify();
  }

  @override
  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    bleHr.forget();
    persist();
    _notify();
  }

  @override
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

  final GuideRepositoryImpl guideRepository = GuideRepositoryImpl();

  bool isGuideSeen(String id) => guideRepository.isSeen(id);

  void markGuideSeen(String id) {
    if (guideRepository.isSeen(id)) return;
    guideRepository.markSeen(id);
    persist();
    _notify();
  }

  void resetGuides() {
    if (guideRepository.seenIds.isEmpty) return;
    guideRepository.resetSeen();
    persist();
    _notify();
  }

  static const int historyLimit = 8;

  final List<String> packetSearchHistory = [];

  @override
  final List<String> serverHistory = [];

  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? serverHistory : packetSearchHistory;

  @override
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

  @override
  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    persist();
    _notify();
  }

  @override
  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    persist();
    _notify();
  }

  @override
  bool connected = false;

  @override
  bool get msgLinkUp => dataSourceMsg == srcK10
      ? k10GlobalTxReady : isUp(dataSourceMsg);
  bool connecting = false;
  ConnStatus _conn = const ConnStatus(ConnPhase.idle);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    _conn = ConnStatus(phase, arg: arg, seconds: seconds);
    _notify();
  }

  @override
  String get connInfo => _conn.localized(l10n);
  bool passcodeInvalid = false;
  bool _igateIsVerified = false;

  @override
  String dataSource = 'aprsis';

  @override
  String dataSourceMsg = 'aprsis';

  List<String> posTxExtra = <String>[];

  @override
  bool advChannels = false;

  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    persist();
    _notify();
    _updateNotification();
  }

  @override
  bool posTxHas(String src) => posTxTargets.contains(src);

  @override
  final Set<String> enabledSources = {srcAprsIs};

  final Map<String, bool> _linkUp = {};

  @override
  bool igateEnabled = false;

  @override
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

  @override
  final TncLink tnc = TncLink();

  @override
  final K10Link k10 = K10Link();

  @override
  final AudioLink audio = AudioLink();

  @override
  final PkwdwplLink pkwdwpl = PkwdwplLink();

  @override
  final NmeaGpsLink nmeaGps = NmeaGpsLink();

  @override
  final BoxLink box = BoxLink();

  bool get usingTnc => dataSource == 'tnc';

  @override
  bool get usingAudio => dataSource == 'audio';

  @override
  bool get aprsIsOn => enabledSources.contains(srcAprsIs);
  @override
  bool get tncOn => enabledSources.contains(srcTnc);
  @override
  bool get audioOn => enabledSources.contains(srcAudio);
  @override
  bool get pkwdwplOn => enabledSources.contains(srcPkwdwpl);

  @override
  bool get nmeaGpsOn => enabledSources.contains(srcNmeaGps);

  @override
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

  @override
  BlacklistHit? blacklistHit;

  DateTime? _blacklistNext;

  @override
  MinVersion? minVersionLimit;

  DateTime? _minVersionNext;

  bool _minVersionFetched = false;

  bool get versionBlocked => minVersionLimit?.blocks(appVersion) ?? false;

  String get minVersionRequired =>
      versionBlocked ? (minVersionLimit?.minVersion ?? '') : '';

  bool dataNoticeAccepted = false;

  @override
  bool pendingDataNotice = false;

  @override
  void acceptDataNotice() {
    dataNoticeAccepted = true;
    pendingDataNotice = false;
    persist();
    _notify();
    unawaited(toggleConnect());
  }

  @override
  void declineDataNotice() {
    pendingDataNotice = false;
    _notify();
  }

  @override
  final ConsentStore consent = ConsentStore();

  @override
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

  @override
  bool ensureRfConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.rf}, then: then);

  bool ensureIgateConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.igate, ConsentScope.rf}, then: then);

  @override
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

  @override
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

  @override
  bool pendingAgentNotice = false;

  @override
  void acceptAgentNotice() {
    agentNoticeAccepted = true;
    pendingAgentNotice = false;
    persist();
    _notify();
    setAgentEnabled(true);
  }

  @override
  void declineAgentNotice() {
    pendingAgentNotice = false;
    _notify();
  }

  bool? agentAllow;
  @override
  bool agentAllowed = false;

  @override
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

  @override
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

  @override
  void dismissAgentAuth() {
    pendingAgentAuth = false;
    _notify();
  }

  @override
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

  @override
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

  @override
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

  @override
  bool get k10On => k10.config.enabled;

  @override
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

  @override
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

  @override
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

  @override
  bool get k10ForwardArmed => _k10ForwardArmed;
  bool get canArmK10Forwarding => _k10RfReady;

  @override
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
        stationCoordinator.pushPacket(Packet(line, RfRelay.source(line) ?? myFullCall,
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

  @override
  bool k10AutoFollow = false;

  @override
  int k10AutoIntervalSec = 300;

  @override
  String k10Mode = 'radio';
  K10WorkMode _k10WorkMode = K10WorkMode.custom;
  @override
  K10WorkMode get k10WorkMode => _k10WorkMode;
  bool _k10GlobalTxArmed = false;
  bool get k10GlobalTxReady => _k10GlobalTxArmed && _k10RfReady;
  @override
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
      messagingCoordinator.clearPendingTx();
      messagingCoordinator.stopAllMsgResend();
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

  @override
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
    messagingCoordinator.clearPendingTx();
    messagingCoordinator.stopAllMsgResend();
    _k10GlobalTxArmed = true;
    enabledSources.add(srcK10);
    dataSourceMsg = srcK10;
  }

  bool _k10PresetUsesTx(K10WorkMode mode) => const {
    K10WorkMode.bluetoothTnc, K10WorkMode.offlineDigi,
    K10WorkMode.offlineAck, K10WorkMode.twoWayGate,
  }.contains(mode);

  @override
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

  @override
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

  @override
  bool k10AutoFeed = true;
  DateTime? _lastK10FeedAt;

  @override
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

  @override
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

  @override
  void setK10AutoFollow(bool v) {
    if (k10AutoFollow == v) return;
    k10AutoFollow = v;
    k10.stopAutoBeacon();
    persist();
    _notify();
  }

  @override
  void setK10AutoIntervalSec(int v) {
    final n = v.clamp(30, 3600);
    if (k10AutoIntervalSec == n) return;
    k10AutoIntervalSec = n;
    persist();
    _notify();
  }

  @override
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {
    if (_disposed) return;
    final now = DateTime.now();
    _lastRfRelay[srcK10] = now;
    _noteRfTx(tnc2);
    _lastTx = now;
    packetsTx++;
    stationCoordinator.pushPacket(Packet(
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


  @override
  String? deviceBoundBy(String? deviceId) {
    if (deviceId == null || deviceId.isEmpty) return null;
    if (tnc.device?.id == deviceId) return srcTnc;
    if (pkwdwpl.device?.id == deviceId) return srcPkwdwpl;
    if (nmeaGps.device?.id == deviceId) return srcNmeaGps;
    if (box.device?.id == deviceId) return srcBox;
    if (k10.device?.id == deviceId) return srcK10;
    return null;
  }

  @override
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

  @override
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
  @override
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

  static const String srcAprsIs = DeviceSources.aprsIs;
  static const String srcTnc = DeviceSources.tnc;
  static const String srcAudio = DeviceSources.audio;

  static const String srcPkwdwpl = DeviceSources.pkwdwpl;

  static const String srcK10 = DeviceSources.k10;

  static const String srcNmeaGps = DeviceSources.nmeaGps;

  static const String srcBox = DeviceSources.box;

  static const String srcAcn = DeviceSources.acn;

  static const Set<String> txCapableSources = {
    srcAprsIs,
    srcAcn,
    srcTnc,
    srcAudio,
    srcK10,
  };

  static bool canTransmit(String src) => txCapableSources.contains(src);

  @override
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

  @override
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


  @override
  void adoptDeviceLink(String src, bool up) {
    final s0 = _normalizeSrc(src);
    if (!up) _rfSessionEnded(s0);
    if (up) ensureSourceEnabled(s0);
    _setLinkUp(s0, up);
    _notify();
    _updateNotification();
  }

  @override
  void adoptBoxLink(bool up) {
    _setLinkUp(srcBox, up);
    _notify();
  }

  @override
  void adoptK10Link(bool up) {
    if (up) _stopK10Reconnect();
    if (!up) _rfSessionEnded(srcK10);
    _setLinkUp(srcK10, up);
    _notify();
    _updateNotification();
  }

  @override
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

  @override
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

  @override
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

  @override
  void setTxMsgSource(String src) {
    final s0 = _normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSourceMsg == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSourceMsg == srcK10 || s0 == srcK10) {
      _clearK10Acks();
      messagingCoordinator.clearPendingTx();
      messagingCoordinator.stopAllMsgResend();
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
    linkSignal.emit();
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
      stationCoordinator.onAprsLine(line, rf: false, source: srcAprsIs);

  @visibleForTesting
  void debugAgeSubNotify(String ruleId, Duration ago) =>
      subscriptionRepository.debugAgeSubNotify(ruleId, ago);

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

  @override
  String coordDatum = 'wgs84';

  String coordFormat = 'dec';

  @override
  CoordFormat get coordFmt => coordFormatOf(coordFormat);

  void setCoordFormat(String v) {
    final n = coordFormatName(coordFormatOf(v));
    if (n == coordFormat) return;
    coordFormat = n;
    _notify();
    persist();
  }

  bool mapCenterCoord = false;

  void setMapCenterCoord(bool v) {
    if (v == mapCenterCoord) return;
    mapCenterCoord = v;
    _notify();
    persist();
  }

  late final AppThemeRepositoryImpl appThemeRepository;

  bool get darkMode => appThemeRepository.darkMode;

  bool weatherEnabled = true;


  @override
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

  @override
  AppMode get appMode {
    if (satelliteMode) return AppMode.satellite;
    if (liteMode) return AppMode.lite;
    if (lightMode) return AppMode.light;
    return uiLayoutValue == UiLayout.sheet ? AppMode.sheet : AppMode.classic;
  }

  @override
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

  @override
  bool liteMode = false;

  @override
  bool lightMode = false;

  void enterSatelliteMode() {
    liteMode = false;
    lightMode = false;
    uiLayout = uiLayoutName(UiLayout.sheet);
  }

  final Set<String> featuresOff = <String>{};

  bool featureOn(String id) =>
      !liteMode && !lightMode && !featuresOff.contains(id);

  @override
  bool featureEnabled(AppFeature f) => featureOn(f.id);

  @override
  bool get cloudSyncOn => featureEnabled(AppFeature.cloudSync);

  @override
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

  @override
  void reloadUi() {
    reloadTick++;
    persist();
    _notify();
  }

  String themeColor = '';

  void setDarkMode(bool v) {
    appThemeRepository.darkMode = v;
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

  void applySavedTheme() => appThemeRepository.applySavedTheme();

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

  late final PowerSaveRepositoryImpl powerSaveRepository;

  bool get powerSave => powerSaveRepository.powerSave;

  bool get powerSaveNotice => powerSaveRepository.powerSaveNotice;

  bool lowBatteryAsk = true;

  void setLowBatteryAsk(bool v) {
    if (lowBatteryAsk == v) return;
    lowBatteryAsk = v;
    if (v) _lowBatteryWarned = -1;
    persist();
    _notify();
  }

  void setPowerSaveNotice(bool v) => powerSaveRepository.setPowerSaveNotice(v);

  int get effectiveGpsIntervalSec =>
      powerSave && gpsIntervalSec < powerSaveGpsSec
          ? powerSaveGpsSec
          : gpsIntervalSec;

  void setPowerSave(bool v) => powerSaveRepository.setPowerSave(v);

  void _onPowerSaveChanged(bool v) {
    _gpsAdaptive.reset();
    unawaited(loc.setSampling(effectiveGpsIntervalSec * 1000));
    if (v) _lowBatteryWarned = -1;
  }

  late final CloudSyncService cloudSyncService;

  static const syncModes = CloudSyncService.syncModes;

  static const syncAutoChoices = CloudSyncService.syncAutoChoices;

  int get syncAutoMinutes => cloudSyncService.syncAutoMinutes;
  set syncAutoMinutes(int v) => cloudSyncService.syncAutoMinutes = v;

  String get syncMode => cloudSyncService.syncMode;
  set syncMode(String v) => cloudSyncService.syncMode = v;

  String get syncAccount => cloudSyncService.syncAccount;
  set syncAccount(String v) => cloudSyncService.syncAccount = v;

  String get syncPassword => cloudSyncService.syncPassword;
  set syncPassword(String v) => cloudSyncService.syncPassword = v;

  String get syncToken => cloudSyncService.syncToken;
  set syncToken(String v) => cloudSyncService.syncToken = v;

  String get syncDeviceId => cloudSyncService.syncDeviceId;
  set syncDeviceId(String v) => cloudSyncService.syncDeviceId = v;

  String get syncCall => cloudSyncService.syncCall;
  set syncCall(String v) => cloudSyncService.syncCall = v;

  bool get syncMessagesOn => cloudSyncService.syncMessagesOn;
  set syncMessagesOn(bool v) => cloudSyncService.syncMessagesOn = v;

  bool get syncTracksOn => cloudSyncService.syncTracksOn;
  set syncTracksOn(bool v) => cloudSyncService.syncTracksOn = v;

  int get syncMsgAt => cloudSyncService.syncMsgAt;
  set syncMsgAt(int v) => cloudSyncService.syncMsgAt = v;

  int get syncPullAt => cloudSyncService.syncPullAt;
  set syncPullAt(int v) => cloudSyncService.syncPullAt = v;

  int get syncTrackAt => cloudSyncService.syncTrackAt;
  set syncTrackAt(int v) => cloudSyncService.syncTrackAt = v;

  bool get syncMsgAllDone => cloudSyncService.syncMsgAllDone;
  set syncMsgAllDone(bool v) => cloudSyncService.syncMsgAllDone = v;

  String get syncTrackSig => cloudSyncService.syncTrackSig;
  set syncTrackSig(String v) => cloudSyncService.syncTrackSig = v;

  String get syncServerSig => cloudSyncService.syncServerSig;
  set syncServerSig(String v) => cloudSyncService.syncServerSig = v;

  bool get syncBusy => cloudSyncService.syncBusy;

  String get syncBase => cloudSyncService.syncBase;

  SyncApi get syncApi => cloudSyncService.syncApi;

  bool get syncReady => cloudSyncService.syncReady;

  @override
  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) =>
      cloudSyncService.dropSyncSessionIfMoved(oldServer, oldPort);

  void setSyncMode(String v) => cloudSyncService.setSyncMode(v);

  void setSyncAutoMinutes(int v) => cloudSyncService.setSyncAutoMinutes(v);

  void setSyncMessagesOn(bool v) => cloudSyncService.setSyncMessagesOn(v);

  void setSyncTracksOn(bool v) => cloudSyncService.setSyncTracksOn(v);

  void setSyncAccount(String v) => cloudSyncService.setSyncAccount(v);

  void setSyncPassword(String v) => cloudSyncService.setSyncPassword(v);

  Future<String> syncLogin() => cloudSyncService.syncLogin();

  Future<void> syncLogout() => cloudSyncService.syncLogout();

  Future<Map<String, dynamic>> syncState() => cloudSyncService.syncState();

  Future<String> syncPushMessages({bool all = false}) =>
      cloudSyncService.syncPushMessages(all: all);

  Future<String> syncPullMessages({bool all = false}) =>
      cloudSyncService.syncPullMessages(all: all);

  Future<String> syncPushTracks({bool all = false}) =>
      cloudSyncService.syncPushTracks(all: all);

  Future<String> syncPullTracks() => cloudSyncService.syncPullTracks();

  Future<String> syncNow() => cloudSyncService.syncNow();

  Future<String> syncUploadBackup(String text, String label) =>
      cloudSyncService.syncUploadBackup(text, label);

  Future<String> syncDownloadBackup(String id) =>
      cloudSyncService.syncDownloadBackup(id);

  Future<String> syncClearCloud() => cloudSyncService.syncClearCloud();

  void setLocationMode(String v) {
    if (v != 'gps' && v != 'gps_network' && v != 'network') return;
    locationMode = v;
    loc.setMode(v);
    persist();
    _notify();
  }

  String get mapType => mapSettings.mapType;

  void setMapType(String t) => mapSettings.setMapType(t);

  bool get tileCacheOn => mapSettings.tileCacheOn;

  void setTileCacheOn(bool v) => mapSettings.setTileCacheOn(v);

  bool get offlineOnly => mapSettings.offlineOnly;

  void setOfflineOnly(bool v) => mapSettings.setOfflineOnly(v);

  late final SatelliteCoordinator satelliteCoordinator;

  static const Duration satPassWindow = SatelliteCoordinator.satPassWindow;

  static const List<String> satFavoriteDefaults =
      SatelliteCoordinator.satFavoriteDefaults;

  bool get satQsoOn => satelliteCoordinator.satQsoOn;
  set satQsoOn(bool v) => satelliteCoordinator.satQsoOn = v;

  String get satName => satelliteCoordinator.satName;
  set satName(String v) => satelliteCoordinator.satName = v;

  int get satPassIndex => satelliteCoordinator.satPassIndex;
  set satPassIndex(int v) => satelliteCoordinator.satPassIndex = v;

  String get satTleText => satelliteCoordinator.satTleText;
  set satTleText(String v) => satelliteCoordinator.satTleText = v;

  List<String> get satCustomTles => satelliteCoordinator.satCustomTles;
  set satCustomTles(List<String> v) => satelliteCoordinator.satCustomTles = v;

  String get satSyncedAt => satelliteCoordinator.satSyncedAt;
  set satSyncedAt(String v) => satelliteCoordinator.satSyncedAt = v;

  bool get satSyncing => satelliteCoordinator.satSyncing;
  set satSyncing(bool v) => satelliteCoordinator.satSyncing = v;

  String get satError => satelliteCoordinator.satError;
  set satError(String v) => satelliteCoordinator.satError = v;

  bool get satelliteMode => satelliteCoordinator.satelliteMode;
  set satelliteMode(bool v) => satelliteCoordinator.satelliteMode = v;

  String get satPath => satelliteCoordinator.satPath;
  set satPath(String v) => satelliteCoordinator.satPath = v;

  String get satTone => satelliteCoordinator.satTone;
  set satTone(String v) => satelliteCoordinator.satTone = v;

  double get satUpMhz => satelliteCoordinator.satUpMhz;
  set satUpMhz(double v) => satelliteCoordinator.satUpMhz = v;

  double get satDownMhz => satelliteCoordinator.satDownMhz;
  set satDownMhz(double v) => satelliteCoordinator.satDownMhz = v;

  List<String> get satFavorites => satelliteCoordinator.satFavorites;
  set satFavorites(List<String> v) => satelliteCoordinator.satFavorites = v;

  bool get satAutoDoppler => satelliteCoordinator.satAutoDoppler;
  set satAutoDoppler(bool v) => satelliteCoordinator.satAutoDoppler = v;

  List<Tle> get satTles => satelliteCoordinator.satTles;

  bool addSatCustomTle(String blob) =>
      satelliteCoordinator.addSatCustomTle(blob);

  void removeSatCustomTle(String name) =>
      satelliteCoordinator.removeSatCustomTle(name);

  bool satIsCustom(String name) => satelliteCoordinator.satIsCustom(name);

  Tle? get satSelected => satelliteCoordinator.satSelected;

  List<SatPass> satPasses() => satelliteCoordinator.satPasses();

  SatPass? get satPickedPass => satelliteCoordinator.satPickedPass;

  SatPass? satNextPass() => satelliteCoordinator.satNextPass();

  void setSatPassIndex(int i) => satelliteCoordinator.setSatPassIndex(i);

  SatQso? get satQso => satelliteCoordinator.satQso;

  void setSatQsoOn(bool v) => satelliteCoordinator.setSatQsoOn(v);

  void setSatelliteMode(bool v) => satelliteCoordinator.setSatelliteMode(v);

  void setSatPath(String v) => satelliteCoordinator.setSatPath(v);

  void setSatTone(String v) => satelliteCoordinator.setSatTone(v);

  void setSatFreqs({double? up, double? down}) =>
      satelliteCoordinator.setSatFreqs(up: up, down: down);

  void setSatName(String name) => satelliteCoordinator.setSatName(name);

  bool isSatFavorite(String name) => satelliteCoordinator.isSatFavorite(name);

  void toggleSatFavorite(String name) =>
      satelliteCoordinator.toggleSatFavorite(name);

  void setSatAutoDoppler(bool v) => satelliteCoordinator.setSatAutoDoppler(v);

  void selectSatPass(String name, DateTime aos) =>
      satelliteCoordinator.selectSatPass(name, aos);

  Future<bool> syncSatEphemeris() => satelliteCoordinator.syncSatEphemeris();

  late final UpdateService updateService;

  static const int updateChannelsTtlMs = UpdateService.updateChannelsTtlMs;

  static const int strongNoticeTtlMs = UpdateService.strongNoticeTtlMs;

  static const updatePkgActions = UpdateService.updatePkgActions;

  String get updateChannel => updateService.updateChannel;
  set updateChannel(String v) => updateService.updateChannel = v;

  String get updateChannelsJson => updateService.updateChannelsJson;
  set updateChannelsJson(String v) => updateService.updateChannelsJson = v;

  int get updateChannelsAt => updateService.updateChannelsAt;
  set updateChannelsAt(int v) => updateService.updateChannelsAt = v;

  UpdateChannelConfig get updateChannels => updateService.updateChannels;

  String get updateChannelId => updateService.updateChannelId;

  UpdateChannel? get updateChannelNow => updateService.updateChannelNow;

  String get updateChannelBase => updateService.updateChannelBase;

  String get updateChannelName => updateService.updateChannelName;

  Future<void> refreshUpdateChannels({bool force = false}) =>
      updateService.refreshUpdateChannels(force: force);

  void setUpdateChannel(String c) => updateService.setUpdateChannel(c);

  String get strongNoticeJson => updateService.strongNoticeJson;
  set strongNoticeJson(String v) => updateService.strongNoticeJson = v;

  int get strongNoticeAt => updateService.strongNoticeAt;
  set strongNoticeAt(int v) => updateService.strongNoticeAt = v;

  String get strongNoticeSeen => updateService.strongNoticeSeen;
  set strongNoticeSeen(String v) => updateService.strongNoticeSeen = v;

  Set<String> get strongNoticeSeenIds => updateService.strongNoticeSeenIds;

  StrongNotice? get strongNoticeNow => updateService.strongNoticeNow;

  void dismissStrongNotice(StrongNotice n) =>
      updateService.dismissStrongNotice(n);

  @override
  Future<void> refreshStrongNotice({bool force = false}) =>
      updateService.refreshStrongNotice(force: force);

  String get updatePkgAction => updateService.updatePkgAction;
  set updatePkgAction(String v) => updateService.updatePkgAction = v;

  String get updatePkgJson => updateService.updatePkgJson;
  set updatePkgJson(String v) => updateService.updatePkgJson = v;

  String get updatePkgAsked => updateService.updatePkgAsked;
  set updatePkgAsked(String v) => updateService.updatePkgAsked = v;

  String get updatePkgWelcomeSeen => updateService.updatePkgWelcomeSeen;
  set updatePkgWelcomeSeen(String v) => updateService.updatePkgWelcomeSeen = v;

  Map<String, dynamic> get updatePkg => updateService.updatePkg;

  String get updatePkgTag => updateService.updatePkgTag;
  String get updatePkgName => updateService.updatePkgName;
  String get updatePkgPath => updateService.updatePkgPath;
  int get updatePkgSize => updateService.updatePkgSize;

  List<String> get updatePkgNotes => updateService.updatePkgNotes;

  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  }) =>
      updateService.rememberUpdatePackage(
        tag: tag,
        name: name,
        path: path,
        size: size,
        notes: notes,
      );

  void forgetUpdatePackage() => updateService.forgetUpdatePackage();

  void markUpdatePkgWelcomeSeen(String tag) =>
      updateService.markUpdatePkgWelcomeSeen(tag);

  void markUpdatePkgAsked(String tag) =>
      updateService.markUpdatePkgAsked(tag);

  void setUpdatePkgAction(String v) => updateService.setUpdatePkgAction(v);

  late final NoticeRepositoryImpl noticeRepository;

  bool get noticeBanner => noticeRepository.noticeBanner;

  void setNoticeBanner(bool v) => noticeRepository.setNoticeBanner(v);

  void onNoticeLoaded(String body) => noticeRepository.onNoticeLoaded(body);

  void _onNoticeRepositoryChanged() {
    persist();
    _notify();
  }

  late final AdifExportRepositoryImpl adifExportRepository;

  double filterLat = 39.9042;
  double filterLng = 116.4074;
  int filterRadius = 300;

  int heatLevel = 1;

  bool mapLabelsAlways = false;

  int mapRecentHours = 6;

  int mapFollowMode = 0;

  String get myBaseCall => _baseCall(myCall);

  bool filterFollow = true;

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

  @override
  void restartOobe() {
    oobeDone = false;
    persist();
    _notify();
  }

  Future<void> factoryReset() async {
    _resetting = true;
    _persistGeneration++;
    _cancelTimers();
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
    mapSettings.reset();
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
    installMarkSent = false;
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
    appThemeRepository.reset();
    weatherEnabled = true;
    noticeRepository.reset();
    locale = '';
    themeColor = '';
    uiScale = 1.0;
    settingsLayout = 'list';
    uiMaterial = '';
    uiLayout = '';
    liteMode = false;
    lightMode = false;
    featuresOff.clear();
    mapSettings.reset();
    updateService.reset();
    adifExportRepository.reset();
    locationMode = 'gps_network';
    loc.mode = locationMode;
    gpsIntervalSec = 1;
    gpsAdaptive = true;
    autoPerfMode = true;
    clockModeRepository.reset();
    k10AutoFollow = false;
    k10AutoIntervalSec = 300;
    k10Mode = 'radio';
    k10AutoFeed = true;
    powerSaveRepository.reset();
    lowBatteryAsk = true;
    cloudSyncService.reset();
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
    stationCoordinator.reset();
    onlineWindowMin = 5;
    _applyOnlineWindow();
    filterFollow = true;
    guideRepository.reset();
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
    satelliteCoordinator.reset();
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

    myTrack.clear();
    beaconMarks.clear();
    messagingCoordinator.reset();
    groupChatCoordinator.reset();
    strategyCoordinator.reset();
    logStore.clear();
    _lastBoxFeed = null;
    _lastBoxPushApp = null;
    _lastBoxPushNear = null;
    _blacklistNext = null;
    _minVersionNext = null;
    _agentAllowNext = null;
    acnRx = 0;
    myLat = null;
    myLng = null;
    myHasFix = false;
    myHr = null;
    myFixAt = null;
    myHrAt = null;
    subscriptionRepository.reset();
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

    _cancelTimers();
    OfflineMapStore.instance.reset();
    try {
      await preferencesDao.ensureReady();
      final p = preferencesDao;
      await p.clear();
      await ThemeController.instance.saveTo(p);
      _prefWriter.forgetAll();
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
    _resetting = false;
    _startTimers();
    reloadTick++;
    _log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
    _notify();
  }

  bool initialized = false;

  late final StationCoordinator stationCoordinator;
  late final MessagingCoordinator messagingCoordinator;
  late final GroupChatCoordinator groupChatCoordinator;
  late final StrategyCoordinator strategyCoordinator;

  static const List<String> stationSorts = StationCoordinator.stationSorts;

  static const Map<String, List<String>> countryCallPrefixes =
      StationCoordinator.countryCallPrefixes;

  static const Map<String, String> countryNames =
      StationCoordinator.countryNames;

  static bool isValidCallsign(String raw) =>
      StationCoordinator.isValidCallsign(raw);

  @override
  List<Station> get stations => stationCoordinator.stations;

  @override
  List<Packet> get packets => stationCoordinator.packets;

  @override
  int get packetsRx => stationCoordinator.packetsRx;
  set packetsRx(int v) => stationCoordinator.packetsRx = v;

  int get packetsTx => stationCoordinator.packetsTx;
  set packetsTx(int v) => stationCoordinator.packetsTx = v;

  @override
  int get rxPerMin => stationCoordinator.rxPerMin;

  int get packetsPerMin => stationCoordinator.packetsPerMin;

  @override
  List<String> get receiveCountries => stationCoordinator.receiveCountries;

  @override
  bool get receiveOthers => stationCoordinator.receiveOthers;
  set receiveOthers(bool v) => stationCoordinator.receiveOthers = v;

  StationFilter get stationFilter => stationCoordinator.stationFilter;
  set stationFilter(StationFilter v) => stationCoordinator.stationFilter = v;

  bool get applyFilterToMap => stationCoordinator.applyFilterToMap;
  set applyFilterToMap(bool v) => stationCoordinator.applyFilterToMap = v;

  Set<TypeGroup> get mapHiddenTypes => stationCoordinator.mapHiddenTypes;

  bool get mapOnlyOnAir => stationCoordinator.mapOnlyOnAir;
  set mapOnlyOnAir(bool v) => stationCoordinator.mapOnlyOnAir = v;

  String get stationSort => stationCoordinator.stationSort;
  set stationSort(String v) => stationCoordinator.stationSort = v;

  @override
  int get maxStations => stationCoordinator.maxStations;
  set maxStations(int v) => stationCoordinator.maxStations = v;

  int get maxPackets => stationCoordinator.maxPackets;
  set maxPackets(int v) => stationCoordinator.maxPackets = v;

  int get maxTrackPts => stationCoordinator.maxTrackPts;
  set maxTrackPts(int v) => stationCoordinator.maxTrackPts = v;

  int get stationRetentionDays => stationCoordinator.stationRetentionDays;
  set stationRetentionDays(int v) =>
      stationCoordinator.stationRetentionDays = v;

  Set<String> get ignoredStations => stationCoordinator.ignoredStations;

  @override
  AcnSyncResult? get acnLast => stationCoordinator.acnLast;
  set acnLast(AcnSyncResult? v) => stationCoordinator.acnLast = v;

  @override
  bool get acnSyncing => stationCoordinator.acnSyncing;

  String? get packetHistoryError => stationCoordinator.packetHistoryError;
  set packetHistoryError(String? v) =>
      stationCoordinator.packetHistoryError = v;

  int get packetHistoryLoaded => stationCoordinator.packetHistoryLoaded;
  set packetHistoryLoaded(int v) =>
      stationCoordinator.packetHistoryLoaded = v;

  @override
  Station? get myStation => stationCoordinator.myStation;

  @override
  AprsTelemetry? telemetryFor(String call) =>
      stationCoordinator.telemetryFor(call);

  int get igateHeardCount => stationCoordinator.igateHeardCount;

  @override
  int get stationsVersion => stationCoordinator.stationsVersion;
  set stationsVersion(int v) => stationCoordinator.stationsVersion = v;

  Stream<int> get stationsStream => stationCoordinator.stationsStream;

  int get online => stationCoordinator.online;

  int get moving => stationCoordinator.moving;

  int get stoppedCount => stationCoordinator.stoppedCount;

  void addReceiveCountry(String code) =>
      stationCoordinator.addReceiveCountry(code);

  void removeReceiveCountry(String code) =>
      stationCoordinator.removeReceiveCountry(code);

  void setReceiveOthers(bool v) => stationCoordinator.setReceiveOthers(v);

  void clearMatchCache() => stationCoordinator.clearMatchCache();

  bool stationAllowed(String call) => stationCoordinator.stationAllowed(call);

  @override
  @override
  bool stationAllowedFor(Station s) => stationCoordinator.stationAllowedFor(s);

  void toggleMapHiddenType(TypeGroup g) =>
      stationCoordinator.toggleMapHiddenType(g);

  void clearMapHiddenTypes() => stationCoordinator.clearMapHiddenTypes();

  void setStationFilter(StationFilter f) =>
      stationCoordinator.setStationFilter(f);

  void setApplyFilterToMap(bool v) =>
      stationCoordinator.setApplyFilterToMap(v);

  void setMapOnlyOnAir(bool v) => stationCoordinator.setMapOnlyOnAir(v);

  void setStationSort(String v) => stationCoordinator.setStationSort(v);

  void setMaxPackets(int n) => stationCoordinator.setMaxPackets(n);

  void setMaxTrackPts(int n) => stationCoordinator.setMaxTrackPts(n);

  void setMaxStations(int n) => stationCoordinator.setMaxStations(n);

  void setStationRetentionDays(int n) =>
      stationCoordinator.setStationRetentionDays(n);

  int get prunableStationCount => stationCoordinator.prunableStationCount;

  int prunableStationCountFor(int days) =>
      stationCoordinator.prunableStationCountFor(days);

  int pruneOldStations([int? days]) =>
      stationCoordinator.pruneOldStations(days);

  @override
  void toggleFavorite(String call) => stationCoordinator.toggleFavorite(call);

  void setFavorite(String call, bool on) =>
      stationCoordinator.setFavorite(call, on);

  bool addManualStation(String call) =>
      stationCoordinator.addManualStation(call);

  bool isStationIgnored(String call) =>
      stationCoordinator.isStationIgnored(call);

  void setStationIgnored(String call, bool ignored) =>
      stationCoordinator.setStationIgnored(call, ignored);

  int mergeAcnStations(List<AcnStation> rows) =>
      stationCoordinator.mergeAcnStations(rows);

  @override
  Future<AcnSyncResult> syncAcnStations() =>
      stationCoordinator.syncAcnStations();

  void clearPackets() => stationCoordinator.clearPackets();

  void clearStations() => stationCoordinator.clearStations();

  void _bumpStationsVersion() => stationCoordinator.bumpStationsVersion();

  bool _bumpStatusVersionIfChanged() =>
      stationCoordinator.bumpStatusVersionIfChanged();

  @override
  List<AprsMsg> get messages => messagingCoordinator.messages;

  @override
  List<ChatGroup> get chatGroups => groupChatCoordinator.chatGroups;

  Map<String, StrategyItem> get strategyItems =>
      strategyCoordinator.strategyItems;

  int strategyAckPending(String groupCall) =>
      strategyCoordinator.strategyAckPending(groupCall);

  @override
  final LogStore logStore = LogStore();
  List<LogEntry> get logs => logStore.logs;

  int get unreadMessages => messagingCoordinator.unreadMessages;
  set unreadMessages(int v) => messagingCoordinator.unreadMessages = v;

  List<String> get quickTexts => messagingCoordinator.quickTexts;
  set quickTexts(List<String> v) => messagingCoordinator.quickTexts = v;

  static const int kQuickTextMax = MessagingCoordinator.kQuickTextMax;

  static const int kQuickTextMaxLen = MessagingCoordinator.kQuickTextMaxLen;

  bool addQuickText(String raw) => messagingCoordinator.addQuickText(raw);

  bool removeQuickText(String t) => messagingCoordinator.removeQuickText(t);

  bool get agentQuiet => logStore.agentQuiet;
  set agentQuiet(bool v) => logStore.agentQuiet = v;

  void _log(LogLevel level, String source, String message) {
    if (_disposed) return;
    logStore.add(level, source, message);
  }

  final List<TrackPt> myTrack = [];

  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  static const double _kTurnMinSpeedKmh = 5;

  static const double _kTurnMinGapSec = 20;

  final LocService loc = LocService();
  final GpsAdaptiveSampling _gpsAdaptive = GpsAdaptiveSampling();
  @override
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

  @override
  AcnInfo? acnInfo;

  @override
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

  final AprsConnector acnLink = createAprs();

  @override
  bool get acnOn => enabledSources.contains(srcAcn);

  @override
  String acnServer = '';
  @override
  int acnPort = kAcnServerPort;
  @override
  int acnHttpPort = kAcnHttpPort;

  @override
  bool get acnConnected => isUp(srcAcn);

  int acnRx = 0;
  bool _acnConnecting = false;
  int _acnAttempt = 0;
  bool _acnConfWarned = false;

  DateTime? _acnRetryAt;

  @override
  String acnAccount = '';
  @override
  String acnPassword = '';

  @override
  String acnPasscode = '';

  @override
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

  bool isRfHeard(Station s) =>
      s.heardVia == srcTnc || s.heardVia == srcAudio;


  List<String> miniItems = <String>['speed', 'beaconIn'];

  @override
  String miniStyle = 'standard';

  static const List<String> kMiniItemIds = MiniOverlayCatalog.itemIds;

  static const List<String> kMiniStyles = MiniOverlayCatalog.styles;

  @override
  bool miniHas(String id) => miniItems.contains(id);

  @override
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
    _notify();
  }

  @override
  void setMiniStyle(String v) {
    if (!kMiniStyles.contains(v) || miniStyle == v) return;
    miniStyle = v;
    persist();
    _notify();
  }

  int _miniItemOrder(String id) => kMiniItemIds.indexOf(id);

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
      mapSettings.loadTrackLogOn(
          p.getBool('trackLogOn') ?? mapSettings.trackLogOn);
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
      messagingCoordinator.loadSettings(p);
      installMarkSent = p.getBool('installMarkSent') ?? installMarkSent;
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
      appThemeRepository.loadDarkMode(
          p.getBool('darkMode') ?? appThemeRepository.darkMode);
      weatherEnabled = p.getBool('weatherEnabled') ?? weatherEnabled;
      noticeRepository.loadBanner(
          p.getBool('noticeBanner') ?? noticeRepository.noticeBanner);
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
      mapSettings.loadMapType(p.getString('mapType') ?? mapSettings.mapType);
      mapSettings.loadTileCacheOn(
          p.getBool('tileCacheOn') ?? mapSettings.tileCacheOn);
      mapSettings.loadOfflineOnly(
          p.getBool('offlineOnly') ?? mapSettings.offlineOnly);
      updateService.load(p);
      adifExportRepository.loadMode(p.getString('adifMode'));
      adifExportRepository.loadSubMode(p.getBool('adifSubMode'));
      adifExportRepository.loadBand(p.getString('adifBand'));
      adifExportRepository.loadFreq(p.getString('adifFreq'));
      adifExportRepository.loadStripSsid(p.getBool('adifStripSsid'));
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
      clockModeRepository.loadJson(p.getString('clockModeJson'));
      if (!autoPerfMode) {
        _perfGuard.reset();
        C.perfMode = false;
      }
      if (!gpsSampleChoices.contains(gpsIntervalSec)) gpsIntervalSec = 1;
      powerSaveRepository.loadPowerSave(
          p.getBool('powerSave') ?? powerSaveRepository.powerSave);
      powerSaveRepository.loadPowerSaveNotice(p.getBool('powerSaveNotice') ??
          powerSaveRepository.powerSaveNotice);
      lowBatteryAsk = p.getBool('lowBatteryAsk') ?? lowBatteryAsk;
      loc.samplingMs = effectiveGpsIntervalSec * 1000;
      cloudSyncService.load(p);
      useSimLocation = p.getBool('useSimLocation') ?? useSimLocation;
      filterLat = p.getDouble('filterLat') ?? filterLat;
      filterLng = p.getDouble('filterLng') ?? filterLng;
      filterRadius = p.getInt('filterRadius') ?? filterRadius;
      heatLevel = (p.getInt('heatLevel') ?? heatLevel).clamp(0, 2);
      mapLabelsAlways = p.getBool('mapLabelsAlways') ?? mapLabelsAlways;
      mapRecentHours = p.getInt('mapRecentHours') ?? mapRecentHours;
      mapFollowMode = (p.getInt('mapFollowMode') ?? mapFollowMode).clamp(0, 2);
      stationCoordinator.load(p);
      messagingCoordinator.loadQuickTexts(p);
      onlineWindowMin = p.getInt('onlineWindowMin') ?? onlineWindowMin;
      _applyOnlineWindow();
      filterFollow = p.getBool('filterFollow') ?? filterFollow;
      try {
        final gseen = p.getStringList('guideSeen');
        if (gseen != null) guideRepository.loadSeen(gseen);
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
      satelliteCoordinator.applySettings(satelliteSettings.read());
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
      messagingCoordinator.loadMessages(p);
      groupChatCoordinator.load(p);
      strategyCoordinator.load(p);
      messagingCoordinator.recalcUnread();
      subscriptionRepository.load(p);
      try {
        await ThemeController.instance.load(p);
      } catch (_) {}

      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
      unawaited(stationCoordinator.loadStationsSoon(p));
      if (rigLocalOn) unawaited(startRigDaemon());
    } catch (_) {
      applySavedTheme();
      initialized = true;
      _applyOrientation();
      _notify();
    }
  }

  @override
  @override
  void persist() {
    if (_disposed || _resetting) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 100), () {
      _persistTimer = null;
      if (!_disposed) unawaited(persistNow());
    });
  }

  Future<void> persistNow() async {
    final generation = _persistGeneration;
    try {
      await preferencesDao.ensureReady();
      if (generation != _persistGeneration) return;
      await _writePrefs(preferencesDao);
    } catch (_) {}
  }

  Future<void> _writePrefs(PreferencesDao p) async {
    final w = _prefWriter;
    await w.setString('myCall', myCall);
    await w.setString('mySsid', mySsid);
    await w.setString('mySymbol', mySymbol);
    await w.setString('myComment', myComment);
    await w.setBool('beacon', beaconEnabled);
    await w.setBool('beaconAutoAsked', beaconAutoAsked);
    await w.setBool('dataNoticeAccepted', dataNoticeAccepted);
    await w.setBool('agentNoticeAccepted', agentNoticeAccepted);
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
    await w.setString('aprsStatusText', aprsStatusText);
    await w.setBool('beaconIncludeHr', beaconIncludeHr);
    await w.setBool('beaconBarDetailed', beaconBarDetailed);
    await w.setBool('trackLogOn', mapSettings.trackLogOn);
    await w.setBool('closeToTray', closeToTray);
    await w.setString('networkSymbol', networkSymbol);
    await w.setBool('extGpsStandby', extGpsStandby);
    await w.setBool('hrAlarmEnabled', hrAlarmEnabled);
    await w.setInt('hrAlarmHigh', hrAlarmHigh);
    await w.setInt('hrAlarmLow', hrAlarmLow);
    await w.setBool('crashDetectEnabled', crashDetectEnabled);
    await w.setString('crashSensitivity', crashSensitivity);
    await w.setString('emergencyTel', emergencyTel);
    await w.setBool('beaconIncludeSteps', beaconIncludeSteps);
    await w.setBool('beaconIncludeSats', beaconIncludeSats);
    await w.setBool('beaconIncludeDeskLoad', beaconIncludeDeskLoad);
    await messagingCoordinator.save(w);
    await subscriptionRepository.save(w);
    await w.setInt('beaconAmbiguity', beaconAmbiguity);
    await w.setString('notifStyle', notifStyle);
    await w.setString('notifLiveText', notifLiveText);
    await w.setBool('installMarkSent', installMarkSent);
    await w.setInt('stepsBaseline', _stepsBaseline);
    await w.setString('stepsDayKey', _stepsDayKey);
    await w.setInt('stepsCarry', _stepsCarry);
    await w.setInt('stepsToday', stepsToday);
    await w.setBool('beaconIncludeTripMileage', beaconIncludeTripMileage);
    await w.setBool('beaconIncludeTotalMileage', beaconIncludeTotalMileage);
    await w.setDouble('totalMileageKm', totalMileageKm);
    await w.setBool('beaconForceCoarse', beaconForceCoarse);
    await w.setInt('autoStartMode', autoStartMode);
    await w.setString('bleHrId', bleHrId);
    await w.setString('bleHrName', bleHrName);
    await w.setString('garminUrl', garminUrl);
    await w.setString('coordDatum', coordDatum);
    await w.setString('coordFormat', coordFormat);
    await w.setBool('mapCenterCoord', mapCenterCoord);
    await w.setBool('darkMode', appThemeRepository.darkMode);
    await w.setBool('weatherEnabled', weatherEnabled);
    await w.setBool('noticeBanner', noticeRepository.noticeBanner);
    await w.setString('locale', locale);
    await w.setString('themeColor', themeColor);
    await w.setDouble('uiScale', uiScale);
    await w.setString('settingsLayout', settingsLayout);
    await w.setString('uiMaterial', uiMaterial);
    await w.setString('uiLayout', uiLayout);
    await w.setBool('liteMode', liteMode);
    await w.setBool('lightMode', lightMode);
    await w.setStringList('featuresOff', featuresOff.toList()..sort());
    await w.setString('mapType', mapSettings.mapType);
    await w.setBool('tileCacheOn', mapSettings.tileCacheOn);
    await w.setBool('offlineOnly', mapSettings.offlineOnly);
    await updateService.save(w);
    final adif = adifExportRepository.adifOptions;
    await w.setString('adifMode', adif.mode ?? '');
    await w.setBool('adifSubMode', adif.subModeAprs);
    await w.setString('adifBand', adif.band ?? '');
    await w.setString('adifFreq', adif.freq ?? '');
    await w.setBool('adifStripSsid', adif.stripSsid);
    await w.setString('locationMode', locationMode);
    await w.setInt('gpsIntervalSec', gpsIntervalSec);
    await w.setBool('gpsAdaptive', gpsAdaptive);
    await w.setBool('autoPerfMode', autoPerfMode);
    await w.setString('clockModeJson',
        jsonEncode(clockModeRepository.clockMode.toJson()));
    await w.setBool('k10AutoFollow', k10AutoFollow);
    await w.setString('k10Mode', k10Mode);
    await w.setBool('k10AutoFeed', k10AutoFeed);
    await w.setInt('k10AutoIntervalSec', k10AutoIntervalSec);
    await w.setBool('powerSave', powerSaveRepository.powerSave);
    await w.setBool('powerSaveNotice', powerSaveRepository.powerSaveNotice);
    await w.setBool('lowBatteryAsk', lowBatteryAsk);
    await cloudSyncService.save(w);
    await w.setBool('useSimLocation', useSimLocation);
    await w.setDouble('filterLat', filterLat);
    await w.setDouble('filterLng', filterLng);
    await w.setInt('filterRadius', filterRadius);
    await w.setInt('heatLevel', heatLevel);
    await w.setBool('mapLabelsAlways', mapLabelsAlways);
    await w.setInt('mapRecentHours', mapRecentHours);
    await w.setInt('mapFollowMode', mapFollowMode);
    await stationCoordinator.save(w);
    await w.setInt('onlineWindowMin', onlineWindowMin);
    await w.setBool('filterFollow', filterFollow);
    await w.setStringList('guideSeen', guideRepository.seenIds);
    await w.setStringList('packetSearchHistory', packetSearchHistory);
    await w.setStringList('serverHistory', serverHistory);
    await w.setBool('labLandscape', labLandscape);
    await w.setBool('sensorAssist', sensorAssist);
    await w.setBool('oobeDone', oobeDone);
    await w.setString('server', aprs.server);
    await w.setInt('port', aprs.port);
    await w.setString('passcode', aprs.passcode);
    await w.setString('aprsAccount', aprs.account);
    await w.setString('aprsPassword', aprs.password);
    await w.setString('acnPasscode', acnPasscode);
    await w.setString('acnServer', acnServer);
    await w.setInt('acnPort', acnPort);
    await w.setInt('acnHttpPort', acnHttpPort);
    await w.setString('acnAccount', acnAccount);
    await w.setString('acnPassword', acnPassword);
    await w.setString('dataSource', dataSource == srcK10 ? _k10PreviousPos ?? srcAprsIs : dataSource);
    await w.setString('dataSourceMsg', dataSourceMsg == srcK10 ? _k10PreviousMsg ?? srcAprsIs : dataSourceMsg);
    await w.setStringList('posTxExtra', (dataSource == srcK10 ? _k10PreviousExtras ?? <String>[] : posTxExtra).where((s) => s != srcK10).toList());
    await w.setBool('advChannels', advChannels);
    await w.setStringList('enabledSources', enabledSources.where((s) => s != srcK10).toList());
    await w.setBool('acnOn', acnOn);
    await w.setBool('rigOn', rigOn);
    await w.setString('rigHost', rigHost);
    await w.setInt('rigPort', rigPort);
    await w.setBool('rigKeyTx', rigKeyTx);
    await w.setInt('rigTxFreqHz', rigTxFreqHz);
    await w.setString('rigTxMode', rigTxMode);
    await w.setBool('rigLocalOn', rigLocalOn);
    await w.setBool('rigReuseExisting', rigReuseExisting);
    await w.setInt('rigLocalModel', rigLocalModel);
    await w.setString('rigLocalDevice', rigLocalDevice);
    await w.setInt('rigLocalBaud', rigLocalBaud);
    await w.setString('rigLocalPttType', rigLocalPttType);
    await w.setInt('rigLocalPort', rigLocalPort);
    await w.setBool('onAirOn', onAirOn);
    await w.setString('onAirFreq', onAirFreq);
    await w.setString('onAirMode', onAirMode);
    await w.setString('onAirExtra', onAirExtra);
    await w.setBool('onAirLegacyCompat', onAirLegacyCompat);
    await w.setInt('onAirTtlMinutes', onAirTtlMinutes);
    await w.setInt('onAirMaxKm', onAirMaxKm);
    await satelliteSettings.write(satelliteCoordinator.settings);
    await w.setStringList('miniItems', miniItems);
    await w.setString('miniStyle', miniStyle);
    await w.setBool('igateEnabled', igateEnabled);
    await w.setBool('igateTwoWay', igateTwoWay);
    await w.setBool('igateAllowOwn', igateAllowOwn);
    if (myHasFix && myLat != null && myLng != null) {
      await w.setDouble('myLat', myLat!);
      await w.setDouble('myLng', myLng!);
    }
    await groupChatCoordinator.save(w);
    await strategyCoordinator.save(w);
    try {
      await ThemeController.instance.saveTo(w);
    } catch (_) {}
  }

  Future<KeyValueStore?> _openCoordinatorStore() async {
    try {
      await preferencesDao.ensureReady();
      return preferencesDao;
    } catch (_) {
      return null;
    }
  }

  void _onChatGroupsChanged() {
    if (!connected) return;
    final newFilter = filterString;
    if (_lastFilter != newFilter) {
      aprs.filter = newFilter;
      _log(LogLevel.info, '连接', '群组变更，更新过滤器: $newFilter');
      reconnect();
    }
  }

  void _recordHeard(String line, String call, String? source) {
    _heard.heard(call);
    final internetGate =
        Igate.internetThirdParty(line) || Igate.directInternet(line);
    if (internetGate) _internetHeard.heard(call);
    if (!internetGate &&
        Igate.rfHops(line) <= 1 &&
        source != null &&
        RfRelay.validCall(call.toUpperCase())) {
      (_rfHeard[source] ??= HeardList(ttl: const Duration(minutes: 30)))
          .heard(call);
    }
  }

  String? _handleIncomingMessage(
    String src,
    String body, {
    required bool rf,
    required String source,
  }) {
    final parsed = messagingCoordinator.parseIncomingMessage(src, body);
    if (parsed == null) return null;
    final info = parsed.$1;
    _log(LogLevel.info, '消息', '收到 $src：${_trunc(info)}');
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
        loc.showMessageNotification('群·$groupName', info);
      } else {
        loc.showMessageNotification(src, info);
      }
    }
    final ackId = parsed.$2;
    if (ackId != null &&
        rf &&
        const [srcTnc, srcAudio, srcK10].contains(source)) {
      bool enabled() => switch (source) {
            srcTnc => tnc.config.autoAck,
            srcAudio => audio.config.autoAck,
            _ => _k10AutoRfAck &&
                (_k10ForwardArmed || k10GlobalTxReady) &&
                k10.aprsSettings.lastSnapshot?.config
                        .value(K10AprsField.autoReply) ==
                    '0',
          };
      if (enabled() &&
          body.startsWith(':${myFullCall.padRight(9)}:') &&
          RfRelay.validCall(src) &&
          _ackIdRe.hasMatch(ackId)) {
        final ack = '$myFullCall>APALOC::${src.padRight(9)}:ack$ackId';
        final frame = Ax25.encodeTnc2(ack);
        if (frame != null) {
          _relayRf(frame, ack, source, enabled,
              ack: true, dedupe: const Duration(seconds: 15));
        }
      }
    } else if (ackId != null &&
        source != srcK10 &&
        msgLinkUp &&
        _autoAckEnabled) {
      final ack = '$myFullCall>$_destHeader::${src.padRight(9)}:ack$ackId';
      _sendRawMsg(ack);
      stationCoordinator.pushPacket(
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
    return info;
  }

  void _initDeviceDb() {
    final callback = () {
      if (_disposed) return;
      _bumpStationsVersion();
      _notify();
    };
    _prevDeviceReadyCallback = AprsDevice.instance.onReady;
    _deviceReadyCallback = callback;
    AprsDevice.instance.onReady = callback;
    unawaited(AprsDevice.instance.ensureLoaded());
  }

  final PreferencesDao preferencesDao;
  late final SatelliteSettingsRepository satelliteSettings;
  late final PrefWriteCache _prefWriter;
  late final SubscriptionRepository subscriptionRepository;

  AppState({
    PacketRepository? packetRepository,
    PreferencesDao? preferencesDao,
    SatelliteSettingsRepository? satelliteSettings,
  })  : _ownsPacketRepository = packetRepository == null,
        packetRepository =
            packetRepository ?? PacketRepositoryImpl(createPacketDao()),
        preferencesDao = preferencesDao ?? PreferencesDao() {
    this.satelliteSettings = satelliteSettings ??
        SatelliteSettingsRepository(this.preferencesDao);
    _prefWriter = PrefWriteCache(this.preferencesDao);
    subscriptionRepository =
        SubscriptionRepositoryImpl(host: _SubscriptionHostAdapter(this));
    _liveOwners++;
    appThemeRepository = AppThemeRepositoryImpl(
      material: () => this.uiMaterialValue,
      layout: () => this.uiLayoutValue,
      liteMode: () => this.liteMode,
      lightMode: () => this.lightMode,
      primary: () => this.themeColorValue,
      onPersist: persist,
      onNotify: _notify,
    );
    linkTestRepository = LinkTestRepositoryImpl(
      audio: audio,
      tnc: tnc,
      connected: () => this.connected,
      usingK10: () => this.usingK10,
      myFullCall: () => this.myFullCall,
      txPath: () => this.txPath,
      dataSource: () => this.dataSource,
      sendVia: _sendVia,
      onSent: _onLinkTestFrameSent,
    );
    adifExportRepository = AdifExportRepositoryImpl(
      messages: () => this.messages,
      chatGroups: () => this.chatGroups,
      stations: () => this.stations,
      onPersist: () {
        persist();
        _notify();
      },
    );
    clockModeRepository = ClockModeRepositoryImpl(
      packetsRx: () => this.packetsRx,
      stations: () => this.stations,
      myFullCall: () => this.myFullCall,
      myGrid: () => this.myGrid,
      igateActive: () => this.igateActive,
      onPersist: () {
        persist();
        _notify();
      },
    );
    powerSaveRepository = PowerSaveRepositoryImpl(
      onPersist: () {
        persist();
        _notify();
      },
      onPowerSaveChanged: _onPowerSaveChanged,
    );
    mapSettings = MapSettingsRepositoryImpl();
    mapSettings.addListener(_onMapSettingsChanged);
    noticeRepository = NoticeRepositoryImpl(
        onLog: (message) => _log(LogLevel.info, '公告', message));
    noticeRepository.addListener(_onNoticeRepositoryChanged);
    stationCoordinator = StationCoordinator(
      identity: this,
      position: this,
      events: _StationEventSinkAdapter(this),
      gate: _StationGatePortAdapter(this),
      acn: _AcnPortAdapter(this),
      packetRepository: packetRepository,
    );
    final transportPort = _TransportServiceAdapter(this);
    final stationDirectoryPort = _StationDirectoryAdapter(this);
    final storePort = _CoordinatorStoreAdapter(this);
    messagingCoordinator = MessagingCoordinator(
      identity: this,
      transport: transportPort,
      events: _MessagingEventSinkAdapter(this),
      host: _MessagingHostAdapter(this),
      stations: stationDirectoryPort,
      store: storePort,
    );
    groupChatCoordinator = GroupChatCoordinator(
      identity: this,
      transport: transportPort,
      messageTx: messagingCoordinator,
      events: _GroupChatEventSinkAdapter(this),
      strings: _GroupChatStringsAdapter(this),
      store: storePort,
    );
    strategyCoordinator = StrategyCoordinator(
      identity: this,
      transport: transportPort,
      messageTx: messagingCoordinator,
      groupChat: groupChatCoordinator,
      stationDirectory: stationDirectoryPort,
      events: _StrategyEventSinkAdapter(this),
      strings: _StrategyStringsAdapter(this),
      store: storePort,
    );
    messagingCoordinator.bindGroupChat(groupChatCoordinator);
    messagingCoordinator.bindStrategy(strategyCoordinator);
    updateService = UpdateService(
      onChanged: _notify,
      onPersist: persist,
      onLog: _log,
      locale: () => locale,
      appVersion: appVersion,
    );
    cloudSyncService = CloudSyncService(
      host: _CloudSyncHostAdapter(this),
      appVersion: appVersion,
    );
    satelliteCoordinator = SatelliteCoordinator(
      events: _SatelliteEventSinkAdapter(this),
      position: this,
      tleFetcher: const _TleFetcherAdapter(),
    );
    _initDeviceDb();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) unawaited(stationCoordinator.initPacketHistory());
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
    aprs.onLine = (l) => stationCoordinator.onAprsLine(l, rf: false, source: srcAprsIs);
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
    _prevBleHrOnChanged = bleHr.onChanged;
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
    _prevGarminOnPoint = garmin.onPoint;
    _prevGarminOnChanged = garmin.onChanged;
    garmin.onPoint = _onGarminPoint;
    garmin.onChanged = _onGarminChanged;
    _prevShareInOnShared = shareIn.onShared;
    shareIn.onShared = _onSharedIncoming;
    unawaited(shareIn.ensureInit());
    _startTimers();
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

  @override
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
    _notify();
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

  @override
  Future<void> shutdownForExit() async {
    final existing = _shutdownFuture;
    if (existing != null) {
      await existing;
      return;
    }
    if (_disposed) return;
    late final Future<void> future;
    future = _shutdownForExitBody();
    _shutdownFuture = future;
    try {
      await future;
    } finally {
      if (identical(_shutdownFuture, future)) _shutdownFuture = null;
    }
  }

  Future<void> _shutdownForExitBody() async {
    if (_disposed) return;
    _disposed = true;
    SatOverlayController.instance.detach(this);
    updateService.detach();
    cloudSyncService.detach();
    satelliteCoordinator.detach();
    stationCoordinator.detach();
    messagingCoordinator.detach();
    groupChatCoordinator.detach();
    strategyCoordinator.detach();
    _clearRfSession();
    _cancelTimers();
    _detachCallbacks();
    messagingCoordinator.clearMsgResendState();
    messagingCoordinator.clearPendingTx();
    k10.stopAutoBeacon();
    final persistFuture = persistNow();
    final stationsFuture = stationCoordinator.stationsDirty
        ? stationCoordinator.saveStationsNow()
        : null;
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
    await _disposeConnections();
    await _disposeSharedServices();
    if (_ownsPacketRepository) {
      try {
        await packetRepository.close();
      } catch (_) {}
    }
    await TrackLogStore.instance.flush();
    await persistFuture;
    if (stationsFuture != null) await stationsFuture;
    await Future.delayed(const Duration(milliseconds: 400));
  }

  bool _finalized = false;

  void _startTimers() {
    if (_disposed || _resetting) return;
    _simTimer?.cancel();
    _tickTimer?.cancel();
    _keepaliveTimer?.cancel();
    _simTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (devMode) _simTick();
    });
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      nmeaGps.heartbeat();
      _tickK10Beacon();
      messagingCoordinator.tickMsgResend(DateTime.now());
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
      stationCoordinator.checkStationAchievement();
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
      cloudSyncService.autoTick();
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
  }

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
    subscriptionRepository.detach();
    _persistTimer?.cancel();
    _persistTimer = null;
    _coalesceTimer?.cancel();
    _coalesceTimer = null;
    _coalescedNotifyAt = null;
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
    onLowBattery = null;
  }

  Future<void> _disposeConnections() async {
    tnc.dispose();
    box.dispose();
    pkwdwpl.dispose();
    k10.dispose();
    nmeaGps.dispose();
    await audio.dispose();
  }

  Future<void> _disposeSharedServices() async {
    if (_sharedReleased) return;
    _sharedReleased = true;
    if (_liveOwners > 0) _liveOwners--;
    final last = _liveOwners == 0;
    if (_deviceReadyCallback != null &&
        AprsDevice.instance.onReady == _deviceReadyCallback) {
      AprsDevice.instance.onReady = last ? null : _prevDeviceReadyCallback;
    }
    _deviceReadyCallback = null;
    _prevDeviceReadyCallback = null;
    if (bleHr.onChanged != null && bleHr.onChanged == _bleHrCallback) {
      bleHr.onChanged = last ? null : _prevBleHrOnChanged;
    }
    _bleHrCallback = null;
    _prevBleHrOnChanged = null;
    if (garmin.onPoint == _onGarminPoint) {
      garmin.onPoint = last ? null : _prevGarminOnPoint;
    }
    if (garmin.onChanged == _onGarminChanged) {
      garmin.onChanged = last ? null : _prevGarminOnChanged;
    }
    _prevGarminOnPoint = null;
    _prevGarminOnChanged = null;
    if (last && garmin.on) garmin.stop();
    if (shareIn.onShared == _onSharedIncoming) {
      shareIn.onShared = last ? null : _prevShareInOnShared;
    }
    _prevShareInOnShared = null;
    if (last && MotionService.instance.running) {
      unawaited(MotionService.instance.stop());
    }
    if (last) {
      await bleHr.dispose();
      await shareIn.dispose();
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
    final wasShutdown = _disposed;
    _disposed = true;
    SatOverlayController.instance.detach(this);
    tick.dispose();
    stationCoordinator.close();
    if (!wasShutdown) {
      updateService.detach();
      cloudSyncService.dispose();
      satelliteCoordinator.detach();
      stationCoordinator.detach();
      messagingCoordinator.detach();
      groupChatCoordinator.detach();
      strategyCoordinator.detach();
      if (_ownsPacketRepository) unawaited(packetRepository.close());
      _clearRfSession();
      _cancelTimers();
      _detachCallbacks();
      unawaited(persistNow());
      messagingCoordinator.clearMsgResendState();
      messagingCoordinator.clearPendingTx();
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
      unawaited(_disposeConnections());
      unawaited(_disposeSharedServices());
      if (stationCoordinator.stationsDirty) {
        unawaited(stationCoordinator.saveStationsNow());
      }
    } else {
      _cancelTimers();
      _detachCallbacks();
    }
    locationSignal.dispose();
    stationsSignal.dispose();
    linkSignal.dispose();
    subscriptionRepository.dispose();
    noticeRepository.removeListener(_onNoticeRepositoryChanged);
    noticeRepository.dispose();
    mapSettings.removeListener(_onMapSettingsChanged);
    mapSettings.dispose();
    powerSaveRepository.dispose();
    clockModeRepository.dispose();
    adifExportRepository.dispose();
    linkTestRepository.dispose();
    appThemeRepository.dispose();
    logStore.dispose();
    super.dispose();
  }

  int _reconnectAttempt = 0;

  void _scheduleReconnect() {
    if (_disposed || _resetting) return;
    _reconnectTimer?.cancel();
    final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
    _reconnectAttempt++;
    _reconnectTimer = Timer(Duration(seconds: backoff), () {
      if (_disposed || _userDisconnected) return;
      if (_allExpectedLinksUp) return;
      _connect(autoRetry: true);
    });
  }

  bool get _canRetryK10 => !_disposed && !_resetting && !_userDisconnected &&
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
    tnc.onLine = (l) => stationCoordinator.onAprsLine(l, rf: true, source: srcTnc);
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
    audio.onLine = (l) => stationCoordinator.onAprsLine(l, rf: true, source: srcAudio);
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
      stationCoordinator.onAprsLine(line, rf: true, source: srcK10);
    };
    k10.onTextLine = (line) {
      if (_disposed) return;
      stationCoordinator.onAprsLine(line, rf: false, source: srcK10);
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
    stationCoordinator.upsertStation(
      fix.callsign,
      p,
      raw: fix.raw,
      path: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      toCall: fix.format == WplFormat.nmea ? 'WPL' : 'PKWDWPL',
      via: srcPkwdwpl,
    );
    stationCoordinator.pushPacket(Packet(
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

  @override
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

  @override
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
        (l) => stationCoordinator.onAprsLine(l, rf: false, source: srcAcn, fromAcn: true);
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

  @override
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

  @override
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
      messagingCoordinator.flushPendingTx();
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
      messagingCoordinator.flushPendingTx();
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
      messagingCoordinator.flushPendingTx();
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

  late final LinkTestRepositoryImpl linkTestRepository;

  String? sendTestFrame() => linkTestRepository.sendTestFrame();

  void _onLinkTestFrameSent(String raw, String src) {
    _lastTx = DateTime.now();
    _log(LogLevel.info, '测试', '已发出测试帧：${_trunc(raw)}');
    stationCoordinator.pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: src,
      info: '链路测试',
    ));
    _notify();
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
    stationCoordinator.pushPacket(Packet(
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
    _notify();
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
  bool _resetting = false;
  int _persistGeneration = 0;
  Future<void>? _shutdownFuture;
  static int _liveOwners = 0;
  bool _sharedReleased = false;
  void Function()? _deviceReadyCallback;
  void Function()? _prevDeviceReadyCallback;
  void Function()? _prevBleHrOnChanged;
  void Function(GarminPoint)? _prevGarminOnPoint;
  void Function()? _prevGarminOnChanged;
  void Function(String)? _prevShareInOnShared;

  @override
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

  @override
  @override
  void notifyChanged() {
    _notify();
  }

  final DomainSignal locationSignal = DomainSignal();
  final DomainSignal stationsSignal = DomainSignal();
  final DomainSignal linkSignal = DomainSignal();

  DateTime? _coalescedNotifyAt;
  Timer? _coalesceTimer;

  void _notifyCoalesced() {
    if (_disposed) return;
    final now = DateTime.now();
    final last = _coalescedNotifyAt;
    if (last == null ||
        now.difference(last) >= const Duration(milliseconds: 100)) {
      _coalescedNotifyAt = now;
      _coalesceTimer?.cancel();
      _coalesceTimer = null;
      super.notifyListeners();
      return;
    }
    _coalesceTimer ??= Timer(const Duration(milliseconds: 100), () {
      _coalesceTimer = null;
      _coalescedNotifyAt = DateTime.now();
      if (!_disposed) super.notifyListeners();
    });
  }

  void _onStationsChanged() {
    stationsSignal.emit();
    _notifyCoalesced();
  }

  void _notify() {
    if (_disposed) return;
    super.notifyListeners();
  }

  bool _rxNotifyPending = false;
  Timer? _rxNotifyTimer;

  void _notifyRx() {
    if (_disposed || _resetting) return;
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
        if (!_disposed) {
          linkSignal.emit();
          super.notifyListeners();
        }
      },
    );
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
    locationSignal.emit();
    _notifyCoalesced();
    _updateNotification();
    unawaited(_refreshBattery());
  }

  @override
  String get beaconAttachedDetail {
    final l = l10n;
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      return l.beaconAttachedHr('$myHr bpm');
    }
    return l.beaconAttachedNone;
  }

  @override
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
    stationCoordinator.pushPacket(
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

  void _handleServerLine(
    String line, {
    required bool rf,
    required String source,
  }) {
    final lm = _isLogRespRe.firstMatch(line);
    if (lm != null) {
      final status = lm.group(2)!.toLowerCase();
      if (!rf && source == srcAprsIs) {
        _igateIsVerified = status == 'verified' &&
            lm.group(1)!.toUpperCase() == myFullCall.toUpperCase();
      }
      if (status == 'unverified') {
        passcodeInvalid = true;
        _log(LogLevel.warn, '连接',
            '登录未验证：passcode 或账号口令可能不对（unverified）');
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

  @override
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


  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  late final ClockModeRepositoryImpl clockModeRepository;

  final PacketRepository packetRepository;
  final bool _ownsPacketRepository;

  Timer? _persistTimer;

  List<SubRule> get subscriptions => subscriptionRepository.subscriptions;

  List<SubHit> get subHits => subscriptionRepository.subHits;

  int get subUnread => subscriptionRepository.subUnread;

  bool get subsNotify => subscriptionRepository.subsNotify;

  int get subHitCount => subscriptionRepository.subHitCount;

  void setSubsNotify(bool v) => subscriptionRepository.setSubsNotify(v);

  @override
  bool isSubscribedStation(String call) =>
      subscriptionRepository.isSubscribedStation(call);

  bool addSubscription(
    SubKind kind,
    String value, {
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) =>
      subscriptionRepository.addSubscription(
        kind,
        value,
        asSource: asSource,
        asPath: asPath,
        packet: packet,
      );

  bool updateSubscription(
    String id, {
    SubKind? kind,
    String? value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) =>
      subscriptionRepository.updateSubscription(
        id,
        kind: kind,
        value: value,
        asSource: asSource,
        asPath: asPath,
        packet: packet,
      );

  void removeSubscription(String id) =>
      subscriptionRepository.removeSubscription(id);

  void setSubscriptionEnabled(String id, bool on) =>
      subscriptionRepository.setSubscriptionEnabled(id, on);

  @override
  bool toggleStationSubscription(String call) =>
      subscriptionRepository.toggleStationSubscription(call);

  void clearSubHits() => subscriptionRepository.clearSubHits();

  void markSubscriptionsRead() => subscriptionRepository.markSubscriptionsRead();

  void _noteSubscriptions(Packet p) => subscriptionRepository.notePacket(p);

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

  Future<void> flushForBackup() async {
    await persistNow();
    await messagingCoordinator.saveMessagesNow();
    await stationCoordinator.saveStationsNow();
    await groupChatCoordinator.saveGroupsNow();
  }

  Future<void> reloadFromPrefs() async {
    messagingCoordinator.clearLoadedContent();
    groupChatCoordinator.clearLoadedContent();
    stations.clear();
    stationCoordinator.clearTelemetry();
    await _loadPrefs();
    messagingCoordinator.recalcUnread();
    _bumpStationsVersion();
    _notify();
  }

  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) => MessagingCoordinator.partnersOf(messages, groups, stations);

  void clearMessages() => messagingCoordinator.clearMessages();

  void deleteConversation(String call) =>
      messagingCoordinator.deleteConversation(call);

  void clearGroupConversation(String groupId) =>
      messagingCoordinator.clearGroupConversation(groupId);

  void deleteConversations(
    Iterable<String> calls,
    Iterable<String> groupIds,
  ) => messagingCoordinator.deleteConversations(calls, groupIds);

  static String normCall(String call) => MessagingCoordinator.normCall(call);

  static String convKeyOfMsg(AprsMsg m) =>
      MessagingCoordinator.convKeyOfMsg(m);

  void setActiveConversation({String? call, String? groupId}) =>
      messagingCoordinator.setActiveConversation(call: call, groupId: groupId);

  int conversationUnread(String call) =>
      messagingCoordinator.conversationUnread(call);

  void markConversationRead(String call) =>
      messagingCoordinator.markConversationRead(call);

  int groupUnreadCount(String groupId) =>
      messagingCoordinator.groupUnreadCount(groupId);

  void markGroupRead(String groupId) =>
      messagingCoordinator.markGroupRead(groupId);

  @visibleForTesting
  void recalcUnreadForTest() => messagingCoordinator.recalcUnreadForTest();

  void clearUnread() => messagingCoordinator.clearUnread();

  @override
  void removeContact(String call) => messagingCoordinator.removeContact(call);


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

  bool sendSsidCommand(String call, SsidCmd cmd) =>
      messagingCoordinator.sendSsidCommand(call, cmd);

  void applySsidCommand(SsidCmd cmd) =>
      messagingCoordinator.applySsidCommand(cmd);

  bool get acceptOtherSsidMsgs => messagingCoordinator.acceptOtherSsidMsgs;
  set acceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.acceptOtherSsidMsgs = v;

  void setAcceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.setAcceptOtherSsidMsgs(v);

  String? get msgSendAs => messagingCoordinator.msgSendAs;
  set msgSendAs(String? v) => messagingCoordinator.msgSendAs = v;

  void setMsgSendAs(String? call) => messagingCoordinator.setMsgSendAs(call);

  String get msgSendCall => messagingCoordinator.msgSendCall;

  bool get msgResend => messagingCoordinator.msgResend;
  set msgResend(bool v) => messagingCoordinator.msgResend = v;

  static const msgResendGapChoices = MessagingCoordinator.msgResendGapChoices;

  int get msgResendGapSec => messagingCoordinator.msgResendGapSec;
  set msgResendGapSec(int v) => messagingCoordinator.msgResendGapSec = v;

  static const msgResendTimesChoices = MessagingCoordinator.msgResendTimesChoices;

  int get msgResendTimes => messagingCoordinator.msgResendTimes;
  set msgResendTimes(int v) => messagingCoordinator.msgResendTimes = v;

  void setMsgResend(bool v) => messagingCoordinator.setMsgResend(v);

  void setMsgResendGap(int sec) => messagingCoordinator.setMsgResendGap(sec);

  void setMsgResendTimes(int n) => messagingCoordinator.setMsgResendTimes(n);

  MsgResend? msgResendOf(String? id) => messagingCoordinator.msgResendOf(id);

  int? msgResendInSec(String? id) =>
      messagingCoordinator.msgResendInSec(id);

  bool msgResendCounting(AprsMsg m) =>
      messagingCoordinator.msgResendCounting(m);

  bool cancelMsgResend(AprsMsg m) =>
      messagingCoordinator.cancelMsgResend(m);

  bool msgResendCancelled(AprsMsg m) =>
      messagingCoordinator.msgResendCancelled(m);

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

  bool msgResendGaveUp(AprsMsg m) =>
      messagingCoordinator.msgResendGaveUp(m);

  bool resendMessage(AprsMsg m) => messagingCoordinator.resendMessage(m);

  @visibleForTesting
  void debugTickMsgResend(DateTime now) =>
      messagingCoordinator.tickMsgResend(now);

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      messagingCoordinator.sendMessage(to, text,
          sentAs: sentAs, fromCall: fromCall);

  @override
  bool sendLocation(String to, double lat, double lng, {String? asStation}) =>
      messagingCoordinator.sendLocation(to, lat, lng, asStation: asStation);

  int sendGroupMessage(String groupCall, String text, {String? groupId}) =>
      groupChatCoordinator.sendGroupMessage(
        groupCall,
        text,
        groupId: groupId,
      );

  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) =>
      groupChatCoordinator.createGroup(
        name,
        members,
        groupCall: groupCall,
        owner: owner,
      );

  void sendInvite(String groupCall, String memberCall, String groupName) =>
      groupChatCoordinator.sendInvite(groupCall, memberCall, groupName);

  void sendJoinConfirm(String ownerCall, String groupCall) =>
      groupChatCoordinator.sendJoinConfirm(ownerCall, groupCall);

  void sendLeave(String ownerCall, String groupCall) =>
      groupChatCoordinator.sendLeave(ownerCall, groupCall);

  void updateGroup(
    String groupId, {
    String? name,
    Set<String>? members,
    Set<String>? remove,
  }) =>
      groupChatCoordinator.updateGroup(
        groupId,
        name: name,
        members: members,
        remove: remove,
      );

  ChatGroup? findGroup(String query) => groupChatCoordinator.findGroup(query);

  String? setMyGroupMembership(String groupId, bool joined) =>
      groupChatCoordinator.setMyGroupMembership(groupId, joined);

  void deleteGroup(String groupId) =>
      groupChatCoordinator.deleteGroup(groupId);

  String _lastFilter = '';

  void saveGroupNow() => groupChatCoordinator.saveGroupNow();


  List<StrategyItem> strategyOf(String groupCall) =>
      strategyCoordinator.strategyOf(groupCall);

  List<StrategyItem> get allStrategy => strategyCoordinator.allStrategy;

  List<Station> strategyTeammates(ChatGroup g) =>
      strategyCoordinator.strategyTeammates(g);

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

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
  }) =>
      strategyCoordinator.putStrategy(
        groupCall,
        kind,
        lat: lat,
        lng: lng,
        id: id,
        radiusM: radiusM,
        path: path,
        label: label,
        colorIndex: colorIndex,
      );

  void deleteStrategy(String groupCall, String id) =>
      strategyCoordinator.deleteStrategy(groupCall, id);

  void requestStrategySnapshot(String groupCall) =>
      strategyCoordinator.requestStrategySnapshot(groupCall);

  void clearStrategy(String groupCall) =>
      strategyCoordinator.clearStrategy(groupCall);

  int retryStrategy(String groupCall, {bool all = false}) =>
      strategyCoordinator.retryStrategy(groupCall, all: all);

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
      final hdr = StationCoordinator.unwrapThirdParty(
          StationCoordinator.splitTnc2Header(raw));
      if (hdr.src.isEmpty) {
        stationCoordinator.pushPacket(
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
          stationCoordinator.upsertStation(src, p, raw: raw, toCall: toCall);
          stationCoordinator.pushPacket(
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
      final type = StationCoordinator.packetType(body);
      var info = body;
      if (body.startsWith(':')) {
        final parsed = messagingCoordinator.parseIncomingMessage(src, body);
        if (parsed != null) info = parsed.$1;
      }
      if (hdr.relay.isNotEmpty) info = '$info  ·  [转递 ${hdr.relay}]';
      stationCoordinator.pushPacket(
        Packet(raw.trim(), src, 'APRS', type, DateTime.now(),
            source: 'local', info: info),
      );
      _notify();
      return '已加入数据包（$src · $type）';
    } catch (e) {
      return '解析异常：$e';
    }
  }

  void clearAllData() {
    stations.clear();
    myTrack.clear();
    beaconMarks.clear();
    _resetSelfFix();
    _bumpStationsVersion();
    messagingCoordinator.clearAllData();
    groupChatCoordinator.reset();
    logStore.clear();
    packets.clear();
    stationCoordinator.clearTelemetry();
    packetsTx = 0;
    packetsRx = 0;
    acnRx = 0;
    stationCoordinator.saveStations();
    messagingCoordinator.saveMessages();
    groupChatCoordinator.saveChatGroups();
    logStore.clearLogs();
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

  @override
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

  @override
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

  @override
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

  @override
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

class _StationEventSinkAdapter implements StationEventSink {
  _StationEventSinkAdapter(this._state);

  final AppState _state;

  @override
  void onChanged() => _state._onStationsChanged();

  @override
  void onPersist() => _state.persist();

  @override
  void onLog(LogLevel level, String source, String message) =>
      _state._log(level, source, message);

  @override
  void onNotifyRx() => _state._notifyRx();

  @override
  void noteSubscriptions(Packet packet) => _state._noteSubscriptions(packet);

  @override
  void bumpAchievement(String key) {
    AchievementCenter.instance.bump(key);
  }

  @override
  void onStationAchievement(int count) {
    AchievementCenter.instance.reach('flowerWorld', count);
  }

  @override
  void onRefreshFilter() => _state._refreshFilter();

  @override
  void trimMyTrack(int max) {
    if (_state.myTrack.length > max) {
      _state.myTrack.removeRange(0, _state.myTrack.length - max);
    }
  }

  @override
  void saveIgnoredStations(List<String> stations) {
    unawaited(_state.preferencesDao
        .setStringList('ignoredStations', stations)
        .catchError((_) {}));
  }

  @override
  Future<KeyValueStore?> openStore() => _state._openCoordinatorStore();

  @override
  Future<List<Station>> decodeStations(String json) =>
      compute(StationCoordinator.parseSavedStations, json);

  @override
  bool get isDisposed => _state._disposed;

  @override
  void onHeardObserved(String line, String call, String? source) =>
      _state._recordHeard(line, call, source);

  @override
  Set<String> activeHeard() => _state._heard.active();
}

class _StationGatePortAdapter implements StationGatePort {
  _StationGatePortAdapter(this._state);

  final AppState _state;

  @override
  void gateRfToIs(String line, {required String source}) {
    _state._gateRfToIs(line, source: source);
  }

  @override
  void observeInternetForGate(String line) {
    if (_state._igateIsVerified && !_state.passcodeInvalid) {
      _state._observeInternetForGate(line);
    }
  }

  @override
  void gateIsToRf(String line) => _state._gateIsToRf(line);

  @override
  void handleServerLine(
    String line, {
    required bool rf,
    required String source,
  }) =>
      _state._handleServerLine(line, rf: rf, source: source);

  @override
  void observeRf(
    String line,
    String normalized, {
    required bool rf,
    required String source,
  }) =>
      _state._observeRf(line, normalized, rf: rf, source: source);

  @override
  String? handleIncomingMessage(
    String src,
    String body, {
    required bool rf,
    required String source,
  }) =>
      _state._handleIncomingMessage(src, body, rf: rf, source: source);
}

class _AcnPortAdapter implements AcnPort {
  _AcnPortAdapter(this._state);

  final AppState _state;

  @override
  Future<List<AcnStation>> fetchAcnStations({
    required String account,
    required String password,
  }) =>
      _state.acn.stations(account: account, password: password);

  @override
  String get acnServer => _state.acnServer;

  @override
  String get acnAccount => _state.acnAccount;

  @override
  String get acnPassword => _state.acnPassword;

  @override
  String acnErrorText(Object error) => _state._acnError(error);

  @override
  void noteAcnServerLine(String line) => _state._noteAcnServerLine(line);

  @override
  void bumpAcnRx() {
    _state.acnRx++;
  }

  @override
  void resetAcnRx() {
    _state.acnRx = 0;
  }
}

class _TransportServiceAdapter implements TransportService {
  _TransportServiceAdapter(this._state);

  final AppState _state;

  @override
  String get dataSourceMsg => _state.dataSourceMsg;

  @override
  String get txPathMsg => _state.txPathMsg;

  @override
  bool get msgLinkUp => _state.msgLinkUp;

  @override
  bool get usingRfMsg => _state.usingRfMsg;

  @override
  int get k10MessageByteLimit => _state.k10MessageByteLimit;

  @override
  int get tncMaxMsgLen => AppState.tncMaxMsgLen;

  @override
  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) =>
      _state._sendRawMsg(raw, onK10Result: onK10Result);

  @override
  void markTx() {
    _state._lastTx = DateTime.now();
  }

  @override
  void bumpPacketsTx() {
    _state.packetsTx++;
  }

  @override
  void pushPacket(Packet packet) =>
      _state.stationCoordinator.pushPacket(packet);

  @override
  void bumpAchievement(String key) {
    AchievementCenter.instance.bump(key);
  }
}

class _MessagingEventSinkAdapter implements MessagingEventSink {
  _MessagingEventSinkAdapter(this._state);

  final AppState _state;

  @override
  void onChanged() => _state._notify();

  @override
  void onPersist() => _state.persist();

  @override
  void onLog(LogLevel level, String source, String message) =>
      _state._log(level, source, message);

  @override
  void emitNewMessage(String src, String text, String? groupId) =>
      _state._emitNewMessage(src, text, groupId);
}

class _CloudSyncHostAdapter implements CloudSyncHost {
  _CloudSyncHostAdapter(this._state);

  final AppState _state;

  @override
  bool get cloudSyncOn => _state.cloudSyncOn;

  @override
  String get server => _state.acnServer;

  @override
  int get httpPort => _state.acnHttpPort;

  @override
  String get myBaseCall => _state.myBaseCall;

  @override
  String get myFullCall => _state.myFullCall;

  @override
  List<AprsMsg> get messages => _state.messagingCoordinator.messages;

  @override
  Future<void> saveMessages() => _state.messagingCoordinator.saveMessagesNow();

  @override
  void onPersist() => _state.persist();

  @override
  void onNotify() => _state._notify();
}

class _MessagingHostAdapter implements MessagingHost {
  _MessagingHostAdapter(this._state);

  final AppState _state;

  @override
  bool get acnConnected => _state.acnOn && _state.acnConnected;

  @override
  bool get canSaveMessages => !_state._disposed && !_state._resetting;

  @override
  String get msgLocation => _state.l10n.msgLocation;

  @override
  bool isValidCallsign(String call) => AppState.isValidCallsign(call);

  @override
  void onSsidActivate() {
    unawaited(_state.ensureLocationRunning());
    _state.sendBeacon();
  }

  @override
  void onSsidBeacon() => _state.sendBeacon();

  @override
  void onSsidStop() {
    _state.setBeaconEnabled(false);
  }
}

class _StationDirectoryAdapter implements StationDirectory {
  _StationDirectoryAdapter(this._state);

  final AppState _state;

  @override
  List<Station> get stations => _state.stations;

  @override
  void bumpStationsVersion() => _state._bumpStationsVersion();

  @override
  void saveStations() => _state.stationCoordinator.saveStations();
}

class _CoordinatorStoreAdapter implements CoordinatorStore {
  _CoordinatorStoreAdapter(this._state);

  final AppState _state;

  @override
  Future<KeyValueStore?> openStore() => _state._openCoordinatorStore();
}

class _GroupChatEventSinkAdapter implements GroupChatEventSink {
  _GroupChatEventSinkAdapter(this._state);

  final AppState _state;

  @override
  void onChanged() => _state._notify();

  @override
  void onLog(LogLevel level, String source, String message) =>
      _state._log(level, source, message);

  @override
  void onGroupsChanged() => _state._onChatGroupsChanged();

  @override
  void showGroupNotification(String title, String body) {
    _state.loc.showGroupNotification(title, body);
  }

  @override
  void onInviteReceived(String from, String groupCall, String groupName) {
    _state.onInviteReceived?.call(from, groupCall, groupName);
  }

  @override
  void onGroupEvent(String groupCall, String event) {
    _state.onGroupEvent?.call(groupCall, event);
  }
}

class _GroupChatStringsAdapter implements GroupChatStrings {
  _GroupChatStringsAdapter(this._state);

  final AppState _state;

  @override
  String get grpInviteTitle => _state.l10n.grpInviteTitle;

  @override
  String grpInviteBody(String from, String name) =>
      _state.l10n.grpInviteBody(from, name);

  @override
  String grpSysJoined(String who) => _state.l10n.grpSysJoined(who);

  @override
  String grpSysLeft(String who) => _state.l10n.grpSysLeft(who);
}

class _StrategyEventSinkAdapter implements StrategyEventSink {
  _StrategyEventSinkAdapter(this._state);

  final AppState _state;

  @override
  void onChanged() => _state._notify();

  @override
  void onLog(LogLevel level, String source, String message) =>
      _state._log(level, source, message);
}

class _StrategyStringsAdapter implements StrategyStrings {
  _StrategyStringsAdapter(this._state);

  final AppState _state;

  @override
  String strategyKindLabel(StrategyKind kind) => switch (kind) {
        StrategyKind.point => _state.l10n.strategyAddPoint,
        StrategyKind.line => _state.l10n.strategyAddLine,
        StrategyKind.circle => _state.l10n.strategyAddCircle,
        StrategyKind.rally => _state.l10n.strategyAddRally,
      };

  @override
  String strategyClearedMsg(String owner) =>
      _state.l10n.strategyClearedMsg(owner);

  @override
  String strategyDeletedItem(String owner, String kind) =>
      _state.l10n.strategyDeletedItem(owner, kind);

  @override
  String strategyUpdatedItem(String owner, String kind) =>
      _state.l10n.strategyUpdatedItem(owner, kind);

  @override
  String strategySharedItem(String owner, String kind) =>
      _state.l10n.strategySharedItem(owner, kind);
}

class _SatelliteEventSinkAdapter implements SatelliteEventSink {
  _SatelliteEventSinkAdapter(this._state);

  final AppState _state;

  @override
  void onChanged() => _state._notify();

  @override
  void onPersist() => _state.persist();

  @override
  void onPublishOnAir() {
    _state._publishOnAirNow();
  }

  @override
  void onApplySavedTheme() => _state.applySavedTheme();

  @override
  void onUpdateNotification() => _state._updateNotification();

  @override
  void onEnterSatelliteMode() => _state.enterSatelliteMode();
}

class _TleFetcherAdapter implements TleFetcher {
  const _TleFetcherAdapter();

  @override
  Future<String> fetchTle(Uri uri, Duration timeout) =>
      httpSend('GET', uri, timeout: timeout);
}

class _SubscriptionHostAdapter implements SubscriptionHost {
  _SubscriptionHostAdapter(this._state);

  final AppState _state;

  @override
  String get myFullCall => _state.myFullCall;

  @override
  bool get disposed => _state._disposed;

  @override
  bool get resetting => _state._resetting;

  @override
  void persist() => _state.persist();

  @override
  void notifyChanged() => _state._notify();

  @override
  void notifyRx() => _state._notifyRx();

  @override
  Future<void> showSubscriptionNotification(
          String title, String text, String id) =>
      _state.loc.showSubscriptionNotification(title, text, id);

  @override
  String notifyMore(String count) => _state.l10n.subsNotifyMore(count);

  @override
  String notifyTitle(String value) => _state.l10n.subsNotifyTitle(value);
}
