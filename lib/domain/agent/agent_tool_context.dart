import '../../model/agent.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../model/track_point.dart';
import '../health/steps_status.dart';
import '../radio/aprs/aprs_base.dart';

typedef AgentHttpSendFn = Future<String> Function(
  String method,
  Uri uri, {
  Map<String, String>? headers,
  String? body,
  Duration timeout,
});

abstract interface class AgentServicePort {
  AgentConfig get config;
  List<AgentTask> get tasks;
  List<AgentMemory> get memories;

  Future<AgentTask> addTask(
    String prompt, {
    AgentTaskTrigger trigger = AgentTaskTrigger.timer,
    int intervalMinutes = 0,
  });
  Future<void> removeTask(String id);
  Future<void> setTaskEnabled(String id, bool on);
  Future<bool> updateTask(
    String id, {
    String? prompt,
    AgentTaskTrigger? trigger,
    int? intervalMinutes,
    DateTime? runAt,
    bool clearRunAt = false,
  });
  List<AgentTaskRun> taskRunsFor(String taskId);
  Future<void> clearTaskRuns(String taskId);
  Future<bool> addMemory(String text);
  Future<int> forgetMemory(String key);
}

abstract interface class AgentToolContext {
  AgentServicePort get agentService;
  AgentHttpSendFn get httpSend;

  bool get agentQuiet;
  set agentQuiet(bool v);

  String get myFullCall;
  String get myCall;
  set myCall(String v);
  String get mySymbol;
  set mySymbol(String v);
  String get myComment;
  set myComment(String v);
  String get aprsStatusText;

  double? get myLat;
  double? get myLng;
  double? get myAlt;
  bool get myHasFix;
  bool get myPositionReportable;
  DateTime? get myFixAt;

  bool get connected;
  bool get usingRf;
  bool get agentNoticeAccepted;
  bool get agentAllowed;
  bool get dataNoticeAccepted;
  bool get anyLinkUp;
  bool get userDisconnected;

  AprsConnector get aprs;
  bool get acnOn;
  bool get acnConnected;
  String get dataSource;
  String get dataSourceMsg;
  bool get aprsIsOn;
  bool get tncOn;
  bool get audioOn;
  bool get pkwdwplOn;
  bool get nmeaGpsOn;

  List<Station> get stations;
  List<AprsMsg> get messages;
  int get unreadMessages;
  List<ChatGroup> get chatGroups;

  bool get beaconEnabled;
  int get beaconInterval;
  int get beaconNetInterval;
  bool get smartBeaconEnabled;
  bool get beaconIncludeSpeed;
  bool get beaconIncludeCourse;
  bool get beaconIncludeBattery;
  bool get beaconIncludeHr;
  bool get beaconIncludeSats;

  String get locale;
  bool get darkMode;
  String get uiLayout;
  double get uiScale;
  String get mapType;
  String get uiMaterial;
  bool get weatherEnabled;
  bool get sensorAssist;

  int get filterRadius;
  bool get consentSatisfied;

  int? get myHr;
  DateTime? get myHrAt;
  int get stepsToday;
  StepsStatus get stepsStatus;
  int get battery;
  DateTime? get batteryAt;
  double? get mySpeed;
  double? get myCourse;
  double get tripMileageKm;
  double get totalMileageKm;

  List<Packet> get packets;
  bool get useSimLocation;
  Set<String> get enabledSources;
  Map<String, StrategyItem> get strategyItems;
  List<TrackPt> get myTrack;

  List<Station> nearbyStations(double radiusKm, {int limit = 5});
  ChatGroup? findGroup(String query);
  void markGroupRead(String groupId);
  void markConversationRead(String call);
  String? sendMessage(String to, String text, {String? sentAs, String? fromCall});
  int sendGroupMessage(String groupCall, String text, {String? groupId});
  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  });

  void sendBeacon();
  void setBeaconEnabled(bool v);
  void setBeaconInterval(int seconds);
  void setBeaconNetInterval(int seconds);
  void setSmartBeaconOn(bool v);
  void setBeaconIncludeSpeed(bool v);
  void setBeaconIncludeCourse(bool v);
  void setBeaconIncludeBattery(bool v);
  void setBeaconIncludeHr(bool v);
  void setBeaconIncludeSteps(bool v);
  void setBeaconIncludeTripMileage(bool v);
  void setBeaconIncludeTotalMileage(bool v);

  void setReceiveOthers(bool v);
  void setMaxStations(int n);
  void setMaxPackets(int n);
  void setMaxTrackPts(int n);
  void setStationRetentionDays(int n);

  void setLocale(String lang);
  void setDarkMode(bool v);
  void setUiLayout(String v);
  void setUiScale(double v);
  void setMapType(String t);
  void setUiMaterial(String v);
  void setWeatherEnabled(bool v);
  void setSensorAssist(bool v);
  void setHeatLevel(int v);

  bool setSsid(String raw);
  void persist();
  void notifyChanged();

  void focusOnMap(Station s);
  void requestTab(int index);

  void updateGroup(
    String groupId, {
    String? name,
    Set<String>? members,
    Set<String>? remove,
  });
  String? setMyGroupMembership(String groupId, bool joined);
  void deleteGroup(String groupId);

  void setFavorite(String call, bool on);
  void setStationIgnored(String call, bool ignored);
  void setAprsStatusText(String v);
  void setMyPosition(double lat, double lng, {double? alt});
  void setUseSimLocation(bool v);
  Future<void> toggleSource(String src, bool on);
  Future<void> toggleConnect();

  List<StrategyItem> strategyOf(String groupCall);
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
  });
  void deleteStrategy(String groupCall, String id);
  void clearStrategy(String groupCall);
  void requestStrategySnapshot(String groupCall);
}
