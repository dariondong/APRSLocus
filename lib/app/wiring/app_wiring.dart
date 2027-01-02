import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../adapters/acn_port_adapter.dart';
import '../adapters/agent_tool_context_adapter.dart';
import '../adapters/app_callbacks.dart';
import '../adapters/ui_settings_legacy_adapter.dart';
import '../adapters/cloud_sync_host_adapter.dart';
import '../adapters/coordinator_store_adapter.dart';
import '../adapters/group_chat_event_sink_adapter.dart';
import '../adapters/group_chat_strings_adapter.dart';
import '../adapters/location_host_adapter.dart';
import '../adapters/messaging_event_sink_adapter.dart';
import '../adapters/messaging_host_adapter.dart';
import '../adapters/notification_sink_adapter.dart';
import '../adapters/satellite_event_sink_adapter.dart';
import '../adapters/station_directory_adapter.dart';
import '../adapters/station_event_sink_adapter.dart';
import '../adapters/strategy_event_sink_adapter.dart';
import '../adapters/strategy_strings_adapter.dart';
import '../adapters/subscription_host_adapter.dart';
import '../adapters/tle_fetcher_adapter.dart';
import '../app_runtime.dart';
import '../app_signals.dart';
import '../services/app_reset_service.dart';
import '../../model/app_info.dart';
import '../../model/station.dart';
import '../../model/track_point.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/packet.dart';
import '../../model/log_entry.dart';
import '../../utils/ssid.dart' as ssid_util;
import '../../utils/coord_format.dart';
import '../../utils/features.dart';
import '../../domain/simulation/mock_data.dart';
import '../../data/sources/device_registry.dart';
import '../../data/repositories/guide_repository_impl.dart';
import '../../data/repositories/notice_repository_impl.dart';
import '../../data/repositories/map_settings_repository_impl.dart';
import '../../data/repositories/propagation_repository_impl.dart';
import '../../data/repositories/power_save_repository_impl.dart';
import '../../data/repositories/clock_mode_repository_impl.dart';
import '../../data/repositories/adif_export_repository_impl.dart';
import '../../data/repositories/gate_repository_impl.dart';
import '../../data/repositories/identity_repository_impl.dart';
import '../../data/repositories/link_test_repository_impl.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../data/repositories/preferences_coordinator.dart';
import '../../domain/system/app_lifecycle_service.dart';
import '../../domain/system/maintenance_service.dart';
import '../../data/repositories/ui_settings_repository_impl.dart';
import '../../domain/beacon/beacon_coordinator.dart';
import '../services/box_telemetry_coordinator.dart';
import '../services/health_and_safety_coordinator.dart';
import '../../domain/radio/aprs/aprs_base.dart';
import '../../domain/radio/aprs/aprs_line_parser.dart';
import '../../domain/radio/link_events.dart';
import '../../domain/radio/link/ports/link_environment.dart';
import '../../domain/radio/link/services/input_history_store.dart';
import '../services/link_orchestrator.dart';
import '../services/rf_relay_and_igate_coordinator.dart';
import '../../domain/radio/rig_controller_impl.dart';
import '../../domain/system/foreground_notification_coordinator.dart';
import '../../domain/system/tick_service.dart';
import '../../domain/services/clock.dart';
import '../../data/platform/desktop_metrics.dart';
import '../../data/platform/desktop_metrics_monitor.dart';
import '../../domain/services/l10n_service.dart';
import '../../l10n/app_localizations.dart';
import '../../data/network/http_send.dart';
import '../../data/network/strong_notice_service.dart';
import '../../data/network/update_channels_service.dart';
import '../../data/radio/rig/rig_daemon.dart';
import '../../data/radio/rig/rig_link.dart';
import '../../data/radio/tnc/tnc_link.dart';
import '../../data/devices/audio_link.dart';
import '../../model/device/audio_config.dart';
import '../../model/device/box_config.dart';
import '../../data/sources/packet_dao_factory.dart';
import '../../data/sources/station_dao_factory.dart';
import '../../data/sources/message_dao_factory.dart';
import '../../data/sources/credential_store.dart';
import '../../data/sources/flutter_secure_key_value_store.dart';
import '../../data/sources/preferences_dao.dart';
import '../../domain/contracts/key_value_store.dart';
import '../../data/contracts/secure_key_value_store.dart';
import '../../domain/contracts/packet_repository.dart';
import '../../domain/contracts/station_storage_repository.dart';
import '../../data/repositories/packet_repository_impl.dart';
import '../../data/repositories/station_storage_repository_impl.dart';
import '../../domain/contracts/message_storage_repository.dart';
import '../../data/repositories/message_storage_repository_impl.dart';
import '../../data/repositories/satellite_settings_repository.dart';
import '../../data/sources/pref_write_cache.dart';
import '../../domain/navigation/ui_intent_controller.dart';
import '../../domain/notifications/domain_signal.dart';
import '../../domain/system/update_service.dart';
import '../services/cloud_sync_service.dart';
import '../../domain/satellite/satellite_coordinator.dart';
import '../../domain/station/station_coordinator.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/radio/input_history.dart';
import '../../domain/device/k10_work_mode.dart';
import '../../ui/theme/app_theme_repository_impl.dart';
import '../../domain/beacon/beacon_phase.dart';
import '../../domain/beacon/smart_beacon_tier.dart';
import '../../domain/radio/tnc/conn_phase.dart';
import '../../domain/settings/app_mode.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../domain/system/log_store.dart';
import '../../domain/messaging/messaging_coordinator.dart';
import '../../domain/messaging/group_chat_coordinator.dart';
import '../../domain/messaging/strategy_coordinator.dart';
import '../../data/devices/k10/k10_link.dart';
import '../../model/device/k10_aprs_config.dart';
import '../../data/devices/k10/k10_aprs_tx.dart';
import '../../data/devices/tnc_link.dart';
import '../../data/sources/honor_store.dart';
import '../../ui/theme/theme.dart';
import '../../domain/theme/theme_controller.dart';
import '../../data/sources/achievements_store.dart';
import '../../data/sources/agent_service.dart';
import '../../model/acn.dart';
import '../../model/consent.dart';
import '../../model/garmin.dart';
import '../../domain/radio/igate_controller.dart';
import '../../data/platform/motion_service.dart';
import '../../data/sources/offline_map_store.dart';
import '../../utils/aprs_format.dart';
import '../../model/strategy_map.dart';
import '../../model/subscriptions.dart';
import '../../data/cache/tile_cache.dart';
import '../../data/sources/track_log_store.dart';
import '../../data/sources/translate_service.dart';

class AppWiring {
  final Clock _clock;
  final TimerFactory _timers;
  final bool _skipTimers;
  AppRuntime? _runtime;
  static const appVersion = AppInfo.version;

  static final RegExp ssidPattern = ssid_util.ssidPattern;

  static final RegExp toCallPattern = RegExp(
    r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$',
  );
  static final RegExp _wsRe = RegExp(r'\s+');
  static final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _stepsRe = RegExp(r'STEPS=(\d+)');
  static final RegExp _digiAckRe = RegExp(r'\{[A-Za-z0-9]{1,5}$');
  static final RegExp _rfAckMsgRe = RegExp(
    r'^:([^:]{9}):.*\{([A-Za-z0-9]{1,5})$',
  );
  static final RegExp _leadingCommaSpaceRe = RegExp(r'^[,\s]+');
  static final RegExp _isLogRespRe = RegExp(
    r'#\s*logresp[:\s]*(\S+)\s+(unverified|verified)',
    caseSensitive: false,
  );
  static final RegExp _ackIdRe = RegExp(r'^[A-Za-z0-9]{1,5}$');

  static const int statusMaxLen = 60;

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

  void Function(String from, String groupCall, String groupName)?
  onInviteReceived;

  void Function(String groupCall, String event)? onGroupEvent;

  late final LocationRepositoryImpl locationRepository;
  late final AppLocationHostAdapter locationHostAdapter;
  late final AppAgentToolContextAdapter agentToolContextAdapter;

  ({String? url, bool noLink})? consumeShareNotice() =>
      healthCoordinator.consumeShareNotice();

  void _syncFilterToPosition() {
    if (!mapSettings.filterFollow) return;
    if (locationRepository.myLat == null || locationRepository.myLng == null)
      return;
    mapSettings.filterLat = locationRepository.myLat!;
    mapSettings.filterLng = locationRepository.myLng!;
    linkOrchestrator.refreshFilter();
  }

  void Function()? onAskBeaconAuto;

  static const String apalocToCall = 'APALOC';

  static bool _heardToday(DateTime t, DateTime now) =>
      t.year == now.year && t.month == now.month && t.day == now.day;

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

  Future<void> _refreshBattery({bool force = false}) =>
      healthCoordinator.refreshBattery(force: force);

  int? _boxUploadInSec() {
    return beaconCoordinator.boxUploadInSec();
  }

  List<BoxNearRow> _buildBoxNearRows() {
    if (!locationRepository.myHasFix ||
        locationRepository.myLat == null ||
        locationRepository.myLng == null)
      return const [];
    final lat = locationRepository.myLat!, lng = locationRepository.myLng!;
    final list = healthCoordinator.nearbyStations(
      mapSettings.filterRadius.toDouble(),
      limit: 8,
    );
    final rows = <BoxNearRow>[];
    for (final st in list) {
      if (st.call == identityRepository.myFullCall) continue;
      rows.add(
        BoxNearRow(
          call: st.call,
          distM: (st.distKm(lat, lng) * 1000).round(),
          brg: st.bearingFrom(lat, lng).round(),
          ageSec: DateTime.now().difference(st.lastHeard).inSeconds,
          comment: st.comment ?? '',
        ),
      );
    }
    return rows;
  }

  late final MapSettingsRepositoryImpl mapSettings;

  void _onMapSettingsChanged() {
    preferencesCoordinator.scheduleSection(mapSettings);
    signals.notify();
  }

  void _onThemeControllerChanged() {
    preferencesCoordinator.scheduleSection(ThemeController.instance);
  }

  void _ensureSmartTiers() {
    if (beaconCoordinator.smartTiers.isEmpty)
      beaconCoordinator.smartTiers.addAll(
        BeaconCoordinator.defaultSmartTiers(),
      );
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
        t.minDistM = t.minDistM < 20
            ? 20
            : (t.minDistM > 20000 ? 20000 : t.minDistM);
      }
      if (t.minTurnDeg != 0) {
        t.minTurnDeg = t.minTurnDeg < 10
            ? 10
            : (t.minTurnDeg > 180 ? 180 : t.minTurnDeg);
      }
    }
    beaconCoordinator.smartTiers.sort(
      (a, b) => a.minSpeed.compareTo(b.minSpeed),
    );
  }

  static const int turnGateSpeedKmh = 5;
  static const int turnGateSec = 20;

  late final GuideRepositoryImpl guideRepository;

  static const int historyLimit = InputHistoryStore.historyLimit;

  final HeardList _heard = HeardList();

  bool _rxSourceUp(String source) => source == srcK10
      ? linkOrchestrator.k10.config.enabled &&
            linkOrchestrator.k10.receivingAprs
      : linkOrchestrator.isUp(source);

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
                              : (s == srcK10
                                    ? '泉盛 K10 Pro（BLE）'
                                    : 'APRS-IS')))));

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

  void _notePosTxLink(String src) {
    if (linkOrchestrator.advChannels ||
        !txCapableSources.contains(src) ||
        linkOrchestrator.posTxExtra.contains(src))
      return;
    linkOrchestrator.posTxExtra = <String>[...linkOrchestrator.posTxExtra, src];
  }

  @visibleForTesting
  @visibleForTesting
  void debugFeedLine(String line) {
    stationCoordinator.onAprsLine(line, rf: false, source: srcAprsIs);
    rfRelayAndIgateCoordinator.handleServerLine(
      line,
      rf: false,
      source: srcAprsIs,
    );
  }

  late final AppThemeRepositoryImpl appThemeRepository;

  static const gpsSampleChoices = LocationRepositoryImpl.gpsSampleChoices;

  static const int powerSaveGpsSec = LocationRepositoryImpl.powerSaveGpsSec;

  late final PowerSaveRepositoryImpl powerSaveRepository;

  void _onPowerSaveChanged(bool v) {
    locationRepository.onPowerSaveChanged();
    healthCoordinator.onPowerSaveChanged(v);
  }

  late final CloudSyncService cloudSyncService;

  static const syncModes = CloudSyncService.syncModes;

  static const syncAutoChoices = CloudSyncService.syncAutoChoices;

  late final SatelliteCoordinator satelliteCoordinator;

  static const Duration satPassWindow = SatelliteCoordinator.satPassWindow;

  static const List<String> satFavoriteDefaults =
      SatelliteCoordinator.satFavoriteDefaults;

  late final UpdateService updateService;

  static const int updateChannelsTtlMs = UpdateService.updateChannelsTtlMs;

  static const int strongNoticeTtlMs = UpdateService.strongNoticeTtlMs;

  static const updatePkgActions = UpdateService.updatePkgActions;

  late final NoticeRepositoryImpl noticeRepository;

  void _onNoticeRepositoryChanged() {
    preferencesCoordinator.scheduleSection(noticeRepository);
    signals.notify();
  }

  late final AdifExportRepositoryImpl adifExportRepository;

  String get myBaseCall => _baseCall(identityRepository.myCall);

  final Set<String> _demoCalls = {};

  bool get _needMotion =>
      uiSettingsRepository.sensorAssist || healthCoordinator.crashDetectEnabled;

  late final StationCoordinator stationCoordinator;
  late final MessagingCoordinator messagingCoordinator;
  late final GroupChatCoordinator groupChatCoordinator;
  late final StrategyCoordinator strategyCoordinator;

  static const List<String> stationSorts = StationCoordinator.stationSorts;

  static const Map<String, List<String>> countryCallPrefixes =
      StationCoordinator.countryCallPrefixes;

  static const Map<String, String> countryNames =
      StationCoordinator.countryNames;

  final LogStore logStore = LogStore();

  static const int kQuickTextMax = MessagingCoordinator.kQuickTextMax;

  static const int kQuickTextMaxLen = MessagingCoordinator.kQuickTextMaxLen;

  static const int maxBeaconMarks = 200;

  static const List<String> kMiniItemIds =
      UiSettingsRepositoryImpl.kMiniItemIds;

  static const List<String> kMiniStyles = UiSettingsRepositoryImpl.kMiniStyles;

  TimerHandle? _simTimer;

  late final TickService tickService;
  late final ValueNotifier<int> tick = tickService.tick;
  late final DesktopMetricsMonitor desktopMetricsMonitor =
      DesktopMetricsMonitor(
        enabled: () => beaconCoordinator.beaconIncludeDeskLoad,
        timers: _timers,
      );
  static Future<void> _noopPrefsMigration(PreferencesDao prefs) async {}

  static Future<void> _disablePressureByDefaultMigration(
    PreferencesDao prefs,
  ) async {
    await disableBeaconPressureByDefault(prefs);
  }

  Future<void> _restorePreferences() async {
    await preferencesCoordinator.loadAll();
    linkOrchestrator.syncIgnoredStations(stationCoordinator.ignoredStations);
    locationRepository.applyLoadedSampling();
    appThemeRepository.applySavedTheme();
    gateRepository.markInitialized();
    uiSettingsRepository.applyOrientation();
    signals.notify();
    unawaited(stationCoordinator.loadStationsSoon(preferencesDao));
    if (rigController.rigLocalOn) unawaited(rigController.startRigDaemon());
    unawaited(_runStartupRechecks());
  }

  Future<void> _runStartupRechecks() async {
    await _runStartupCheck(gateRepository.recheckBlacklist);
    await _runStartupCheck(gateRepository.recheckMinVersion);
    await _runStartupCheck(gateRepository.recheckAgentAllow);
    await _runStartupCheck(updateService.refreshUpdateChannels);
    await _runStartupCheck(updateService.refreshStrongNotice);
  }

  Future<void> _runStartupCheck(Future<void> Function() check) async {
    try {
      await check().timeout(
        const Duration(milliseconds: 400),
        onTimeout: () {},
      );
    } catch (e) {
      signals.log(LogLevel.warn, '启动', '后台检查失败：$e');
    }
  }

  VoidCallback _sectionPersist(PersistableSection Function() section) {
    return () {
      preferencesCoordinator.scheduleSection(section());
    };
  }

  AppCallbacks _callbacksFor(PersistableSection Function() section) {
    return AppCallbacks(
      notify: signals.notify,
      notifyRx: signals.notifyRx,
      persist: _sectionPersist(section),
      log: signals.log,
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
      signals.notify();
    };
    _prevDeviceReadyCallback = AprsDevice.instance.onReady;
    _deviceReadyCallback = callback;
    AprsDevice.instance.onReady = callback;
    unawaited(AprsDevice.instance.ensureLoaded());
  }

  late final AppLifecycleService appLifecycleService;
  late final AppResetService resetService;
  late final AppSignals signals;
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
  late final PropagationRepositoryImpl propagationRepository;

  AppWiring({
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
  }) : _ownsPacketRepository = packetRepository == null,
       packetRepository =
           packetRepository ?? PacketRepositoryImpl(createPacketDao()),
       _ownsStationStorage = stationStorageRepository == null,
       stationStorageRepository =
           stationStorageRepository ??
           StationStorageRepositoryImpl(createStationDao()),
       _ownsMessageStorage = messageStorageRepository == null,
       messageStorageRepository =
           messageStorageRepository ??
           MessageStorageRepositoryImpl(createMessageDao()),
       preferencesDao = preferencesDao ?? PreferencesDao(),
       _clock = clock ?? const SystemClock(),
       _timers = timers ?? const SystemTimerFactory(),
       _skipTimers = skipTimers {
    credentialStore = CredentialStore(
      secure: secureKeyValueStore ?? FlutterSecureKeyValueStore(),
      prefs: this.preferencesDao,
    );
    tickService = TickService(timers: _timers);
    signals = AppSignals(
      locationSignal: locationSignal,
      stationsSignal: stationsSignal,
      linkSignal: linkSignal,
      logStore: logStore,
      onStateChanged: () {
        appLifecycleService.notifyStateChanged();
        maintenanceService.notifyStateChanged();
      },
      onUpdateNotification: () => notificationCoordinator.requestRender(),
      isDisposed: () => _disposed,
      isResetting: () => _resetting,
    );
    guideRepository = GuideRepositoryImpl(
      onPersist: () => preferencesCoordinator.scheduleSection(guideRepository),
      onChanged: signals.notify,
    );
    appLifecycleService = AppLifecycleService(
      closeToTray: () => uiSettingsRepository.closeToTray,
      setCloseToTray: (v) => uiSettingsRepository.setCloseToTray(v),
      isDisposed: () => _disposed,
      shutdownForExit: _performShutdownForExit,
      restartOobe: () => resetService.restartOobe(),
    );
    maintenanceService = MaintenanceService(
      clearAllData: () => resetService.clearAllData(),
      factoryReset: () => resetService.factoryReset(),
    );
    this.satelliteSettings =
        satelliteSettings ?? SatelliteSettingsRepository(this.preferencesDao);
    _prefWriter = PrefWriteCache(this.preferencesDao);
    identityRepository = IdentityRepositoryImpl(
      onPersist: _sectionPersist(() => identityRepository),
      onChanged: signals.notify,
      beaconSymbolNow: () => beaconCoordinator.beaconSymbolNow,
    );
    gateRepository = GateRepositoryImpl(
      identity: identityRepository,
      appVersion: appVersion,
      beaconConsentScopes: () => linkOrchestrator.beaconConsentScopes,
      onToggleConnect: () => linkOrchestrator.toggleConnect(),
      onShutdownForExit: appLifecycleService.shutdownForExit,
      onLog: signals.log,
      onPersist: _sectionPersist(() => gateRepository),
      onChanged: signals.notify,
      onUpdateNotification: signals.updateNotification,
      onOobeCompleted: () =>
          unawaited(locationRepository.requestLocationAfterOobe()),
      onConsentRevoked: (s) {
        if (s == ConsentScope.rf) linkOrchestrator.k10.stopAutoBeacon();
        if (s == ConsentScope.rf || s == ConsentScope.igate) {
          rfRelayAndIgateCoordinator.discardK10SavedSetup();
          rfRelayAndIgateCoordinator.clearRfSession();
          rfRelayAndIgateCoordinator.igateEnabled = false;
          rfRelayAndIgateCoordinator.igateTwoWay = false;
          preferencesCoordinator.scheduleSection(rfRelayAndIgateCoordinator);
        }
        if (!gateRepository.consentSatisfied)
          beaconCoordinator.beaconArmed = false;
      },
    );
    uiSettingsRepository = UiSettingsRepositoryImpl(
      legacy: UiSettingsLegacyAdapter(
        satellite: () => satelliteCoordinator,
        health: () => healthCoordinator,
        beacon: () => beaconCoordinator,
        notification: () => notificationCoordinator,
        guide: () => guideRepository,
      ),
      onPersist: _sectionPersist(() => uiSettingsRepository),
      onChanged: signals.notify,
      onApplyTheme: () => appThemeRepository.applySavedTheme(),
      onUpdateNotification: signals.updateNotification,
      onLocaleChanged: TranslateService.instance.setUiLocale,
      onPerfModeChanged: (bad) {
        C.perfMode = bad;
        signals.log(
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
      sections: [identityRepository, uiSettingsRepository, gateRepository],
      onLog: signals.log,
      canPersist: () => !_disposed && !_resetting,
      currentVersion: 2,
      migrations: [
        _noopPrefsMigration,
        _disablePressureByDefaultMigration,
      ],
    );
    rigController = RigControllerImpl(
      rigLink: createRigLink(),
      rigDaemon: createRigDaemon(),
      onPersist: _sectionPersist(() => rigController),
      onChanged: signals.notify,
      onLog: signals.log,
    );
    preferencesCoordinator.register(rigController);
    subscriptionRepository = SubscriptionRepositoryImpl(
      host: SubscriptionHostAdapter(
        fullCall: () => identityRepository.myFullCall,
        isDisposed: () => _disposed,
        isResetting: () => _resetting,
        callbacks: _callbacksFor(() => subscriptionRepository),
        showNotification: (title, text, id) => locationRepository.loc
            .showSubscriptionNotification(title, text, id),
        l10n: () => l10n,
      ),
    );
    preferencesCoordinator.register(subscriptionRepository);
    locationHostAdapter = AppLocationHostAdapter(
      callbacks: AppCallbacks(
        notify: signals.notify,
        notifyRx: signals.notifyRx,
        persist: _sectionPersist(() => locationRepository),
        log: signals.log,
      ),
      notifyCoalesced: signals.notifyCoalesced,
      isDisposedCallback: () => _disposed,
      locationSignal: locationSignal,
      gateRepository: gateRepository,
      uiSettingsRepository: uiSettingsRepository,
      preferencesCoordinator: preferencesCoordinator,
      trackLogStore: TrackLogStore.instance,
      isNmeaGpsFresh: () =>
          linkOrchestrator.nmeaGpsOn && linkOrchestrator.nmeaGps.fresh,
      onRefreshFilter: () => linkOrchestrator.refreshFilter(),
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
    late final InputHistoryStore inputHistoryStore;
    inputHistoryStore = InputHistoryStore(
      env: LinkEnvironment(
        l10n: () => l10n,
        log: signals.log,
        persist: _sectionPersist(() => inputHistoryStore),
        notify: signals.notifyCoalesced,
        notifyRx: signals.notifyRx,
        reloadUi: uiSettingsRepository.reloadUi,
      ),
    );
    linkOrchestrator = LinkOrchestrator(
      credentials: credentialStore,
      clock: _clock,
      timers: _timers,
      inputHistoryStore: inputHistoryStore,
      k10: k10Link,
      tnc: tncLink,
      audio: audioLink,
      pttHook: rigController,
      linkSignal: linkSignal,
      locationRepository: locationRepository,
      getL10n: () => l10n,
      onPersist: () {
        preferencesCoordinator.scheduleSection(linkOrchestrator);
        preferencesCoordinator.scheduleSection(linkOrchestrator.sourceRouter);
      },
      onUpdateNotification: signals.updateNotification,
      onReloadUi: uiSettingsRepository.reloadUi,
      onBeforeRxNotify: () => stationCoordinator.bumpStationsVersion(),
      onDeviceRegistryReady: () => stationCoordinator.bumpStationsVersion(),
      onLog: signals.log,
      onBumpAchievement: (k) => AchievementCenter.instance.bump(k),
      onPushPacket: (p) => stationCoordinator.pushPacket(p),
      onBumpPacketsTx: () => stationCoordinator.packetsTx++,
      onClearPackets: () => stationCoordinator.clearPackets(),
      onSyncAcnStations: () => stationCoordinator.syncAcnStations(),
      isAcnSyncing: () => stationCoordinator.acnSyncing,
      getAcnLast: () => stationCoordinator.acnLast,
      onDropSyncSessionIfMoved: (oldServer, [oldPort]) =>
          cloudSyncService.dropSyncSessionIfMoved(oldServer, oldPort),
      getCloudSyncOn: () =>
          uiSettingsRepository.featureEnabled(AppFeature.cloudSync),
      getBattery: () => healthCoordinator.battery,
      getMyCall: () => identityRepository.myCall,
      getMyFullCall: () => identityRepository.myFullCall,
      getAprsStatusText: () => identityRepository.aprsStatusText,
      onSetAprsStatusText: identityRepository.setAprsStatusText,
      getFilterString: () => mapSettings.filterString,
      getDataNoticeAccepted: () => gateRepository.dataNoticeAccepted,
      onRequestDataNotice: ({then}) => gateRepository.requestDataNotice(then: then),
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
      onSetBeaconEnabled: (v, [save = true]) =>
          beaconCoordinator.setBeaconEnabled(v),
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
      onClearRfSession: () {
        rfRelayAndIgateCoordinator.endK10SetupSession();
        rfRelayAndIgateCoordinator.clearRfSession();
      },
      onRfSessionEnded: (src) => rfRelayAndIgateCoordinator.rfSessionEnded(src),
      onNoteRfTx: (raw) => rfRelayAndIgateCoordinator.noteRfTx(raw),
      onNoteK10Tx: (preview, {required kind, required info}) =>
          rfRelayAndIgateCoordinator.noteK10Tx(preview, kind: kind, info: info),
      hasK10PacketReceipt: (raw) =>
          rfRelayAndIgateCoordinator.hasK10PacketReceipt(raw),
      onRecordRfRelay: (ev) => rfRelayAndIgateCoordinator.recordRfRelay(ev),
      getRfEpoch: () => rfRelayAndIgateCoordinator.rfEpoch,
      onClearK10Acks: () => rfRelayAndIgateCoordinator.clearK10Acks(),
      onK10MessageRouteChanged: (value) =>
          rfRelayAndIgateCoordinator.setK10SetupMessageRoute(value),
      onClearIgateDedupe: () => rfRelayAndIgateCoordinator.clearIgateDedupe(),
      onClearHeard: _heard.clear,
    );
    linkOrchestrator.addListener(signals.notify);
    preferencesCoordinator.register(inputHistoryStore);
    preferencesCoordinator.register(linkOrchestrator);
    preferencesCoordinator.register(linkOrchestrator.sourceRouter);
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
      myFullCall: () => identityRepository.myFullCall,
      isBlacklistBlocked: () => gateRepository.blacklistHit != null,
      hasConsent: (s) => gateRepository.hasConsent(s),
      onEnsureRfConsent: ([then]) => linkOrchestrator.ensureRfConsent(then),
      onEnsureIgateConsent: ([then]) => gateRepository.ensureIgateConsent(then),
      onConnectK10SetupNetwork: linkOrchestrator.connectAprsIsFromGuide,
      onLocateForK10Setup: locationRepository.startTracking,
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
      isUserDisconnected: () => linkOrchestrator.k10UserDisconnected,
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
      onSetBeaconEnabled: (v, [save = true]) =>
          beaconCoordinator.setBeaconEnabled(v),
      beaconAmbiguity: () => beaconCoordinator.beaconAmbiguity,
      isRfBeaconEnabled: () => beaconCoordinator.rfBeaconEnabled,
      isAutoAckEnabled: () => _autoAckEnabled,
      onClearPendingMsgTx: () => messagingCoordinator.clearPendingTx(),
      onSetK10GlobalTxArmed: (v) => linkOrchestrator.k10GlobalTxArmed = v,
      onK10ModeChanged: (v) => linkOrchestrator.k10Mode = v,
      onSetConnected: (v) => linkOrchestrator.connected = v,
      messages: () => messagingCoordinator.messages,
      findChatGroupName: (id) => groupChatCoordinator.chatGroups
          .where((g) => g.id == id)
          .firstOrNull
          ?.name,
      onParseIncomingMessage: (
        String src,
        String body, {
        String? radioCall,
        required bool acceptK10Ack,
      }) =>
          messagingCoordinator.parseIncomingMessage(
            src,
            body,
            radioCall: radioCall,
            acceptK10Ack: acceptK10Ack,
          ),
      myPositionReportable: () => locationRepository.myPositionReportable,
      myLat: () => locationRepository.myLat,
      myLng: () => locationRepository.myLng,
      myAlt: () => locationRepository.myAlt,
      beaconAltOverrideM: () => beaconCoordinator.beaconAltOverrideM,
      beaconHeartRate: () => beaconCoordinator.beaconHeartRate,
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
      onAdoptK10Link: linkOrchestrator.adoptK10Link,
      onBeginK10Connect: linkOrchestrator.beginK10Connect,
      onK10AprsLine: (line, {required rf, required source}) =>
          stationCoordinator.onAprsLine(line, rf: rf, source: source),
      onRefreshConnected: () => linkOrchestrator.refreshConnected(),
      onRefreshFilter: linkOrchestrator.refreshFilter,
      onPersist: _sectionPersist(() => rfRelayAndIgateCoordinator),
      onPersistK10Setup: () => rfRelayAndIgateCoordinator.save(_prefWriter),
      onUpdateNotification: signals.updateNotification,
      onNotifyRx: signals.notifyRx,
      onReloadUi: uiSettingsRepository.reloadUi,
      onLog: signals.log,
      l10n: () => l10n,
      isAppInBackground: () =>
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.inactive,
      onShowMessageNotification: (src, text, {group}) => locationRepository.loc
          .showMessageNotification(group != null ? '群·$group' : src, text),
    );
    rfRelayAndIgateCoordinator.addListener(signals.notify);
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
      myPressure: () => MotionService.instance.pressureHpa,
      myGrid: () => locationRepository.myGrid,
      myCall: () => identityRepository.myCall,
      myFullCall: () => identityRepository.myFullCall,
      mySymbol: () => identityRepository.mySymbol,
      myComment: () => identityRepository.myComment,
      txPath: () => linkOrchestrator.txPath,
      locationMode: () => locationRepository.locationMode,
      nmeaGpsSupplying: () => locationRepository.nmeaGpsSupplying,
      garminSupplying: () =>
          healthCoordinator.garmin.on && healthCoordinator.garmin.fresh,
      usingK10: () => linkOrchestrator.usingK10,
      usingRf: () => linkOrchestrator.usingRf,
      usingTnc: () => linkOrchestrator.usingTnc,
      usingAudio: () => linkOrchestrator.usingAudio,
      k10GlobalTxReady: () => rfRelayAndIgateCoordinator.k10GlobalTxReady,
      tncRfBeacon: () => linkOrchestrator.tnc.config.rfBeacon,
      audioRfBeacon: () => linkOrchestrator.audio.config.rfBeacon,
      enableTncRfBeacon: () async {
        linkOrchestrator.tnc.config.rfBeacon = true;
        await linkOrchestrator.tnc.persistConfig();
      },
      enableAudioRfBeacon: () async {
        linkOrchestrator.audio.config.rfBeacon = true;
        await linkOrchestrator.audio.save();
      },
      dataSource: () => linkOrchestrator.dataSource,
      sourceName: (s) => linkOrchestrator.sourceName(s),
      aprsIsOn: () => linkOrchestrator.aprsIsOn,
      acnOn: () => linkOrchestrator.acnOn,
      isUp: (s) => linkOrchestrator.isUp(s),
      oobeDone: () => gateRepository.oobeDone,
      anyLinkUp: () => linkOrchestrator.anyLinkUp,
      toggleConnect: linkOrchestrator.toggleConnect,
      consentSatisfied: () => gateRepository.consentSatisfied,
      ensureBeaconConsent: ({then}) => gateRepository.ensureConsent(
        linkOrchestrator.beaconConsentScopes,
        then: then,
      ),
      ensureRfConsent: ([then]) => linkOrchestrator.ensureRfConsent(then),
      sendRaw: linkOrchestrator.sendRaw,
      sendVia: (src, raw) =>
          linkOrchestrator.sendVia(src, linkOrchestrator.lineForLink(src, raw)),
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
      coordFmt: () => coordFormatOf(uiSettingsRepository.coordFormat),
      tileCacheOn: () => mapSettings.tileCacheOn,
      offlineOnly: () => mapSettings.offlineOnly,
      l10n: () => l10n,
      log: signals.log,
      onPersist: _sectionPersist(() => beaconCoordinator),
      onChanged: signals.notify,
      onUpdateNotification: signals.updateNotification,
      onBumpAchievement: (k) => AchievementCenter.instance.bump(k),
      desktopMetrics: () => DesktopMetrics.latest,
      clock: _clock,
      timers: _timers,
    );
    beaconCoordinator.addListener(signals.notify);
    beaconCoordinator.addListener(desktopMetricsMonitor.sync);
    preferencesCoordinator.register(beaconCoordinator);
    notificationCoordinator = ForegroundNotificationCoordinator(
      setLiveUpdates: (live) => locationRepository.loc.setLiveUpdates(live),
      setToggleConnectHandler: (handler) =>
          locationRepository.loc.onToggleConnect = handler,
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
      rfBeaconEnabled: () => beaconCoordinator.rfBeaconEnabled,
      stations: () => stationCoordinator.stations,
      nearbyStationCount: (r) => stationCoordinator.nearbyStationCount(r),
      filterRadius: () => mapSettings.filterRadius,
      enabledSources: () => linkOrchestrator.enabledSources,
      isUp: (s) => linkOrchestrator.isUp(s),
      connected: () => linkOrchestrator.connected,
      connecting: () => linkOrchestrator.connecting,
      readOnlyMode: () => linkOrchestrator.readOnlyMode,
      usingTnc: () => linkOrchestrator.usingTnc,
      usingAudio: () => linkOrchestrator.usingAudio,
      isIcomLanTx: () => linkOrchestrator.isIcomLanTx,
      aprsIsOn: () => linkOrchestrator.aprsIsOn,
      pkwdwplOn: () => linkOrchestrator.pkwdwplOn,
      icomLanOn: () => linkOrchestrator.icomLanOn,
      audioSnapshot: () => (
        radioName: linkOrchestrator.audio.config.icomLan.model.id,
        rxFrames: linkOrchestrator.audio.rxFrames,
        txFrames: linkOrchestrator.audio.txFrames,
      ),
      tncRxFrames: () => linkOrchestrator.tnc.rxFrames,
      tncTxFrames: () => linkOrchestrator.tnc.txFrames,
      pkwdwplRxFrames: () => linkOrchestrator.pkwdwpl.rxFrames,
      myFullCall: () => identityRepository.myFullCall,
      online: () => stationCoordinator.online,
      packetsRx: () => stationCoordinator.packetsRx,
      packetsTx: () => stationCoordinator.packetsTx,
      unreadMessages: () => messagingCoordinator.unreadMessages,
      hrAlarm: () => healthCoordinator.hrAlarm,
      crashAlarm: () => healthCoordinator.crashAlarm,
      onPersist: _sectionPersist(() => notificationCoordinator),
      onChanged: signals.notify,
      timers: _timers,
    );
    notificationCoordinator.addListener(signals.notify);
    preferencesCoordinator.register(notificationCoordinator);
    healthCoordinator = HealthAndSafetyCoordinator(
      locationRepository: locationRepository,
      prefs: this.preferencesDao,
      stations: () => stationCoordinator.stations,
      myFullCall: () => identityRepository.myFullCall,
      needMotion: () => _needMotion,
      shouldPollBattery: () =>
          beaconCoordinator.beaconIncludeBattery ||
          linkOrchestrator.box.config.enabled ||
          notificationCoordinator.notifLiveText == 'batt',
      isPowerSave: () => powerSaveRepository.powerSave,
      sendMessage: (to, text, {sentAs, fromCall}) => messagingCoordinator
          .sendMessage(to, text, sentAs: sentAs, fromCall: fromCall),
      l10n: () => l10n,
      log: signals.log,
      onPersist: _sectionPersist(() => healthCoordinator),
      onChanged: signals.notify,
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
      beaconIntervalSec: () => beaconCoordinator.beaconIntervalNow,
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
      onNotifyRx: signals.notifyRx,
      onLog: signals.log,
    );
    appThemeRepository = AppThemeRepositoryImpl(
      material: () => uiSettingsRepository.uiMaterialValue,
      layout: () => uiSettingsRepository.uiLayoutValue,
      liteMode: () => uiSettingsRepository.liteMode,
      lightMode: () => uiSettingsRepository.lightMode,
      primary: () => uiSettingsRepository.themeColorValue,
      onPersist: _sectionPersist(() => appThemeRepository),
      onNotify: signals.notify,
    );
    linkTestRepository = LinkTestRepositoryImpl(
      audio: linkOrchestrator.audio,
      tnc: linkOrchestrator.tnc,
      connected: () => linkOrchestrator.connected,
      usingK10: () => linkOrchestrator.usingK10,
      myFullCall: () => identityRepository.myFullCall,
      txPath: () => linkOrchestrator.txPath,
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
        signals.notify();
      },
    );
    clockModeRepository = ClockModeRepositoryImpl(
      packetsRx: () => stationCoordinator.packetsRx,
      stations: () => stationCoordinator.stations,
      myFullCall: () => identityRepository.myFullCall,
      myGrid: () => locationRepository.myGrid,
      igateActive: () => rfRelayAndIgateCoordinator.igateActive,
      onPersist: () {
        preferencesCoordinator.scheduleSection(clockModeRepository);
        signals.notify();
      },
    );
    powerSaveRepository = PowerSaveRepositoryImpl(
      onPersist: () {
        preferencesCoordinator.scheduleSection(powerSaveRepository);
        signals.notify();
      },
      onPowerSaveChanged: _onPowerSaveChanged,
    );
    mapSettings = MapSettingsRepositoryImpl(
      onFilterChanged: () => linkOrchestrator.refreshFilter(),
      onBigRadiusUnlocked: () => AchievementCenter.instance.unlock('bigRadius'),
      groupCalls: () => groupChatCoordinator.chatGroups
          .map((g) => g.groupCall.trim().toUpperCase())
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList(),
      igateTwoWay: () =>
          rfRelayAndIgateCoordinator.igateEnabled &&
          rfRelayAndIgateCoordinator.igateTwoWay,
    );
    mapSettings.addListener(_onMapSettingsChanged);
    propagationRepository = PropagationRepositoryImpl(
      onPersistRequested: () =>
          preferencesCoordinator.scheduleSection(propagationRepository),
    );
    noticeRepository = NoticeRepositoryImpl(
      onLog: (message) => signals.log(LogLevel.info, '公告', message),
    );
    noticeRepository.addListener(_onNoticeRepositoryChanged);
    stationCoordinator = StationCoordinator(
      identity: identityRepository,
      position: locationRepository,
      events: StationEventSinkAdapter(
        callbacks: _callbacksFor(() => stationCoordinator),
        onStationsChanged: signals.onStationsChanged,
        onSubscriptionsNoted: subscriptionRepository.notePacket,
        refreshFilter: linkOrchestrator.refreshFilter,
        myTrack: () => locationRepository.myTrack,
        preferencesDao: this.preferencesDao,
        openCoordinatorStore: _openCoordinatorStore,
        disposed: () => _disposed,
        recordHeard: _recordHeard,
        activeHeardSet: () => _heard.active(),
        onIgnoredStationsChanged: (list) =>
            linkOrchestrator.syncIgnoredStations(list.toSet()),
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
      stationStorage: stationStorageRepository,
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
      stationCoordinator.onAprsLine(ev.line, rf: ev.rf, source: ev.source);
      rfRelayAndIgateCoordinator.handleServerLine(
        ev.line,
        rf: ev.rf,
        source: ev.source,
      );
    });
    _inboundParsedBatchesSub = linkOrchestrator.inboundParsedBatches.listen((
      batch,
    ) {
      if (_disposed) return;
      stationCoordinator.applyParsedBatch(batch);
      for (final item in batch) {
        if (!item.fromAcn && item.isServerLine) {
          rfRelayAndIgateCoordinator.handleServerLine(
            item.raw,
            rf: item.rf,
            source: item.source,
          );
        }
      }
    });
    _k10RecoveredReportsSub = linkOrchestrator.k10.recoveredReports
        .asyncMap<void>((reports) async {
          if (!_disposed) {
            await stationCoordinator.mergeK10HistoryReports(reports);
          }
        })
        .listen(null);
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
      ),
      host: MessagingHostAdapter(
        isAcnOn: () => linkOrchestrator.acnOn,
        isAcnConnected: () => linkOrchestrator.acnConnected,
        isDisposed: () => _disposed,
        isResetting: () => _resetting,
        l10n: () => l10n,
        ensureLocationRunning: locationRepository.ensureLocationRunning,
        sendBeacon: beaconCoordinator.sendBeacon,
        setBeaconEnabled: beaconCoordinator.setBeaconEnabled,
      ),
      stations: stationDirectoryPort,
      store: storePort,
      messageStorage: messageStorageRepository,
      k10RadioCall: () => rfRelayAndIgateCoordinator.k10RadioCall,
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
        groupEvent: (groupCall, event) => onGroupEvent?.call(groupCall, event),
      ),
      strings: GroupChatStringsAdapter(l10n: () => l10n),
      store: storePort,
      messageStorage: messageStorageRepository,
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
      coordFmt: () => coordFormatOf(uiSettingsRepository.coordFormat),
      removeContact: messagingCoordinator.removeContact,
      filterLat: () => mapSettings.filterLat,
      filterLng: () => mapSettings.filterLng,
      filterRadius: () => mapSettings.filterRadius,
      filterFollow: () => mapSettings.filterFollow,
      filterString: () => mapSettings.filterString,
      setFilter: mapSettings.setFilter,
      setFilterFollow: mapSettings.setFilterFollow,
    );
    updateService = UpdateService(
      onChanged: signals.notify,
      onPersist: _sectionPersist(() => updateService),
      onLog: signals.log,
      locale: () => uiSettingsRepository.locale,
      fetchUpdateChannels: ({required userAgent}) =>
          fetchUpdateChannelsJson(userAgent: userAgent),
      fetchStrongNotice: ({required userAgent}) =>
          fetchStrongNoticeJson(userAgent: userAgent),
      appVersion: appVersion,
    );
    cloudSyncService = CloudSyncService(
      credentials: credentialStore,
      host: CloudSyncHostAdapter(
        callbacks: _callbacksFor(() => cloudSyncService),
        cloudSyncEnabled: () =>
            uiSettingsRepository.featureEnabled(AppFeature.cloudSync),
        serverAddress: () => linkOrchestrator.acnServer,
        port: () => linkOrchestrator.acnHttpPort,
        baseCall: () => myBaseCall,
        fullCall: () => identityRepository.myFullCall,
        currentMessages: () => messagingCoordinator.messages,
        saveMessagesNow: messagingCoordinator.syncMessagesToStorage,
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
        updateNotification: signals.updateNotification,
        enterSatelliteMode: uiSettingsRepository.enterSatelliteMode,
      ),
      position: locationRepository,
      tleFetcher: httpTleFetcher,
    );
    agentToolContextAdapter = AppAgentToolContextAdapter(
      callbacks: AppCallbacks(
        notify: signals.notify,
        notifyRx: signals.notifyRx,
        persist: () => preferencesCoordinator.schedulePersist(),
        log: signals.log,
      ),
      clearHeard: _heard.clear,
      identityRepository: identityRepository,
      locationRepository: locationRepository,
      logStore: logStore,
      link: _AgentLinkPortAdapter(linkOrchestrator),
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
    resetService = AppResetService(
      preferencesCoordinator: preferencesCoordinator,
      onResetAcnRx: () => linkOrchestrator.acnRx = 0,
      onPlannedLinkDisconnect: () =>
          linkOrchestrator.plannedLinkChange(disconnecting: true),
      linkDisconnectSteps: [
        () async => linkOrchestrator.aprs.disconnect(),
        () async => linkOrchestrator.acnLink.disconnect(),
        () => linkOrchestrator.tnc.disconnect(manual: false),
        () => linkOrchestrator.audio.disconnect(manual: false),
        () => linkOrchestrator.pkwdwpl.disconnect(manual: false),
        () => linkOrchestrator.k10.disconnect(manual: false),
        () => linkOrchestrator.k10.resetHistory(),
        () => linkOrchestrator.nmeaGps.disconnect(manual: false),
        () => linkOrchestrator.box.disconnect(manual: false),
      ],
      onResetLinkConfig: () {
        linkOrchestrator.packetSearchHistory.clear();
        linkOrchestrator.serverHistory.clear();
        linkOrchestrator.aprs.server = '';
        linkOrchestrator.aprs.port = 14580;
        linkOrchestrator.aprs.passcode = '-1';
        linkOrchestrator.aprs.account = '';
        linkOrchestrator.aprs.password = '';
        linkOrchestrator.acnServer = '';
        linkOrchestrator.acnPort = kAcnServerPort;
        linkOrchestrator.acnHttpPort = kAcnHttpPort;
        linkOrchestrator.acnPasscode = '';
        linkOrchestrator.acnAccount = '';
        linkOrchestrator.acnPassword = '';
        linkOrchestrator.acnLogin = null;
        linkOrchestrator.dataSource = DeviceSources.aprsIs;
        linkOrchestrator.dataSourceMsg = DeviceSources.aprsIs;
        linkOrchestrator.posTxExtra = <String>[];
        linkOrchestrator.advChannels = false;
        linkOrchestrator.enabledSources
          ..clear()
          ..add(DeviceSources.aprsIs);
      },
      locationRepository: locationRepository,
      healthCoordinator: healthCoordinator,
      beaconCoordinator: beaconCoordinator,
      mapSettings: mapSettings,
      uiSettingsRepository: uiSettingsRepository,
      notificationCoordinator: notificationCoordinator,
      appThemeRepository: appThemeRepository,
      noticeRepository: noticeRepository,
      updateService: updateService,
      adifExportRepository: adifExportRepository,
      clockModeRepository: clockModeRepository,
      rfRelayAndIgateCoordinator: rfRelayAndIgateCoordinator,
      powerSaveRepository: powerSaveRepository,
      cloudSyncService: cloudSyncService,
      stationCoordinator: stationCoordinator,
      guideRepository: guideRepository,
      satelliteCoordinator: satelliteCoordinator,
      messagingCoordinator: messagingCoordinator,
      groupChatCoordinator: groupChatCoordinator,
      strategyCoordinator: strategyCoordinator,
      logStore: logStore,
      subscriptionRepository: subscriptionRepository,
      gateRepository: gateRepository,
      preferencesDao: this.preferencesDao,
      credentialStore: credentialStore,
      prefWriter: _prefWriter,
      setResetting: (v) => _resetting = v,
      cancelTimers: _cancelTimers,
      startTimers: _startTimers,
      log: signals.log,
      notify: signals.notify,
    );
    preferencesCoordinator
      ..register(mapSettings)
      ..register(propagationRepository)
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
    unawaited(
      AgentService.instance.load().then((_) {
        if (!_disposed) unawaited(gateRepository.recheckAgentAllow());
      }),
    );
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
          signals.updateNotification();
          return;
        }
        for (int i = 0; i < 15; i++) {
          if (_disposed) return;
          final ok = await locationRepository.startTracking();
          if (_disposed) return;
          if (ok) break;
          await Future.delayed(const Duration(seconds: 1));
        }
        signals.updateNotification();
      });
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (_disposed) return;
        unawaited(() async {
          await _waitInitialized();
          if (_disposed || !gateRepository.oobeDone) return;
          await beaconCoordinator.autoStartOnLaunch();
          if (beaconCoordinator.autoStartMode > 0) {
            await linkOrchestrator.connectK10OnLaunch();
          }
        }());
      });
    }
  }

  Future<void> _waitInitialized() async {
    for (var i = 0; i < 300; i++) {
      if (_disposed || gateRepository.initialized) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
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
    linkOrchestrator.k10.stopAutoBeacon();
    final persistFuture = preferencesCoordinator.persistNow();
    final achFuture = AchievementCenter.instance.flush();
    final stationsFuture = stationCoordinator.stationsDirty
        ? stationCoordinator.saveStationsNow()
        : null;
    locationRepository.loc.stop();
    linkOrchestrator.aprs.disconnect();
    linkOrchestrator.acnLink.disconnect();
    unawaited(linkOrchestrator.k10.disconnect(manual: false));
    unawaited(linkOrchestrator.pkwdwpl.disconnect(manual: false));
    unawaited(linkOrchestrator.nmeaGps.disconnect(manual: false));
    unawaited(linkOrchestrator.box.disconnect(manual: false));
    unawaited(linkOrchestrator.tnc.disconnect(manual: false));
    unawaited(linkOrchestrator.audio.disconnect(manual: false));
    unawaited(rigController.rigDaemon.stop());
    rigController.rigLink.disconnect();
    await _disposeConnections();
    await _disposeSharedServices();
    if (_ownsPacketRepository) {
      try {
        await packetRepository.close();
      } catch (e) {
        signals.log(LogLevel.warn, '数据包历史', '关闭失败：$e');
      }
    }
    if (_ownsStationStorage) {
      try {
        await stationStorageRepository.close();
      } catch (e) {
        signals.log(LogLevel.warn, '台站存储', '关闭失败：$e');
      }
    }
    if (_ownsMessageStorage) {
      try {
        await messageStorageRepository.close();
      } catch (e) {
        signals.log(LogLevel.warn, '消息存储', '关闭失败：$e');
      }
    }
    await TrackLogStore.instance.flush();
    await persistFuture;
    await achFuture;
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
        linkOrchestrator.nmeaGps,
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
    signals.dispose();
    subscriptionRepository.detach();
    preferencesCoordinator.cancelPending();
  }

  StreamSubscription<InboundAprsLine>? _inboundLinesSub;
  StreamSubscription<List<ParsedAprsLine>>? _inboundParsedBatchesSub;
  StreamSubscription<void>? _k10RecoveredReportsSub;

  void _detachCallbacks() {
    unawaited(_inboundLinesSub?.cancel());
    _inboundLinesSub = null;
    unawaited(_inboundParsedBatchesSub?.cancel());
    _inboundParsedBatchesSub = null;
    unawaited(_k10RecoveredReportsSub?.cancel());
    _k10RecoveredReportsSub = null;
    locationRepository.loc.onFix = null;
    locationRepository.loc.onStatus = null;
    notificationCoordinator.unbindLocToggleConnect();
    onInviteReceived = null;
    onGroupEvent = null;
    onAskBeaconAuto = null;
    healthCoordinator.onGarminShared = null;
    healthCoordinator.onGarminShareNoLink = null;
  }

  Future<void> _disposeConnections() async {
    linkOrchestrator.aprs.dispose();
    linkOrchestrator.acnLink.dispose();
    linkOrchestrator.tnc.dispose();
    linkOrchestrator.box.dispose();
    linkOrchestrator.pkwdwpl.dispose();
    linkOrchestrator.k10.dispose();
    linkOrchestrator.nmeaGps.dispose();
    await linkOrchestrator.audio.dispose();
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
      if (_ownsStationStorage) unawaited(stationStorageRepository.close());
      if (_ownsMessageStorage) unawaited(messageStorageRepository.close());
      rfRelayAndIgateCoordinator.clearRfSession();
      _cancelTimers();
      _detachCallbacks();
      unawaited(preferencesCoordinator.persistNow());
      unawaited(AchievementCenter.instance.flush());
      messagingCoordinator.clearMsgResendState();
      messagingCoordinator.clearPendingTx();
      locationRepository.loc.stop();
      unawaited(TrackLogStore.instance.flush());
      linkOrchestrator.aprs.disconnect();
      linkOrchestrator.acnLink.disconnect();
      unawaited(linkOrchestrator.k10.disconnect(manual: false));
      unawaited(linkOrchestrator.pkwdwpl.disconnect(manual: false));
      unawaited(linkOrchestrator.nmeaGps.disconnect(manual: false));
      unawaited(linkOrchestrator.box.disconnect(manual: false));
      unawaited(linkOrchestrator.tnc.disconnect(manual: false));
      unawaited(linkOrchestrator.audio.disconnect(manual: false));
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
    linkOrchestrator.removeListener(signals.notify);
    linkOrchestrator.dispose();
    rfRelayAndIgateCoordinator.removeListener(signals.notify);
    rfRelayAndIgateCoordinator.dispose();
    beaconCoordinator.removeListener(signals.notify);
    beaconCoordinator.removeListener(desktopMetricsMonitor.sync);
    beaconCoordinator.dispose();
    notificationCoordinator.removeListener(signals.notify);
    notificationCoordinator.dispose();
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
    propagationRepository.dispose();
    powerSaveRepository.dispose();
    clockModeRepository.dispose();
    adifExportRepository.dispose();
    linkTestRepository.dispose();
    appThemeRepository.dispose();
    logStore.dispose();
    signals.dispose();
  }

  static const int kRigDefaultPort = rigDefaultPort;

  late final LinkTestRepositoryImpl linkTestRepository;

  void _onLinkTestFrameSent(String raw, String src) {
    linkOrchestrator.markTx();
    signals.log(LogLevel.info, '测试', '已发出测试帧：${_trunc(raw)}');
    stationCoordinator.pushPacket(
      Packet(
        raw,
        identityRepository.myFullCall,
        'APRS',
        'status',
        DateTime.now(),
        source: src,
        info: '链路测试',
      ),
    );
    signals.notify();
  }

  bool get _autoAckEnabled => linkOrchestrator.dataSourceMsg == srcK10
      ? false
      : !linkOrchestrator.usingRfMsg ||
            (linkOrchestrator.dataSourceMsg == srcTnc
                ? linkOrchestrator.tnc.config.autoAck
                : linkOrchestrator.audio.config.autoAck);

  static const int tncMaxMsgLen = 67;

  bool get rfActive => linkOrchestrator.usingRf && linkOrchestrator.connected;

  bool _disposed = false;
  bool _resetting = false;
  Future<void>? _shutdownFuture;
  bool _sharedReleased = false;
  void Function()? _deviceReadyCallback;
  void Function()? _prevDeviceReadyCallback;

  final DomainSignal locationSignal = DomainSignal();
  final DomainSignal stationsSignal = DomainSignal();
  final DomainSignal linkSignal = DomainSignal();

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
        rfRelayAndIgateCoordinator.igateIsVerified =
            status == 'verified' &&
            lm.group(1)!.toUpperCase() ==
                identityRepository.myFullCall.toUpperCase();
      }
      if (status == 'unverified') {
        linkOrchestrator.passcodeInvalid = true;
        signals.log(
          LogLevel.warn,
          '连接',
          '登录未验证：passcode 或账号口令可能不对（unverified）',
        );
        if (linkOrchestrator.connected) {
          linkOrchestrator.setConnStatus(ConnPhase.unverified);
          signals.notify();
          signals.updateNotification();
        }
      } else {
        linkOrchestrator.passcodeInvalid = false;
        signals.log(LogLevel.info, '连接', '登录已通过服务器验证');
      }
    }
  }

  String _fmtMileageField(double km) {
    final k = km < 0 ? 0.0 : km;
    return k >= 100 ? '${k.round()}km' : '${k.toStringAsFixed(1)}km';
  }

  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  late final ClockModeRepositoryImpl clockModeRepository;

  final PacketRepository packetRepository;
  final bool _ownsPacketRepository;
  final StationStorageRepository stationStorageRepository;
  final bool _ownsStationStorage;
  final MessageStorageRepository messageStorageRepository;
  final bool _ownsMessageStorage;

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
    await AchievementCenter.instance.flush();
    await messagingCoordinator.saveMessagesNow();
    await stationCoordinator.saveStationsNow();
    await groupChatCoordinator.saveGroupsNow();
  }

  Set<String> dbBackupKeys() => {
    if (stationStorageRepository.available &&
        stationCoordinator.stations.isNotEmpty)
      'stations',
    if (messageStorageRepository.available &&
        messagingCoordinator.messages.isNotEmpty)
      'messages',
    if (messageStorageRepository.available &&
        groupChatCoordinator.chatGroups.isNotEmpty)
      'chatGroups',
  };

  Future<Map<String, Object?>> dbBackupEntries() async {
    final out = <String, Object?>{};
    final stations = await stationCoordinator.encodeBackupStations();
    if (stations != null) out['stations'] = stations;
    final messages = await messagingCoordinator.encodeBackupMessages();
    if (messages != null) out['messages'] = messages;
    final groups = await groupChatCoordinator.encodeBackupGroups();
    if (groups != null) out['chatGroups'] = groups;
    return out;
  }

  Future<void> reloadFromPrefs() async {
    messagingCoordinator.clearLoadedContent();
    groupChatCoordinator.clearLoadedContent();
    stationCoordinator.stations.clear();
    stationCoordinator.clearTelemetry();
    await preferencesCoordinator.loadAll();
    linkOrchestrator.syncIgnoredStations(stationCoordinator.ignoredStations);
    locationRepository.applyLoadedSampling();
    appThemeRepository.applySavedTheme();
    gateRepository.markInitialized();
    uiSettingsRepository.applyOrientation();
    await stationCoordinator.restoreStationsFromStore(preferencesDao);
    await messagingCoordinator.restoreMessagesFromStore(preferencesDao);
    await groupChatCoordinator.restoreGroupsFromStore(preferencesDao);
    messagingCoordinator.recalcUnread();
    stationCoordinator.bumpStationsVersion();
    signals.notify();
    if (rigController.rigLocalOn) unawaited(rigController.startRigDaemon());
    unawaited(_runStartupRechecks());
  }

  @visibleForTesting
  static const msgResendGapChoices = MessagingCoordinator.msgResendGapChoices;

  static const msgResendTimesChoices =
      MessagingCoordinator.msgResendTimesChoices;

  @visibleForTesting
  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  void _simTick() {
    final moving = stationCoordinator.stations
        .where((s) => s.status == St.moving)
        .toList();
    if (moving.isNotEmpty) {
      final s = moving[math.Random().nextInt(moving.length)];
      s.lat += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lng += (math.Random().nextDouble() - 0.5) * 0.004;
      s.lastHeard = DateTime.now();
      s.track = [...s.track, TrackPt(s.lat, s.lng, DateTime.now())];
      if (s.track.length > stationCoordinator.maxTrackPts) {
        s.track = s.track.sublist(
          s.track.length - stationCoordinator.maxTrackPts,
        );
      }
    }
    stationCoordinator.bumpStationsVersion();
    signals.notify();
  }

  late final UiIntentController uiIntent = UiIntentController(
    onChanged: signals.notify,
  );

  late final L10nService l10nService = L10nService(uiSettingsRepository.locale);

  AppLocalizations get l10n => l10nService.of(uiSettingsRepository.locale);
}

class _AgentLinkPortAdapter implements AgentLinkPort {
  _AgentLinkPortAdapter(this._link);

  final LinkOrchestrator _link;

  @override
  bool get connected => _link.connected;

  @override
  bool get usingRf => _link.usingRf;

  @override
  bool get anyLinkUp => _link.anyLinkUp;

  @override
  bool get userDisconnected => _link.userDisconnected;

  @override
  AprsConnector get aprs => _link.aprs;

  @override
  bool get acnOn => _link.acnOn;

  @override
  bool isUp(String src) => _link.isUp(src);

  @override
  String get dataSource => _link.dataSource;

  @override
  String get dataSourceMsg => _link.dataSourceMsg;

  @override
  bool get aprsIsOn => _link.aprsIsOn;

  @override
  bool get tncOn => _link.tncOn;

  @override
  bool get audioOn => _link.audioOn;

  @override
  bool get pkwdwplOn => _link.pkwdwplOn;

  @override
  bool get nmeaGpsOn => _link.nmeaGpsOn;

  @override
  bool get k10GlobalTxArmed => _link.k10GlobalTxArmed;

  @override
  Set<String> get enabledSources => _link.enabledSources;

  @override
  String normalizeSrc(String src) => _link.normalizeSrc(src);

  @override
  Future<void> toggleSource(String src, bool on) => _link.toggleSource(src, on);

  @override
  Future<void> toggleConnect() => _link.toggleConnect();
}
