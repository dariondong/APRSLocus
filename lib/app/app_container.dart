import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'adapters/acn_port_adapter.dart';
import 'adapters/agent_tool_context_adapter.dart';
import 'adapters/app_callbacks.dart';
import 'adapters/cloud_sync_host_adapter.dart';
import 'adapters/coordinator_store_adapter.dart';
import 'adapters/group_chat_event_sink_adapter.dart';
import 'adapters/group_chat_strings_adapter.dart';
import 'adapters/location_host_adapter.dart';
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

class AppContainer extends ChangeNotifier {
  final Clock _clock;
  final TimerFactory _timers;
  final bool _skipTimers;
  AppRuntime? _runtime;
  static const appVersion = AppInfo.version;


  static final RegExp ssidPattern = ssid_util.ssidPattern;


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





  void applyCallsign(String call, String ssid) =>
      identityRepository.applyCallsign(call, ssid);





  static const int statusMaxLen = 60;


  int get onlineWindowMin {
    return stationCoordinator.onlineWindowMin;
  }

  set onlineWindowMin(int v) {
    stationCoordinator.setOnlineWindowMin(v);
  }

  void setOnlineWindowMin(int v) {
    stationCoordinator.setOnlineWindowMin(v);
  }

  String get myFullCall => identityRepository.mySsid.isEmpty ? identityRepository.myCall : '${identityRepository.myCall}-${identityRepository.mySsid}';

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
  late final AppLocationHostAdapter locationHostAdapter;
  late final AppAgentToolContextAdapter agentToolContextAdapter;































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


  PositionSourceNow get positionSourceNow =>
      locationRepository.positionSourceNow;

  void setMyPosition(double lat, double lng, {double? alt}) =>
      locationRepository.setMyPosition(lat, lng, alt: alt);

  void _syncFilterToPosition() {
    if (!filterFollow) return;
    if (locationRepository.myLat == null || locationRepository.myLng == null) return;
    filterLat = locationRepository.myLat!;
    filterLng = locationRepository.myLng!;
    _refreshFilter();
  }




  void Function()? onAskBeaconAuto;





  Future<void> autoStartOnLaunch() async {
    final mode = beaconCoordinator.autoStartMode;
    if (mode <= 0 || _disposed) return;
    if (!gateRepository.oobeDone) return;
    if (!anyLinkUp) {
      await toggleConnect();
      if (_disposed) return;
    }
    if (mode >= 2) startReportingAuto();
  }

  void startReportingAuto() {
    if (_disposed) return;
    if (!ensureConsent(beaconConsentScopes, then: startReportingAuto)) return;
    if (!beaconCoordinator.beaconEnabled) beaconCoordinator.setBeaconEnabled(true);
    beaconCoordinator.beginReporting();
  }




  static const String apalocToCall = 'APALOC';

  List<(Station, int)> sportRank({int limit = 50}) {
    final now = DateTime.now();
    final out = <(Station, int)>[];
    for (final s in stationCoordinator.stations) {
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



  set beaconIncludeDeskLoad(bool v) {
    beaconCoordinator.beaconIncludeDeskLoad = v;
    desktopMetricsMonitor.sync();
  }








  void setBeaconIncludeSteps(bool v) {
    beaconCoordinator.beaconIncludeSteps = v;
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  Future<bool> requestStepsPermission() =>
      healthCoordinator.requestStepsPermission();












  void setCrashDetectEnabled(bool v) =>
      healthCoordinator.setCrashDetectEnabled(v);

  void setCrashSensitivity(String v) =>
      healthCoordinator.setCrashSensitivity(v);








  void setHrAlarmThresholds({int? high, int? low}) =>
      healthCoordinator.setHrAlarmThresholds(high: high, low: low);




  int nearbyStationCount(double radiusKm) {
    if (!locationRepository.myHasFix || locationRepository.myLat == null || locationRepository.myLng == null) return 0;
    final lat = locationRepository.myLat!, lng = locationRepository.myLng!;
    var n = 0;
    for (final s in stationCoordinator.stations) {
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
    if (!locationRepository.myHasFix || locationRepository.myLat == null || locationRepository.myLng == null) return const [];
    final lat = locationRepository.myLat!, lng = locationRepository.myLng!;
    final list =
        healthCoordinator.nearbyStations(filterRadius.toDouble(), limit: 8);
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



  late final MapSettingsRepositoryImpl mapSettings;



  void _onMapSettingsChanged() {
    preferencesCoordinator.scheduleSection(mapSettings);
    _notify();
  }

  void _onThemeControllerChanged() {
    preferencesCoordinator.scheduleSection(ThemeController.instance);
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
    if (beaconCoordinator.smartTiers.isEmpty) beaconCoordinator.smartTiers.addAll(defaultSmartTiers());
  }

  void _normalizeSmartTiers() {
    beaconCoordinator.smartTiers.first.minSpeed = 0;
    for (int i = 1; i < beaconCoordinator.smartTiers.length; i++) {
      final t = beaconCoordinator.smartTiers[i];
      if (t.minSpeed < 1) t.minSpeed = 1;
      if (t.intervalSec < 5) t.intervalSec = 5;
    }
    for (final t in beaconCoordinator.smartTiers) {
      if (t.minDistM != 0) {
        t.minDistM = t.minDistM < 20 ? 20 : (t.minDistM > 20000 ? 20000 : t.minDistM);
      }
      if (t.minTurnDeg != 0) {
        t.minTurnDeg =
            t.minTurnDeg < 10 ? 10 : (t.minTurnDeg > 180 ? 180 : t.minTurnDeg);
      }
    }
    beaconCoordinator.smartTiers.sort((a, b) => a.minSpeed.compareTo(b.minSpeed));
  }

  void resetSmartTiers() {
    beaconCoordinator.smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void addSmartTier() {
    _ensureSmartTiers();
    var next = 10;
    for (final t in beaconCoordinator.smartTiers) {
      if (t.minSpeed >= next) next = t.minSpeed + 10;
    }
    beaconCoordinator.smartTiers.add(SmartBeaconTier(
        minSpeed: next, intervalSec: 60, symbol: '', minDistM: 400, minTurnDeg: 45));
    _normalizeSmartTiers();
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void updateSmartTier(int index, SmartBeaconTier tier) {
    if (index < 0 || index >= beaconCoordinator.smartTiers.length) return;
    beaconCoordinator.smartTiers[index] = tier;
    _normalizeSmartTiers();
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void removeSmartTier(int index) {
    if (index <= 0 || index >= beaconCoordinator.smartTiers.length) return;
    beaconCoordinator.smartTiers.removeAt(index);
    _normalizeSmartTiers();
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  SmartBeaconTier? get activeSmartTier {
    if (!beaconCoordinator.smartBeaconEnabled || beaconCoordinator.smartTiers.isEmpty) return null;
    final speed = locationRepository.mySpeed ?? 0;
    SmartBeaconTier? hit;
    for (final t in beaconCoordinator.smartTiers) {
      if (t.minSpeed <= speed) {
        hit = t;
      } else {
        break;
      }
    }
    return hit ?? beaconCoordinator.smartTiers.first;
  }

  int get beaconIntervalNow => locationRepository.locationMode == 'network'
      ? beaconCoordinator.beaconNetInterval
      : (activeSmartTier?.intervalSec ?? beaconCoordinator.beaconInterval);

  int get beaconMinDistNow =>
      locationRepository.locationMode == 'network' ? 0 : (activeSmartTier?.minDistM ?? 0);

  int get beaconMinTurnNow =>
      locationRepository.locationMode == 'network' ? 0 : (activeSmartTier?.minTurnDeg ?? 0);

  double get beaconTurnDeg {
    return beaconCoordinator.beaconTurnDeg;
  }

  int get beaconSecsSinceLast {
    return beaconCoordinator.beaconSecsSinceLast;
  }

  double get beaconDistToGoM {
    return beaconCoordinator.beaconDistToGoM;
  }

  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

  int get beaconTurnGateSecLeft {
    return beaconCoordinator.beaconTurnGateSecLeft;
  }

  double get beaconDistMovedM {
    return beaconCoordinator.beaconDistMovedM;
  }



  String get beaconSymbolNow {
    final tier = activeSmartTier;
    if (tier != null && tier.symbol.isNotEmpty) return tier.symbol;
    if (locationRepository.locationMode == 'network' && beaconCoordinator.networkSymbol.isNotEmpty) {
      return beaconCoordinator.networkSymbol;
    }
    return identityRepository.mySymbol;
  }




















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



  void setAprsStatusText(String v) =>
      identityRepository.setAprsStatusText(v);











  bool get hasPhg =>
      beaconCoordinator.beaconPowerW != null ||
      beaconCoordinator.beaconAntennaHeightFt != null ||
      beaconCoordinator.beaconGainDb != null;

  String get phgPreview {
    if (!hasPhg) return '';
    return AprsPhg.encode(
      watts: beaconCoordinator.beaconPowerW ?? 0,
      heightFeet: beaconCoordinator.beaconAntennaHeightFt ?? 0,
      gainDb: beaconCoordinator.beaconGainDb ?? 0,
    );
  }

  double? get effectiveAltM => beaconCoordinator.beaconAltOverrideM ?? locationRepository.myAlt;

  String get autoAltExtension {
    final a = effectiveAltM;
    if (a == null || a < 0) return '';
    final ft = (a / 0.3048).round().clamp(0, 999999);
    return '/A=${ft.toString().padLeft(6, '0')}';
  }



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


  Future<bool> setGarminOn(bool v) async {
    if (!v) {
      healthCoordinator.garmin.stop();
      healthCoordinator.garminOn = false;
      preferencesCoordinator.scheduleSection(healthCoordinator);
      _notify();
      return true;
    }
    final url = extractLiveTrackUrl(healthCoordinator.garminUrl);
    if (url == null) return false;
    final ok = await healthCoordinator.garmin.start(url);
    healthCoordinator.garminOn = ok;
    if (ok) healthCoordinator.garminUrl = url;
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
    final calls = groupChatCoordinator.chatGroups
        .map((g) => g.groupCall.trim().toUpperCase())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    for (var i = 0; i < calls.length; i += 5) {
      final end = i + 5 < calls.length ? i + 5 : calls.length;
      f += ' b/${calls.sublist(i, end).join('/')}';
    }
    if (rfRelayAndIgateCoordinator.igateEnabled && rfRelayAndIgateCoordinator.igateTwoWay) f += ' t/m';
    return f;
  }

  final GuideRepositoryImpl guideRepository = GuideRepositoryImpl();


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



  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? linkOrchestrator.serverHistory : linkOrchestrator.packetSearchHistory;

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

  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    preferencesCoordinator.scheduleSection(linkOrchestrator);
    _notify();
  }

  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    preferencesCoordinator.scheduleSection(linkOrchestrator);
    _notify();
  }


  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      linkOrchestrator.setConnStatus(phase, arg: arg, seconds: seconds);














  String get igateLastReject {
    return rfRelayAndIgateCoordinator.igateLastReject;
  }


  int get igateBlocked {
    return rfRelayAndIgateCoordinator.igateBlocked;
  }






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

  bool get usingTnc => linkOrchestrator.dataSource == 'tnc';

  bool get usingAudio => linkOrchestrator.dataSource == 'audio';

  bool get aprsIsOn => linkOrchestrator.enabledSources.contains(srcAprsIs);
  bool get tncOn => linkOrchestrator.enabledSources.contains(srcTnc);
  bool get audioOn => linkOrchestrator.enabledSources.contains(srcAudio);
  bool get pkwdwplOn => linkOrchestrator.enabledSources.contains(srcPkwdwpl);

  bool get nmeaGpsOn => linkOrchestrator.enabledSources.contains(srcNmeaGps);

  bool get icomLanOn => audioOn && audio.config.source == AudioSource.icomLan;

  bool get audioDeviceOn => audioOn && audio.config.source == AudioSource.device;

  bool get isIcomLanTx =>
      linkOrchestrator.posTxHas(srcAudio) && audio.config.source == AudioSource.icomLan;

  bool get isIcomLanTxMsg =>
      linkOrchestrator.dataSourceMsg == srcAudio && audio.config.source == AudioSource.icomLan;

  bool get isAudioDeviceTx =>
      linkOrchestrator.posTxHas(srcAudio) && audio.config.source == AudioSource.device;

  bool get isAudioDeviceTxMsg =>
      linkOrchestrator.dataSourceMsg == srcAudio && audio.config.source == AudioSource.device;











  Set<ConsentScope> get beaconConsentScopes {
    final s = <ConsentScope>{};
    if (linkOrchestrator.dataSource == srcK10) return {ConsentScope.rf};
    if (aprsIsOn || acnOn) s.add(ConsentScope.internet);
    if (tncOn || audioOn || linkOrchestrator.k10GlobalTxArmed) {
      s.add(ConsentScope.rf);
    }
    return s;
  }

  bool get consentSatisfied => gateRepository.consent.hasAll(beaconConsentScopes);

  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then}) =>
      gateRepository.ensureConsent(want, then: then);

  bool ensureRfConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.rf}, then: then);

  bool ensureIgateConsent([VoidCallback? then]) =>
      ensureConsent({ConsentScope.igate, ConsentScope.rf}, then: then);

  Future<void> acceptConsent(Set<ConsentScope> picked) =>
      gateRepository.acceptConsent(picked);


  Future<void> revokeConsent(ConsentScope s) =>
      gateRepository.revokeConsent(s);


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








  Future<void> recheckAgentAllow({bool force = false}) =>
      gateRepository.recheckAgentAllow(force: force);

  Future<bool> submitAgentAuthApplication() =>
      gateRepository.submitAgentAuthApplication();



  Future<void> recheckBlacklist({bool force = false}) =>
      gateRepository.recheckBlacklist(force: force);

  Future<void> recheckMinVersion({bool force = false}) =>
      gateRepository.recheckMinVersion(force: force);



  bool get canK10Transmit => !_disposed &&
      k10.receivingAprs &&
      gateRepository.blacklistHit == null &&
      !gateRepository.versionBlocked &&
      gateRepository.hasConsent(ConsentScope.rf);

  bool get rfFeedbackEnabled {
    return rfRelayAndIgateCoordinator.rfFeedbackEnabled;
  }

  set rfFeedbackEnabled(bool v) =>
      rfRelayAndIgateCoordinator.rfFeedbackEnabled = v;

  Set<String> get rfForwardCalls {
    return rfRelayAndIgateCoordinator.rfForwardCalls;
  }

  set rfForwardCalls(Set<String> v) =>
      rfRelayAndIgateCoordinator.rfForwardCalls = v;

  RfStatus get rfFeedback {
    return rfRelayAndIgateCoordinator.rfFeedback;
  }


  RfStatus get rfMessageFeedback {
    return rfRelayAndIgateCoordinator.rfMessageFeedback;
  }

  set rfMessageFeedback(RfStatus v) =>
      rfRelayAndIgateCoordinator.rfMessageFeedback = v;

  RfStatus get rfRelayStatus {
    return rfRelayAndIgateCoordinator.rfRelayStatus;
  }

  set rfRelayStatus(RfStatus v) =>
      rfRelayAndIgateCoordinator.rfRelayStatus = v;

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

  String? get rfFeedbackPeer {
    return rfRelayAndIgateCoordinator.rfFeedbackPeer;
  }

  String? get rfAckPeer {
    return rfRelayAndIgateCoordinator.rfAckPeer;
  }

  Map<String, int> get rfRelayCounts {
    return rfRelayAndIgateCoordinator.rfRelayCounts;
  }

  String get rfRelayLastDecision {
    return rfRelayAndIgateCoordinator.rfRelayLastDecision;
  }

  set rfRelayLastDecision(String v) =>
      rfRelayAndIgateCoordinator.rfRelayLastDecision = v;


  void setRfRelaySource(String source) =>
      rfRelayAndIgateCoordinator.setRfRelaySource(source);

  void setRfOptions({bool? digi, bool? ack, bool? feedback,
      Set<String>? calls, int? wideLimit}) =>
      rfRelayAndIgateCoordinator.setRfOptions(
        digi: digi, ack: ack, feedback: feedback, calls: calls, wideLimit: wideLimit);

  void armK10Forwarding(bool enabled) =>
      rfRelayAndIgateCoordinator.armK10Forwarding(enabled);


  List<K10RfBlocker> get k10RfBlockers {
    return rfRelayAndIgateCoordinator.k10RfBlockers;
  }

  bool get rfRelayReady {
    return rfRelayAndIgateCoordinator.rfRelayReady;
  }


  set k10AutoIntervalSec(int v) =>
      rfRelayAndIgateCoordinator.k10AutoIntervalSec = v;


  K10WorkMode get k10WorkMode {
    return rfRelayAndIgateCoordinator.k10WorkMode;
  }

  bool get k10GlobalTxReady {
    return rfRelayAndIgateCoordinator.k10GlobalTxReady;
  }

  bool get k10ScheduledByApp {
    return rfRelayAndIgateCoordinator.k10ScheduledByApp;
  }


  List<String> k10PresetBlockers(K10WorkMode mode) {
    return rfRelayAndIgateCoordinator.k10PresetBlockers(mode);
  }

  bool applyK10WorkMode(K10WorkMode mode) =>
      rfRelayAndIgateCoordinator.applyK10WorkMode(mode);



  void setK10AutoFeed(bool v) =>
      rfRelayAndIgateCoordinator.setK10AutoFeed(v);

  void setK10AutoFollow(bool v) =>
      rfRelayAndIgateCoordinator.setK10AutoFollow(v);

  void setK10AutoIntervalSec(int v) =>
      rfRelayAndIgateCoordinator.setK10AutoIntervalSec(v);

  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) =>
      rfRelayAndIgateCoordinator.noteK10Tx(tnc2, kind: kind, info: info);

  bool get multiSource => linkOrchestrator.enabledSources.length > 1;


  bool get txSourceUp => linkOrchestrator.isUp(linkOrchestrator.dataSource);

  bool _rxSourceUp(String source) =>
      source == srcK10 ? k10.config.enabled && k10.receivingAprs : linkOrchestrator.isUp(source);

  bool get rxActive => _rxSourceUp(srcK10) || linkOrchestrator.enabledSources.any(_rxSourceUp);

  String get rxSourceLabel {
    for (final s in [srcTnc, srcAudio, srcPkwdwpl, srcK10, srcAprsIs]) {
      if (s != linkOrchestrator.dataSource && _rxSourceUp(s)) return _sourceName(s);
    }
    for (final s in [srcAprsIs, srcTnc, srcAudio, srcPkwdwpl, srcK10]) {
      if (_rxSourceUp(s)) return _sourceName(s);
    }
    return '—';
  }

  bool get readOnlyMode => !linkOrchestrator.enabledSources.any(txCapableSources.contains);


  String? deviceBoundBy(String? deviceId) {
    return linkOrchestrator.deviceBoundBy(deviceId);
  }

  bool get tncPkwdwplConflict {
    return linkOrchestrator.tncPkwdwplConflict;
  }

  bool get anyLinkUp => linkOrchestrator.enabledSources.any(linkOrchestrator.isUp);

  String? get activeRfSource {
    if (usingRf && linkOrchestrator.isUp(linkOrchestrator.dataSource)) return linkOrchestrator.dataSource;
    if (tncOn && linkOrchestrator.isUp(srcTnc)) return srcTnc;
    if (audioOn && linkOrchestrator.isUp(srcAudio)) return srcAudio;
    return null;
  }

  bool get igateReady => tncOn || audioOn || k10.config.enabled || pkwdwplOn;

  bool get igateRfUp =>
      (tncOn && linkOrchestrator.isUp(srcTnc)) ||
      (audioOn && linkOrchestrator.isUp(srcAudio)) ||
      _rxSourceUp(srcK10) ||
      (pkwdwplOn && linkOrchestrator.isUp(srcPkwdwpl));

  bool get igateActive => rfRelayAndIgateCoordinator.igateEnabled && igateRfUp && linkOrchestrator.isUp(srcAprsIs) &&
      rfRelayAndIgateCoordinator.igateIsVerified && !linkOrchestrator.passcodeInvalid &&
      gateRepository.hasConsent(ConsentScope.igate) && gateRepository.hasConsent(ConsentScope.rf);

  String get igateIdleReason {
    if (!rfRelayAndIgateCoordinator.igateEnabled) return '';
    if (igateActive) {
      return (rfRelayAndIgateCoordinator.igateRfSeen > 0 && rfRelayAndIgateCoordinator.igateGated == 0 && rfRelayAndIgateCoordinator.igateBlocked > 0)
          ? 'all-rejected'
          : '';
    }
    if (!igateReady) return 'no-rf-source';
    if (!igateRfUp) return 'rf-down';
    if (!linkOrchestrator.isUp(srcAprsIs)) return 'is-down';
    if (!rfRelayAndIgateCoordinator.igateIsVerified || linkOrchestrator.passcodeInvalid) return 'is-unverified';
    return 'consent-required';
  }

  String rfPathOf(String src) => src == srcK10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == srcAudio ? audio.config.path : tnc.config.path);

  bool get usingK10 => linkOrchestrator.dataSource == srcK10;
  bool get usingRf => usingTnc || usingAudio || usingK10;

  bool get usingRfMsg =>
      linkOrchestrator.dataSourceMsg == srcTnc || linkOrchestrator.dataSourceMsg == srcAudio || linkOrchestrator.dataSourceMsg == srcK10;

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


  String get txPath => pathFor(linkOrchestrator.dataSource);

  String pathFor(String src) {
    return linkOrchestrator.pathFor(src);
  }

  String get txPathMsg => pathFor(linkOrchestrator.dataSourceMsg);

  String lineForLink(String src, String raw) {
    return linkOrchestrator.lineForLink(src, raw);
  }

  void _notePosTxLink(String src) {
    if (linkOrchestrator.advChannels || !txCapableSources.contains(src) || linkOrchestrator.posTxExtra.contains(src)) return;
    linkOrchestrator.posTxExtra = <String>[...linkOrchestrator.posTxExtra, src];
  }

  Future<void> toggleSource(String src, bool on) async {
    await linkOrchestrator.toggleSource(src, on);
    final s0 = linkOrchestrator.normalizeSrc(src);
    if (s0 == srcTnc || s0 == srcAudio) {
      _heard.clear();
    }
  }

  Future<void> toggleIcomLan(bool on) async {
    await linkOrchestrator.toggleIcomLan(on);
  }

  Future<void> toggleAudioDevice(bool on) async {
    await linkOrchestrator.toggleAudioDevice(on);
  }

  Future<void> setTxIcomLan({bool forMsg = false}) async {
    await linkOrchestrator.setTxIcomLan(forMsg: forMsg);
  }

  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    await linkOrchestrator.setTxAudioDevice(forMsg: forMsg);
  }

  void ensureSourceEnabled(String src) {
    linkOrchestrator.ensureSourceEnabled(src);
  }

  void adoptDeviceLink(String src, bool up) =>
      linkOrchestrator.adoptDeviceLink(src, up);

  void adoptBoxLink(bool up) {
    linkOrchestrator.adoptBoxLink(up);
  }


  Future<String?> guardDeviceConnect(String src) {
    return linkOrchestrator.guardDeviceConnect(src);
  }

  bool takeOverDeviceBinding(String src, TncDevice? device) {
    return linkOrchestrator.takeOverDeviceBinding(src, device);
  }

  void setTxSource(String src) {
    linkOrchestrator.setTxSource(src);
  }

  void togglePosTx(String src) {
    linkOrchestrator.togglePosTx(src);
  }

  void setTxMsgSource(String src) {
    linkOrchestrator.setTxMsgSource(src);
  }

  @visibleForTesting

  @visibleForTesting
  void debugPlannedLinkChange({required bool disconnecting}) {
    linkOrchestrator.plannedLinkChange(disconnecting: disconnecting);
  }

  @visibleForTesting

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

  List<String> get posTxTargets {
    return linkOrchestrator.posTxTargets;
  }

  bool blockedByConflict(String src) {
    return linkOrchestrator.blockedByConflict(src);
  }



  CoordFormat get coordFmt => coordFormatOf(uiSettingsRepository.coordFormat);





  late final AppThemeRepositoryImpl appThemeRepository;










  void setAppMode(AppMode m) {
    uiSettingsRepository.setAppMode(m);
    cloudSyncService.rescheduleAutoSync();
  }

  set liteMode(bool v) {
    uiSettingsRepository.liteMode = v;
    cloudSyncService.rescheduleAutoSync();
  }

  set lightMode(bool v) {
    uiSettingsRepository.lightMode = v;
    cloudSyncService.rescheduleAutoSync();
  }

  void enterSatelliteMode() {
    uiSettingsRepository.enterSatelliteMode();
    cloudSyncService.rescheduleAutoSync();
  }




  bool get cloudSyncOn => uiSettingsRepository.featureEnabled(AppFeature.cloudSync);

  void setFeature(String id, bool on) {
    uiSettingsRepository.setFeature(id, on);
    cloudSyncService.rescheduleAutoSync();
  }

  void setLiteMode(bool v) {
    uiSettingsRepository.setLiteMode(v);
    cloudSyncService.rescheduleAutoSync();
  }








  String get themeColor {
    return uiSettingsRepository.themeColor;
  }

  set themeColor(String v) {
    uiSettingsRepository.themeColor = v;
  }

  void setDarkMode(bool v) {
    appThemeRepository.darkMode = v;
    appThemeRepository.applySavedTheme();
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







  static const gpsSampleChoices = LocationRepositoryImpl.gpsSampleChoices;




  static const int powerSaveGpsSec = LocationRepositoryImpl.powerSaveGpsSec;

  late final PowerSaveRepositoryImpl powerSaveRepository;






  int get effectiveGpsIntervalSec =>
      locationRepository.effectiveGpsIntervalSec;


  void _onPowerSaveChanged(bool v) {
    locationRepository.onPowerSaveChanged();
    healthCoordinator.onPowerSaveChanged(v);
  }

  late final CloudSyncService cloudSyncService;

  static const syncModes = CloudSyncService.syncModes;

  static const syncAutoChoices = CloudSyncService.syncAutoChoices;

















  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) =>
      cloudSyncService.dropSyncSessionIfMoved(oldServer, oldPort);










  Future<String> syncPushMessages({bool all = false}) =>
      cloudSyncService.syncPushMessages(all: all);

  Future<String> syncPullMessages({bool all = false}) =>
      cloudSyncService.syncPullMessages(all: all);

  Future<String> syncPushTracks({bool all = false}) =>
      cloudSyncService.syncPushTracks(all: all);



  Future<String> syncUploadBackup(String text, String label) =>
      cloudSyncService.syncUploadBackup(text, label);

  Future<String> syncDownloadBackup(String id) =>
      cloudSyncService.syncDownloadBackup(id);









  late final SatelliteCoordinator satelliteCoordinator;

  static const Duration satPassWindow = SatelliteCoordinator.satPassWindow;

  static const List<String> satFavoriteDefaults =
      SatelliteCoordinator.satFavoriteDefaults;

















  bool addSatCustomTle(String blob) =>
      satelliteCoordinator.addSatCustomTle(blob);

  void removeSatCustomTle(String name) =>
      satelliteCoordinator.removeSatCustomTle(name);












  void setSatFreqs({double? up, double? down}) =>
      satelliteCoordinator.setSatFreqs(up: up, down: down);



  void toggleSatFavorite(String name) =>
      satelliteCoordinator.toggleSatFavorite(name);


  void selectSatPass(String name, DateTime aos) =>
      satelliteCoordinator.selectSatPass(name, aos);


  late final UpdateService updateService;

  static const int updateChannelsTtlMs = UpdateService.updateChannelsTtlMs;

  static const int strongNoticeTtlMs = UpdateService.strongNoticeTtlMs;

  static const updatePkgActions = UpdateService.updatePkgActions;







  Future<void> refreshUpdateChannels({bool force = false}) =>
      updateService.refreshUpdateChannels(force: force);




  void dismissStrongNotice(StrongNotice n) =>
      updateService.dismissStrongNotice(n);

  Future<void> refreshStrongNotice({bool force = false}) =>
      updateService.refreshStrongNotice(force: force);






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


  void markUpdatePkgWelcomeSeen(String tag) =>
      updateService.markUpdatePkgWelcomeSeen(tag);

  void markUpdatePkgAsked(String tag) =>
      updateService.markUpdatePkgAsked(tag);


  late final NoticeRepositoryImpl noticeRepository;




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

  int get mapFollowMode {
    return uiSettingsRepository.mapFollowMode;
  }

  set mapFollowMode(int v) {
    uiSettingsRepository.mapFollowMode = v;
  }

  String get myBaseCall => _baseCall(identityRepository.myCall);

  bool get filterFollow {
    return mapSettings.filterFollow;
  }

  set filterFollow(bool v) {
    mapSettings.filterFollow = v;
  }

  DateTime? _lastBoxFeed;

  DateTime? _lastBoxPushApp;
  DateTime? _lastBoxPushNear;

  final Set<String> _demoCalls = {};


  bool get sensorAssist {
    return uiSettingsRepository.sensorAssist;
  }

  set sensorAssist(bool v) {
    uiSettingsRepository.sensorAssist = v;
  }


  bool get _needMotion => sensorAssist || healthCoordinator.crashDetectEnabled;

  void setSensorAssist(bool v) {
    uiSettingsRepository.setSensorAssist(v);
  }



  Future<void> restoreOrientation() =>
      uiSettingsRepository.restoreOrientation();



  void restartOobe() {
    appLifecycleService.restartOobe();
  }

  void _performRestartOobe() {
    gateRepository.oobeDone = false;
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
      locationRepository.loc.stop();
    } catch (_) {}
    try {
      await healthCoordinator.bleHr.disconnect();
    } catch (_) {}
    try {
      healthCoordinator.garmin.stop();
    } catch (_) {}
    healthCoordinator.garminOn = false;

    await preferencesCoordinator.resetAll();
    beaconCoordinator.beaconEnabled = true;
    beaconCoordinator.beaconAutoAsked = false;
    beaconCoordinator.beaconArmed = false;
    beaconCoordinator.beaconInterval = 60;
    beaconCoordinator.beaconNetInterval = 300;
    beaconCoordinator.smartBeaconEnabled = false;
    beaconCoordinator.smartTiers
      ..clear()
      ..addAll(defaultSmartTiers());
    beaconCoordinator.beaconIncludeSpeed = true;
    beaconCoordinator.beaconIncludeCourse = true;
    beaconCoordinator.beaconIncludeBattery = true;
    beaconCoordinator.beaconPowerW = null;
    beaconCoordinator.beaconAntennaHeightFt = null;
    beaconCoordinator.beaconGainDb = null;
    beaconCoordinator.beaconAltOverrideM = null;
    beaconCoordinator.beaconIncludeHr = true;
    beaconCoordinator.beaconBarDetailed = true;
    mapSettings.reset();
    uiSettingsRepository.closeToTray = true;
    beaconCoordinator.networkSymbol = '';
    locationRepository.loadExtGpsStandby(true);
    healthCoordinator.hrAlarmEnabled = true;
    healthCoordinator.hrAlarmHigh = 150;
    healthCoordinator.hrAlarmLow = 40;
    healthCoordinator.crashDetectEnabled = true;
    healthCoordinator.crashSensitivity = 'standard';
    healthCoordinator.emergencyTel = '120';
    beaconCoordinator.beaconIncludeSteps = false;
    beaconCoordinator.beaconIncludeSats = false;
    beaconCoordinator.beaconIncludeDeskLoad = false;
    beaconCoordinator.beaconAmbiguity = 0;
    notificationCoordinator.notifStyle = 'plain';
    notificationCoordinator.notifLiveText = 'default';
    beaconCoordinator.beaconIncludeTripMileage = false;
    beaconCoordinator.beaconIncludeTotalMileage = false;
    beaconCoordinator.totalMileageKm = 0;
    beaconCoordinator.beaconForceCoarse = false;
    beaconCoordinator.autoStartMode = 0;
    appThemeRepository.reset();
    noticeRepository.reset();
    themeColor = '';
    mapSettings.reset();
    updateService.reset();
    adifExportRepository.reset();
    locationRepository.reset();
    clockModeRepository.reset();
    rfRelayAndIgateCoordinator.k10AutoFollow = false;
    rfRelayAndIgateCoordinator.k10AutoIntervalSec = 300;
    rfRelayAndIgateCoordinator.k10Mode = 'radio';
    rfRelayAndIgateCoordinator.k10AutoFeed = true;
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
    linkOrchestrator.packetSearchHistory.clear();
    linkOrchestrator.serverHistory.clear();
    sensorAssist = true;
    aprs.server = '';
    aprs.port = 14580;
    aprs.passcode = '-1';
    aprs.account = '';
    aprs.password = '';
    linkOrchestrator.acnServer = '';
    linkOrchestrator.acnPort = kAcnServerPort;
    linkOrchestrator.acnHttpPort = kAcnHttpPort;
    linkOrchestrator.acnPasscode = '';
    linkOrchestrator.acnAccount = '';
    beaconCoordinator.onAirOn = false;
    beaconCoordinator.onAirFreq = '';
    beaconCoordinator.onAirMode = 'FM';
    beaconCoordinator.onAirExtra = '';
    beaconCoordinator.onAirTtlMinutes = 30;
    beaconCoordinator.onAirMaxKm = 0;
    satelliteCoordinator.reset();
    linkOrchestrator.acnPassword = '';
    linkOrchestrator.acnLogin = null;
    linkOrchestrator.dataSource = srcAprsIs;
    linkOrchestrator.dataSourceMsg = srcAprsIs;
    linkOrchestrator.posTxExtra = <String>[];
    linkOrchestrator.advChannels = false;
    linkOrchestrator.enabledSources
      ..clear()
      ..add(srcAprsIs);
    rfRelayAndIgateCoordinator.igateEnabled = false;
    rfRelayAndIgateCoordinator.igateTwoWay = false;
    rfRelayAndIgateCoordinator.igateAllowOwn = false;

    locationRepository.myTrack.clear();
    beaconMarks.clear();
    messagingCoordinator.reset();
    groupChatCoordinator.reset();
    strategyCoordinator.reset();
    logStore.clear();
    _lastBoxFeed = null;
    _lastBoxPushApp = null;
    _lastBoxPushNear = null;
    linkOrchestrator.acnRx = 0;
    healthCoordinator.myHr = null;
    healthCoordinator.myHrAt = null;
    subscriptionRepository.reset();
    stationCoordinator.bumpStationsVersion();
    gateRepository.pendingDataNotice = false;

    ThemeController.instance.resetToDefaults();
    AchievementCenter.instance.resetToDefaults();
    TranslateService.instance.resetToDefaults();
    AgentService.instance.resetToDefaults();
    try {
      await resetHonorSeen();
    } catch (_) {}

    appThemeRepository.applySavedTheme();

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

    gateRepository.oobeDone = false;
    _resetting = false;
    _startTimers();
    uiSettingsRepository.reloadTick++;
    _log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
    _notify();
  }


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

















  set stationRetentionDays(int v) =>
      stationCoordinator.stationRetentionDays = v;





  AprsTelemetry? telemetryFor(String call) =>
      stationCoordinator.telemetryFor(call);







  void addReceiveCountry(String code) =>
      stationCoordinator.addReceiveCountry(code);

  void removeReceiveCountry(String code) =>
      stationCoordinator.removeReceiveCountry(code);

  void setReceiveCountries(List<String> countries) {
    stationCoordinator.receiveCountries
      ..clear()
      ..addAll(countries);
  }



  void toggleMapHiddenType(TypeGroup g) =>
      stationCoordinator.toggleMapHiddenType(g);


  void setStationFilter(StationFilter f) =>
      stationCoordinator.setStationFilter(f);

  void setApplyFilterToMap(bool v) =>
      stationCoordinator.setApplyFilterToMap(v);






  void setStationRetentionDays(int n) =>
      stationCoordinator.setStationRetentionDays(n);


  int prunableStationCountFor(int days) =>
      stationCoordinator.prunableStationCountFor(days);

  int pruneOldStations([int? days]) =>
      stationCoordinator.pruneOldStations(days);


  bool addManualStation(String call) =>
      stationCoordinator.addManualStation(call);

  bool isStationIgnored(String call) =>
      stationCoordinator.isStationIgnored(call);

  void setStationIgnored(String call, bool ignored) =>
      stationCoordinator.setStationIgnored(call, ignored);

  Future<AcnSyncResult> syncAcnStations() =>
      stationCoordinator.syncAcnStations();






  Map<String, StrategyItem> get strategyItems =>
      strategyCoordinator.strategyItems;

  int strategyAckPending(String groupCall) =>
      strategyCoordinator.strategyAckPending(groupCall);

  final LogStore logStore = LogStore();



  static const int kQuickTextMax = MessagingCoordinator.kQuickTextMax;

  static const int kQuickTextMaxLen = MessagingCoordinator.kQuickTextMaxLen;



  void _log(LogLevel level, String source, String message) {
    if (_disposed) return;
    logStore.add(level, source, message);
  }


  final List<TrackPt> beaconMarks = [];
  static const int maxBeaconMarks = 200;

  AprsConnector get aprs {
    return linkOrchestrator.aprs;
  }

  AprsConnector get acnLink {
    return linkOrchestrator.acnLink;
  }

  AcnClient get acn {
    return linkOrchestrator.acn;
  }

  AcnInfo? get acnInfo {
    return linkOrchestrator.acnInfo;
  }


  Future<void> fetchAcnInfo() async {
    await linkOrchestrator.fetchAcnInfo();
  }

  bool get acnOn => linkOrchestrator.enabledSources.contains(srcAcn);




  bool get acnConnected => linkOrchestrator.isUp(srcAcn);

  int get acnRx {
    return linkOrchestrator.acnRx;
  }





  String? get acnLogin {
    return linkOrchestrator.acnLogin;
  }




  bool isRfHeard(Station s) =>
      s.heardVia == srcTnc || s.heardVia == srcAudio;




  static const List<String> kMiniItemIds = UiSettingsRepositoryImpl.kMiniItemIds;

  static const List<String> kMiniStyles = UiSettingsRepositoryImpl.kMiniStyles;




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
    appThemeRepository.applySavedTheme();
    gateRepository.markInitialized();
    uiSettingsRepository.applyOrientation();
    _notify();
    unawaited(stationCoordinator.loadStationsSoon(preferencesDao));
    if (rigController.rigLocalOn) unawaited(startRigDaemon());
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
      stationCoordinator.bumpStationsVersion();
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
          rfRelayAndIgateCoordinator.igateEnabled = false;
          rfRelayAndIgateCoordinator.igateTwoWay = false;
          preferencesCoordinator.scheduleSection(rfRelayAndIgateCoordinator);
        }
        if (!consentSatisfied) beaconCoordinator.beaconArmed = false;
      },
    );
    uiSettingsRepository = UiSettingsRepositoryImpl(
      legacy: _UiSettingsLegacyAdapter(this),
      onPersist: _sectionPersist(() => uiSettingsRepository),
      onChanged: _notify,
      onApplyTheme: appThemeRepository.applySavedTheme,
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
        if (locationRepository.loc.running) {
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
        appThemeRepository.applySavedTheme();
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
            locationRepository.loc.showSubscriptionNotification(title, text, id),
        l10n: () => l10n,
      ),
    );
    preferencesCoordinator.register(subscriptionRepository);
    locationHostAdapter = AppLocationHostAdapter(
      callbacks: AppCallbacks(
        notify: _notify,
        notifyRx: _notifyRx,
        persist: _sectionPersist(() => locationRepository),
        log: _log,
      ),
      notifyCoalesced: _notifyCoalesced,
      isDisposedCallback: () => _disposed,
      locationSignal: locationSignal,
      gateRepository: gateRepository,
      uiSettingsRepository: uiSettingsRepository,
      preferencesCoordinator: preferencesCoordinator,
      trackLogStore: TrackLogStore.instance,
      linkOrchestrator: () => linkOrchestrator,
      rfRelayAndIgateCoordinator: () => rfRelayAndIgateCoordinator,
      beacon: () => beaconCoordinator,
      notifier: () => notificationCoordinator,
      healthCoordinator: () => healthCoordinator,
      mapSettings: () => mapSettings,
      powerSaveRepository: () => powerSaveRepository,
      station: () => stationCoordinator,
    );
    locationRepository = LocationRepositoryImpl(
      host: locationHostAdapter,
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
      onReloadUi: uiSettingsRepository.reloadUi,
      onBeforeRxNotify: stationCoordinator.bumpStationsVersion,
      onDeviceRegistryReady: stationCoordinator.bumpStationsVersion,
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
      getBattery: () => healthCoordinator.battery,
      getMyCall: () => identityRepository.myCall,
      getMyFullCall: () => this.myFullCall,
      getAprsStatusText: () => identityRepository.aprsStatusText,
      onSetAprsStatusText: setAprsStatusText,
      getFilterString: () => this.filterString,
      getDataNoticeAccepted: () => gateRepository.dataNoticeAccepted,
      onRequestDataNotice: () => gateRepository.requestDataNotice(),
      getInstallMarkSent: () => identityRepository.installMarkSent,
      onMarkInstallSent: () => identityRepository.markInstallSent(),
      onEnsureConsent: (want, {then}) =>
          gateRepository.ensureConsent(want, then: then),
      onHasConsent: (s) => gateRepository.hasConsent(s),
      getBlacklistHit: () => gateRepository.blacklistHit,
      getVersionBlocked: () => gateRepository.versionBlocked,
      getSatelliteMode: () => satelliteCoordinator.satelliteMode,
      getSatPath: () => satelliteCoordinator.satPath,
      getBeaconEnabled: () => beaconCoordinator.beaconEnabled,
      onSetBeaconEnabled: (v, [save = true]) => beaconCoordinator.setBeaconEnabled(v),
      onSetBeaconArmed: (v) => beaconCoordinator.beaconArmed = v,
      onBumpBeaconsSent: () => beaconCoordinator.beaconsSent++,
      getStations: () => stationCoordinator.stations,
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
      isBeaconEnabled: () => beaconCoordinator.beaconEnabled,
      onSetBeaconEnabled: (v, [save = true]) => beaconCoordinator.setBeaconEnabled(v),
      beaconAmbiguity: () => beaconCoordinator.beaconAmbiguity,
      isRfBeaconEnabled: () => this.rfBeaconEnabled,
      isAutoAckEnabled: () => _autoAckEnabled,
      onClearPendingMsgTx: () => messagingCoordinator.clearPendingTx(),
      onSetK10GlobalTxArmed: (v) => linkOrchestrator.k10GlobalTxArmed = v,
      onK10ModeChanged: (v) => linkOrchestrator.k10Mode = v,
      onSetConnected: (v) => linkOrchestrator.connected = v,
      messages: () => messagingCoordinator.messages,
      findChatGroupName: (id) =>
          groupChatCoordinator.chatGroups.where((g) => g.id == id).firstOrNull?.name,
      onParseIncomingMessage: (src, body) =>
          messagingCoordinator.parseIncomingMessage(src, body),
      myPositionReportable: () => locationRepository.myPositionReportable,
      myLat: () => locationRepository.myLat,
      myLng: () => locationRepository.myLng,
      myAlt: () => locationRepository.myAlt,
      isMyFixCoarse: () => locationRepository.myFixCoarse,
      isBeaconForceCoarse: () => beaconCoordinator.beaconForceCoarse,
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
      onReloadUi: uiSettingsRepository.reloadUi,
      onLog: _log,
      l10n: () => l10n,
      isAppInBackground: () =>
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.inactive,
      onShowMessageNotification: (src, text, {group}) =>
          locationRepository.loc.showMessageNotification(group != null ? '群·$group' : src, text),
    );
    rfRelayAndIgateCoordinator.addListener(_notify);
    preferencesCoordinator.register(rfRelayAndIgateCoordinator);
    beaconCoordinator = BeaconCoordinator(
      prefs: this.preferencesDao,
      isDisposed: () => _disposed,
      myPositionReportable: () => locationRepository.myPositionReportable,
      connected: () => linkOrchestrator.connected,
      myHasFix: () => locationRepository.myHasFix,
      myLat: () => locationRepository.myLat,
      myLng: () => locationRepository.myLng,
      myAlt: () => locationRepository.myAlt,
      mySpeed: () => locationRepository.mySpeed,
      myFixCoarse: () => locationRepository.myFixCoarse,
      myCourse: () => locationRepository.myCourse,
      myHr: () => healthCoordinator.myHr,
      mySats: () => locationRepository.mySats,
      myGrid: () => locationRepository.myGrid,
      myCall: () => identityRepository.myCall,
      myFullCall: () => this.myFullCall,
      mySymbol: () => identityRepository.mySymbol,
      myComment: () => identityRepository.myComment,
      txPath: () => this.txPath,
      locationMode: () => locationRepository.locationMode,
      nmeaGpsSupplying: () => locationRepository.nmeaGpsSupplying,
      garminSupplying: () => healthCoordinator.garmin.on && healthCoordinator.garmin.fresh,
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
      dataSource: () => linkOrchestrator.dataSource,
      sourceName: (s) => linkOrchestrator.sourceName(s),
      aprsIsOn: () => this.aprsIsOn,
      acnOn: () => this.acnOn,
      isUp: (s) => linkOrchestrator.isUp(s),
      oobeDone: () => gateRepository.oobeDone,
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
      battery: () => healthCoordinator.battery,
      stepsToday: () => healthCoordinator.stepsToday,
      satQso: () => satelliteCoordinator.satQso,
      stations: () => stationCoordinator.stations,
      chatGroups: () => groupChatCoordinator.chatGroups,
      stationAllowedFor: (s) => stationCoordinator.stationAllowedFor(s),
      mapType: () => mapSettings.mapType,
      coordDatum: () => uiSettingsRepository.coordDatum,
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
      loc: () => locationRepository.loc,
      sink: NotificationSinkAdapter(loc: () => locationRepository.loc),
      isDisposed: () => _disposed,
      ensureLocationRunning: locationRepository.ensureLocationRunning,
      refreshStrongNotice: ({force = false}) =>
          updateService.refreshStrongNotice(force: force),
      toggleConnect: linkOrchestrator.toggleConnect,
      refreshBattery: ({force = false}) => _refreshBattery(force: force),
      l10n: () => l10n,
      myHasFix: () => locationRepository.myHasFix,
      myLat: () => locationRepository.myLat,
      myLng: () => locationRepository.myLng,
      myGrid: () => locationRepository.myGrid,
      mySpeed: () => locationRepository.mySpeed,
      myAlt: () => locationRepository.myAlt,
      myCourse: () => locationRepository.myCourse,
      myHr: () => healthCoordinator.myHr,
      myHrAt: () => healthCoordinator.myHrAt,
      battery: () => healthCoordinator.battery,
      tripMileageKm: () => beaconCoordinator.tripMileageKm,
      nextBeaconIn: () => beaconCoordinator.nextBeaconIn,
      beaconPhase: () => beaconCoordinator.beaconPhase,
      beaconSecondsLeft: () => beaconCoordinator.beaconSecondsLeft,
      beaconEnabled: () => beaconCoordinator.beaconEnabled,
      rfBeaconEnabled: () => this.rfBeaconEnabled,
      stations: () => stationCoordinator.stations,
      nearbyStationCount: nearbyStationCount,
      filterRadius: () => this.filterRadius,
      enabledSources: () => linkOrchestrator.enabledSources,
      isUp: (s) => linkOrchestrator.isUp(s),
      connected: () => linkOrchestrator.connected,
      connecting: () => linkOrchestrator.connecting,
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
      online: () => stationCoordinator.online,
      packetsRx: () => stationCoordinator.packetsRx,
      packetsTx: () => stationCoordinator.packetsTx,
      unreadMessages: () => messagingCoordinator.unreadMessages,
      hrAlarm: () => healthCoordinator.hrAlarm,
      crashAlarm: () => healthCoordinator.crashAlarm,
      onPersist: _sectionPersist(() => notificationCoordinator),
      onChanged: _notify,
      timers: _timers,
    );
    notificationCoordinator.addListener(_notify);
    preferencesCoordinator.register(notificationCoordinator);
    healthCoordinator = HealthAndSafetyCoordinator(
      locationRepository: locationRepository,
      prefs: this.preferencesDao,
      stations: () => stationCoordinator.stations,
      myFullCall: () => myFullCall,
      needMotion: () => _needMotion,
      shouldPollBattery: () =>
          beaconCoordinator.beaconIncludeBattery || box.config.enabled || notificationCoordinator.notifLiveText == 'batt',
      isPowerSave: () => powerSaveRepository.powerSave,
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
      myPositionReportable: () => locationRepository.myPositionReportable,
      myHasFix: () => locationRepository.myHasFix,
      myLat: () => locationRepository.myLat,
      myLng: () => locationRepository.myLng,
      myAlt: () => locationRepository.myAlt,
      mySpeed: () => locationRepository.mySpeed,
      myCourse: () => locationRepository.myCourse,
      myAccuracy: () => locationRepository.myAccuracy,
      isAprsIsUp: () => linkOrchestrator.isUp(srcAprsIs),
      unreadMessages: () => messagingCoordinator.unreadMessages,
      myHr: () => healthCoordinator.myHr,
      batteryLevel: () => healthCoordinator.battery,
      tripMileageKm: () => beaconCoordinator.tripMileageKm,
      totalMileageKm: () => beaconCoordinator.totalMileageKm,
      nextBeaconSec: _boxUploadInSec,
      beaconIntervalSec: () => this.beaconIntervalNow,
      stepsToday: () => healthCoordinator.stepsToday,
      crashDetectEnabled: () => healthCoordinator.crashDetectEnabled,
      nearbyRows: _buildBoxNearRows,
      isUserDisconnected: () => linkOrchestrator.userDisconnected,
      onAdoptBoxLink: linkOrchestrator.adoptBoxLink,
      onGuardDeviceConnect: linkOrchestrator.guardDeviceConnect,
      onReloadUi: uiSettingsRepository.reloadUi,
      onDeviceBoundBy: linkOrchestrator.deviceBoundBy,
      onSetLinkUp: linkOrchestrator.setLinkUp,
      onScheduleReconnectIfNeeded: linkOrchestrator.scheduleReconnectIfNeeded,
      onNotifyRx: _notifyRx,
      onLog: _log,
    );
    appThemeRepository = AppThemeRepositoryImpl(
      material: () => uiSettingsRepository.uiMaterialValue,
      layout: () => uiSettingsRepository.uiLayoutValue,
      liteMode: () => uiSettingsRepository.liteMode,
      lightMode: () => uiSettingsRepository.lightMode,
      primary: () => this.themeColorValue,
      onPersist: _sectionPersist(() => appThemeRepository),
      onNotify: _notify,
    );
    linkTestRepository = LinkTestRepositoryImpl(
      audio: linkOrchestrator.audio,
      tnc: linkOrchestrator.tnc,
      connected: () => linkOrchestrator.connected,
      usingK10: () => this.usingK10,
      myFullCall: () => this.myFullCall,
      txPath: () => this.txPath,
      dataSource: () => linkOrchestrator.dataSource,
      sendVia: linkOrchestrator.sendVia,
      onSent: _onLinkTestFrameSent,
    );
    adifExportRepository = AdifExportRepositoryImpl(
      messages: () => messagingCoordinator.messages,
      chatGroups: () => groupChatCoordinator.chatGroups,
      stations: () => stationCoordinator.stations,
      onPersist: () {
        preferencesCoordinator.scheduleSection(adifExportRepository);
        _notify();
      },
    );
    clockModeRepository = ClockModeRepositoryImpl(
      packetsRx: () => stationCoordinator.packetsRx,
      stations: () => stationCoordinator.stations,
      myFullCall: () => this.myFullCall,
      myGrid: () => locationRepository.myGrid,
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
        onSubscriptionsNoted: subscriptionRepository.notePacket,
        refreshFilter: _refreshFilter,
        myTrack: () => locationRepository.myTrack,
        preferencesDao: this.preferencesDao,
        openCoordinatorStore: _openCoordinatorStore,
        disposed: () => _disposed,
        recordHeard: _recordHeard,
        activeHeardSet: () => _heard.active(),
      ),
      gate: rfRelayAndIgateCoordinator,
      acn: AcnPortAdapter(
        client: () => linkOrchestrator.acn,
        server: () => linkOrchestrator.acnServer,
        account: () => linkOrchestrator.acnAccount,
        password: () => linkOrchestrator.acnPassword,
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
      stationList: () => stationCoordinator.stations,
      onBumpStationsVersion: stationCoordinator.bumpStationsVersion,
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
        ensureLocationRunning: locationRepository.ensureLocationRunning,
        sendBeacon: beaconCoordinator.sendBeacon,
        setBeaconEnabled: beaconCoordinator.setBeaconEnabled,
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
        showNotification: locationRepository.loc.showGroupNotification,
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
      isConnected: () => linkOrchestrator.connected,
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
      locale: () => uiSettingsRepository.locale,
      appVersion: appVersion,
    );
    cloudSyncService = CloudSyncService(
      credentials: credentialStore,
      host: CloudSyncHostAdapter(
        callbacks: _callbacksFor(() => cloudSyncService),
        cloudSyncEnabled: () => cloudSyncOn,
        serverAddress: () => linkOrchestrator.acnServer,
        port: () => linkOrchestrator.acnHttpPort,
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
        publishOnAir: beaconCoordinator.publishOnAirNow,
        applySavedTheme: appThemeRepository.applySavedTheme,
        updateNotification: _updateNotification,
        enterSatelliteMode: enterSatelliteMode,
      ),
      position: locationRepository,
      tleFetcher: httpTleFetcher,
    );
    agentToolContextAdapter = AppAgentToolContextAdapter(
      callbacks: AppCallbacks(
        notify: _notify,
        notifyRx: _notifyRx,
        persist: () => preferencesCoordinator.schedulePersist(),
        log: _log,
      ),
      clearHeard: _heard.clear,
      identityRepository: identityRepository,
      locationRepository: locationRepository,
      logStore: logStore,
      linkOrchestrator: linkOrchestrator,
      gateRepository: gateRepository,
      stationCoordinator: stationCoordinator,
      messagingCoordinator: messagingCoordinator,
      groupChatCoordinator: groupChatCoordinator,
      strategyCoordinator: strategyCoordinator,
      beaconCoordinator: beaconCoordinator,
      uiSettingsRepository: uiSettingsRepository,
      appThemeRepository: appThemeRepository,
      mapSettings: mapSettings,
      healthCoordinator: healthCoordinator,
      uiIntent: uiIntent,
      preferencesCoordinator: preferencesCoordinator,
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
    TranslateService.instance.setUiLocale(uiSettingsRepository.locale);
    unawaited(ensureMembersLoaded());
    unawaited(AchievementCenter.instance.ensureLoaded());
    unawaited(_restorePreferences());
    notificationCoordinator.bindLocToggleConnect();
    unawaited(healthCoordinator.shareIn.ensureInit());
    if (!skipTimers) {
      _startTimers();
      Future.delayed(const Duration(milliseconds: 900), () async {
        if (_disposed) return;
        await _waitInitialized();
        if (_disposed) return;
        if (!gateRepository.initialized) return;
        if (!gateRepository.oobeDone) return;
        if (locationRepository.useSimLocation) {
          await locationRepository.startTracking();
          if (_disposed) return;
          _updateNotification();
          return;
        }
        for (int i = 0; i < 15; i++) {
          if (_disposed) return;
          final ok = await locationRepository.startTracking();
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
      if (_disposed || gateRepository.initialized) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }



  void maybeAskBeaconAuto() {
    if (_disposed) return;
    if (beaconCoordinator.beaconAutoAsked) return;
    if (!linkOrchestrator.connected) return;
    if (!beaconCoordinator.beaconEnabled) return;
    onAskBeaconAuto?.call();
  }

  void beaconAutoAnswered() {
    beaconCoordinator.beaconAutoAsked = true;
    preferencesCoordinator.scheduleSection(beaconCoordinator);
    _notify();
  }

  void setDevMode(bool v) {
    uiSettingsRepository.devMode = v;
    if (v) {
      final demo = makeStations();
      for (final s in demo) {
        if (!stationCoordinator.stations.any((x) => x.call == s.call)) {
          stationCoordinator.stations.add(s);
        }
        _demoCalls.add(s.call);
      }
      if (messagingCoordinator.messages.isEmpty) {
        messagingCoordinator.messages.addAll(makeMessages());
      }
    } else {
      stationCoordinator.stations.removeWhere((s) => _demoCalls.contains(s.call));
      _demoCalls.clear();
    }
    stationCoordinator.bumpStationsVersion();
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
    final persistFuture = preferencesCoordinator.persistNow();
    final stationsFuture = stationCoordinator.stationsDirty
        ? stationCoordinator.saveStationsNow()
        : null;
    locationRepository.loc.stop();
    aprs.disconnect();
    acnLink.disconnect();
    unawaited(k10.disconnect(manual: false));
    unawaited(pkwdwpl.disconnect(manual: false));
    unawaited(nmeaGps.disconnect(manual: false));
    unawaited(box.disconnect(manual: false));
    unawaited(tnc.disconnect(manual: false));
    unawaited(audio.disconnect(manual: false));
    unawaited(rigController.rigDaemon.stop());
    rigController.rigLink.disconnect();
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
      if (uiSettingsRepository.devMode) _simTick();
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
    locationRepository.loc.onFix = null;
    locationRepository.loc.onStatus = null;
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
      unawaited(preferencesCoordinator.persistNow());
      messagingCoordinator.clearMsgResendState();
      messagingCoordinator.clearPendingTx();
      locationRepository.loc.stop();
      unawaited(TrackLogStore.instance.flush());
      aprs.disconnect();
      acnLink.disconnect();
      unawaited(k10.disconnect(manual: false));
      unawaited(pkwdwpl.disconnect(manual: false));
      unawaited(nmeaGps.disconnect(manual: false));
      unawaited(box.disconnect(manual: false));
      unawaited(tnc.disconnect(manual: false));
      unawaited(audio.disconnect(manual: false));
      unawaited(rigController.rigDaemon.stop());
      rigController.rigLink.disconnect();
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



  void setIgateAllowOwn(bool v) {
    rfRelayAndIgateCoordinator.setIgateAllowOwn(v);
  }

  void resetIgateStats() {
    rfRelayAndIgateCoordinator.resetIgateStats();
  }

  bool get rfBeaconEnabled => usingK10 ? k10GlobalTxReady :
      (!usingRf || (usingTnc ? tnc.config.rfBeacon : audio.config.rfBeacon));

  bool get beaconNeedsRfEnable => beaconCoordinator.beaconEnabled && usingRf && !rfBeaconEnabled;

  Future<void> enableRfBeacon() async {
    if (!ensureRfConsent(() => unawaited(enableRfBeacon()))) return;
    if (usingTnc) {
      tnc.config.rfBeacon = true;
      await tnc.persistConfig();
    } else if (usingAudio) {
      audio.config.rfBeacon = true;
      await audio.save();
    }
    _log(LogLevel.info, '信标', '已打开射频信标（${_sourceName(linkOrchestrator.dataSource)}）');
    _notify();
    _updateNotification();
  }

  Future<AutoReportResult> toggleAutoReport() async {
    if (beaconCoordinator.beaconEnabled) {
      beaconCoordinator.setBeaconEnabled(false);
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    if (!ensureConsent(beaconConsentScopes,
        then: () => unawaited(toggleAutoReport()))) {
      return const AutoReportResult(on: false, rfEnabled: false);
    }
    beaconCoordinator.setBeaconEnabled(true);
    final needRf = beaconNeedsRfEnable;
    if (needRf) await enableRfBeacon();
    if (locationRepository.myPositionReportable) beaconCoordinator.sendBeacon();
    return AutoReportResult(on: true, rfEnabled: needRf);
  }

  bool get canAutoBeacon => linkOrchestrator.connected &&
      beaconCoordinator.beaconEnabled &&
      locationRepository.myPositionReportable &&
      beaconCoordinator.beaconArmed &&
      consentSatisfied &&
      (!locationRepository.myFixCoarse || beaconCoordinator.beaconForceCoarse || locationRepository.locationMode == 'network') &&
      rfBeaconEnabled;

  void setAcnOn(bool v) {
    linkOrchestrator.setAcnOn(v);
  }

  Future<void> reconnectAcn() async {
    await linkOrchestrator.reconnectAcn();
  }

  static const int kRigDefaultPort = rigDefaultPort;

  int get rigListenPort => rigController.rigLocalPort > 0 ? rigController.rigLocalPort : kRigDefaultPort;

  String get rigEffHost => rigController.rigLocalOn ? '127.0.0.1' : rigController.rigHost.trim();

  int get rigEffPort => rigController.rigLocalOn ? rigListenPort : rigController.rigPort;

  String get rigAddr {
    final h = rigEffHost;
    final port = rigEffPort;
    return h.isEmpty || port <= 0 ? '' : '$h:$port';
  }

  Future<bool> startRigDaemon({bool connect = true}) =>
      rigController.startRigDaemon(connect: connect);
  Future<void> setRigReuseExisting(bool v) =>
      rigController.setRigReuseExisting(v);


  late final LinkTestRepositoryImpl linkTestRepository;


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

  bool get _autoAckEnabled => linkOrchestrator.dataSourceMsg == srcK10 ? false :
      !usingRfMsg || (linkOrchestrator.dataSourceMsg == srcTnc ? tnc.config.autoAck : audio.config.autoAck);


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


  bool get rfActive => usingRf && linkOrchestrator.connected;

  bool _disposed = false;
  bool _resetting = false;
  Future<void>? _shutdownFuture;
  bool _sharedReleased = false;
  void Function()? _deviceReadyCallback;
  void Function()? _prevDeviceReadyCallback;


  void addShutdownHook(VoidCallback hook) {
    appLifecycleService.addShutdownHook(hook);
  }

  void removeShutdownHook(VoidCallback hook) {
    appLifecycleService.removeShutdownHook(hook);
  }



  void notifyChanged() {
    _notify();
  }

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


  String get beaconAttachedDetail {
    final l = l10n;
    if (beaconCoordinator.beaconIncludeHr && healthCoordinator.myHr != null && healthCoordinator.myHr! > 0) {
      return l.beaconAttachedHr('${healthCoordinator.myHr} bpm');
    }
    return l.beaconAttachedNone;
  }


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
        rfRelayAndIgateCoordinator.igateIsVerified = status == 'verified' &&
            lm.group(1)!.toUpperCase() == myFullCall.toUpperCase();
      }
      if (status == 'unverified') {
        linkOrchestrator.passcodeInvalid = true;
        _log(LogLevel.warn, '连接',
            '登录未验证：passcode 或账号口令可能不对（unverified）');
        if (linkOrchestrator.connected) {
          setConnStatus(ConnPhase.unverified);
          _notify();
          _updateNotification();
        }
      } else {
        linkOrchestrator.passcodeInvalid = false;
        _log(LogLevel.info, '连接', '登录已通过服务器验证');
      }
    }
  }


  String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }


  Future<void> reconnect() async {
    await linkOrchestrator.reconnect();
  }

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

  bool toggleStationSubscription(String call) =>
      subscriptionRepository.toggleStationSubscription(call);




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
    await preferencesCoordinator.persistNow();
    await messagingCoordinator.saveMessagesNow();
    await stationCoordinator.saveStationsNow();
    await groupChatCoordinator.saveGroupsNow();
  }

  Future<void> reloadFromPrefs() async {
    messagingCoordinator.clearLoadedContent();
    groupChatCoordinator.clearLoadedContent();
    stationCoordinator.stations.clear();
    stationCoordinator.clearTelemetry();
    await _restorePreferences();
    messagingCoordinator.recalcUnread();
    stationCoordinator.bumpStationsVersion();
    _notify();
  }

  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) => MessagingCoordinator.partnersOf(messages, groups, stations);


  void deleteConversation(String call) =>
      messagingCoordinator.deleteConversation(call);

  void clearGroupConversation(String groupId) =>
      messagingCoordinator.clearGroupConversation(groupId);

  void deleteConversations(
    Iterable<String> calls,
    Iterable<String> groupIds,
  ) => messagingCoordinator.deleteConversations(calls, groupIds);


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




  List<Station> get myOtherSsidStations {
    final me = myFullCall.toUpperCase();
    final base = _baseCall(me);
    final list = stationCoordinator.stations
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

  set acceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.acceptOtherSsidMsgs = v;

  void setAcceptOtherSsidMsgs(bool v) =>
      messagingCoordinator.setAcceptOtherSsidMsgs(v);




  static const msgResendGapChoices = MessagingCoordinator.msgResendGapChoices;


  static const msgResendTimesChoices = MessagingCoordinator.msgResendTimesChoices;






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


  @visibleForTesting
  void debugTickMsgResend(DateTime now) =>
      messagingCoordinator.tickMsgResend(now);

  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      messagingCoordinator.sendMessage(to, text,
          sentAs: sentAs, fromCall: fromCall);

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

  void deleteGroup(String groupId) =>
      groupChatCoordinator.deleteGroup(groupId);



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
    stationCoordinator.stations.clear();
    locationRepository.myTrack.clear();
    beaconMarks.clear();
    locationRepository.resetSelfFix();
    stationCoordinator.bumpStationsVersion();
    messagingCoordinator.clearAllData();
    groupChatCoordinator.reset();
    logStore.clear();
    stationCoordinator.packets.clear();
    stationCoordinator.clearTelemetry();
    stationCoordinator.packetsTx = 0;
    stationCoordinator.packetsRx = 0;
    linkOrchestrator.acnRx = 0;
    stationCoordinator.saveStations();
    messagingCoordinator.saveMessages();
    groupChatCoordinator.saveChatGroups();
    logStore.clearLogs();
    _notify();
  }

  void _simTick() {
    final moving = stationCoordinator.stations.where((s) => s.status == St.moving).toList();
    if (moving.isNotEmpty) {
      final s = moving[math.Random().nextInt(moving.length)];
      s.lat += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lng += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lastHeard = DateTime.now();
      s.track = [...s.track, TrackPt(s.lat, s.lng, DateTime.now())];
      if (s.track.length > stationCoordinator.maxTrackPts) {
        s.track = s.track.sublist(s.track.length - stationCoordinator.maxTrackPts);
      }
    }
    stationCoordinator.bumpStationsVersion();
    _notify();
  }

  late final UiIntentController uiIntent =
      UiIntentController(onChanged: _notify);






  void openStrategyMap([String groupCall = '']) =>
      uiIntent.openStrategyMap(groupCall);












  late final L10nService l10nService = L10nService(uiSettingsRepository.locale);

  AppLocalizations get l10n => l10nService.of(uiSettingsRepository.locale);

  int get beaconSecondsLeft {
    return beaconCoordinator.beaconSecondsLeft;
  }

  BeaconPhase get beaconPhase {
    if (!beaconCoordinator.beaconEnabled) return BeaconPhase.off;
    if (!linkOrchestrator.connected) return BeaconPhase.disconnected;
    if (!rfBeaconEnabled) return BeaconPhase.rfDisabled;
    if (!beaconCoordinator.beaconArmed) return BeaconPhase.needConfirm;
    if (locationRepository.nmeaGpsSupplying) return BeaconPhase.spp;
    if (healthCoordinator.garmin.on && healthCoordinator.garmin.fresh) return BeaconPhase.garmin;
    if (locationRepository.myFixCoarse && locationRepository.locationMode != 'network') {
      return beaconCoordinator.beaconForceCoarse
          ? BeaconPhase.coarseForced
          : BeaconPhase.coarseFix;
    }
    if (!locationRepository.myPositionReportable) return BeaconPhase.waitingFix;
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
    notificationCoordinator.requestRender();
  }
}

class _UiSettingsLegacyAdapter implements UiSettingsLegacyPort {
  _UiSettingsLegacyAdapter(this._state);

  final AppContainer _state;

  @override
  bool get satelliteMode => _state.satelliteCoordinator.satelliteMode;
  @override
  set satelliteMode(bool v) => _state.satelliteCoordinator.satelliteMode = v;
  @override
  bool get lowBatteryAsk => _state.healthCoordinator.lowBatteryAsk;
  @override
  void setLowBatteryAsk(bool v) => _state.healthCoordinator.setLowBatteryAsk(v);
  @override
  int get autoStartMode => _state.beaconCoordinator.autoStartMode;
  @override
  void setAutoStartMode(int v) => _state.beaconCoordinator.setAutoStartMode(v);
  @override
  String get notifStyle => _state.notificationCoordinator.notifStyle;
  @override
  void setNotifStyle(String v) => _state.notificationCoordinator.setNotifStyle(v);
  @override
  bool get notifLiveUpdates => _state.notificationCoordinator.notifLiveUpdates;
  @override
  String get notifLiveText => _state.notificationCoordinator.notifLiveText;
  @override
  void setNotifLiveText(String v) => _state.setNotifLiveText(v);
  @override
  bool isGuideSeen(String id) => _state.guideRepository.isSeen(id);
  @override
  void markGuideSeen(String id) => _state.markGuideSeen(id);
}
