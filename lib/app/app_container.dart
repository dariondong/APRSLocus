import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'adapters/acn_port_adapter.dart';
import 'adapters/agent_tool_context_adapter.dart';
import 'adapters/app_callbacks.dart';
import 'adapters/ui_settings_legacy_adapter.dart';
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
import 'app_signals.dart';
import 'services/app_reset_service.dart';
import '../model/app_info.dart';
import '../model/station.dart';
import '../model/track_point.dart';
import '../model/aprs_message.dart';
import '../model/chat_group.dart';
import '../model/packet.dart';
import '../model/log_entry.dart';
import '../utils/ssid.dart' as ssid_util;
import '../utils/coord_format.dart';
import '../utils/features.dart';
import '../domain/simulation/mock_data.dart';
import '../data/sources/device_registry.dart';
import '../data/repositories/guide_repository_impl.dart';
import '../data/repositories/notice_repository_impl.dart';
import '../data/repositories/map_settings_repository_impl.dart';
import '../data/repositories/propagation_repository_impl.dart';
import '../data/repositories/power_save_repository_impl.dart';
import '../data/repositories/clock_mode_repository_impl.dart';
import '../data/repositories/adif_export_repository_impl.dart';
import '../data/repositories/gate_repository_impl.dart';
import '../data/repositories/identity_repository_impl.dart';
import '../data/repositories/link_test_repository_impl.dart';
import '../domain/contracts/persistable_section.dart';
import '../data/repositories/preferences_coordinator.dart';
import '../domain/system/app_lifecycle_service.dart';
import '../domain/system/maintenance_service.dart';
import '../data/repositories/ui_settings_repository_impl.dart';
import '../domain/beacon/beacon_coordinator.dart';
import 'services/box_telemetry_coordinator.dart';
import 'services/health_and_safety_coordinator.dart';
import '../domain/radio/link_events.dart';
import 'services/link_orchestrator.dart';
import 'services/rf_relay_and_igate_coordinator.dart';
import '../domain/radio/rig_controller_impl.dart';
import '../domain/system/foreground_notification_coordinator.dart';
import '../domain/system/tick_service.dart';
import '../domain/services/clock.dart';
import '../data/platform/desktop_metrics_monitor.dart';
import '../domain/services/l10n_service.dart';
import '../l10n/app_localizations.dart';
import '../data/network/http_send.dart';
import '../data/radio/rig/rig_daemon.dart';
import '../data/radio/tnc/tnc_link.dart';
import '../data/devices/audio_link.dart';
import '../model/device/audio_config.dart';
import '../model/device/box_config.dart';
import '../data/sources/packet_dao_factory.dart';
import '../data/sources/station_dao_factory.dart';
import '../data/sources/message_dao_factory.dart';
import '../data/sources/credential_store.dart';
import '../data/sources/flutter_secure_key_value_store.dart';
import '../data/sources/preferences_dao.dart';
import '../domain/contracts/key_value_store.dart';
import '../data/contracts/secure_key_value_store.dart';
import '../domain/contracts/packet_repository.dart';
import '../domain/contracts/station_storage_repository.dart';
import '../data/repositories/packet_repository_impl.dart';
import '../data/repositories/station_storage_repository_impl.dart';
import '../domain/contracts/message_storage_repository.dart';
import '../data/repositories/message_storage_repository_impl.dart';
import '../data/repositories/satellite_settings_repository.dart';
import '../data/sources/pref_write_cache.dart';
import '../domain/navigation/ui_intent_controller.dart';
import '../domain/notifications/domain_signal.dart';
import '../domain/system/update_service.dart';
import 'services/cloud_sync_service.dart';
import '../domain/satellite/satellite_coordinator.dart';
import '../domain/station/station_coordinator.dart';
import '../domain/device/device_sources.dart';
import '../domain/radio/input_history.dart';
import '../domain/device/k10_work_mode.dart';
import '../ui/theme/app_theme_repository_impl.dart';
import '../domain/beacon/beacon_phase.dart';
import '../domain/beacon/smart_beacon_tier.dart';
import '../domain/radio/tnc/conn_phase.dart';
import '../domain/settings/app_mode.dart';
import '../data/repositories/location_repository_impl.dart';
import '../data/repositories/subscription_repository_impl.dart';
import '../domain/system/log_store.dart';
import '../domain/messaging/messaging_coordinator.dart';
import '../domain/messaging/group_chat_coordinator.dart';
import '../domain/messaging/strategy_coordinator.dart';
import '../data/devices/k10/k10_link.dart';
import '../model/device/k10_aprs_config.dart';
import '../data/devices/k10/k10_aprs_tx.dart';
import '../data/devices/tnc_link.dart';
import '../data/sources/honor_store.dart';
import '../ui/theme/theme.dart';
import '../domain/theme/theme_controller.dart';
import '../data/sources/achievements_store.dart';
import '../data/sources/agent_service.dart';
import '../model/acn.dart';
import '../model/consent.dart';
import '../model/garmin.dart';
import '../domain/radio/igate_controller.dart';
import '../data/platform/motion_service.dart';
import '../data/sources/offline_map_store.dart';
import '../utils/aprs_format.dart';
import '../model/strategy_map.dart';
import '../model/subscriptions.dart';
import '../data/cache/tile_cache.dart';
import '../data/sources/track_log_store.dart';
import '../data/sources/translate_service.dart';
import 'wiring/app_wiring.dart';

export '../domain/radio/link_error_text.dart' show linkErrorText;
export '../domain/device/k10_work_mode.dart';
export '../domain/device/k10_rf_blocker.dart';
export '../domain/radio/tnc/conn_phase.dart';
export '../domain/radio/input_history.dart';
export '../domain/health/steps_status.dart';
export '../domain/beacon/beacon_phase.dart';
export '../domain/position/position_source_now.dart';
export '../domain/settings/app_mode.dart';
export '../domain/messaging/messaging_coordinator.dart' show MsgResend;

class AppContainer {
  AppContainer({
    PacketRepository? packetRepository,
    StationStorageRepository? stationStorageRepository,
    MessageStorageRepository? messageStorageRepository,
    PreferencesDao? preferencesDao,
    SecureKeyValueStore? secureKeyValueStore,
    SatelliteSettingsRepository? satelliteSettings,
    K10Link? k10Link,
    TncLink? tncLink,
    AudioLink? audioLink,
    bool skipTimers = false,
    Clock? clock,
    TimerFactory? timers,
  }) {
    wiring = AppWiring(
      packetRepository: packetRepository,
      stationStorageRepository: stationStorageRepository,
      messageStorageRepository: messageStorageRepository,
      preferencesDao: preferencesDao,
      secureKeyValueStore: secureKeyValueStore,
      satelliteSettings: satelliteSettings,
      k10Link: k10Link,
      tncLink: tncLink,
      audioLink: audioLink,
      skipTimers: skipTimers,
      clock: clock,
      timers: timers,
    );
    locationRepository = wiring.locationRepository;
    locationHostAdapter = wiring.locationHostAdapter;
    agentToolContextAdapter = wiring.agentToolContextAdapter;
    mapSettings = wiring.mapSettings;
    propagationRepository = wiring.propagationRepository;
    guideRepository = wiring.guideRepository;
    appThemeRepository = wiring.appThemeRepository;
    powerSaveRepository = wiring.powerSaveRepository;
    cloudSyncService = wiring.cloudSyncService;
    satelliteCoordinator = wiring.satelliteCoordinator;
    updateService = wiring.updateService;
    noticeRepository = wiring.noticeRepository;
    adifExportRepository = wiring.adifExportRepository;
    stationCoordinator = wiring.stationCoordinator;
    messagingCoordinator = wiring.messagingCoordinator;
    groupChatCoordinator = wiring.groupChatCoordinator;
    strategyCoordinator = wiring.strategyCoordinator;
    tickService = wiring.tickService;
    tick = wiring.tick;
    appLifecycleService = wiring.appLifecycleService;
    resetService = wiring.resetService;
    signals = wiring.signals;
    maintenanceService = wiring.maintenanceService;
    this.preferencesDao = wiring.preferencesDao;
    credentialStore = wiring.credentialStore;
    this.satelliteSettings = wiring.satelliteSettings;
    preferencesCoordinator = wiring.preferencesCoordinator;
    identityRepository = wiring.identityRepository;
    uiSettingsRepository = wiring.uiSettingsRepository;
    gateRepository = wiring.gateRepository;
    healthCoordinator = wiring.healthCoordinator;
    rigController = wiring.rigController;
    boxCoordinator = wiring.boxCoordinator;
    linkOrchestrator = wiring.linkOrchestrator;
    rfRelayAndIgateCoordinator = wiring.rfRelayAndIgateCoordinator;
    beaconCoordinator = wiring.beaconCoordinator;
    notificationCoordinator = wiring.notificationCoordinator;
    subscriptionRepository = wiring.subscriptionRepository;
    linkTestRepository = wiring.linkTestRepository;
    clockModeRepository = wiring.clockModeRepository;
    this.packetRepository = wiring.packetRepository;
    logStore = wiring.logStore;
    desktopMetricsMonitor = wiring.desktopMetricsMonitor;
    locationSignal = wiring.locationSignal;
    stationsSignal = wiring.stationsSignal;
    linkSignal = wiring.linkSignal;
    uiIntent = wiring.uiIntent;
    l10nService = wiring.l10nService;
  }

  late final AppWiring wiring;
  late final LocationRepositoryImpl locationRepository;
  late final AppLocationHostAdapter locationHostAdapter;
  late final AppAgentToolContextAdapter agentToolContextAdapter;
  late final MapSettingsRepositoryImpl mapSettings;
  late final PropagationRepositoryImpl propagationRepository;
  late final GuideRepositoryImpl guideRepository;
  late final AppThemeRepositoryImpl appThemeRepository;
  late final PowerSaveRepositoryImpl powerSaveRepository;
  late final CloudSyncService cloudSyncService;
  late final SatelliteCoordinator satelliteCoordinator;
  late final UpdateService updateService;
  late final NoticeRepositoryImpl noticeRepository;
  late final AdifExportRepositoryImpl adifExportRepository;
  late final StationCoordinator stationCoordinator;
  late final MessagingCoordinator messagingCoordinator;
  late final GroupChatCoordinator groupChatCoordinator;
  late final StrategyCoordinator strategyCoordinator;
  late final TickService tickService;
  late final ValueNotifier<int> tick;
  late final AppLifecycleService appLifecycleService;
  late final AppResetService resetService;
  late final AppSignals signals;
  late final MaintenanceService maintenanceService;
  late final PreferencesDao preferencesDao;
  late final CredentialStore credentialStore;
  late final SatelliteSettingsRepository satelliteSettings;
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
  late final LinkTestRepositoryImpl linkTestRepository;
  late final ClockModeRepositoryImpl clockModeRepository;
  late final PacketRepository packetRepository;
  late final LogStore logStore;
  late final DesktopMetricsMonitor desktopMetricsMonitor;
  late final DomainSignal locationSignal;
  late final DomainSignal stationsSignal;
  late final DomainSignal linkSignal;
  late final UiIntentController uiIntent;
  late final L10nService l10nService;

  static const appVersion = AppWiring.appVersion;
  static final RegExp ssidPattern = AppWiring.ssidPattern;
  static final RegExp toCallPattern = AppWiring.toCallPattern;
  static const int statusMaxLen = AppWiring.statusMaxLen;

  static String get platformTag {
    return AppWiring.platformTag;
  }

  static const String apalocToCall = AppWiring.apalocToCall;
  static const int turnGateSpeedKmh = AppWiring.turnGateSpeedKmh;
  static const int turnGateSec = AppWiring.turnGateSec;
  static const int historyLimit = AppWiring.historyLimit;
  static const String srcAprsIs = AppWiring.srcAprsIs;
  static const String srcTnc = AppWiring.srcTnc;
  static const String srcAudio = AppWiring.srcAudio;
  static const String srcPkwdwpl = AppWiring.srcPkwdwpl;
  static const String srcK10 = AppWiring.srcK10;
  static const String srcNmeaGps = AppWiring.srcNmeaGps;
  static const String srcBox = AppWiring.srcBox;
  static const String srcAcn = AppWiring.srcAcn;
  static const Set<String> txCapableSources = AppWiring.txCapableSources;
  static const gpsSampleChoices = AppWiring.gpsSampleChoices;
  static const int powerSaveGpsSec = AppWiring.powerSaveGpsSec;
  static const syncModes = AppWiring.syncModes;
  static const syncAutoChoices = AppWiring.syncAutoChoices;
  static const Duration satPassWindow = AppWiring.satPassWindow;
  static const List<String> satFavoriteDefaults = AppWiring.satFavoriteDefaults;
  static const int updateChannelsTtlMs = AppWiring.updateChannelsTtlMs;
  static const int strongNoticeTtlMs = AppWiring.strongNoticeTtlMs;
  static const updatePkgActions = AppWiring.updatePkgActions;
  static const List<String> stationSorts = AppWiring.stationSorts;
  static const Map<String, List<String>> countryCallPrefixes = AppWiring.countryCallPrefixes;
  static const Map<String, String> countryNames = AppWiring.countryNames;
  static const int kQuickTextMax = AppWiring.kQuickTextMax;
  static const int kQuickTextMaxLen = AppWiring.kQuickTextMaxLen;
  static const int maxBeaconMarks = AppWiring.maxBeaconMarks;
  static const List<String> kMiniItemIds = AppWiring.kMiniItemIds;
  static const List<String> kMiniStyles = AppWiring.kMiniStyles;
  static const int kRigDefaultPort = AppWiring.kRigDefaultPort;
  static const int tncMaxMsgLen = AppWiring.tncMaxMsgLen;
  static const msgResendGapChoices = AppWiring.msgResendGapChoices;
  static const msgResendTimesChoices = AppWiring.msgResendTimesChoices;

  void dispose() {
    wiring.dispose();
  }
}
