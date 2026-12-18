import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'adapters/acn_port_adapter.dart';
import 'adapters/app_callbacks.dart';
import 'adapters/cloud_sync_host_adapter.dart';
import 'adapters/coordinator_store_adapter.dart';
import 'adapters/group_chat_event_sink_adapter.dart';
import 'adapters/group_chat_strings_adapter.dart';
import 'adapters/messaging_event_sink_adapter.dart';
import 'adapters/messaging_host_adapter.dart';
import 'adapters/notification_sink_adapter.dart';
import 'adapters/satellite_event_sink_adapter.dart';
import 'adapters/station_directory_adapter.dart';
import 'adapters/station_event_sink_adapter.dart';
import 'adapters/strategy_event_sink_adapter.dart';
import 'adapters/strategy_strings_adapter.dart';
import 'adapters/subscription_host_adapter.dart';
import 'adapters/tle_fetcher_adapter.dart';
import 'app_runtime.dart';

import '../model/app_info.dart';
import '../model/station.dart';
import '../model/station_filter.dart';
import '../model/track_point.dart';
import '../model/aprs_message.dart';
import '../model/chat_group.dart';
import '../model/packet.dart';
import '../model/log_entry.dart';
import '../utils/geo.dart';
import '../utils/ssid.dart' as ssid_util;



import '../model/install_mark.dart';

import '../utils/coord_format.dart';

import '../utils/features.dart';
import '../domain/simulation/mock_data.dart';



import '../data/sources/device_registry.dart';
import '../data/repositories/guide_repository_impl.dart';
import '../data/repositories/notice_repository_impl.dart';
import '../data/repositories/map_settings_repository_impl.dart';
import '../data/repositories/power_save_repository_impl.dart';
import '../data/repositories/clock_mode_repository_impl.dart';
import '../data/repositories/adif_export_repository_impl.dart';
import '../data/repositories/gate_repository_impl.dart';
import '../data/repositories/identity_repository_impl.dart';
import '../data/repositories/link_test_repository_impl.dart';
import '../data/contracts/persistable_section.dart';
import '../data/repositories/preferences_coordinator.dart';
import '../domain/system/app_lifecycle_service.dart';
import '../domain/system/maintenance_service.dart';
import '../data/repositories/ui_settings_repository_impl.dart';
import '../domain/agent/agent_tool_context.dart';
import '../domain/beacon/beacon_coordinator.dart';
import '../domain/device/box_telemetry_coordinator.dart';
import '../domain/health/health_and_safety_coordinator.dart';
import '../domain/radio/link_events.dart';
import '../domain/radio/link_orchestrator.dart';
import '../domain/radio/rf_relay_and_igate_coordinator.dart';
import '../domain/radio/rig_controller_impl.dart';
import '../domain/system/foreground_notification_coordinator.dart';
import '../domain/system/tick_service.dart';
import '../domain/services/clock.dart';
import '../domain/radio/link_maintenance_timers.dart';
import '../data/platform/desktop_metrics_monitor.dart';
import '../domain/services/l10n_service.dart';
import '../utils/pos_quality.dart';

import '../model/ssid_remote.dart';



import '../l10n/app_localizations.dart';
import '../data/radio/aprs/aprs_link.dart';
import '../data/network/http_send.dart';
import '../data/radio/rig/rig_daemon.dart';
import '../data/radio/rig/rig_link.dart';
import '../data/radio/tnc/tnc_link.dart';

import '../data/devices/audio_link.dart';
import '../model/device/audio_config.dart';
import '../data/devices/box_link.dart';
import '../model/device/box_config.dart';
import '../model/clock_mode_config.dart';
import '../utils/gps_adaptive.dart';
import '../data/sources/packet_dao_factory.dart';
import '../data/sources/credential_store.dart';
import '../data/sources/flutter_secure_key_value_store.dart';
import '../data/sources/preferences_dao.dart';
import '../data/contracts/key_value_store.dart';
import '../data/contracts/secure_key_value_store.dart';
import '../data/contracts/packet_repository.dart';
import '../data/repositories/packet_repository_impl.dart';
import '../data/repositories/satellite_settings_repository.dart';
import '../data/sources/pref_write_cache.dart';
import '../domain/navigation/ui_intent_controller.dart';
import '../domain/notifications/domain_signal.dart';
import '../domain/system/update_service.dart';
import '../domain/system/cloud_sync_service.dart';
import '../domain/satellite/satellite_coordinator.dart';
import '../domain/station/station_coordinator.dart';
import '../domain/device/device_sources.dart';
import '../domain/repositories/adif_export_repository.dart';
import '../domain/repositories/app_lifecycle_repository.dart';
import '../domain/repositories/app_theme_repository.dart';
import '../domain/repositories/device_control_repository.dart';
import '../domain/repositories/device_links_repository.dart';
import '../domain/repositories/device_status_repository.dart';
import '../domain/repositories/gate_repository.dart';
import '../domain/repositories/guide_repository.dart';
import '../domain/repositories/health_repository.dart';
import '../domain/repositories/identity_repository.dart';
import '../domain/radio/link_error_text.dart';
export '../domain/radio/link_error_text.dart' show linkErrorText;
import '../domain/repositories/k10_repository.dart';
import '../domain/repositories/k10_usage_repository.dart';
import '../domain/repositories/k10_device_repository.dart';
import '../domain/repositories/clock_mode_repository.dart';
import '../domain/repositories/box_device_repository.dart';
import '../domain/repositories/ic705_device_repository.dart';
import '../domain/repositories/tnc_device_repository.dart';
import '../domain/repositories/audio_device_repository.dart';
import '../domain/repositories/k10_aprs_settings_repository.dart';
import '../domain/repositories/location_picker_repository.dart';
import '../domain/repositories/widget_sync_repository.dart';
import '../domain/repositories/acn_repository.dart';
import '../domain/repositories/aprs_is_repository.dart';
import '../domain/radio/input_history.dart';
import '../domain/radio/rf_to_call.dart';
import '../domain/device/k10_work_mode.dart';
import '../domain/device/k10_rf_blocker.dart';
import '../domain/repositories/k10_tx_repository.dart';
import '../domain/repositories/hr_alarm_repository.dart';
import '../ui/theme/app_theme_repository_impl.dart';
import '../domain/repositories/sport_rank_repository.dart';
import '../domain/health/steps_status.dart';
import '../domain/beacon/beacon_phase.dart';
import '../domain/beacon/smart_beacon_tier.dart';
import '../domain/repositories/beacon_repository.dart';
import '../domain/repositories/ui_settings_repository.dart';
import '../domain/repositories/maintenance_repository.dart';
import '../domain/repositories/link_source_repository.dart';
import '../domain/repositories/rig_repository.dart';
import '../domain/repositories/rf_relay_repository.dart';
import '../domain/repositories/igate_repository.dart';
import '../domain/repositories/on_air_repository.dart';
import '../domain/repositories/system_ui_repository.dart';
import '../domain/repositories/oobe_repository.dart';
import '../domain/repositories/packet_tx_repository.dart';
import '../domain/repositories/ticker_repository.dart';
import '../domain/repositories/power_save_repository.dart';
import '../domain/radio/tnc/conn_phase.dart';
import '../domain/settings/app_mode.dart';
import '../domain/settings/mini_overlay_catalog.dart';
import '../domain/repositories/feature_settings_repository.dart';
import '../domain/repositories/link_test_repository.dart';
import '../domain/repositories/track_group_repository.dart';
import '../domain/repositories/log_repository.dart';
import '../domain/repositories/notice_repository.dart';
import '../domain/repositories/map_settings_repository.dart';
import '../domain/repositories/position_repository.dart';
import '../domain/repositories/location_repository.dart';
import '../domain/position/location_host.dart';
import '../domain/position/position_source_now.dart';
import '../data/repositories/location_repository_impl.dart';
import '../domain/repositories/subscription_repository.dart';

export '../domain/device/k10_work_mode.dart';
export '../domain/device/k10_rf_blocker.dart';
export '../domain/radio/tnc/conn_phase.dart';
export '../domain/radio/input_history.dart';
export '../domain/health/steps_status.dart';
export '../domain/beacon/beacon_phase.dart';
export '../domain/position/position_source_now.dart';
export '../domain/settings/app_mode.dart';
import '../data/repositories/subscription_repository_impl.dart';
import '../domain/services/acn_port.dart';
import '../domain/services/coordinator_store.dart';
import '../domain/services/group_chat_event_sink.dart';
import '../domain/services/group_chat_strings.dart';
import '../domain/services/messaging_event_sink.dart';
import '../domain/services/messaging_host.dart';
import '../domain/services/cloud_sync_host.dart';
import '../domain/services/satellite_event_sink.dart';
import '../domain/services/station_directory.dart';
import '../domain/services/station_event_sink.dart';
import '../domain/services/station_gate_port.dart';
import '../domain/services/strategy_event_sink.dart';
import '../domain/services/strategy_strings.dart';
import '../domain/services/subscription_host.dart';
import '../domain/services/tle_fetcher.dart';
import '../domain/services/transport_service.dart';
import '../domain/system/log_store.dart';
import '../domain/messaging/messaging_coordinator.dart';
import '../domain/messaging/group_chat_coordinator.dart';
import '../domain/messaging/strategy_coordinator.dart';
export '../domain/messaging/messaging_coordinator.dart' show MsgResend;
import '../utils/perf_guard.dart';
import '../data/devices/k10/k10_link.dart';
import '../model/device/k10_config.dart';
import '../data/devices/k10/k10_aprs_cps.dart';
import '../model/device/k10_aprs_config.dart';
import '../data/devices/k10/k10_aprs_tx.dart';


import '../data/devices/pkwdwpl_link.dart';
import '../model/device/pkwdwpl_config.dart';

import '../data/devices/nmea_gps_link.dart';
import '../model/device/nmea_gps_config.dart';





import '../model/terms_version.dart';
import '../data/devices/tnc_link.dart';
import '../model/device/tnc_config.dart';


import '../data/sources/honor_store.dart';

import '../ui/theme/theme.dart';
import '../ui/theme/theme_backdrop.dart';
import '../domain/theme/theme_controller.dart';









import '../data/sources/achievements_store.dart';
import '../model/adif.dart';
import '../data/sources/agent_service.dart';
import '../data/sources/agent_allow_store.dart';
import '../model/parsed_position.dart';
import '../domain/radio/aprs_position_parser.dart';
import '../model/aprs_telemetry.dart';
import '../model/acn.dart';
import '../data/network/aprsnetcn_client.dart';
import '../model/blacklist.dart';
import '../data/sources/blacklist_store.dart';
import '../data/platform/ble_hr_service.dart';
import '../data/network/cloud_sync_api.dart';
import '../model/consent.dart';
import '../data/sources/consent_store.dart';
import '../data/platform/link_diag.dart';
import '../model/garmin.dart';
import '../data/network/garmin_track_service.dart';
import '../domain/radio/igate_controller.dart';
import '../domain/radio/kiss_codec.dart';
import '../data/sources/min_version_store.dart';
import '../model/motion_sample.dart';
import '../data/platform/motion_service.dart';
import '../model/nmea_fix.dart';
import '../data/sources/offline_map_store.dart';
import '../model/onair.dart';
import '../domain/radio/rf_relay_controller.dart';
import '../model/satellite.dart';
import '../utils/aprs_format.dart';
import '../data/platform/location_service.dart';
import '../data/platform/share_in_service.dart';
import '../model/strategy_map.dart';
import '../model/strong_notice.dart';
import '../model/subscriptions.dart';
import '../data/cache/tile_cache.dart';
import '../data/sources/track_log_store.dart';
import '../data/sources/translate_service.dart';
import '../model/update_channel.dart';

class AppContainer extends ChangeNotifier
    implements LocationHost, AgentToolContext {
  final Clock _clock;
  final TimerFactory _timers;
  final bool _skipTimers;
  AppRuntime? _runtime;
  static const appVersion = AppInfo.version;
  String get myCall => identityRepository.myCall;
  set myCall(String v) => identityRepository.myCall = v;

  String get mySsid => identityRepository.mySsid;
  set mySsid(String v) => identityRepository.mySsid = v;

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

  bool setSsid(String raw) => identityRepository.setSsid(raw);

  void setCall(String call) => identityRepository.setCall(call);

  void setComment(String comment) => identityRepository.setComment(comment);

  void applyCallsign(String call, String ssid) =>
      identityRepository.applyCallsign(call, ssid);

  String get mySymbol => identityRepository.mySymbol;
  set mySymbol(String v) => identityRepository.mySymbol = v;

  void applySymbol(String symbol) => identityRepository.applySymbol(symbol);

  String get myComment => identityRepository.myComment;
  set myComment(String v) => identityRepository.myComment = v;

  String get aprsStatusText => identityRepository.aprsStatusText;
  set aprsStatusText(String v) => identityRepository.aprsStatusText = v;

  static const int statusMaxLen = 60;

  bool get installMarkSent => identityRepository.installMarkSent;
  set installMarkSent(bool v) => identityRepository.installMarkSent = v;

  int get onlineWindowMin {
    return stationCoordinator.onlineWindowMin;
  }

  set onlineWindowMin(int v) {
    stationCoordinator.setOnlineWindowMin(v);
  }

  void setOnlineWindowMin(int v) {
    stationCoordinator.setOnlineWindowMin(v);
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

  late final LocationRepositoryImpl locationRepository;

  @override
  bool get myHasFix => locationRepository.myHasFix;

  @override
  bool get myPositionReportable => locationRepository.myPositionReportable;

  set myHasFix(bool v) => locationRepository.myHasFix = v;

  @override
  double? get myLat => locationRepository.myLat;

  set myLat(double? v) => locationRepository.myLat = v;

  @override
  double? get myLng => locationRepository.myLng;

  set myLng(double? v) => locationRepository.myLng = v;

  @override
  double? get myAlt => locationRepository.myAlt;

  set myAlt(double? v) => locationRepository.myAlt = v;

  @override
  double? get mySpeed => locationRepository.mySpeed;

  set mySpeed(double? v) => locationRepository.mySpeed = v;

  @override
  double? get myCourse => locationRepository.myCourse;

  set myCourse(double? v) => locationRepository.myCourse = v;

  String get locStatus => locationRepository.locStatus;

  set locStatus(String v) => locationRepository.locStatus = v;

  double get myAccuracy => locationRepository.myAccuracy;

  set myAccuracy(double v) => locationRepository.myAccuracy = v;

  int? get mySats => locationRepository.mySats;

  set mySats(int? v) => locationRepository.mySats = v;

  bool get myFixCoarse => locationRepository.myFixCoarse;

  set myFixCoarse(bool v) => locationRepository.myFixCoarse = v;

  int? get myHr => healthCoordinator.myHr;
  set myHr(int? v) => healthCoordinator.myHr = v;

  DateTime? get myFixAt => locationRepository.myFixAt;

  set myFixAt(DateTime? v) => locationRepository.myFixAt = v;

  DateTime? get myHrAt => healthCoordinator.myHrAt;
  set myHrAt(DateTime? v) => healthCoordinator.myHrAt = v;

  BleHrService get bleHr => healthCoordinator.bleHr;

  GarminTrackService get garmin => healthCoordinator.garmin;

  ShareInService get shareIn => healthCoordinator.shareIn;

  String get bleHrId => healthCoordinator.bleHrId;
  set bleHrId(String v) => healthCoordinator.bleHrId = v;

  String get bleHrName => healthCoordinator.bleHrName;
  set bleHrName(String v) => healthCoordinator.bleHrName = v;


  String get garminUrl => healthCoordinator.garminUrl;
  set garminUrl(String v) => healthCoordinator.garminUrl = v;

  bool get garminOn => healthCoordinator.garminOn;
  set garminOn(bool v) => healthCoordinator.garminOn = v;

  void Function(String url)? get onGarminShared =>
      healthCoordinator.onGarminShared;
  set onGarminShared(void Function(String url)? f) =>
      healthCoordinator.onGarminShared = f;

  void Function()? get onGarminShareNoLink =>
      healthCoordinator.onGarminShareNoLink;
  set onGarminShareNoLink(void Function()? f) =>
      healthCoordinator.onGarminShareNoLink = f;

  ({String? url, bool noLink})? consumeShareNotice() =>
      healthCoordinator.consumeShareNotice();

  bool get nmeaGpsSupplying => locationRepository.nmeaGpsSupplying;

  PositionSourceNow get positionSourceNow =>
      locationRepository.positionSourceNow;

  void setMyPosition(double lat, double lng, {double? alt}) =>
      locationRepository.setMyPosition(lat, lng, alt: alt);

  void _syncFilterToPosition() {
    if (!filterFollow) return;
    if (myLat == null || myLng == null) return;
    filterLat = myLat!;
    filterLng = myLng!;
    _refreshFilter();
  }

  @override
  bool get beaconEnabled => beaconCoordinator.beaconEnabled;
  set beaconEnabled(bool v) => beaconCoordinator.beaconEnabled = v;
  int get beaconInterval => beaconCoordinator.beaconInterval;
  set beaconInterval(int v) => beaconCoordinator.beaconInterval = v;

  int get beaconNetInterval => beaconCoordinator.beaconNetInterval;
  set beaconNetInterval(int v) => beaconCoordinator.beaconNetInterval = v;
  @override
  int get beaconsSent => beaconCoordinator.beaconsSent;
  set beaconsSent(int v) => beaconCoordinator.beaconsSent = v;

  bool get beaconAutoAsked => beaconCoordinator.beaconAutoAsked;
  set beaconAutoAsked(bool v) => beaconCoordinator.beaconAutoAsked = v;

  void Function()? onAskBeaconAuto;

  @override
  bool get beaconArmed => beaconCoordinator.beaconArmed;
  set beaconArmed(bool v) => beaconCoordinator.beaconArmed = v;

  @override
  void beginReporting() => beaconCoordinator.beginReporting();

  int get autoStartMode => beaconCoordinator.autoStartMode;
  set autoStartMode(int v) => beaconCoordinator.autoStartMode = v;

  void setAutoStartMode(int v) => beaconCoordinator.setAutoStartMode(v);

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

  bool get beaconIncludeSpeed => beaconCoordinator.beaconIncludeSpeed;
  set beaconIncludeSpeed(bool v) => beaconCoordinator.beaconIncludeSpeed = v;
  bool get beaconIncludeCourse => beaconCoordinator.beaconIncludeCourse;
  set beaconIncludeCourse(bool v) => beaconCoordinator.beaconIncludeCourse = v;
  bool get beaconIncludeBattery => beaconCoordinator.beaconIncludeBattery;
  set beaconIncludeBattery(bool v) => beaconCoordinator.beaconIncludeBattery = v;
  @override
  bool get beaconIncludeHr => beaconCoordinator.beaconIncludeHr;
  set beaconIncludeHr(bool v) => beaconCoordinator.beaconIncludeHr = v;

  bool get beaconIncludeTripMileage => beaconCoordinator.beaconIncludeTripMileage;
  set beaconIncludeTripMileage(bool v) => beaconCoordinator.beaconIncludeTripMileage = v;

  bool get beaconIncludeTotalMileage => beaconCoordinator.beaconIncludeTotalMileage;
  set beaconIncludeTotalMileage(bool v) => beaconCoordinator.beaconIncludeTotalMileage = v;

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

  String get notifExtra {
    return notificationCoordinator.notifExtra;
  }

  void setNotifExtra(String v) {
    notificationCoordinator.setNotifExtra(v);
  }

  String get notifStyle => notificationCoordinator.notifStyle;
  set notifStyle(String v) => notificationCoordinator.notifStyle = v;

  bool get notifLiveUpdates => notificationCoordinator.notifLiveUpdates;

  void setNotifStyle(String v) => notificationCoordinator.setNotifStyle(v);

  String get notifLiveText => notificationCoordinator.notifLiveText;
  set notifLiveText(String v) => notificationCoordinator.notifLiveText = v;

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

  void setNotifLiveText(String v) =>
      notificationCoordinator.setNotifLiveText(v);

  @override
  bool get beaconIncludeSteps => beaconCoordinator.beaconIncludeSteps;
  set beaconIncludeSteps(bool v) => beaconCoordinator.beaconIncludeSteps = v;

  bool get beaconIncludeSats => beaconCoordinator.beaconIncludeSats;
  set beaconIncludeSats(bool v) => beaconCoordinator.beaconIncludeSats = v;

  bool get beaconIncludeDeskLoad => beaconCoordinator.beaconIncludeDeskLoad;
  set beaconIncludeDeskLoad(bool v) {
    beaconCoordinator.beaconIncludeDeskLoad = v;
    desktopMetricsMonitor.sync();
  }

  void setBeaconIncludeDeskLoad(bool v) => beaconCoordinator.setBeaconIncludeDeskLoad(v);

  @override
  int get beaconAmbiguity => beaconCoordinator.beaconAmbiguity;
  set beaconAmbiguity(int v) => beaconCoordinator.beaconAmbiguity = v;

  void setBeaconAmbiguity(int n) => beaconCoordinator.setBeaconAmbiguity(n);

  int get stepsToday => healthCoordinator.stepsToday;
  set stepsToday(int v) => healthCoordinator.stepsToday = v;

  int get stepsRaw => healthCoordinator.stepsRaw;

  bool get hasStepSensor => healthCoordinator.hasStepSensor;

  StepsStatus get stepsStatus => healthCoordinator.stepsStatus;

  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  Future<bool> requestStepsPermission() =>
      healthCoordinator.requestStepsPermission();

  void _syncSteps() => healthCoordinator.syncSteps();

  bool get extGpsStandby => locationRepository.extGpsStandby;

  void setExtGpsStandby(bool v) => locationRepository.setExtGpsStandby(v);

  bool get crashDetectEnabled => healthCoordinator.crashDetectEnabled;
  set crashDetectEnabled(bool v) => healthCoordinator.crashDetectEnabled = v;

  String? get crashAlarm => healthCoordinator.crashAlarm;

  String get crashSensitivity => healthCoordinator.crashSensitivity;
  set crashSensitivity(String v) => healthCoordinator.crashSensitivity = v;

  String get crashAlarmKind => healthCoordinator.crashAlarmKind;

  int get crashAlarmSeq => healthCoordinator.crashAlarmSeq;

  bool get impactPending => healthCoordinator.impactPending;

  bool get hasCrashSensor => healthCoordinator.hasCrashSensor;


  void setCrashDetectEnabled(bool v) =>
      healthCoordinator.setCrashDetectEnabled(v);

  void setCrashSensitivity(String v) =>
      healthCoordinator.setCrashSensitivity(v);

  void clearCrashAlarm() => healthCoordinator.clearCrashAlarm();

  bool get hrAlarmEnabled => healthCoordinator.hrAlarmEnabled;
  set hrAlarmEnabled(bool v) => healthCoordinator.hrAlarmEnabled = v;

  int get hrAlarmHigh => healthCoordinator.hrAlarmHigh;
  set hrAlarmHigh(int v) => healthCoordinator.hrAlarmHigh = v;

  int get hrAlarmLow => healthCoordinator.hrAlarmLow;
  set hrAlarmLow(int v) => healthCoordinator.hrAlarmLow = v;

  String get emergencyTel => healthCoordinator.emergencyTel;
  set emergencyTel(String v) => healthCoordinator.emergencyTel = v;

  void setEmergencyTel(String v) => healthCoordinator.setEmergencyTel(v);

  void setHrAlarmEnabled(bool v) => healthCoordinator.setHrAlarmEnabled(v);

  void setHrAlarmThresholds({int? high, int? low}) =>
      healthCoordinator.setHrAlarmThresholds(high: high, low: low);

  int? get hrAlarm => healthCoordinator.hrAlarm;

  int get hrAlarmSeq => healthCoordinator.hrAlarmSeq;

  void clearHrAlarm() => healthCoordinator.clearHrAlarm();

  List<Station> nearbyStations(double radiusKm, {int limit = 5}) =>
      healthCoordinator.nearbyStations(radiusKm, limit: limit);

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

  Future<void> _refreshBattery({bool force = false}) =>
      healthCoordinator.refreshBattery(force: force);

  int? _boxUploadInSec() {
    return beaconCoordinator.boxUploadInSec();
  }

  List<BoxNearRow> _buildBoxNearRows() {
    if (!myHasFix || myLat == null || myLng == null) return const [];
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
    return rows;
  }

  bool get beaconBarDetailed => beaconCoordinator.beaconBarDetailed;
  set beaconBarDetailed(bool v) => beaconCoordinator.beaconBarDetailed = v;

  void setBeaconBarDetailed(bool v) => beaconCoordinator.setBeaconBarDetailed(v);

  late final MapSettingsRepositoryImpl mapSettings;

  bool get trackLogOn => mapSettings.trackLogOn;

  void setTrackLogOn(bool v) => mapSettings.setTrackLogOn(v);

  void _onMapSettingsChanged() {
    preferencesCoordinator.scheduleSection(mapSettings);
    _notify();
  }

  void _onThemeControllerChanged() {
    preferencesCoordinator.scheduleSection(ThemeController.instance);
  }

  bool get closeToTray => uiSettingsRepository.closeToTray;
  set closeToTray(bool v) => uiSettingsRepository.closeToTray = v;

  void setCloseToTray(bool v) => uiSettingsRepository.setCloseToTray(v);

  double get tripMileageKm => beaconCoordinator.tripMileageKm;
  set tripMileageKm(double v) => beaconCoordinator.tripMileageKm = v;

  double get totalMileageKm => beaconCoordinator.totalMileageKm;
  set totalMileageKm(double v) => beaconCoordinator.totalMileageKm = v;

  int get battery => healthCoordinator.battery;

  DateTime? get batteryAt => healthCoordinator.batteryAt;

  bool get beaconForceCoarse => beaconCoordinator.beaconForceCoarse;
  set beaconForceCoarse(bool v) => beaconCoordinator.beaconForceCoarse = v;

  @override
  bool get smartBeaconEnabled => beaconCoordinator.smartBeaconEnabled;
  set smartBeaconEnabled(bool v) => beaconCoordinator.smartBeaconEnabled = v;
  List<SmartBeaconTier> get smartTiers => beaconCoordinator.smartTiers;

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
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void resetSmartTiers() {
    smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    preferencesCoordinator.scheduleSection(beaconCoordinator);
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
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void updateSmartTier(int index, SmartBeaconTier tier) {
    if (index < 0 || index >= smartTiers.length) return;
    smartTiers[index] = tier;
    _normalizeSmartTiers();
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void removeSmartTier(int index) {
    if (index <= 0 || index >= smartTiers.length) return;
    smartTiers.removeAt(index);
    _normalizeSmartTiers();
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  @override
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

  @override
  int get beaconIntervalNow => locationMode == 'network'
      ? beaconNetInterval
      : (activeSmartTier?.intervalSec ?? beaconInterval);

  @override
  int get beaconMinDistNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minDistM ?? 0);

  @override
  int get beaconMinTurnNow =>
      locationMode == 'network' ? 0 : (activeSmartTier?.minTurnDeg ?? 0);

  @override
  double get beaconTurnDeg {
    return beaconCoordinator.beaconTurnDeg;
  }

  int get beaconSecsSinceLast {
    return beaconCoordinator.beaconSecsSinceLast;
  }

  @override
  double get beaconDistToGoM {
    return beaconCoordinator.beaconDistToGoM;
  }

  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

  @override
  int get beaconTurnGateSecLeft {
    return beaconCoordinator.beaconTurnGateSecLeft;
  }

  double get beaconDistMovedM {
    return beaconCoordinator.beaconDistMovedM;
  }

  String get networkSymbol => beaconCoordinator.networkSymbol;
  set networkSymbol(String v) => beaconCoordinator.networkSymbol = v;

  void setNetworkSymbol(String v) => beaconCoordinator.setNetworkSymbol(v);

  @override
  String get beaconSymbolNow {
    final tier = activeSmartTier;
    if (tier != null && tier.symbol.isNotEmpty) return tier.symbol;
    if (locationMode == 'network' && networkSymbol.isNotEmpty) {
      return networkSymbol;
    }
    return mySymbol;
  }

  void setBeaconEnabled(bool v) => beaconCoordinator.setBeaconEnabled(v);

  void setBeaconInterval(int seconds) => beaconCoordinator.setBeaconInterval(seconds);

  void setBeaconNetInterval(int seconds) => beaconCoordinator.setBeaconNetInterval(seconds);

  void setBeaconIncludeSpeed(bool v) => beaconCoordinator.setBeaconIncludeSpeed(v);

  void setBeaconIncludeSats(bool v) => beaconCoordinator.setBeaconIncludeSats(v);


  OnAirInfo get onAirInfo => beaconCoordinator.onAirInfo;

  bool get onAirVisible => beaconCoordinator.onAirVisible;

  bool get onAirServerUp => beaconCoordinator.onAirServerUp;

  List<OnAirFriend> get onAirFriends => beaconCoordinator.onAirFriends;

  bool get onAirOn => beaconCoordinator.onAirOn;
  set onAirOn(bool v) => beaconCoordinator.onAirOn = v;

  String get onAirFreq => beaconCoordinator.onAirFreq;
  set onAirFreq(String v) => beaconCoordinator.onAirFreq = v;

  String get onAirMode => beaconCoordinator.onAirMode;
  set onAirMode(String v) => beaconCoordinator.onAirMode = v;

  String get onAirExtra => beaconCoordinator.onAirExtra;
  set onAirExtra(String v) => beaconCoordinator.onAirExtra = v;

  bool get onAirLegacyCompat => beaconCoordinator.onAirLegacyCompat;
  set onAirLegacyCompat(bool v) => beaconCoordinator.onAirLegacyCompat = v;

  int get onAirTtlMinutes => beaconCoordinator.onAirTtlMinutes;
  set onAirTtlMinutes(int v) => beaconCoordinator.onAirTtlMinutes = v;

  int get onAirMaxKm => beaconCoordinator.onAirMaxKm;
  set onAirMaxKm(int v) => beaconCoordinator.onAirMaxKm = v;

  void setOnAirOn(bool v) => beaconCoordinator.setOnAirOn(v);

  void setOnAirTtlMinutes(int v) => beaconCoordinator.setOnAirTtlMinutes(v);

  void setOnAirMaxKm(int v) => beaconCoordinator.setOnAirMaxKm(v);

  void setOnAirLegacyCompat(bool v) =>
      beaconCoordinator.setOnAirLegacyCompat(v);

  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) =>
      beaconCoordinator.saveOnAir(freq: freq, mode: mode, extra: extra);

  bool applyQsy(
    String freq, {
    String mode = 'FM',
    String tone = '',
    String offset = '',
  }) =>
      beaconCoordinator.applyQsy(freq, mode: mode, tone: tone, offset: offset);

  bool _publishOnAirNow() => beaconCoordinator.publishOnAirNow();


  void setBeaconIncludeCourse(bool v) => beaconCoordinator.setBeaconIncludeCourse(v);

  void setAprsStatusText(String v) =>
      identityRepository.setAprsStatusText(v);

  void setBeaconIncludeBattery(bool v) => beaconCoordinator.setBeaconIncludeBattery(v);


  double? get beaconPowerW => beaconCoordinator.beaconPowerW;
  set beaconPowerW(double? v) => beaconCoordinator.beaconPowerW = v;

  double? get beaconAntennaHeightFt => beaconCoordinator.beaconAntennaHeightFt;
  set beaconAntennaHeightFt(double? v) => beaconCoordinator.beaconAntennaHeightFt = v;

  double? get beaconGainDb => beaconCoordinator.beaconGainDb;
  set beaconGainDb(double? v) => beaconCoordinator.beaconGainDb = v;

  double? get beaconAltOverrideM => beaconCoordinator.beaconAltOverrideM;
  set beaconAltOverrideM(double? v) => beaconCoordinator.beaconAltOverrideM = v;


  void setBeaconAltOverride(double? m) => beaconCoordinator.setBeaconAltOverride(m);

  void setBeaconPower(double? w) => beaconCoordinator.setBeaconPower(w);

  void setBeaconAntennaHeight(double? ft) => beaconCoordinator.setBeaconAntennaHeight(ft);

  void setBeaconGain(double? db) => beaconCoordinator.setBeaconGain(db);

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
  void setBeaconIncludeHr(bool v) => beaconCoordinator.setBeaconIncludeHr(v);

  void setBeaconIncludeTripMileage(bool v) => beaconCoordinator.setBeaconIncludeTripMileage(v);

  void setBeaconIncludeTotalMileage(bool v) => beaconCoordinator.setBeaconIncludeTotalMileage(v);

  void setBeaconForceCoarse(bool v) => beaconCoordinator.setBeaconForceCoarse(v);

  void Function(int level)? _onLowBatteryLegacy;
  StreamSubscription<int>? _lowBatteryLegacySub;

  void Function(int level)? get onLowBattery => _onLowBatteryLegacy;
  set onLowBattery(void Function(int level)? f) {
    _onLowBatteryLegacy = f;
    _lowBatteryLegacySub?.cancel();
    _lowBatteryLegacySub =
        f == null ? null : healthCoordinator.lowBatteryEvents.listen(f);
  }

  void setBleHrDevice(String id, String name) =>
      healthCoordinator.setBleHrDevice(id, name);

  void clearBleHrDevice() => healthCoordinator.clearBleHrDevice();

  @override
  Future<bool> setGarminOn(bool v) async {
    if (!v) {
      garmin.stop();
      garminOn = false;
      preferencesCoordinator.scheduleSection(healthCoordinator);
      _notify();
      return true;
    }
    final url = extractLiveTrackUrl(garminUrl);
    if (url == null) return false;
    final ok = await garmin.start(url);
    garminOn = ok;
    if (ok) garminUrl = url;
    preferencesCoordinator.scheduleSection(healthCoordinator);
    _notify();
    return ok;
  }

  void setFilterFollow(bool v) {
    if (filterFollow == v) return;
    mapSettings.filterFollow = v;
    preferencesCoordinator.scheduleSection(mapSettings);
    _notify();
  }

  void setFilter(double lat, double lng, int radiusKm) {
    mapSettings.filterLat = lat;
    mapSettings.filterLng = lng;
    final r = radiusKm < 10 ? 10 : radiusKm;
    mapSettings.filterRadius = r;
    if (r >= 5000) AchievementCenter.instance.unlock('bigRadius');
    preferencesCoordinator.scheduleSection(mapSettings);
    _notify();
    _refreshFilter();
  }

  void _refreshFilter() {
    linkOrchestrator.refreshFilter();
  }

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

  @override
  bool isGuideSeen(String id) => guideRepository.isSeen(id);

  @override
  void markGuideSeen(String id) {
    if (guideRepository.isSeen(id)) return;
    guideRepository.markSeen(id);
    preferencesCoordinator.scheduleSection(guideRepository);
    _notify();
  }

  void resetGuides() {
    if (guideRepository.seenIds.isEmpty) return;
    guideRepository.resetSeen();
    preferencesCoordinator.scheduleSection(guideRepository);
    _notify();
  }

  static const int historyLimit = 8;

  List<String> get packetSearchHistory => linkOrchestrator.packetSearchHistory;

  List<String> get serverHistory => linkOrchestrator.serverHistory;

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
    preferencesCoordinator.scheduleSection(linkOrchestrator);
    _notify();
  }

  @override
  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    preferencesCoordinator.scheduleSection(linkOrchestrator);
    _notify();
  }

  @override
  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    preferencesCoordinator.scheduleSection(linkOrchestrator);
    _notify();
  }

  @override
  bool get connected => linkOrchestrator.connected;
  set connected(bool v) => linkOrchestrator.connected = v;

  @override
  bool get msgLinkUp => linkOrchestrator.msgLinkUp;
  @override
  bool get connecting => linkOrchestrator.connecting;
  set connecting(bool v) => linkOrchestrator.connecting = v;
  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      linkOrchestrator.setConnStatus(phase, arg: arg, seconds: seconds);

  @override
  String get connInfo => linkOrchestrator.connInfo;
  bool get passcodeInvalid => linkOrchestrator.passcodeInvalid;
  set passcodeInvalid(bool v) => linkOrchestrator.passcodeInvalid = v;
  bool get _igateIsVerified => rfRelayAndIgateCoordinator.igateIsVerified;
  set _igateIsVerified(bool v) => rfRelayAndIgateCoordinator.igateIsVerified = v;

  @override
  String get dataSource => linkOrchestrator.dataSource;
  set dataSource(String v) => linkOrchestrator.dataSource = v;

  @override
  String get dataSourceMsg => linkOrchestrator.dataSourceMsg;
  set dataSourceMsg(String v) => linkOrchestrator.dataSourceMsg = v;

  List<String> get posTxExtra => linkOrchestrator.posTxExtra;
  set posTxExtra(List<String> v) => linkOrchestrator.posTxExtra = v;

  @override
  bool get advChannels => linkOrchestrator.advChannels;
  set advChannels(bool v) => linkOrchestrator.advChannels = v;

  @override
  void setAdvChannels(bool v) => linkOrchestrator.setAdvChannels(v);

  @override
  bool posTxHas(String src) => linkOrchestrator.posTxHas(src);

  @override
  Set<String> get enabledSources => linkOrchestrator.enabledSources;

  @override
  bool get igateEnabled => rfRelayAndIgateCoordinator.igateEnabled;
  set igateEnabled(bool v) => rfRelayAndIgateCoordinator.igateEnabled = v;

  @override
  bool get igateTwoWay => rfRelayAndIgateCoordinator.igateTwoWay;
  set igateTwoWay(bool v) => rfRelayAndIgateCoordinator.igateTwoWay = v;

  @override
  bool get igateAllowOwn => rfRelayAndIgateCoordinator.igateAllowOwn;
  set igateAllowOwn(bool v) => rfRelayAndIgateCoordinator.igateAllowOwn = v;

  @override
  int get igateOwnDropped => rfRelayAndIgateCoordinator.igateOwnDropped;
  set igateOwnDropped(int v) => rfRelayAndIgateCoordinator.igateOwnDropped = v;

  @override
  String get igateLastRfReject => rfRelayAndIgateCoordinator.igateLastRfReject;
  set igateLastRfReject(String v) => rfRelayAndIgateCoordinator.igateLastRfReject = v;

  @override
  String get igateLastReject {
    return rfRelayAndIgateCoordinator.igateLastReject;
  }

  set igateLastReject(String v) => rfRelayAndIgateCoordinator.igateLastReject = v;

  @override
  int get igateBlocked {
    return rfRelayAndIgateCoordinator.igateBlocked;
  }

  set igateBlocked(int v) => rfRelayAndIgateCoordinator.igateBlocked = v;

  @override
  int get igateRfSeen => rfRelayAndIgateCoordinator.igateRfSeen;
  set igateRfSeen(int v) => rfRelayAndIgateCoordinator.igateRfSeen = v;

  @override
  int get igateGated => rfRelayAndIgateCoordinator.igateGated;
  set igateGated(int v) => rfRelayAndIgateCoordinator.igateGated = v;

  @override
  int get igateToRf => rfRelayAndIgateCoordinator.igateToRf;
  set igateToRf(int v) => rfRelayAndIgateCoordinator.igateToRf = v;

  @override
  int get igateDupDropped => rfRelayAndIgateCoordinator.igateDupDropped;
  set igateDupDropped(int v) => rfRelayAndIgateCoordinator.igateDupDropped = v;

  final HeardList _heard = HeardList();

  TncLink get tnc {
    return linkOrchestrator.tnc;
  }

  K10Link get k10 {
    return linkOrchestrator.k10;
  }

  AudioLink get audio {
    return linkOrchestrator.audio;
  }

  PkwdwplLink get pkwdwpl {
    return linkOrchestrator.pkwdwpl;
  }

  NmeaGpsLink get nmeaGps {
    return linkOrchestrator.nmeaGps;
  }

  BoxLink get box {
    return linkOrchestrator.box;
  }

  @override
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

  @override
  bool get audioDeviceOn => audioOn && audio.config.source == AudioSource.device;

  @override
  bool get isIcomLanTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.icomLan;

  @override
  bool get isIcomLanTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.icomLan;

  @override
  bool get isAudioDeviceTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.device;

  @override
  bool get isAudioDeviceTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.device;

  BlacklistHit? get blacklistHit => gateRepository.blacklistHit;

  MinVersion? get minVersionLimit => gateRepository.minVersionLimit;

  bool get versionBlocked => gateRepository.versionBlocked;

  bool get dataNoticeAccepted => gateRepository.dataNoticeAccepted;
  set dataNoticeAccepted(bool v) => gateRepository.dataNoticeAccepted = v;

  bool get pendingDataNotice => gateRepository.pendingDataNotice;
  set pendingDataNotice(bool v) => gateRepository.pendingDataNotice = v;

  void acceptDataNotice() => gateRepository.acceptDataNotice();

  void declineDataNotice() => gateRepository.declineDataNotice();

  ConsentStore get consent => gateRepository.consent;

  Set<ConsentScope> get pendingConsent => gateRepository.pendingConsent;

  bool hasConsent(ConsentScope s) => gateRepository.hasConsent(s);

  Set<ConsentScope> get beaconConsentScopes {
    final s = <ConsentScope>{};
    if (dataSource == srcK10) return {ConsentScope.rf};
    if (aprsIsOn || acnOn) s.add(ConsentScope.internet);
    if (tncOn || audioOn || linkOrchestrator.k10GlobalTxArmed) {
      s.add(ConsentScope.rf);
    }
    return s;
  }

  bool get consentSatisfied => consent.hasAll(beaconConsentScopes);

  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then}) =>
      gateRepository.ensureConsent(want, then: then);

  @override
  bool ensureRfConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.rf}, then: then);

  bool ensureIgateConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.igate, ConsentScope.rf}, then: then);

  Future<void> acceptConsent(Set<ConsentScope> picked) =>
      gateRepository.acceptConsent(picked);

  void declineConsent() => gateRepository.declineConsent();

  Future<void> revokeConsent(ConsentScope s) =>
      gateRepository.revokeConsent(s);

  Future<void> clearConsentLog() => gateRepository.clearConsentLog();

  void debugGrantConsent([Iterable<ConsentScope>? scopes]) =>
      gateRepository.debugGrantConsent(scopes);

  void debugBattery(int level, {bool? charging}) =>
      healthCoordinator.debugBattery(level, charging: charging);

  int get connectNoServerSeq {
    return linkOrchestrator.connectNoServerSeq;
  }

  set connectNoServerSeq(int v) {
    linkOrchestrator.connectNoServerSeq = v;
  }

  bool get connectBlockedNoServer {
    return linkOrchestrator.connectBlockedNoServer;
  }

  void markConnectNoServer() {
    linkOrchestrator.markConnectNoServer();
  }

  bool get agentNoticeAccepted => gateRepository.agentNoticeAccepted;
  set agentNoticeAccepted(bool v) => gateRepository.agentNoticeAccepted = v;

  bool get pendingAgentNotice => gateRepository.pendingAgentNotice;
  set pendingAgentNotice(bool v) => gateRepository.pendingAgentNotice = v;

  void acceptAgentNotice() => gateRepository.acceptAgentNotice();

  void declineAgentNotice() => gateRepository.declineAgentNotice();

  bool get agentAllowed => gateRepository.agentAllowed;
  set agentAllowed(bool v) => gateRepository.agentAllowed = v;

  bool get agentAuthChecking => gateRepository.agentAuthChecking;

  bool get pendingAgentAuth => gateRepository.pendingAgentAuth;
  set pendingAgentAuth(bool v) => gateRepository.pendingAgentAuth = v;

  Future<void> recheckAgentAllow({bool force = false}) =>
      gateRepository.recheckAgentAllow(force: force);

  Future<bool> submitAgentAuthApplication() =>
      gateRepository.submitAgentAuthApplication();

  void dismissAgentAuth() => gateRepository.dismissAgentAuth();

  void setAgentEnabled(bool v) => gateRepository.setAgentEnabled(v);

  Future<void> recheckBlacklist({bool force = false}) =>
      gateRepository.recheckBlacklist(force: force);

  Future<void> recheckMinVersion({bool force = false}) =>
      gateRepository.recheckMinVersion(force: force);

  bool get boxOn => box.config.enabled;

  @override
  bool get k10On => k10.config.enabled;

  @override
  bool get canK10Transmit => !_disposed &&
      k10.receivingAprs &&
      blacklistHit == null &&
      !versionBlocked &&
      hasConsent(ConsentScope.rf);

  @override
  bool get rfDigipeater => rfRelayAndIgateCoordinator.rfDigipeater;
  set rfDigipeater(bool v) => rfRelayAndIgateCoordinator.rfDigipeater = v;
  @override
  int get rfWideLimit => rfRelayAndIgateCoordinator.rfWideLimit;
  set rfWideLimit(int v) => rfRelayAndIgateCoordinator.rfWideLimit = v;
  @override
  bool get rfFeedbackEnabled {
    return rfRelayAndIgateCoordinator.rfFeedbackEnabled;
  }

  set rfFeedbackEnabled(bool v) =>
      rfRelayAndIgateCoordinator.rfFeedbackEnabled = v;

  @override
  Set<String> get rfForwardCalls {
    return rfRelayAndIgateCoordinator.rfForwardCalls;
  }

  set rfForwardCalls(Set<String> v) =>
      rfRelayAndIgateCoordinator.rfForwardCalls = v;

  @override
  RfStatus get rfFeedback {
    return rfRelayAndIgateCoordinator.rfFeedback;
  }

  set rfFeedback(RfStatus v) => rfRelayAndIgateCoordinator.rfFeedback = v;

  @override
  RfStatus get rfMessageFeedback {
    return rfRelayAndIgateCoordinator.rfMessageFeedback;
  }

  set rfMessageFeedback(RfStatus v) =>
      rfRelayAndIgateCoordinator.rfMessageFeedback = v;

  @override
  RfStatus get rfRelayStatus {
    return rfRelayAndIgateCoordinator.rfRelayStatus;
  }

  set rfRelayStatus(RfStatus v) =>
      rfRelayAndIgateCoordinator.rfRelayStatus = v;

  @override
  String get rfRelaySource {
    return rfRelayAndIgateCoordinator.rfRelaySource;
  }

  String rfFeedbackText(AppLocalizations s) {
    return rfRelayAndIgateCoordinator.rfFeedbackText(s);
  }

  String rfMessageFeedbackText(AppLocalizations s) {
    return rfRelayAndIgateCoordinator.rfMessageFeedbackText(s);
  }

  String rfRelayStatusText(AppLocalizations s) {
    return rfRelayAndIgateCoordinator.rfRelayStatusText(s);
  }

  @override
  String? get rfFeedbackPeer {
    return rfRelayAndIgateCoordinator.rfFeedbackPeer;
  }

  @override
  String? get rfAckPeer {
    return rfRelayAndIgateCoordinator.rfAckPeer;
  }

  @override
  int get pendingK10AckCount => k10.aprsSettings.pendingAckCount;
  @override
  int get pendingK10TxCount => k10.aprsSettings.pendingTxCount;
  @override
  Map<String, int> get rfRelayCounts {
    return rfRelayAndIgateCoordinator.rfRelayCounts;
  }

  @override
  String get rfRelayLastDecision {
    return rfRelayAndIgateCoordinator.rfRelayLastDecision;
  }

  set rfRelayLastDecision(String v) =>
      rfRelayAndIgateCoordinator.rfRelayLastDecision = v;

  @override
  bool get rfAutoAck => rfRelayAndIgateCoordinator.rfAutoAck;

  @override
  void setRfRelaySource(String source) =>
      rfRelayAndIgateCoordinator.setRfRelaySource(source);

  @override
  void setRfOptions({bool? digi, bool? ack, bool? feedback,
      Set<String>? calls, int? wideLimit}) =>
      rfRelayAndIgateCoordinator.setRfOptions(
        digi: digi, ack: ack, feedback: feedback, calls: calls, wideLimit: wideLimit);

  @override
  void armK10Forwarding(bool enabled) =>
      rfRelayAndIgateCoordinator.armK10Forwarding(enabled);

  @override
  bool get k10ForwardArmed => rfRelayAndIgateCoordinator.k10ForwardArmed;

  @override
  List<K10RfBlocker> get k10RfBlockers {
    return rfRelayAndIgateCoordinator.k10RfBlockers;
  }

  @override
  bool get rfRelayReady {
    return rfRelayAndIgateCoordinator.rfRelayReady;
  }

  bool get k10AutoFollow => rfRelayAndIgateCoordinator.k10AutoFollow;
  set k10AutoFollow(bool v) => rfRelayAndIgateCoordinator.k10AutoFollow = v;

  int get k10AutoIntervalSec => rfRelayAndIgateCoordinator.k10AutoIntervalSec;
  set k10AutoIntervalSec(int v) =>
      rfRelayAndIgateCoordinator.k10AutoIntervalSec = v;

  String get k10Mode => rfRelayAndIgateCoordinator.k10Mode;
  set k10Mode(String v) => rfRelayAndIgateCoordinator.k10Mode = v;

  K10WorkMode get k10WorkMode {
    return rfRelayAndIgateCoordinator.k10WorkMode;
  }

  @override
  bool get k10GlobalTxReady {
    return rfRelayAndIgateCoordinator.k10GlobalTxReady;
  }

  @override
  bool get k10ScheduledByApp {
    return rfRelayAndIgateCoordinator.k10ScheduledByApp;
  }

  @override
  bool useK10ForMessages() => rfRelayAndIgateCoordinator.useK10ForMessages();

  @override
  List<String> k10PresetBlockers(K10WorkMode mode) {
    return rfRelayAndIgateCoordinator.k10PresetBlockers(mode);
  }

  @override
  bool applyK10WorkMode(K10WorkMode mode) =>
      rfRelayAndIgateCoordinator.applyK10WorkMode(mode);

  bool get k10AutoFeed => rfRelayAndIgateCoordinator.k10AutoFeed;
  set k10AutoFeed(bool v) => rfRelayAndIgateCoordinator.k10AutoFeed = v;

  void setK10Mode(String v) => rfRelayAndIgateCoordinator.setK10Mode(v);

  void setK10AutoFeed(bool v) =>
      rfRelayAndIgateCoordinator.setK10AutoFeed(v);

  void setK10AutoFollow(bool v) =>
      rfRelayAndIgateCoordinator.setK10AutoFollow(v);

  void setK10AutoIntervalSec(int v) =>
      rfRelayAndIgateCoordinator.setK10AutoIntervalSec(v);

  @override
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) =>
      rfRelayAndIgateCoordinator.noteK10Tx(tnc2, kind: kind, info: info);

  @override
  bool get multiSource => enabledSources.length > 1;

  @override
  bool isUp(String src) => linkOrchestrator.isUp(src);

  @override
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

  @override
  bool get readOnlyMode => !enabledSources.any(canTransmit);


  @override
  String? deviceBoundBy(String? deviceId) {
    return linkOrchestrator.deviceBoundBy(deviceId);
  }

  @override
  bool get tncPkwdwplConflict {
    return linkOrchestrator.tncPkwdwplConflict;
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

  @override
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
    return linkOrchestrator.pathFor(src);
  }

  String get txPathMsg => pathFor(dataSourceMsg);

  String lineForLink(String src, String raw) {
    return linkOrchestrator.lineForLink(src, raw);
  }

  void _notePosTxLink(String src) {
    if (advChannels || !canTransmit(src) || posTxExtra.contains(src)) return;
    posTxExtra = <String>[...posTxExtra, src];
  }

  @override
  Future<void> toggleSource(String src, bool on) async {
    await linkOrchestrator.toggleSource(src, on);
    final s0 = linkOrchestrator.normalizeSrc(src);
    if (s0 == srcTnc || s0 == srcAudio) {
      _heard.clear();
    }
  }

  @override
  Future<void> toggleIcomLan(bool on) async {
    await linkOrchestrator.toggleIcomLan(on);
  }

  @override
  Future<void> toggleAudioDevice(bool on) async {
    await linkOrchestrator.toggleAudioDevice(on);
  }

  @override
  Future<void> setTxIcomLan({bool forMsg = false}) async {
    await linkOrchestrator.setTxIcomLan(forMsg: forMsg);
  }

  @override
  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    await linkOrchestrator.setTxAudioDevice(forMsg: forMsg);
  }

  void ensureSourceEnabled(String src) {
    linkOrchestrator.ensureSourceEnabled(src);
  }

  @override
  void adoptDeviceLink(String src, bool up) =>
      linkOrchestrator.adoptDeviceLink(src, up);

  @override
  void adoptBoxLink(bool up) {
    linkOrchestrator.adoptBoxLink(up);
  }

  @override
  void adoptK10Link(bool up) => linkOrchestrator.adoptK10Link(up);

  @override
  Future<String?> guardDeviceConnect(String src) {
    return linkOrchestrator.guardDeviceConnect(src);
  }

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) {
    return linkOrchestrator.takeOverDeviceBinding(src, device);
  }

  void setTxSource(String src) {
    linkOrchestrator.setTxSource(src);
  }

  @override
  void togglePosTx(String src) {
    linkOrchestrator.togglePosTx(src);
  }

  @override
  void setTxMsgSource(String src) {
    linkOrchestrator.setTxMsgSource(src);
  }

  @visibleForTesting
  void debugSetLinkUp(String src, bool up) => linkOrchestrator.debugSetLinkUp(src, up);

  @visibleForTesting
  void debugPlannedLinkChange({required bool disconnecting}) {
    linkOrchestrator.plannedLinkChange(disconnecting: disconnecting);
  }

  @visibleForTesting
  void debugSetFreshFix() => locationRepository.debugSetFreshFix();

  @visibleForTesting
  void debugFeedLine(String line) {
    stationCoordinator.onAprsLine(line, rf: false, source: srcAprsIs);
    rfRelayAndIgateCoordinator.handleServerLine(line, rf: false, source: srcAprsIs);
  }

  @visibleForTesting
  void debugAgeSubNotify(String ruleId, Duration ago) =>
      subscriptionRepository.debugAgeSubNotify(ruleId, ago);

  @visibleForTesting
  void debugSetSavedPosPending() =>
      locationRepository.debugSetSavedPosPending();

  @visibleForTesting
  void debugSyncSteps() => _syncSteps();

  List<String> get posTxTargets {
    return linkOrchestrator.posTxTargets;
  }

  bool blockedByConflict(String src) {
    return linkOrchestrator.blockedByConflict(src);
  }

  String get coordDatum => uiSettingsRepository.coordDatum;
  set coordDatum(String v) => uiSettingsRepository.coordDatum = v;

  String get coordFormat => uiSettingsRepository.coordFormat;
  set coordFormat(String v) => uiSettingsRepository.coordFormat = v;

  @override
  CoordFormat get coordFmt => coordFormatOf(coordFormat);

  void setCoordDatum(String v) => uiSettingsRepository.setCoordDatum(v);

  void setCoordFormat(String v) => uiSettingsRepository.setCoordFormat(v);

  bool get mapCenterCoord => uiSettingsRepository.mapCenterCoord;
  set mapCenterCoord(bool v) => uiSettingsRepository.mapCenterCoord = v;

  void setMapCenterCoord(bool v) => uiSettingsRepository.setMapCenterCoord(v);

  late final AppThemeRepositoryImpl appThemeRepository;

  bool get darkMode => appThemeRepository.darkMode;

  bool get weatherEnabled => uiSettingsRepository.weatherEnabled;
  set weatherEnabled(bool v) => uiSettingsRepository.weatherEnabled = v;

  void setWeatherEnabled(bool v) => uiSettingsRepository.setWeatherEnabled(v);

  String get locale => uiSettingsRepository.locale;
  set locale(String v) => uiSettingsRepository.locale = v;

  String get uiMaterial => uiSettingsRepository.uiMaterial;
  set uiMaterial(String v) => uiSettingsRepository.uiMaterial = v;

  void setUiMaterial(String v) => uiSettingsRepository.setUiMaterial(v);

  UiMaterial get uiMaterialValue => uiSettingsRepository.uiMaterialValue;

  String get uiLayout => uiSettingsRepository.uiLayout;
  set uiLayout(String v) => uiSettingsRepository.uiLayout = v;

  void setUiLayout(String v) => uiSettingsRepository.setUiLayout(v);

  UiLayout get uiLayoutValue => uiSettingsRepository.uiLayoutValue;

  AppMode get appMode => uiSettingsRepository.appMode;

  void setAppMode(AppMode m) {
    uiSettingsRepository.setAppMode(m);
    cloudSyncService.rescheduleAutoSync();
  }

  bool get liteMode => uiSettingsRepository.liteMode;
  set liteMode(bool v) {
    uiSettingsRepository.liteMode = v;
    cloudSyncService.rescheduleAutoSync();
  }

  bool get lightMode => uiSettingsRepository.lightMode;
  set lightMode(bool v) {
    uiSettingsRepository.lightMode = v;
    cloudSyncService.rescheduleAutoSync();
  }

  void enterSatelliteMode() {
    uiSettingsRepository.enterSatelliteMode();
    cloudSyncService.rescheduleAutoSync();
  }

  Set<String> get featuresOff => uiSettingsRepository.featuresOff;

  bool featureOn(String id) => uiSettingsRepository.featureOn(id);

  bool featureEnabled(AppFeature f) => uiSettingsRepository.featureEnabled(f);

  @override
  bool get cloudSyncOn => featureEnabled(AppFeature.cloudSync);

  void setFeature(String id, bool on) {
    uiSettingsRepository.setFeature(id, on);
    cloudSyncService.rescheduleAutoSync();
  }

  void setLiteMode(bool v) {
    uiSettingsRepository.setLiteMode(v);
    cloudSyncService.rescheduleAutoSync();
  }

  void setLocale(String lang) => uiSettingsRepository.setLocale(lang);

  double get uiScale => uiSettingsRepository.uiScale;
  set uiScale(double v) => uiSettingsRepository.uiScale = v;

  String get settingsLayout => uiSettingsRepository.settingsLayout;
  set settingsLayout(String v) => uiSettingsRepository.settingsLayout = v;

  void setSettingsLayout(String v) => uiSettingsRepository.setSettingsLayout(v);

  void setUiScale(double v) => uiSettingsRepository.setUiScale(v);

  int get reloadTick => uiSettingsRepository.reloadTick;
  set reloadTick(int v) => uiSettingsRepository.reloadTick = v;

  void reloadUi() => uiSettingsRepository.reloadUi();

  String get themeColor {
    return uiSettingsRepository.themeColor;
  }

  set themeColor(String v) {
    uiSettingsRepository.themeColor = v;
  }

  void setDarkMode(bool v) {
    appThemeRepository.darkMode = v;
    applySavedTheme();
    preferencesCoordinator.scheduleSection(appThemeRepository);
    _notify();
  }

  void setHeatLevel(int v) {
    uiSettingsRepository.setHeatLevel(v);
  }

  void setMapLabelsAlways(bool v) {
    uiSettingsRepository.setMapLabelsAlways(v);
  }

  void setMapRecentHours(int v) {
    uiSettingsRepository.setMapRecentHours(v);
  }

  @override
  void setMapFollowMode(int v) {
    uiSettingsRepository.setMapFollowMode(v);
  }

  void setThemeColor(String hex) {
    uiSettingsRepository.setThemeColor(hex);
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

  bool get useSimLocation => locationRepository.useSimLocation;

  void setUseSimLocation(bool v) => locationRepository.setUseSimLocation(v);

  String get locationMode => locationRepository.locationMode;

  int get gpsIntervalSec => locationRepository.gpsIntervalSec;

  static const gpsSampleChoices = LocationRepositoryImpl.gpsSampleChoices;

  bool get gpsAdaptive => locationRepository.gpsAdaptive;

  void setGpsIntervalSec(int v) => locationRepository.setGpsIntervalSec(v);

  void setGpsAdaptive(bool v) => locationRepository.setGpsAdaptive(v);

  static const int powerSaveGpsSec = LocationRepositoryImpl.powerSaveGpsSec;

  late final PowerSaveRepositoryImpl powerSaveRepository;

  bool get powerSave => powerSaveRepository.powerSave;

  bool get powerSaveNotice => powerSaveRepository.powerSaveNotice;

  bool get lowBatteryAsk => healthCoordinator.lowBatteryAsk;
  set lowBatteryAsk(bool v) => healthCoordinator.lowBatteryAsk = v;

  void setLowBatteryAsk(bool v) => healthCoordinator.setLowBatteryAsk(v);

  void setPowerSaveNotice(bool v) => powerSaveRepository.setPowerSaveNotice(v);

  int get effectiveGpsIntervalSec =>
      locationRepository.effectiveGpsIntervalSec;

  void setPowerSave(bool v) => powerSaveRepository.setPowerSave(v);

  void _onPowerSaveChanged(bool v) {
    locationRepository.onPowerSaveChanged();
    healthCoordinator.onPowerSaveChanged(v);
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

  void setLocationMode(String v) => locationRepository.setLocationMode(v);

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

  UpdateChannelConfig get updateChannels => updateService.updateChannels;

  String get updateChannelId => updateService.updateChannelId;

  UpdateChannel? get updateChannelNow => updateService.updateChannelNow;

  String get updateChannelBase => updateService.updateChannelBase;

  String get updateChannelName => updateService.updateChannelName;

  Future<void> refreshUpdateChannels({bool force = false}) =>
      updateService.refreshUpdateChannels(force: force);

  void setUpdateChannel(String c) => updateService.setUpdateChannel(c);

  String get strongNoticeSeen => updateService.strongNoticeSeen;
  set strongNoticeSeen(String v) => updateService.strongNoticeSeen = v;

  StrongNotice? get strongNoticeNow => updateService.strongNoticeNow;

  void dismissStrongNotice(StrongNotice n) =>
      updateService.dismissStrongNotice(n);

  @override
  Future<void> refreshStrongNotice({bool force = false}) =>
      updateService.refreshStrongNotice(force: force);

  String get updatePkgAction => updateService.updatePkgAction;
  set updatePkgAction(String v) => updateService.updatePkgAction = v;

  String get updatePkgAsked => updateService.updatePkgAsked;
  set updatePkgAsked(String v) => updateService.updatePkgAsked = v;

  String get updatePkgWelcomeSeen => updateService.updatePkgWelcomeSeen;
  set updatePkgWelcomeSeen(String v) => updateService.updatePkgWelcomeSeen = v;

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
    preferencesCoordinator.scheduleSection(noticeRepository);
    _notify();
  }

  late final AdifExportRepositoryImpl adifExportRepository;

  double get filterLat {
    return mapSettings.filterLat;
  }

  set filterLat(double v) {
    mapSettings.filterLat = v;
  }

  double get filterLng {
    return mapSettings.filterLng;
  }

  set filterLng(double v) {
    mapSettings.filterLng = v;
  }

  int get filterRadius {
    return mapSettings.filterRadius;
  }

  set filterRadius(int v) {
    mapSettings.filterRadius = v;
  }

  int get heatLevel {
    return uiSettingsRepository.heatLevel;
  }

  set heatLevel(int v) {
    uiSettingsRepository.heatLevel = v;
  }

  bool get mapLabelsAlways {
    return uiSettingsRepository.mapLabelsAlways;
  }

  set mapLabelsAlways(bool v) {
    uiSettingsRepository.mapLabelsAlways = v;
  }

  int get mapRecentHours {
    return uiSettingsRepository.mapRecentHours;
  }

  set mapRecentHours(int v) {
    uiSettingsRepository.mapRecentHours = v;
  }

  @override
  int get mapFollowMode {
    return uiSettingsRepository.mapFollowMode;
  }

  set mapFollowMode(int v) {
    uiSettingsRepository.mapFollowMode = v;
  }

  String get myBaseCall => _baseCall(myCall);

  bool get filterFollow {
    return mapSettings.filterFollow;
  }

  set filterFollow(bool v) {
    mapSettings.filterFollow = v;
  }

  bool get userDisconnected {
    return linkOrchestrator.userDisconnected;
  }

  DateTime? _lastBoxFeed;

  DateTime? _lastBoxPushApp;
  DateTime? _lastBoxPushNear;

  bool get devMode => uiSettingsRepository.devMode;
  set devMode(bool v) => uiSettingsRepository.devMode = v;
  final Set<String> _demoCalls = {};

  bool get labLandscape => uiSettingsRepository.labLandscape;
  set labLandscape(bool v) => uiSettingsRepository.labLandscape = v;

  bool get sensorAssist {
    return uiSettingsRepository.sensorAssist;
  }

  set sensorAssist(bool v) {
    uiSettingsRepository.sensorAssist = v;
  }

  void setLabLandscape(bool v) => uiSettingsRepository.setLabLandscape(v);

  bool get _needMotion => sensorAssist || crashDetectEnabled;

  void setSensorAssist(bool v) {
    uiSettingsRepository.setSensorAssist(v);
  }

  Future<void> _applyOrientation() => uiSettingsRepository.applyOrientation();

  Future<void> unlockLandscape() => uiSettingsRepository.unlockLandscape();

  Future<void> restoreOrientation() =>
      uiSettingsRepository.restoreOrientation();

  bool get oobeDone => gateRepository.oobeDone;
  set oobeDone(bool v) => gateRepository.oobeDone = v;

  void completeOobe() => gateRepository.completeOobe();

  void restartOobe() {
    appLifecycleService.restartOobe();
  }

  void _performRestartOobe() {
    oobeDone = false;
    preferencesCoordinator.scheduleSection(gateRepository);
    _notify();
  }

  Future<void> factoryReset() {
    return maintenanceService.factoryReset();
  }

  Future<void> _performFactoryReset() async {
    _resetting = true;
    preferencesCoordinator.cancelPending();
    _cancelTimers();
    linkOrchestrator.plannedLinkChange(disconnecting: true);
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

    await preferencesCoordinator.resetAll();
    beaconEnabled = true;
    beaconAutoAsked = false;
    beaconArmed = false;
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
    locationRepository.loadExtGpsStandby(true);
    hrAlarmEnabled = true;
    hrAlarmHigh = 150;
    hrAlarmLow = 40;
    crashDetectEnabled = true;
    crashSensitivity = 'standard';
    emergencyTel = '120';
    beaconIncludeSteps = false;
    beaconIncludeSats = false;
    beaconIncludeDeskLoad = false;
    beaconAmbiguity = 0;
    notifStyle = 'plain';
    notifLiveText = 'default';
    beaconIncludeTripMileage = false;
    beaconIncludeTotalMileage = false;
    totalMileageKm = 0;
    beaconForceCoarse = false;
    autoStartMode = 0;
    appThemeRepository.reset();
    noticeRepository.reset();
    themeColor = '';
    mapSettings.reset();
    updateService.reset();
    adifExportRepository.reset();
    locationRepository.reset();
    clockModeRepository.reset();
    k10AutoFollow = false;
    k10AutoIntervalSec = 300;
    k10Mode = 'radio';
    k10AutoFeed = true;
    powerSaveRepository.reset();
    cloudSyncService.reset();
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    heatLevel = 1;
    mapLabelsAlways = false;
    mapRecentHours = 6;
    mapFollowMode = 0;
    stationCoordinator.reset();
    onlineWindowMin = 5;
    filterFollow = true;
    guideRepository.reset();
    packetSearchHistory.clear();
    serverHistory.clear();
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
    acnAccount = '';
    onAirOn = false;
    onAirFreq = '';
    onAirMode = 'FM';
    onAirExtra = '';
    onAirTtlMinutes = 30;
    onAirMaxKm = 0;
    satelliteCoordinator.reset();
    acnPassword = '';
    acnLogin = null;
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

    myTrack.clear();
    beaconMarks.clear();
    messagingCoordinator.reset();
    groupChatCoordinator.reset();
    strategyCoordinator.reset();
    logStore.clear();
    _lastBoxFeed = null;
    _lastBoxPushApp = null;
    _lastBoxPushNear = null;
    acnRx = 0;
    myHr = null;
    myHrAt = null;
    subscriptionRepository.reset();
    _bumpStationsVersion();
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
      await credentialStore.clearAll();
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

    oobeDone = false;
    _resetting = false;
    _startTimers();
    reloadTick++;
    _log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
    _notify();
  }

  bool get initialized => gateRepository.initialized;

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

  @override
  bool get applyFilterToMap => stationCoordinator.applyFilterToMap;
  @override
  set applyFilterToMap(bool v) => stationCoordinator.applyFilterToMap = v;

  @override
  Set<TypeGroup> get mapHiddenTypes => stationCoordinator.mapHiddenTypes;

  @override
  bool get mapOnlyOnAir => stationCoordinator.mapOnlyOnAir;
  @override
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

  @override
  void setReceiveCountries(List<String> countries) {
    receiveCountries
      ..clear()
      ..addAll(countries);
  }

  @override
  void setReceiveOthers(bool v) => stationCoordinator.setReceiveOthers(v);

  @override
  @override
  bool stationAllowedFor(Station s) => stationCoordinator.stationAllowedFor(s);

  @override
  void toggleMapHiddenType(TypeGroup g) =>
      stationCoordinator.toggleMapHiddenType(g);

  @override
  void clearMapHiddenTypes() => stationCoordinator.clearMapHiddenTypes();

  void setStationFilter(StationFilter f) =>
      stationCoordinator.setStationFilter(f);

  @override
  void setApplyFilterToMap(bool v) =>
      stationCoordinator.setApplyFilterToMap(v);

  @override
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

  @override
  Future<AcnSyncResult> syncAcnStations() =>
      stationCoordinator.syncAcnStations();

  void clearPackets() => stationCoordinator.clearPackets();

  void clearStations() => stationCoordinator.clearStations();

  void _bumpStationsVersion() => stationCoordinator.bumpStationsVersion();

  @override
  List<AprsMsg> get messages => messagingCoordinator.messages;

  @override
  List<ChatGroup> get chatGroups => groupChatCoordinator.chatGroups;

  Map<String, StrategyItem> get strategyItems =>
      strategyCoordinator.strategyItems;

  @override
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

  List<TrackPt> get myTrack => locationRepository.myTrack;

  @override
  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  LocService get loc => locationRepository.loc;
  @override
  AprsConnector get aprs {
    return linkOrchestrator.aprs;
  }

  AprsConnector get acnLink {
    return linkOrchestrator.acnLink;
  }

  AcnClient get acn {
    return linkOrchestrator.acn;
  }

  @override
  AcnInfo? get acnInfo {
    return linkOrchestrator.acnInfo;
  }

  set acnInfo(AcnInfo? v) => linkOrchestrator.acnInfo = v;

  @override
  Future<void> fetchAcnInfo() async {
    await linkOrchestrator.fetchAcnInfo();
  }

  @override
  bool get acnOn => enabledSources.contains(srcAcn);

  String get acnServer => linkOrchestrator.acnServer;
  set acnServer(String v) => linkOrchestrator.acnServer = v;

  int get acnPort => linkOrchestrator.acnPort;
  set acnPort(int v) => linkOrchestrator.acnPort = v;

  int get acnHttpPort => linkOrchestrator.acnHttpPort;
  set acnHttpPort(int v) => linkOrchestrator.acnHttpPort = v;

  @override
  bool get acnConnected => isUp(srcAcn);

  @override
  int get acnRx {
    return linkOrchestrator.acnRx;
  }

  set acnRx(int v) => linkOrchestrator.acnRx = v;

  String get acnAccount => linkOrchestrator.acnAccount;
  set acnAccount(String v) => linkOrchestrator.acnAccount = v;

  String get acnPassword => linkOrchestrator.acnPassword;
  set acnPassword(String v) => linkOrchestrator.acnPassword = v;

  String get acnPasscode => linkOrchestrator.acnPasscode;
  set acnPasscode(String v) => linkOrchestrator.acnPasscode = v;

  @override
  String? get acnLogin {
    return linkOrchestrator.acnLogin;
  }

  set acnLogin(String? v) => linkOrchestrator.acnLogin = v;

  RigLink get rigLink => rigController.rigLink;
  bool get rigOn => rigController.rigOn;
  set rigOn(bool v) => rigController.rigOn = v;
  String get rigHost => rigController.rigHost;
  set rigHost(String v) => rigController.rigHost = v;
  int get rigPort => rigController.rigPort;
  set rigPort(int v) => rigController.rigPort = v;
  bool get rigConnected => rigController.rigConnected;
  bool get rigBusy => rigController.rigBusy;
  String get rigError => rigController.rigError;
  String get rigInfo => rigController.rigInfo;
  int? get rigFreqHz => rigController.rigFreqHz;
  String get rigMode => rigController.rigMode;
  bool get rigPtt => rigController.rigPtt;

  RigDaemon get rigDaemon => rigController.rigDaemon;
  bool get rigLocalOn => rigController.rigLocalOn;
  set rigLocalOn(bool v) => rigController.rigLocalOn = v;
  bool get rigReuseExisting => rigController.rigReuseExisting;
  set rigReuseExisting(bool v) => rigController.rigReuseExisting = v;
  int get rigLocalModel => rigController.rigLocalModel;
  set rigLocalModel(int v) => rigController.rigLocalModel = v;
  String get rigLocalDevice => rigController.rigLocalDevice;
  set rigLocalDevice(String v) => rigController.rigLocalDevice = v;
  int get rigLocalBaud => rigController.rigLocalBaud;
  set rigLocalBaud(int v) => rigController.rigLocalBaud = v;
  String get rigLocalPttType => rigController.rigLocalPttType;
  set rigLocalPttType(String v) => rigController.rigLocalPttType = v;
  int get rigLocalPort => rigController.rigLocalPort;
  set rigLocalPort(int v) => rigController.rigLocalPort = v;
  bool get rigDaemonBusy => rigController.rigDaemonBusy;
  RigDaemonError get rigDaemonError => rigController.rigDaemonError;
  bool get rigKeyTx => rigController.rigKeyTx;
  set rigKeyTx(bool v) => rigController.rigKeyTx = v;
  int get rigTxFreqHz => rigController.rigTxFreqHz;
  set rigTxFreqHz(int v) => rigController.rigTxFreqHz = v;
  String get rigTxMode => rigController.rigTxMode;
  set rigTxMode(String v) => rigController.rigTxMode = v;

  bool isRfHeard(Station s) =>
      s.heardVia == srcTnc || s.heardVia == srcAudio;


  List<String> get miniItems => uiSettingsRepository.miniItems;
  set miniItems(List<String> v) => uiSettingsRepository.miniItems = v;

  String get miniStyle => uiSettingsRepository.miniStyle;
  set miniStyle(String v) => uiSettingsRepository.miniStyle = v;

  static const List<String> kMiniItemIds = UiSettingsRepositoryImpl.kMiniItemIds;

  static const List<String> kMiniStyles = UiSettingsRepositoryImpl.kMiniStyles;

  bool miniHas(String id) => uiSettingsRepository.miniHas(id);

  void toggleMiniItem(String id) => uiSettingsRepository.toggleMiniItem(id);

  void setMiniStyle(String v) => uiSettingsRepository.setMiniStyle(v);

  TimerHandle? _simTimer;

  late final TickService tickService;
  late final ValueNotifier<int> tick = tickService.tick;
  late final DesktopMetricsMonitor desktopMetricsMonitor =
      DesktopMetricsMonitor(
    enabled: () => beaconCoordinator.beaconIncludeDeskLoad,
    timers: _timers,
  );
  Future<void> _restorePreferences() async {
    await preferencesCoordinator.loadAll();
    locationRepository.applyLoadedSampling();
    applySavedTheme();
    gateRepository.markInitialized();
    _applyOrientation();
    _notify();
    unawaited(stationCoordinator.loadStationsSoon(preferencesDao));
    if (rigLocalOn) unawaited(startRigDaemon());
    unawaited(_runStartupRechecks());
  }

  Future<void> _runStartupRechecks() async {
    await _runStartupCheck(recheckBlacklist);
    await _runStartupCheck(recheckMinVersion);
    await _runStartupCheck(recheckAgentAllow);
    await _runStartupCheck(refreshUpdateChannels);
    await _runStartupCheck(refreshStrongNotice);
  }

  Future<void> _runStartupCheck(Future<void> Function() check) async {
    try {
      await check().timeout(const Duration(milliseconds: 400), onTimeout: () {});
    } catch (e) {
      _log(LogLevel.warn, '启动', '后台检查失败：$e');
    }
  }

  VoidCallback _sectionPersist(PersistableSection Function() section) {
    return () {
      preferencesCoordinator.scheduleSection(section());
    };
  }

  AppCallbacks _callbacksFor(PersistableSection Function() section) {
    return AppCallbacks(
      notify: _notify,
      notifyRx: _notifyRx,
      persist: _sectionPersist(section),
      log: _log,
    );
  }

  @override
  void persist() => preferencesCoordinator.schedulePersist();

  Future<void> persistNow() => preferencesCoordinator.persistNow();

  Future<KeyValueStore?> _openCoordinatorStore() async {
    try {
      await preferencesDao.ensureReady();
      return preferencesDao;
    } catch (_) {
      return null;
    }
  }

  void _onChatGroupsChanged() {
    linkOrchestrator.onChatGroupsChanged();
  }

  void _recordHeard(String line, String call, String? source) {
    _heard.heard(call);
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

  late final AppLifecycleService appLifecycleService;
  late final MaintenanceService maintenanceService;
  final PreferencesDao preferencesDao;
  late final CredentialStore credentialStore;
  late final SatelliteSettingsRepository satelliteSettings;
  late final PrefWriteCache _prefWriter;
  late final PreferencesCoordinator preferencesCoordinator;
  late final IdentityRepositoryImpl identityRepository;
  late final UiSettingsRepositoryImpl uiSettingsRepository;
  late final GateRepositoryImpl gateRepository;
  late final HealthAndSafetyCoordinator healthCoordinator;
  late final RigControllerImpl rigController;
  late final BoxTelemetryCoordinator boxCoordinator;
  late final LinkOrchestrator linkOrchestrator;
  late final RfRelayAndIgateCoordinator rfRelayAndIgateCoordinator;
  late final BeaconCoordinator beaconCoordinator;
  late final ForegroundNotificationCoordinator notificationCoordinator;
  late final SubscriptionRepositoryImpl subscriptionRepository;

  AppContainer({
    PacketRepository? packetRepository,
    PreferencesDao? preferencesDao,
    SecureKeyValueStore? secureKeyValueStore,
    SatelliteSettingsRepository? satelliteSettings,
    K10Link? k10Link,
    TncLink? tncLink,
    AudioLink? audioLink,
    bool skipTimers = false,
    Clock? clock,
    TimerFactory? timers,
  })  : _ownsPacketRepository = packetRepository == null,
        packetRepository =
            packetRepository ?? PacketRepositoryImpl(createPacketDao()),
        preferencesDao = preferencesDao ?? PreferencesDao(),
        _clock = clock ?? const SystemClock(),
        _timers = timers ?? const SystemTimerFactory(),
        _skipTimers = skipTimers {
    credentialStore = CredentialStore(
      secure: secureKeyValueStore ?? FlutterSecureKeyValueStore(),
      prefs: this.preferencesDao,
    );
    tickService = TickService(timers: _timers);
    appLifecycleService = AppLifecycleService(
      closeToTray: () => uiSettingsRepository.closeToTray,
      setCloseToTray: (v) => uiSettingsRepository.setCloseToTray(v),
      isDisposed: () => _disposed,
      shutdownForExit: _performShutdownForExit,
      restartOobe: _performRestartOobe,
    );
    maintenanceService = MaintenanceService(
      clearAllData: _performClearAllData,
      factoryReset: _performFactoryReset,
    );
    this.satelliteSettings = satelliteSettings ??
        SatelliteSettingsRepository(this.preferencesDao);
    _prefWriter = PrefWriteCache(this.preferencesDao);
    identityRepository = IdentityRepositoryImpl(
      onPersist: _sectionPersist(() => identityRepository),
      onChanged: _notify,
      beaconSymbolNow: () => this.beaconSymbolNow,
    );
    gateRepository = GateRepositoryImpl(
      identity: identityRepository,
      appVersion: appVersion,
      onToggleConnect: () => linkOrchestrator.toggleConnect(),
      onShutdownForExit: shutdownForExit,
      onLog: _log,
      onPersist: _sectionPersist(() => gateRepository),
      onChanged: _notify,
      onUpdateNotification: _updateNotification,
      onOobeCompleted: () => unawaited(locationRepository.requestLocationAfterOobe()),
      onConsentRevoked: (s) {
        if (s == ConsentScope.rf) k10.stopAutoBeacon();
        if (s == ConsentScope.rf || s == ConsentScope.igate) {
          rfRelayAndIgateCoordinator.clearRfSession();
          igateEnabled = false;
          igateTwoWay = false;
          preferencesCoordinator.scheduleSection(rfRelayAndIgateCoordinator);
        }
        if (!consentSatisfied) beaconArmed = false;
      },
    );
    uiSettingsRepository = UiSettingsRepositoryImpl(
      legacy: _UiSettingsLegacyAdapter(this),
      onPersist: _sectionPersist(() => uiSettingsRepository),
      onChanged: _notify,
      onApplyTheme: applySavedTheme,
      onUpdateNotification: _updateNotification,
      onLocaleChanged: TranslateService.instance.setUiLocale,
      onPerfModeChanged: (bad) {
        C.perfMode = bad;
        _log(
          LogLevel.info,
          '性能',
          bad ? '掉帧偏多，已关闭磨砂与脉冲动画' : '帧率恢复，已回到常规渲染',
        );
      },
      onSensorAssistChanged: (v) {
        if (loc.running) {
          unawaited(MotionService.instance.start(motion: _needMotion));
        }
      },
      onThemeColorChanged: (v) {
        final tc = ThemeController.instance;
        final a = tc.active;
        if (a.overridesColor('primary') && !a.builtin) {
          a.colors['primary'] = v;
          tc.upsert(a);
        }
        applySavedTheme();
      },
    );
    preferencesCoordinator = PreferencesCoordinator(
      prefs: this.preferencesDao,
      writer: _prefWriter,
      sections: [
        identityRepository,
        uiSettingsRepository,
        gateRepository,
      ],
      onLog: _log,
      canPersist: () => !_disposed && !_resetting,
    );
    rigController = RigControllerImpl(
      onPersist: _sectionPersist(() => rigController),
      onChanged: _notify,
      onLog: _log,
    );
    preferencesCoordinator.register(rigController);
    subscriptionRepository = SubscriptionRepositoryImpl(
      host: SubscriptionHostAdapter(
        fullCall: () => myFullCall,
        isDisposed: () => _disposed,
        isResetting: () => _resetting,
        callbacks: _callbacksFor(() => subscriptionRepository),
        showNotification: (title, text, id) =>
            loc.showSubscriptionNotification(title, text, id),
        l10n: () => l10n,
      ),
    );
    preferencesCoordinator.register(subscriptionRepository);
    locationRepository = LocationRepositoryImpl(
      host: this,
      clock: _clock,
      timers: _timers,
    );
    linkOrchestrator = LinkOrchestrator(
      credentials: credentialStore,
      clock: _clock,
      timers: _timers,
      k10: k10Link,
      tnc: tncLink,
      audio: audioLink,
      pttHook: rigController,
      linkSignal: linkSignal,
      locationRepository: locationRepository,
      getL10n: () => l10n,
      onPersist: _sectionPersist(() => linkOrchestrator),
      onUpdateNotification: _updateNotification,
      onReloadUi: reloadUi,
      onBeforeRxNotify: _bumpStationsVersion,
      onDeviceRegistryReady: _bumpStationsVersion,
      onLog: _log,
      onBumpAchievement: (k) => AchievementCenter.instance.bump(k),
      onPushPacket: (p) => stationCoordinator.pushPacket(p),
      onBumpPacketsTx: () => stationCoordinator.packetsTx++,
      onClearPackets: () => stationCoordinator.clearPackets(),
      onSyncAcnStations: () => stationCoordinator.syncAcnStations(),
      isAcnSyncing: () => stationCoordinator.acnSyncing,
      getAcnLast: () => stationCoordinator.acnLast,
      onDropSyncSessionIfMoved: (oldServer, [oldPort]) =>
          cloudSyncService.dropSyncSessionIfMoved(oldServer, oldPort),
      getCloudSyncOn: () => this.cloudSyncOn,
      getBattery: () => this.battery,
      getMyCall: () => this.myCall,
      getMyFullCall: () => this.myFullCall,
      getAprsStatusText: () => this.aprsStatusText,
      onSetAprsStatusText: setAprsStatusText,
      getFilterString: () => this.filterString,
      getDataNoticeAccepted: () => this.dataNoticeAccepted,
      onRequestDataNotice: () => gateRepository.requestDataNotice(),
      getInstallMarkSent: () => this.installMarkSent,
      onMarkInstallSent: () => identityRepository.markInstallSent(),
      onEnsureConsent: (want, {then}) =>
          gateRepository.ensureConsent(want, then: then),
      onHasConsent: (s) => gateRepository.hasConsent(s),
      getBlacklistHit: () => gateRepository.blacklistHit,
      getVersionBlocked: () => gateRepository.versionBlocked,
      getSatelliteMode: () => this.satelliteMode,
      getSatPath: () => this.satPath,
      getBeaconEnabled: () => this.beaconEnabled,
      onSetBeaconEnabled: (v, [save = true]) => setBeaconEnabled(v),
      onSetBeaconArmed: (v) => beaconCoordinator.beaconArmed = v,
      onBumpBeaconsSent: () => beaconCoordinator.beaconsSent++,
      getStations: () => this.stations,
      onUpsertStation: (call, pos, {raw, toCall}) =>
          stationCoordinator.upsertStation(call, pos, raw: raw, toCall: toCall),
      onParseIncomingMessage: (src, body) =>
          messagingCoordinator.parseIncomingMessage(src, body),
      onSendSsidCommand: (call, cmd) =>
          messagingCoordinator.sendSsidCommand(call, cmd),
      onFlushPendingTx: () => messagingCoordinator.flushPendingTx(),
      onClearPendingTx: () => messagingCoordinator.clearPendingTx(),
      onStopAllMsgResend: () => messagingCoordinator.stopAllMsgResend(),
      onClearRfSession: () => rfRelayAndIgateCoordinator.clearRfSession(),
      onRfSessionEnded: (src) => rfRelayAndIgateCoordinator.rfSessionEnded(src),
      onNoteRfTx: (raw) => rfRelayAndIgateCoordinator.noteRfTx(raw),
      onNoteK10Tx: (preview, {required kind, required info}) =>
          rfRelayAndIgateCoordinator.noteK10Tx(preview, kind: kind, info: info),
      onRecordRfRelay: (ev) => rfRelayAndIgateCoordinator.recordRfRelay(ev),
      getRfEpoch: () => rfRelayAndIgateCoordinator.rfEpoch,
      onClearK10Acks: () => rfRelayAndIgateCoordinator.clearK10Acks(),
      onClearIgateDedupe: () => rfRelayAndIgateCoordinator.clearIgateDedupe(),
    );
    linkOrchestrator.addListener(_notify);
    preferencesCoordinator.register(linkOrchestrator);
    rfRelayAndIgateCoordinator = RfRelayAndIgateCoordinator(
      wireK10OnInit: false,
      clock: _clock,
      timers: _timers,
      k10: linkOrchestrator.k10,
      tnc: linkOrchestrator.tnc,
      audio: linkOrchestrator.audio,
      inboundRawFrames: linkOrchestrator.inboundRawFrames,
      inboundWaypoints: linkOrchestrator.inboundWaypoints,
      sessionEndedSources: linkOrchestrator.sessionEndedSources,
      myFullCall: () => this.myFullCall,
      isBlacklistBlocked: () => gateRepository.blacklistHit != null,
      hasConsent: (s) => gateRepository.hasConsent(s),
      onEnsureRfConsent: ([then]) => ensureRfConsent(then),
      onEnsureIgateConsent: ([then]) => ensureIgateConsent(then),
      isPasscodeInvalid: () => linkOrchestrator.passcodeInvalid,
      onSetPasscodeInvalid: (v) => linkOrchestrator.passcodeInvalid = v,
      isUp: (s) => linkOrchestrator.isUp(s),
      isPkwdwplOn: () => linkOrchestrator.pkwdwplOn,
      isAprsIsOn: () => linkOrchestrator.aprsIsOn,
      activeRfSource: () => linkOrchestrator.activeRfSource,
      isUsingRf: () => linkOrchestrator.usingRf,
      isUsingK10: () => linkOrchestrator.usingK10,
      pathFor: (s) => linkOrchestrator.pathFor(s),
      destHeader: () => linkOrchestrator.destHeader,
      isConnConnected: () => linkOrchestrator.connConnected,
      onSetConnUnverified: () => linkOrchestrator.setConnUnverified(),
      isResetting: () => _resetting,
      isUserDisconnected: () => linkOrchestrator.userDisconnected,
      isPermanentlyDown: (s) => linkOrchestrator.permanentlyDown(s),
      isConnectingAll: () => linkOrchestrator.connectingAll,
      dataSource: () => linkOrchestrator.dataSource,
      onSetDataSource: (v) => linkOrchestrator.dataSource = v,
      dataSourceMsg: () => linkOrchestrator.dataSourceMsg,
      onSetDataSourceMsg: (v) => linkOrchestrator.dataSourceMsg = v,
      posTxExtra: () => linkOrchestrator.posTxExtra,
      onSetPosTxExtra: (v) => linkOrchestrator.posTxExtra = v,
      enabledSources: () => linkOrchestrator.enabledSources,
      onAddEnabledSource: (s) => linkOrchestrator.enabledSources.add(s),
      onRemoveEnabledSource: (s) => linkOrchestrator.enabledSources.remove(s),
      isBeaconEnabled: () => this.beaconEnabled,
      onSetBeaconEnabled: (v, [save = true]) => setBeaconEnabled(v),
      beaconAmbiguity: () => this.beaconAmbiguity,
      isRfBeaconEnabled: () => this.rfBeaconEnabled,
      isAutoAckEnabled: () => _autoAckEnabled,
      onClearPendingMsgTx: () => messagingCoordinator.clearPendingTx(),
      onSetK10GlobalTxArmed: (v) => linkOrchestrator.k10GlobalTxArmed = v,
      onK10ModeChanged: (v) => linkOrchestrator.k10Mode = v,
      onSetConnected: (v) => linkOrchestrator.connected = v,
      messages: () => this.messages,
      findChatGroupName: (id) =>
          groupChatCoordinator.chatGroups.where((g) => g.id == id).firstOrNull?.name,
      onParseIncomingMessage: (src, body) =>
          messagingCoordinator.parseIncomingMessage(src, body),
      myPositionReportable: () => this.myPositionReportable,
      myLat: () => this.myLat,
      myLng: () => this.myLng,
      myAlt: () => this.myAlt,
      isMyFixCoarse: () => this.myFixCoarse,
      isBeaconForceCoarse: () => this.beaconForceCoarse,
      locationMode: () => locationRepository.locationMode,
      onSendAprs: (raw) => linkOrchestrator.sendAprs(raw),
      onSendRawMsg: (raw, {onK10Result}) =>
          linkOrchestrator.sendRawMsg(raw, onK10Result: onK10Result),
      onPushPacket: (p) => stationCoordinator.pushPacket(p),
      onIncrementPacketsTx: () => stationCoordinator.packetsTx++,
      onIncrementBeaconsSent: () => beaconCoordinator.beaconsSent++,
      onSetLastTx: (t) => linkOrchestrator.lastTx = t,
      onGuardDeviceConnect: (s) => linkOrchestrator.guardDeviceConnect(s),
      onDeviceBoundBy: (id) => linkOrchestrator.deviceBoundBy(id),
      onSetLinkUp: (s, up) => linkOrchestrator.setLinkUp(s, up),
      onK10AprsLine: (line, {required rf, required source}) =>
          stationCoordinator.onAprsLine(line, rf: rf, source: source),
      onRefreshConnected: () => linkOrchestrator.refreshConnected(),
      onRefreshFilter: _refreshFilter,
      onPersist: _sectionPersist(() => rfRelayAndIgateCoordinator),
      onUpdateNotification: _updateNotification,
      onNotifyRx: _notifyRx,
      onReloadUi: reloadUi,
      onLog: _log,
      l10n: () => l10n,
      isAppInBackground: () =>
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.inactive,
      onShowMessageNotification: (src, text, {group}) =>
          loc.showMessageNotification(group != null ? '群·$group' : src, text),
    );
    rfRelayAndIgateCoordinator.addListener(_notify);
    preferencesCoordinator.register(rfRelayAndIgateCoordinator);
    beaconCoordinator = BeaconCoordinator(
      prefs: this.preferencesDao,
      isDisposed: () => _disposed,
      myPositionReportable: () => this.myPositionReportable,
      connected: () => this.connected,
      myHasFix: () => this.myHasFix,
      myLat: () => this.myLat,
      myLng: () => this.myLng,
      myAlt: () => this.myAlt,
      mySpeed: () => this.mySpeed,
      myFixCoarse: () => this.myFixCoarse,
      myCourse: () => this.myCourse,
      myHr: () => this.myHr,
      mySats: () => this.mySats,
      myGrid: () => this.myGrid,
      myCall: () => this.myCall,
      myFullCall: () => this.myFullCall,
      mySymbol: () => this.mySymbol,
      myComment: () => this.myComment,
      txPath: () => this.txPath,
      locationMode: () => locationRepository.locationMode,
      nmeaGpsSupplying: () => this.nmeaGpsSupplying,
      garminSupplying: () => garmin.on && garmin.fresh,
      usingK10: () => this.usingK10,
      usingRf: () => this.usingRf,
      usingTnc: () => this.usingTnc,
      usingAudio: () => this.usingAudio,
      k10GlobalTxReady: () => rfRelayAndIgateCoordinator.k10GlobalTxReady,
      tncRfBeacon: () => tnc.config.rfBeacon,
      audioRfBeacon: () => audio.config.rfBeacon,
      enableTncRfBeacon: () async {
        tnc.config.rfBeacon = true;
        await tnc.persistConfig();
      },
      enableAudioRfBeacon: () async {
        audio.config.rfBeacon = true;
        await audio.save();
      },
      dataSource: () => this.dataSource,
      sourceName: (s) => linkOrchestrator.sourceName(s),
      aprsIsOn: () => this.aprsIsOn,
      acnOn: () => this.acnOn,
      isUp: (s) => linkOrchestrator.isUp(s),
      oobeDone: () => this.oobeDone,
      anyLinkUp: () => this.anyLinkUp,
      toggleConnect: linkOrchestrator.toggleConnect,
      consentSatisfied: () => this.consentSatisfied,
      ensureBeaconConsent: ({then}) =>
          gateRepository.ensureConsent(beaconConsentScopes, then: then),
      ensureRfConsent: ([then]) => ensureRfConsent(then),
      sendRaw: (raw) => linkOrchestrator.sendRaw(raw),
      sendVia: (src, raw) => linkOrchestrator.sendVia(src, raw),
      pushPacket: (p) => stationCoordinator.pushPacket(p),
      markLastTxNow: () => linkOrchestrator.lastTx = DateTime.now(),
      onK10FollowBeacon: rfRelayAndIgateCoordinator.k10FollowBeacon,
      setConnStatus: (phase, {arg = '', seconds = 0}) =>
          linkOrchestrator.setConnStatus(phase, arg: arg, seconds: seconds),
      battery: () => this.battery,
      stepsToday: () => this.stepsToday,
      satQso: () => satelliteCoordinator.satQso,
      stations: () => this.stations,
      chatGroups: () => this.chatGroups,
      stationAllowedFor: (s) => stationCoordinator.stationAllowedFor(s),
      mapType: () => mapSettings.mapType,
      coordDatum: () => this.coordDatum,
      coordFmt: () => this.coordFmt,
      tileCacheOn: () => mapSettings.tileCacheOn,
      offlineOnly: () => mapSettings.offlineOnly,
      l10n: () => l10n,
      log: _log,
      onPersist: _sectionPersist(() => beaconCoordinator),
      onChanged: _notify,
      onUpdateNotification: _updateNotification,
      clock: _clock,
      timers: _timers,
    );
    beaconCoordinator.addListener(_notify);
    beaconCoordinator.addListener(desktopMetricsMonitor.sync);
    preferencesCoordinator.register(beaconCoordinator);
    notificationCoordinator = ForegroundNotificationCoordinator(
      loc: () => loc,
      sink: NotificationSinkAdapter(loc: () => loc),
      isDisposed: () => _disposed,
      ensureLocationRunning: ensureLocationRunning,
      refreshStrongNotice: ({force = false}) =>
          updateService.refreshStrongNotice(force: force),
      toggleConnect: linkOrchestrator.toggleConnect,
      refreshBattery: ({force = false}) => _refreshBattery(force: force),
      l10n: () => l10n,
      myHasFix: () => this.myHasFix,
      myLat: () => this.myLat,
      myLng: () => this.myLng,
      myGrid: () => this.myGrid,
      mySpeed: () => this.mySpeed,
      myAlt: () => this.myAlt,
      myCourse: () => this.myCourse,
      myHr: () => this.myHr,
      myHrAt: () => this.myHrAt,
      battery: () => this.battery,
      tripMileageKm: () => this.tripMileageKm,
      nextBeaconIn: () => beaconCoordinator.nextBeaconIn,
      beaconPhase: () => beaconCoordinator.beaconPhase,
      beaconSecondsLeft: () => beaconCoordinator.beaconSecondsLeft,
      beaconEnabled: () => this.beaconEnabled,
      rfBeaconEnabled: () => this.rfBeaconEnabled,
      stations: () => this.stations,
      nearbyStationCount: nearbyStationCount,
      filterRadius: () => this.filterRadius,
      enabledSources: () => this.enabledSources,
      isUp: (s) => linkOrchestrator.isUp(s),
      connected: () => this.connected,
      connecting: () => this.connecting,
      readOnlyMode: () => this.readOnlyMode,
      usingTnc: () => this.usingTnc,
      usingAudio: () => this.usingAudio,
      isIcomLanTx: () => this.isIcomLanTx,
      aprsIsOn: () => this.aprsIsOn,
      pkwdwplOn: () => this.pkwdwplOn,
      icomLanOn: () => this.icomLanOn,
      audio: () => audio,
      tncRxFrames: () => tnc.rxFrames,
      tncTxFrames: () => tnc.txFrames,
      pkwdwplRxFrames: () => pkwdwpl.rxFrames,
      myFullCall: () => this.myFullCall,
      online: () => this.online,
      packetsRx: () => this.packetsRx,
      packetsTx: () => this.packetsTx,
      unreadMessages: () => this.unreadMessages,
      hrAlarm: () => this.hrAlarm,
      crashAlarm: () => this.crashAlarm,
      onPersist: _sectionPersist(() => notificationCoordinator),
      onChanged: _notify,
      timers: _timers,
    );
    notificationCoordinator.addListener(_notify);
    preferencesCoordinator.register(notificationCoordinator);
    healthCoordinator = HealthAndSafetyCoordinator(
      locationRepository: locationRepository,
      prefs: this.preferencesDao,
      stations: () => this.stations,
      myFullCall: () => myFullCall,
      needMotion: () => _needMotion,
      shouldPollBattery: () =>
          beaconIncludeBattery || box.config.enabled || notifLiveText == 'batt',
      isPowerSave: () => powerSave,
      sendMessage: sendMessage,
      l10n: () => l10n,
      log: _log,
      onPersist: _sectionPersist(() => healthCoordinator),
      onChanged: _notify,
      getBeaconIncludeHr: () => beaconCoordinator.beaconIncludeHr,
      setBeaconIncludeHr: beaconCoordinator.setBeaconIncludeHr,
      getBeaconIncludeSteps: () => beaconCoordinator.beaconIncludeSteps,
      setBeaconIncludeSteps: beaconCoordinator.setBeaconIncludeSteps,
    );
    preferencesCoordinator.register(healthCoordinator);
    boxCoordinator = BoxTelemetryCoordinator(
      box: linkOrchestrator.box,
      myPositionReportable: () => this.myPositionReportable,
      myHasFix: () => myHasFix,
      myLat: () => myLat,
      myLng: () => myLng,
      myAlt: () => myAlt,
      mySpeed: () => mySpeed,
      myCourse: () => myCourse,
      myAccuracy: () => myAccuracy,
      isAprsIsUp: () => isUp(srcAprsIs),
      unreadMessages: () => unreadMessages,
      myHr: () => myHr,
      batteryLevel: () => battery,
      tripMileageKm: () => tripMileageKm,
      totalMileageKm: () => totalMileageKm,
      nextBeaconSec: _boxUploadInSec,
      beaconIntervalSec: () => this.beaconIntervalNow,
      stepsToday: () => stepsToday,
      crashDetectEnabled: () => crashDetectEnabled,
      nearbyRows: _buildBoxNearRows,
      isUserDisconnected: () => linkOrchestrator.userDisconnected,
      onAdoptBoxLink: linkOrchestrator.adoptBoxLink,
      onGuardDeviceConnect: linkOrchestrator.guardDeviceConnect,
      onReloadUi: reloadUi,
      onDeviceBoundBy: linkOrchestrator.deviceBoundBy,
      onSetLinkUp: linkOrchestrator.setLinkUp,
      onScheduleReconnectIfNeeded: linkOrchestrator.scheduleReconnectIfNeeded,
      onNotifyRx: _notifyRx,
      onLog: _log,
    );
    appThemeRepository = AppThemeRepositoryImpl(
      material: () => this.uiMaterialValue,
      layout: () => this.uiLayoutValue,
      liteMode: () => this.liteMode,
      lightMode: () => this.lightMode,
      primary: () => this.themeColorValue,
      onPersist: _sectionPersist(() => appThemeRepository),
      onNotify: _notify,
    );
    linkTestRepository = LinkTestRepositoryImpl(
      audio: linkOrchestrator.audio,
      tnc: linkOrchestrator.tnc,
      connected: () => this.connected,
      usingK10: () => this.usingK10,
      myFullCall: () => this.myFullCall,
      txPath: () => this.txPath,
      dataSource: () => this.dataSource,
      sendVia: linkOrchestrator.sendVia,
      onSent: _onLinkTestFrameSent,
    );
    adifExportRepository = AdifExportRepositoryImpl(
      messages: () => this.messages,
      chatGroups: () => this.chatGroups,
      stations: () => this.stations,
      onPersist: () {
        preferencesCoordinator.scheduleSection(adifExportRepository);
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
        preferencesCoordinator.scheduleSection(clockModeRepository);
        _notify();
      },
    );
    powerSaveRepository = PowerSaveRepositoryImpl(
      onPersist: () {
        preferencesCoordinator.scheduleSection(powerSaveRepository);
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
      identity: identityRepository,
      position: locationRepository,
      events: StationEventSinkAdapter(
        callbacks: _callbacksFor(() => stationCoordinator),
        onStationsChanged: _onStationsChanged,
        onSubscriptionsNoted: _noteSubscriptions,
        refreshFilter: _refreshFilter,
        myTrack: () => myTrack,
        preferencesDao: this.preferencesDao,
        openCoordinatorStore: _openCoordinatorStore,
        disposed: () => _disposed,
        recordHeard: _recordHeard,
        activeHeardSet: () => _heard.active(),
      ),
      gate: rfRelayAndIgateCoordinator,
      acn: AcnPortAdapter(
        client: () => linkOrchestrator.acn,
        server: () => acnServer,
        account: () => acnAccount,
        password: () => acnPassword,
        acnError: _acnError,
        onServerLine: (line) => linkOrchestrator.noteAcnServerLine(line),
        onBumpRx: () {
          linkOrchestrator.acnRx++;
        },
        onResetRx: () {
          linkOrchestrator.acnRx = 0;
        },
      ),
      packetRepository: packetRepository,
      subscriptions: subscriptionRepository,
      clock: _clock,
      timers: _timers,
    );
    _inboundLinesSub = linkOrchestrator.inboundLines.listen((ev) {
      if (_disposed) return;
      if (ev.fromAcn) {
        stationCoordinator.onAprsLine(
          ev.line,
          rf: false,
          source: srcAcn,
          fromAcn: true,
        );
        return;
      }
      stationCoordinator.onAprsLine(
        ev.line,
        rf: ev.rf,
        source: ev.source,
      );
      rfRelayAndIgateCoordinator.handleServerLine(
        ev.line,
        rf: ev.rf,
        source: ev.source,
      );
    });
    final stationDirectoryPort = StationDirectoryAdapter(
      stationList: () => this.stations,
      onBumpStationsVersion: _bumpStationsVersion,
      onSaveStations: stationCoordinator.saveStations,
    );
    final storePort = CoordinatorStoreAdapter(_openCoordinatorStore);
    messagingCoordinator = MessagingCoordinator(
      identity: identityRepository,
      transport: linkOrchestrator,
      events: MessagingEventSinkAdapter(
        callbacks: _callbacksFor(() => messagingCoordinator),
        newMessage: _emitNewMessage,
      ),
      host: MessagingHostAdapter(
        isAcnOn: () => acnOn,
        isAcnConnected: () => this.acnConnected,
        isDisposed: () => _disposed,
        isResetting: () => _resetting,
        l10n: () => l10n,
        ensureLocationRunning: ensureLocationRunning,
        sendBeacon: sendBeacon,
        setBeaconEnabled: setBeaconEnabled,
      ),
      stations: stationDirectoryPort,
      store: storePort,
      clock: _clock,
      timers: _timers,
    );
    groupChatCoordinator = GroupChatCoordinator(
      identity: identityRepository,
      transport: linkOrchestrator,
      messageTx: messagingCoordinator,
      events: GroupChatEventSinkAdapter(
        callbacks: _callbacksFor(() => groupChatCoordinator),
        groupsChanged: _onChatGroupsChanged,
        showNotification: loc.showGroupNotification,
        inviteReceived: (from, groupCall, groupName) =>
            onInviteReceived?.call(from, groupCall, groupName),
        groupEvent: (groupCall, event) =>
            onGroupEvent?.call(groupCall, event),
      ),
      strings: GroupChatStringsAdapter(l10n: () => l10n),
      store: storePort,
    );
    strategyCoordinator = StrategyCoordinator(
      identity: identityRepository,
      transport: linkOrchestrator,
      messageTx: messagingCoordinator,
      groupChat: groupChatCoordinator,
      stationDirectory: stationDirectoryPort,
      events: StrategyEventSinkAdapter(
        callbacks: _callbacksFor(() => strategyCoordinator),
      ),
      strings: StrategyStringsAdapter(l10n: () => l10n),
      store: storePort,
    );
    messagingCoordinator.bindGroupChat(groupChatCoordinator);
    messagingCoordinator.bindStrategy(strategyCoordinator);
    stationCoordinator.bindDetailPorts(
      messages: messagingCoordinator,
      groups: groupChatCoordinator,
      uiIntent: uiIntent,
      isConnected: () => this.connected,
      coordFmt: () => this.coordFmt,
      removeContact: messagingCoordinator.removeContact,
      filterLat: () => this.filterLat,
      filterLng: () => this.filterLng,
      filterRadius: () => this.filterRadius,
      filterFollow: () => this.filterFollow,
      filterString: () => this.filterString,
      setFilter: setFilter,
      setFilterFollow: setFilterFollow,
    );
    updateService = UpdateService(
      onChanged: _notify,
      onPersist: _sectionPersist(() => updateService),
      onLog: _log,
      locale: () => locale,
      appVersion: appVersion,
    );
    cloudSyncService = CloudSyncService(
      credentials: credentialStore,
      host: CloudSyncHostAdapter(
        callbacks: _callbacksFor(() => cloudSyncService),
        cloudSyncEnabled: () => cloudSyncOn,
        serverAddress: () => acnServer,
        port: () => acnHttpPort,
        baseCall: () => myBaseCall,
        fullCall: () => myFullCall,
        currentMessages: () => messagingCoordinator.messages,
        saveMessagesNow: messagingCoordinator.saveMessagesNow,
      ),
      appVersion: appVersion,
      clock: _clock,
      timers: _timers,
    );
    satelliteCoordinator = SatelliteCoordinator(
      events: SatelliteEventSinkAdapter(
        callbacks: _callbacksFor(() => satelliteCoordinator),
        publishOnAir: _publishOnAirNow,
        applySavedTheme: applySavedTheme,
        updateNotification: _updateNotification,
        enterSatelliteMode: enterSatelliteMode,
      ),
      position: locationRepository,
      tleFetcher: httpTleFetcher,
    );
    preferencesCoordinator
      ..register(mapSettings)
      ..register(powerSaveRepository)
      ..register(locationRepository)
      ..register(adifExportRepository)
      ..register(clockModeRepository)
      ..register(appThemeRepository)
      ..register(noticeRepository)
      ..register(updateService)
      ..register(cloudSyncService)
      ..register(guideRepository)
      ..register(stationCoordinator)
      ..register(messagingCoordinator)
      ..register(groupChatCoordinator)
      ..register(strategyCoordinator)
      ..register(satelliteCoordinator)
      ..register(ThemeController.instance);
    ThemeController.instance.addListener(_onThemeControllerChanged);
    _initDeviceDb();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) unawaited(stationCoordinator.initPacketHistory());
    });
    uiSettingsRepository.startPerfGuard();
    gateRepository.startPeriodicRecheck();
    healthCoordinator.start();
    unawaited(TranslateService.instance.load());
    unawaited(AgentService.instance.load().then((_) {
      if (!_disposed) unawaited(recheckAgentAllow());
    }));
    TranslateService.instance.setUiLocale(locale);
    unawaited(ensureMembersLoaded());
    unawaited(AchievementCenter.instance.ensureLoaded());
    unawaited(_restorePreferences());
    notificationCoordinator.bindLocToggleConnect();
    unawaited(shareIn.ensureInit());
    if (!skipTimers) {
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
  }

  Future<void> _waitInitialized() async {
    for (var i = 0; i < 300; i++) {
      if (_disposed || initialized) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  @override
  Future<void> ensureLocationRunning() => locationRepository.ensureLocationRunning();


  void maybeAskBeaconAuto() {
    if (_disposed) return;
    if (beaconAutoAsked) return;
    if (!connected) return;
    if (!beaconEnabled) return;
    onAskBeaconAuto?.call();
  }

  void beaconAutoAnswered() {
    beaconAutoAsked = true;
    preferencesCoordinator.scheduleSection(beaconCoordinator);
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
    preferencesCoordinator.scheduleSection(uiSettingsRepository);
    _notify();
  }

  Future<void> shutdownForExit() {
    return appLifecycleService.shutdownForExit();
  }

  Future<void> _performShutdownForExit() async {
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
    appLifecycleService.runShutdownHooks();
    updateService.detach();
    cloudSyncService.detach();
    satelliteCoordinator.detach();
    stationCoordinator.detach();
    messagingCoordinator.detach();
    groupChatCoordinator.detach();
    strategyCoordinator.detach();
    rfRelayAndIgateCoordinator.clearRfSession();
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
    if (_disposed || _resetting || _skipTimers) return;
    _simTimer?.cancel();
    _simTimer = _timers.periodic(const Duration(seconds: 2), () {
      if (devMode) _simTick();
    });
    final runtime = _runtime ??= AppRuntime(
      services: [
        nmeaGps,
        linkOrchestrator,
        rfRelayAndIgateCoordinator,
        messagingCoordinator,
        beaconCoordinator,
        stationCoordinator,
        notificationCoordinator,
        locationRepository,
        desktopMetricsMonitor,
        cloudSyncService,
        tickService,
      ],
      onResume: notificationCoordinator.requestRender,
    );
    runtime.start();
  }

  void _cancelTimers() {
    _simTimer?.cancel();
    _simTimer = null;
    _runtime?.pause();
    _rxNotifyTimer?.cancel();
    _rxNotifyTimer = null;
    _rxNotifyPending = false;
    subscriptionRepository.detach();
    preferencesCoordinator.cancelPending();
    _coalesceTimer?.cancel();
    _coalesceTimer = null;
    _coalescedNotifyAt = null;
  }

  StreamSubscription<InboundAprsLine>? _inboundLinesSub;

  void _detachCallbacks() {
    unawaited(_inboundLinesSub?.cancel());
    _inboundLinesSub = null;
    loc.onFix = null;
    loc.onStatus = null;
    notificationCoordinator.unbindLocToggleConnect();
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
    if (_deviceReadyCallback != null &&
        AprsDevice.instance.onReady == _deviceReadyCallback) {
      AprsDevice.instance.onReady = _prevDeviceReadyCallback;
    }
    _deviceReadyCallback = null;
    _prevDeviceReadyCallback = null;
  }

  @override
  void dispose() {
    if (_finalized) return;
    _finalized = true;
    C.perfMode = false;
    final wasShutdown = _disposed;
    _disposed = true;
    appLifecycleService.runShutdownHooks();
    _runtime?.dispose();
    _runtime = null;
    tickService.disposeTimers();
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
      rfRelayAndIgateCoordinator.clearRfSession();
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
    locationRepository.disposeLocation();
    locationRepository.dispose();
    locationSignal.dispose();
    stationsSignal.dispose();
    linkSignal.dispose();
    subscriptionRepository.dispose();
    preferencesCoordinator.dispose();
    identityRepository.dispose();
    uiSettingsRepository.dispose();
    gateRepository.dispose();
    healthCoordinator.dispose();
    rigController.dispose();
    boxCoordinator.dispose();
    linkOrchestrator.removeListener(_notify);
    linkOrchestrator.dispose();
    rfRelayAndIgateCoordinator.removeListener(_notify);
    rfRelayAndIgateCoordinator.dispose();
    beaconCoordinator.removeListener(_notify);
    beaconCoordinator.removeListener(desktopMetricsMonitor.sync);
    beaconCoordinator.dispose();
    notificationCoordinator.removeListener(_notify);
    notificationCoordinator.dispose();
    _lowBatteryLegacySub?.cancel();
    _lowBatteryLegacySub = null;
    messagingCoordinator.dispose();
    groupChatCoordinator.dispose();
    strategyCoordinator.dispose();
    uiIntent.dispose();
    noticeRepository.removeListener(_onNoticeRepositoryChanged);
    noticeRepository.dispose();
    appLifecycleService.dispose();
    maintenanceService.dispose();
    ThemeController.instance.removeListener(_onThemeControllerChanged);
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

  @override
  void setIgateEnabled(bool v) => rfRelayAndIgateCoordinator.setIgateEnabled(v);

  @override
  void setIgateTwoWay(bool v) => rfRelayAndIgateCoordinator.setIgateTwoWay(v);

  @override
  void setIgateAllowOwn(bool v) {
    rfRelayAndIgateCoordinator.setIgateAllowOwn(v);
  }

  @override
  void resetIgateStats() {
    rfRelayAndIgateCoordinator.resetIgateStats();
  }

  @override
  bool get rfBeaconEnabled => usingK10 ? k10GlobalTxReady :
      (!usingRf || (usingTnc ? tnc.config.rfBeacon : audio.config.rfBeacon));

  @override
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

  @override
  void setAcnOn(bool v) {
    linkOrchestrator.setAcnOn(v);
  }

  @override
  Future<void> reconnectAcn() async {
    await linkOrchestrator.reconnectAcn();
  }

  static const int kRigDefaultPort = rigDefaultPort;

  int get rigListenPort => rigLocalPort > 0 ? rigLocalPort : kRigDefaultPort;

  String get rigEffHost => rigLocalOn ? '127.0.0.1' : rigHost.trim();

  int get rigEffPort => rigLocalOn ? rigListenPort : rigPort;

  @override
  String get rigAddr {
    final h = rigEffHost;
    final port = rigEffPort;
    return h.isEmpty || port <= 0 ? '' : '$h:$port';
  }

  void setRigHost(String v) => rigController.setRigHost(v);
  void setRigPort(int v) => rigController.setRigPort(v);
  void setRigLocalModel(int v) => rigController.setRigLocalModel(v);
  void setRigLocalDevice(String v) => rigController.setRigLocalDevice(v);
  void setRigLocalBaud(int v) => rigController.setRigLocalBaud(v);
  void setRigLocalPttType(String v) => rigController.setRigLocalPttType(v);
  void setRigLocalPort(int v) => rigController.setRigLocalPort(v);
  Future<void> setRigLocalOn(bool v) => rigController.setRigLocalOn(v);
  Future<bool> startRigDaemon({bool connect = true}) =>
      rigController.startRigDaemon(connect: connect);
  Future<void> stopRigDaemon() => rigController.stopRigDaemon();
  Future<void> setRigReuseExisting(bool v) =>
      rigController.setRigReuseExisting(v);
  Future<void> setRigOn(bool v) => rigController.setRigOn(v);
  Future<void> reconnectRig() => rigController.reconnectRig();
  Future<void> rigSetFreq(int hz) => rigController.rigSetFreq(hz);
  Future<void> rigSetMode(String mode) => rigController.rigSetMode(mode);
  Future<void> rigSetPtt(bool on) => rigController.rigSetPtt(on);
  void setRigKeyTx(bool v) => rigController.setRigKeyTx(v);
  void setRigTxFreq(int hz) => rigController.setRigTxFreq(hz);
  void setRigTxMode(String mode) => rigController.setRigTxMode(mode);
  Future<bool> debugRigKeyForTx() => rigController.debugRigKeyForTx();
  Future<void> debugRigUnkey() => rigController.debugRigUnkey();


  late final LinkTestRepositoryImpl linkTestRepository;

  String? sendTestFrame() => linkTestRepository.sendTestFrame();

  void _onLinkTestFrameSent(String raw, String src) {
    linkOrchestrator.markTx();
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

  String sendStatus() {
    return linkOrchestrator.sendStatus();
  }

  @visibleForTesting
  Future<String?> debugInstallMarkPreview() {
    return linkOrchestrator.installMarkPreview();
  }

  @visibleForTesting
  Future<String?> debugInstallMarkText() async {
    final text = await linkOrchestrator.installMarkPreview();
    if (text == null) return null;
    return linkOrchestrator.commitInstallMark(text) ? text : null;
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
  Future<void>? _shutdownFuture;
  bool _sharedReleased = false;
  void Function()? _deviceReadyCallback;
  void Function()? _prevDeviceReadyCallback;

  bool get isDisposed => _disposed;

  void addShutdownHook(VoidCallback hook) {
    appLifecycleService.addShutdownHook(hook);
  }

  void removeShutdownHook(VoidCallback hook) {
    appLifecycleService.removeShutdownHook(hook);
  }

  bool get autoPerfMode => uiSettingsRepository.autoPerfMode;
  set autoPerfMode(bool v) => uiSettingsRepository.autoPerfMode = v;

  void setAutoPerfMode(bool v) => uiSettingsRepository.setAutoPerfMode(v);

  @override
  @override
  void notifyChanged() {
    _notify();
  }

  @override
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    linkOrchestrator.applyAprsServerConfig(
      server: server,
      port: port,
      passcode: passcode,
    );
  }

  @override
  void applyAcnServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) =>
      linkOrchestrator.applyAcnServerConfig(
        server: server,
        port: port,
        passcode: passcode,
      );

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
    appLifecycleService.notifyStateChanged();
    maintenanceService.notifyStateChanged();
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

  Future<bool> startTracking() => locationRepository.startTracking();

  @override
  String get beaconAttachedDetail {
    final l = l10n;
    if (beaconIncludeHr && myHr != null && myHr! > 0) {
      return l.beaconAttachedHr('$myHr bpm');
    }
    return l.beaconAttachedNone;
  }

  @override
  void sendBeacon() => beaconCoordinator.sendBeacon();

  void _sendBeaconNow({bool force = false}) =>
      beaconCoordinator.sendBeaconNow(force: force);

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

  @override
  bool get locationReady => initialized && oobeDone;

  @override
  bool get nmeaGpsFresh => nmeaGpsOn && nmeaGps.fresh;

  @override
  bool get garminFresh => garmin.fresh;

  @override
  bool get needMotion => _needMotion;

  @override
  void locationLog(LogLevel level, String source, String message) =>
      _log(level, source, message);

  @override
  void locationNotify({bool coalesced = false}) {
    if (coalesced) {
      _notifyCoalesced();
    } else {
      _notify();
    }
  }

  @override
  void locationSignalEmit() => locationSignal.emit();

  @override
  void locationUpdateNotification() {
    beaconCoordinator.tickAutoBeacon();
    _updateNotification();
  }

  @override
  Future<void> locationRefreshBattery() => _refreshBattery();

  @override
  void locationSyncSteps() => _syncSteps();

  @override
  void locationCheckAlarms(int? hr) {
    healthCoordinator.recordExternalHr(hr);
  }

  @override
  void locationFilterPosition(double lat, double lng) {
    if (!filterFollow) return;
    mapSettings.filterLat = lat;
    mapSettings.filterLng = lng;
    preferencesCoordinator.scheduleSection(mapSettings);
    _refreshFilter();
  }

  @override
  void locationTurnDot(double course) {
    beaconCoordinator.onLocationCourse(course);
    beaconCoordinator.tickAutoBeacon();
  }

  @override
  void locationTrackPoint(double lat, double lng, double speedKmh,
      double? course, double? alt, double accuracyM, int? hr) {
    if (!trackLogOn) return;
    TrackLogStore.instance.record(
      lat: lat,
      lng: lng,
      speedKmh: speedKmh,
      course: course,
      alt: alt,
      accuracyM: accuracyM,
      hr: hr,
    );
  }

  @override
  void locationMileage(double km) => _addMileage(km);

  @override
  void locationFeedK10() => rfRelayAndIgateCoordinator.maybeFeedK10Position();

  @override
  void locationPersist() {
    preferencesCoordinator.scheduleSection(locationRepository);
  }

  void _addMileage(double dKm) => beaconCoordinator.addMileage(dKm);

  String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }

  String _beaconComment() => beaconCoordinator.buildBeaconComment();

  @override
  Future<void> reconnect() async {
    await linkOrchestrator.reconnect();
  }

  @override
  Future<void> toggleConnect() {
    return linkOrchestrator.toggleConnect();
  }

  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  late final ClockModeRepositoryImpl clockModeRepository;

  final PacketRepository packetRepository;
  final bool _ownsPacketRepository;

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
    await _restorePreferences();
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


  @override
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

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) =>
      messagingCoordinator.sendSsidCommand(call, cmd);

  void applySsidCommand(SsidCmd cmd) =>
      messagingCoordinator.applySsidCommand(cmd);

  bool get acceptOtherSsidMsgs => messagingCoordinator.acceptOtherSsidMsgs;
  set acceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.acceptOtherSsidMsgs = v;

  void setAcceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.setAcceptOtherSsidMsgs(v);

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

  void saveGroupNow() => groupChatCoordinator.saveGroupNow();


  List<StrategyItem> strategyOf(String groupCall) =>
      strategyCoordinator.strategyOf(groupCall);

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
    return linkOrchestrator.validateTnc2(raw);
  }

  String? sendPacket(String raw) {
    return linkOrchestrator.sendPacket(raw);
  }

  String injectRawPacket(String raw) {
    return linkOrchestrator.injectRawPacket(raw);
  }

  void clearAllData() {
    maintenanceService.clearAllData();
  }

  void _performClearAllData() {
    stations.clear();
    myTrack.clear();
    beaconMarks.clear();
    locationRepository.resetSelfFix();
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

  late final UiIntentController uiIntent =
      UiIntentController(onChanged: _notify);

  Station? get mapFocus => uiIntent.mapFocus;

  int get mapFocusSeq => uiIntent.mapFocusSeq;

  void focusOnMap(Station s) => uiIntent.focusOnMap(s);

  int get strategyJumpSeq => uiIntent.strategyJumpSeq;

  String get strategyJumpGroupCall => uiIntent.strategyJumpGroupCall;

  void openStrategyMap([String groupCall = '']) =>
      uiIntent.openStrategyMap(groupCall);

  int get sheetExpandSeq => uiIntent.sheetExpandSeq;

  void requestSheetExpand() => uiIntent.requestSheetExpand();

  int get tabJumpSeq => uiIntent.tabJumpSeq;

  int get tabJumpIndex => uiIntent.tabJumpIndex;

  void requestTab(int index) => uiIntent.requestTab(index);

  bool get pickMode => uiIntent.pickMode;

  int get pickSeq => uiIntent.pickSeq;

  void startPick() => uiIntent.startPick();

  void finishPick() => uiIntent.finishPick();

  String get myPosStr => locationRepository.myPosStr;

  @override
  String get myGrid => locationRepository.myGrid;

  late final L10nService l10nService = L10nService(locale);

  AppLocalizations get l10n => l10nService.of(locale);

  @override
  int get beaconSecondsLeft {
    return beaconCoordinator.beaconSecondsLeft;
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
    notificationCoordinator.requestRender();
  }
}

class _UiSettingsLegacyAdapter implements UiSettingsLegacyPort {
  _UiSettingsLegacyAdapter(this._state);

  final AppContainer _state;

  @override
  bool get satelliteMode => _state.satelliteMode;
  @override
  set satelliteMode(bool v) => _state.satelliteMode = v;
  @override
  bool get lowBatteryAsk => _state.lowBatteryAsk;
  @override
  void setLowBatteryAsk(bool v) => _state.setLowBatteryAsk(v);
  @override
  int get autoStartMode => _state.autoStartMode;
  @override
  void setAutoStartMode(int v) => _state.setAutoStartMode(v);
  @override
  String get notifStyle => _state.notifStyle;
  @override
  void setNotifStyle(String v) => _state.setNotifStyle(v);
  @override
  bool get notifLiveUpdates => _state.notifLiveUpdates;
  @override
  String get notifLiveText => _state.notifLiveText;
  @override
  void setNotifLiveText(String v) => _state.setNotifLiveText(v);
  @override
  bool isGuideSeen(String id) => _state.isGuideSeen(id);
  @override
  void markGuideSeen(String id) => _state.markGuideSeen(id);
}
