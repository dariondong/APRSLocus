import 'package:flutter/foundation.dart';

import '../../data/cache/tile_cache.dart';
import '../../data/repositories/adif_export_repository_impl.dart';
import '../../data/repositories/gate_repository_impl.dart';
import '../../data/repositories/guide_repository_impl.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/map_settings_repository_impl.dart';
import '../../data/repositories/preferences_coordinator.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../data/repositories/ui_settings_repository_impl.dart';
import '../../data/sources/achievements_store.dart';
import '../../data/sources/agent_service.dart';
import '../../data/sources/credential_store.dart';
import '../../data/sources/honor_store.dart';
import '../../data/sources/offline_map_store.dart';
import '../../data/sources/pref_write_cache.dart';
import '../../data/sources/preferences_dao.dart';
import '../../data/sources/track_log_store.dart';
import '../../data/sources/translate_service.dart';
import '../../domain/beacon/beacon_coordinator.dart';
import '../../domain/health/health_and_safety_coordinator.dart';
import '../../domain/messaging/group_chat_coordinator.dart';
import '../../domain/messaging/messaging_coordinator.dart';
import '../../domain/messaging/strategy_coordinator.dart';
import '../../domain/radio/link_orchestrator.dart';
import '../../domain/radio/rf_relay_and_igate_coordinator.dart';
import '../../domain/repositories/notice_repository.dart';
import '../../domain/repositories/power_save_repository.dart';
import '../../domain/satellite/satellite_coordinator.dart';
import '../../domain/station/station_coordinator.dart';
import '../../data/repositories/clock_mode_repository_impl.dart';
import '../../data/repositories/notice_repository_impl.dart';
import '../../data/repositories/power_save_repository_impl.dart';
import '../../domain/system/cloud_sync_service.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/system/foreground_notification_coordinator.dart';
import '../../domain/system/log_store.dart';
import '../../domain/system/update_service.dart';
import '../../model/acn.dart';
import '../../domain/theme/theme_controller.dart';
import '../../model/log_entry.dart';
import '../../ui/theme/app_theme_repository_impl.dart';

class AppResetService {
  AppResetService({
    required this.preferencesCoordinator,
    required this.linkOrchestrator,
    required this.locationRepository,
    required this.healthCoordinator,
    required this.beaconCoordinator,
    required this.mapSettings,
    required this.uiSettingsRepository,
    required this.notificationCoordinator,
    required this.appThemeRepository,
    required this.noticeRepository,
    required this.updateService,
    required this.adifExportRepository,
    required this.clockModeRepository,
    required this.rfRelayAndIgateCoordinator,
    required this.powerSaveRepository,
    required this.cloudSyncService,
    required this.stationCoordinator,
    required this.guideRepository,
    required this.satelliteCoordinator,
    required this.messagingCoordinator,
    required this.groupChatCoordinator,
    required this.strategyCoordinator,
    required this.logStore,
    required this.subscriptionRepository,
    required this.gateRepository,
    required this.preferencesDao,
    required this.credentialStore,
    required this.prefWriter,
    required this.setResetting,
    required this.cancelTimers,
    required this.startTimers,
    required this.log,
    required this.notify,
  });

  final PreferencesCoordinator preferencesCoordinator;
  final LinkOrchestrator linkOrchestrator;
  final LocationRepositoryImpl locationRepository;
  final HealthAndSafetyCoordinator healthCoordinator;
  final BeaconCoordinator beaconCoordinator;
  final MapSettingsRepositoryImpl mapSettings;
  final UiSettingsRepositoryImpl uiSettingsRepository;
  final ForegroundNotificationCoordinator notificationCoordinator;
  final AppThemeRepositoryImpl appThemeRepository;
  final NoticeRepositoryImpl noticeRepository;
  final UpdateService updateService;
  final AdifExportRepositoryImpl adifExportRepository;
  final ClockModeRepositoryImpl clockModeRepository;
  final RfRelayAndIgateCoordinator rfRelayAndIgateCoordinator;
  final PowerSaveRepositoryImpl powerSaveRepository;
  final CloudSyncService cloudSyncService;
  final StationCoordinator stationCoordinator;
  final GuideRepositoryImpl guideRepository;
  final SatelliteCoordinator satelliteCoordinator;
  final MessagingCoordinator messagingCoordinator;
  final GroupChatCoordinator groupChatCoordinator;
  final StrategyCoordinator strategyCoordinator;
  final LogStore logStore;
  final SubscriptionRepositoryImpl subscriptionRepository;
  final GateRepositoryImpl gateRepository;
  final PreferencesDao preferencesDao;
  final CredentialStore credentialStore;
  final PrefWriteCache prefWriter;
  final void Function(bool) setResetting;
  final VoidCallback cancelTimers;
  final VoidCallback startTimers;
  final void Function(LogLevel level, String source, String message) log;
  final VoidCallback notify;

void restartOobe() {
  gateRepository.oobeDone = false;
  preferencesCoordinator.scheduleSection(gateRepository);
  notify();
}

void clearAllData() {
  stationCoordinator.stations.clear();
  locationRepository.myTrack.clear();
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
  notify();
}

Future<void> factoryReset() async {
  setResetting(true);
  preferencesCoordinator.cancelPending();
  cancelTimers();
  linkOrchestrator.plannedLinkChange(disconnecting: true);
  try {
    linkOrchestrator.aprs.disconnect();
  } catch (_) {}
  try {
    linkOrchestrator.acnLink.disconnect();
  } catch (_) {}
  try {
    await linkOrchestrator.tnc.disconnect(manual: false);
  } catch (_) {}
  try {
    await linkOrchestrator.audio.disconnect(manual: false);
  } catch (_) {}
  try {
    await linkOrchestrator.pkwdwpl.disconnect(manual: false);
  } catch (_) {}
  try {
    await linkOrchestrator.k10.disconnect(manual: false);
  } catch (_) {}
  try {
    await linkOrchestrator.k10.resetHistory();
  } catch (_) {}
  try {
    await linkOrchestrator.nmeaGps.disconnect(manual: false);
  } catch (_) {}
  try {
    await linkOrchestrator.box.disconnect(manual: false);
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
    ..addAll(BeaconCoordinator.defaultSmartTiers());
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
  uiSettingsRepository.themeColor = '';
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
  mapSettings.filterLat = 39.9042;
  mapSettings.filterLng = 116.4074;
  mapSettings.filterRadius = 300;
  uiSettingsRepository.heatLevel = 1;
  uiSettingsRepository.mapLabelsAlways = false;
  uiSettingsRepository.mapRecentHours = 6;
  uiSettingsRepository.mapFollowMode = 0;
  stationCoordinator.reset();
  stationCoordinator.setOnlineWindowMin(5);
  mapSettings.filterFollow = true;
  guideRepository.reset();
  linkOrchestrator.packetSearchHistory.clear();
  linkOrchestrator.serverHistory.clear();
  uiSettingsRepository.sensorAssist = true;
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
  beaconCoordinator.onAirOn = false;
  beaconCoordinator.onAirFreq = '';
  beaconCoordinator.onAirMode = 'FM';
  beaconCoordinator.onAirExtra = '';
  beaconCoordinator.onAirTtlMinutes = 30;
  beaconCoordinator.onAirMaxKm = 0;
  satelliteCoordinator.reset();
  linkOrchestrator.acnPassword = '';
  linkOrchestrator.acnLogin = null;
  linkOrchestrator.dataSource = DeviceSources.aprsIs;
  linkOrchestrator.dataSourceMsg = DeviceSources.aprsIs;
  linkOrchestrator.posTxExtra = <String>[];
  linkOrchestrator.advChannels = false;
  linkOrchestrator.enabledSources
    ..clear()
    ..add(DeviceSources.aprsIs);
  rfRelayAndIgateCoordinator.igateEnabled = false;
  rfRelayAndIgateCoordinator.igateTwoWay = false;
  rfRelayAndIgateCoordinator.igateAllowOwn = false;

  locationRepository.myTrack.clear();
  messagingCoordinator.reset();
  groupChatCoordinator.reset();
  strategyCoordinator.reset();
  logStore.clear();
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

  cancelTimers();
  OfflineMapStore.instance.reset();
  try {
    await preferencesDao.ensureReady();
    final p = preferencesDao;
    await p.clear();
    await credentialStore.clearAll();
    await ThemeController.instance.saveTo(p);
    prefWriter.forgetAll();
  } catch (_) {}
  try {
    await TrackLogStore.instance.clearAll();
  } catch (_) {}
  try {
    await TileCache.clear();
    TileMem.clear();
  } catch (_) {}

  gateRepository.oobeDone = false;
  setResetting(false);
  startTimers();
  uiSettingsRepository.reloadTick++;
  log(LogLevel.warn, '数据维护', '已恢复出厂设置：全部数据与设置已清除，正在重新运行首次引导');
  notify();
}
}
