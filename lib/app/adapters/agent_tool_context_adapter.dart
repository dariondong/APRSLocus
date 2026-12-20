import '../../data/network/http_send.dart' as net_http;
import '../../data/repositories/gate_repository_impl.dart';
import '../../data/repositories/identity_repository_impl.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/map_settings_repository_impl.dart';
import '../../data/repositories/preferences_coordinator.dart';
import '../../data/repositories/ui_settings_repository_impl.dart';
import '../../data/sources/agent_service.dart';
import '../../domain/agent/agent_tool_context.dart';
import '../../domain/beacon/beacon_coordinator.dart';
import '../../domain/device/device_sources.dart';
import '../services/health_and_safety_coordinator.dart';
import '../../domain/health/steps_status.dart';
import '../../domain/messaging/group_chat_coordinator.dart';
import '../../domain/messaging/messaging_coordinator.dart';
import '../../domain/messaging/strategy_coordinator.dart';
import '../../domain/navigation/ui_intent_controller.dart';
import '../../domain/radio/aprs/aprs_base.dart';
import '../../domain/station/station_coordinator.dart';
import '../../domain/system/log_store.dart';
import '../../model/agent.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/consent.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../model/track_point.dart';
import '../../ui/theme/app_theme_repository_impl.dart';
import 'app_callbacks.dart';

abstract interface class AgentLinkPort {
  bool get connected;
  bool get usingRf;
  bool get anyLinkUp;
  bool get userDisconnected;
  AprsConnector get aprs;
  bool get acnOn;
  bool isUp(String src);
  String get dataSource;
  String get dataSourceMsg;
  bool get aprsIsOn;
  bool get tncOn;
  bool get audioOn;
  bool get pkwdwplOn;
  bool get nmeaGpsOn;
  bool get k10GlobalTxArmed;
  Set<String> get enabledSources;
  String normalizeSrc(String src);
  Future<void> toggleSource(String src, bool on);
  Future<void> toggleConnect();
}

class _AgentServicePortAdapter implements AgentServicePort {
  _AgentServicePortAdapter(this._service);

  final AgentService _service;

  @override
  AgentConfig get config => _service.config;

  @override
  List<AgentTask> get tasks => _service.tasks;

  @override
  List<AgentMemory> get memories => _service.memories;

  @override
  Future<AgentTask> addTask(
    String prompt, {
    AgentTaskTrigger trigger = AgentTaskTrigger.timer,
    int intervalMinutes = 0,
  }) =>
      _service.addTask(
        prompt,
        trigger: trigger,
        intervalMinutes: intervalMinutes,
      );

  @override
  Future<void> removeTask(String id) => _service.removeTask(id);

  @override
  Future<void> setTaskEnabled(String id, bool on) =>
      _service.setTaskEnabled(id, on);

  @override
  Future<bool> updateTask(
    String id, {
    String? prompt,
    AgentTaskTrigger? trigger,
    int? intervalMinutes,
    DateTime? runAt,
    bool clearRunAt = false,
  }) =>
      _service.updateTask(
        id,
        prompt: prompt,
        trigger: trigger,
        intervalMinutes: intervalMinutes,
        runAt: runAt,
        clearRunAt: clearRunAt,
      );

  @override
  List<AgentTaskRun> taskRunsFor(String taskId) => _service.taskRunsFor(taskId);

  @override
  Future<void> clearTaskRuns(String taskId) => _service.clearTaskRuns(taskId);

  @override
  Future<bool> addMemory(String text) => _service.addMemory(text);

  @override
  Future<int> forgetMemory(String key) => _service.forgetMemory(key);
}

class AppAgentToolContextAdapter implements AgentToolContext {
  AppAgentToolContextAdapter({
    required this.callbacks,
    required this.clearHeard,
    required this.identityRepository,
    required this.locationRepository,
    required this.logStore,
    required this.link,
    required this.gateRepository,
    required this.stationCoordinator,
    required this.messagingCoordinator,
    required this.groupChatCoordinator,
    required this.strategyCoordinator,
    required this.beaconCoordinator,
    required this.uiSettingsRepository,
    required this.appThemeRepository,
    required this.mapSettings,
    required this.healthCoordinator,
    required this.uiIntent,
    required this.preferencesCoordinator,
    AgentServicePort? agentService,
    AgentHttpSendFn? httpSend,
  })  : _agentService =
            agentService ?? _AgentServicePortAdapter(AgentService.instance),
        _httpSend = httpSend ?? net_http.httpSend;

  final AgentServicePort _agentService;
  final AgentHttpSendFn _httpSend;
  final AppCallbacks callbacks;
  final void Function() clearHeard;
  final IdentityRepositoryImpl identityRepository;
  final LocationRepositoryImpl locationRepository;
  final LogStore logStore;
  final AgentLinkPort link;
  final GateRepositoryImpl gateRepository;
  final StationCoordinator stationCoordinator;
  final MessagingCoordinator messagingCoordinator;
  final GroupChatCoordinator groupChatCoordinator;
  final StrategyCoordinator strategyCoordinator;
  final BeaconCoordinator beaconCoordinator;
  final UiSettingsRepositoryImpl uiSettingsRepository;
  final AppThemeRepositoryImpl appThemeRepository;
  final MapSettingsRepositoryImpl mapSettings;
  final HealthAndSafetyCoordinator healthCoordinator;
  final UiIntentController uiIntent;
  final PreferencesCoordinator preferencesCoordinator;

  @override
  AgentServicePort get agentService => _agentService;

  @override
  AgentHttpSendFn get httpSend => _httpSend;

  @override
  bool get agentQuiet => logStore.agentQuiet;

  @override
  set agentQuiet(bool v) => logStore.agentQuiet = v;

  @override
  String get myFullCall => identityRepository.myFullCall;

  @override
  String get myCall => identityRepository.myCall;

  @override
  set myCall(String v) => identityRepository.myCall = v;

  @override
  String get mySymbol => identityRepository.mySymbol;

  @override
  set mySymbol(String v) => identityRepository.mySymbol = v;

  @override
  String get myComment => identityRepository.myComment;

  @override
  set myComment(String v) => identityRepository.myComment = v;

  @override
  String get aprsStatusText => identityRepository.aprsStatusText;

  @override
  double? get myLat => locationRepository.myLat;

  @override
  double? get myLng => locationRepository.myLng;

  @override
  double? get myAlt => locationRepository.myAlt;

  @override
  bool get myHasFix => locationRepository.myHasFix;

  @override
  bool get myPositionReportable => locationRepository.myPositionReportable;

  @override
  DateTime? get myFixAt => locationRepository.myFixAt;

  @override
  bool get connected => link.connected;

  @override
  bool get usingRf => link.usingRf;

  @override
  bool get agentNoticeAccepted => gateRepository.agentNoticeAccepted;

  @override
  bool get agentAllowed => gateRepository.agentAllowed;

  @override
  bool get dataNoticeAccepted => gateRepository.dataNoticeAccepted;

  @override
  bool get anyLinkUp => link.anyLinkUp;

  @override
  bool get userDisconnected => link.userDisconnected;

  @override
  AprsConnector get aprs => link.aprs;

  @override
  bool get acnOn => link.acnOn;

  @override
  bool get acnConnected => link.isUp(DeviceSources.acn);

  @override
  String get dataSource => link.dataSource;

  @override
  String get dataSourceMsg => link.dataSourceMsg;

  @override
  bool get aprsIsOn => link.aprsIsOn;

  @override
  bool get tncOn => link.tncOn;

  @override
  bool get audioOn => link.audioOn;

  @override
  bool get pkwdwplOn => link.pkwdwplOn;

  @override
  bool get nmeaGpsOn => link.nmeaGpsOn;

  @override
  List<Station> get stations => stationCoordinator.stations;

  @override
  List<AprsMsg> get messages => messagingCoordinator.messages;

  @override
  int get unreadMessages => messagingCoordinator.unreadMessages;

  @override
  List<ChatGroup> get chatGroups => groupChatCoordinator.chatGroups;

  @override
  bool get beaconEnabled => beaconCoordinator.beaconEnabled;

  @override
  int get beaconInterval => beaconCoordinator.beaconInterval;

  @override
  int get beaconNetInterval => beaconCoordinator.beaconNetInterval;

  @override
  bool get smartBeaconEnabled => beaconCoordinator.smartBeaconEnabled;

  @override
  bool get beaconIncludeSpeed => beaconCoordinator.beaconIncludeSpeed;

  @override
  bool get beaconIncludeCourse => beaconCoordinator.beaconIncludeCourse;

  @override
  bool get beaconIncludeBattery => beaconCoordinator.beaconIncludeBattery;

  @override
  bool get beaconIncludeHr => beaconCoordinator.beaconIncludeHr;

  @override
  bool get beaconIncludeSats => beaconCoordinator.beaconIncludeSats;

  @override
  String get locale => uiSettingsRepository.locale;

  @override
  bool get darkMode => appThemeRepository.darkMode;

  @override
  String get uiLayout => uiSettingsRepository.uiLayout;

  @override
  double get uiScale => uiSettingsRepository.uiScale;

  @override
  String get mapType => mapSettings.mapType;

  @override
  String get uiMaterial => uiSettingsRepository.uiMaterial;

  @override
  bool get weatherEnabled => uiSettingsRepository.weatherEnabled;

  @override
  bool get sensorAssist => uiSettingsRepository.sensorAssist;

  @override
  int get filterRadius => mapSettings.filterRadius;

  @override
  bool get consentSatisfied =>
      _beaconConsentScopes.every(gateRepository.hasConsent);

  Set<ConsentScope> get _beaconConsentScopes {
    final scopes = <ConsentScope>{};
    if (link.dataSource == DeviceSources.k10) {
      return {ConsentScope.rf};
    }
    if (link.aprsIsOn || link.acnOn) {
      scopes.add(ConsentScope.internet);
    }
    if (link.tncOn ||
        link.audioOn ||
        link.k10GlobalTxArmed) {
      scopes.add(ConsentScope.rf);
    }
    return scopes;
  }

  @override
  int? get myHr => healthCoordinator.myHr;

  @override
  DateTime? get myHrAt => healthCoordinator.myHrAt;

  @override
  int get stepsToday => healthCoordinator.stepsToday;

  @override
  StepsStatus get stepsStatus => healthCoordinator.stepsStatus;

  @override
  int get battery => healthCoordinator.battery;

  @override
  DateTime? get batteryAt => healthCoordinator.batteryAt;

  @override
  double? get mySpeed => locationRepository.mySpeed;

  @override
  double? get myCourse => locationRepository.myCourse;

  @override
  double get tripMileageKm => beaconCoordinator.tripMileageKm;

  @override
  double get totalMileageKm => beaconCoordinator.totalMileageKm;

  @override
  List<Packet> get packets => stationCoordinator.packets;

  @override
  bool get useSimLocation => locationRepository.useSimLocation;

  @override
  Set<String> get enabledSources => link.enabledSources;

  @override
  Map<String, StrategyItem> get strategyItems =>
      strategyCoordinator.strategyItems;

  @override
  List<TrackPt> get myTrack => locationRepository.myTrack;

  @override
  List<Station> nearbyStations(double radiusKm, {int limit = 5}) =>
      healthCoordinator.nearbyStations(radiusKm, limit: limit);

  @override
  ChatGroup? findGroup(String query) => groupChatCoordinator.findGroup(query);

  @override
  void markGroupRead(String groupId) =>
      messagingCoordinator.markGroupRead(groupId);

  @override
  void markConversationRead(String call) =>
      messagingCoordinator.markConversationRead(call);

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      messagingCoordinator.sendMessage(to, text,
          sentAs: sentAs, fromCall: fromCall);

  @override
  int sendGroupMessage(String groupCall, String text, {String? groupId}) =>
      groupChatCoordinator.sendGroupMessage(groupCall, text, groupId: groupId);

  @override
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

  @override
  void sendBeacon() => beaconCoordinator.sendBeacon();

  @override
  void setBeaconEnabled(bool v) => beaconCoordinator.setBeaconEnabled(v);

  @override
  void setBeaconInterval(int seconds) =>
      beaconCoordinator.setBeaconInterval(seconds);

  @override
  void setBeaconNetInterval(int seconds) =>
      beaconCoordinator.setBeaconNetInterval(seconds);

  @override
  void setSmartBeaconOn(bool v) => beaconCoordinator.setSmartBeaconOn(v);

  @override
  void setBeaconIncludeSpeed(bool v) =>
      beaconCoordinator.setBeaconIncludeSpeed(v);

  @override
  void setBeaconIncludeCourse(bool v) =>
      beaconCoordinator.setBeaconIncludeCourse(v);

  @override
  void setBeaconIncludeBattery(bool v) =>
      beaconCoordinator.setBeaconIncludeBattery(v);

  @override
  void setBeaconIncludeHr(bool v) => beaconCoordinator.setBeaconIncludeHr(v);

  @override
  void setBeaconIncludeSteps(bool v) =>
      beaconCoordinator.setBeaconIncludeSteps(v);

  @override
  void setBeaconIncludeTripMileage(bool v) =>
      beaconCoordinator.setBeaconIncludeTripMileage(v);

  @override
  void setBeaconIncludeTotalMileage(bool v) =>
      beaconCoordinator.setBeaconIncludeTotalMileage(v);

  @override
  void setReceiveOthers(bool v) => stationCoordinator.setReceiveOthers(v);

  @override
  void setMaxStations(int n) => stationCoordinator.setMaxStations(n);

  @override
  void setMaxPackets(int n) => stationCoordinator.setMaxPackets(n);

  @override
  void setMaxTrackPts(int n) => stationCoordinator.setMaxTrackPts(n);

  @override
  void setStationRetentionDays(int n) =>
      stationCoordinator.setStationRetentionDays(n);

  @override
  void setLocale(String lang) => uiSettingsRepository.setLocale(lang);

  @override
  void setDarkMode(bool v) {
    appThemeRepository.darkMode = v;
    appThemeRepository.applySavedTheme();
    preferencesCoordinator.scheduleSection(appThemeRepository);
    callbacks.notify();
  }

  @override
  void setUiLayout(String v) => uiSettingsRepository.setUiLayout(v);

  @override
  void setUiScale(double v) => uiSettingsRepository.setUiScale(v);

  @override
  void setMapType(String t) => mapSettings.setMapType(t);

  @override
  void setUiMaterial(String v) => uiSettingsRepository.setUiMaterial(v);

  @override
  void setWeatherEnabled(bool v) =>
      uiSettingsRepository.setWeatherEnabled(v);

  @override
  void setSensorAssist(bool v) => uiSettingsRepository.setSensorAssist(v);

  @override
  void setHeatLevel(int v) => uiSettingsRepository.setHeatLevel(v);

  @override
  bool setSsid(String raw) => identityRepository.setSsid(raw);

  @override
  void persist() => preferencesCoordinator.schedulePersist();

  @override
  void notifyChanged() => callbacks.notify();

  @override
  void focusOnMap(Station s) => uiIntent.focusOnMap(s);

  @override
  void requestTab(int index) => uiIntent.requestTab(index);

  @override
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

  @override
  String? setMyGroupMembership(String groupId, bool joined) =>
      groupChatCoordinator.setMyGroupMembership(groupId, joined);

  @override
  void deleteGroup(String groupId) =>
      groupChatCoordinator.deleteGroup(groupId);

  @override
  void setFavorite(String call, bool on) =>
      stationCoordinator.setFavorite(call, on);

  @override
  void setStationIgnored(String call, bool ignored) =>
      stationCoordinator.setStationIgnored(call, ignored);

  @override
  void setAprsStatusText(String v) =>
      identityRepository.setAprsStatusText(v);

  @override
  void setMyPosition(double lat, double lng, {double? alt}) =>
      locationRepository.setMyPosition(lat, lng, alt: alt);

  @override
  void setUseSimLocation(bool v) => locationRepository.setUseSimLocation(v);

  @override
  Future<void> toggleSource(String src, bool on) async {
    await link.toggleSource(src, on);
    final s0 = link.normalizeSrc(src);
    if (s0 == DeviceSources.tnc || s0 == DeviceSources.audio) {
      clearHeard();
    }
  }

  @override
  Future<void> toggleConnect() => link.toggleConnect();

  @override
  List<StrategyItem> strategyOf(String groupCall) =>
      strategyCoordinator.strategyOf(groupCall);

  @override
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

  @override
  void deleteStrategy(String groupCall, String id) =>
      strategyCoordinator.deleteStrategy(groupCall, id);

  @override
  void clearStrategy(String groupCall) =>
      strategyCoordinator.clearStrategy(groupCall);

  @override
  void requestStrategySnapshot(String groupCall) =>
      strategyCoordinator.requestStrategySnapshot(groupCall);
}
