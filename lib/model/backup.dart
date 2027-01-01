const String kBackupKind = 'aprslocus-backup';

const int kBackupSchema = 2;

const String kTrackPayloadKey = '__tracks';

enum BackupCategory {
  settings,
  stations,
  messages,
  chats,
  translate,
  honors,
  theme,
}

class BackupGroupSpec {
  final BackupCategory id;
  final List<String> keys;
  final List<String> prefixes;

  const BackupGroupSpec(this.id, this.keys, {this.prefixes = const []});
}

const List<BackupGroupSpec> kBackupGroups = [
  BackupGroupSpec(BackupCategory.settings, [
    'myCall',
    'mySsid',
    'mySymbol',
    'myComment',
    'beacon',
    'beaconAutoAsked',
    'beaconInterval',
    'beaconNetInterval',
    'smartBeaconOn',
    'smartTiers',
    'beaconIncludeSpeed',
    'beaconIncludeCourse',
    'beaconIncludeBattery',
    'beaconPowerW',
    'beaconAntennaHeightFt',
    'beaconGainDb',
    'beaconAltOverrideM',
    'aprsStatusText',
    'beaconIncludeHr',
    'beaconBarDetailed',
    'trackLogOn',
    'syncMode',
    'syncAccount',
    'syncDeviceId',
    'syncCall',
    'syncMsgAt',
    'syncPullAt',
    'syncTrackAt',
    'syncMsgAllDone',
    'syncTrackSig',
    'syncServerSig',
    'syncAutoMinutes',
    'syncMessagesOn',
    'syncTracksOn',
    'prefsVersion',
    'networkSymbol',
    'extGpsStandby',
    'hrAlarmEnabled',
    'hrAlarmHigh',
    'hrAlarmLow',
    'crashDetectEnabled',
    'crashSensitivity',
    'beaconIncludeSteps',
    'beaconIncludeSats',
    'beaconIncludePressure',
    'beaconIncludeDeskLoad',
    'acceptOtherSsidMsgs',
    'msgResend',
    'msgResendGapSec',
    'msgResendTimes',
    'subsNotify',
    'beaconAmbiguity',
    'notifStyle',
    'notifLiveText',
    'emergencyTel',
    'beaconIncludeTripMileage',
    'beaconIncludeTotalMileage',
    'totalMileageKm',
    'beaconForceCoarse',
    'bleHrId',
    'bleHrName',
    'garminUrl',
    'coordDatum',
    'darkMode',
    'weatherEnabled',
    'locale',
    'themeColor',
    'coordFormat',
    'mapCenterCoord',
    'noticeBanner',
    'updatePromptedVersion',
    'agentConfigJson',
    'agentChatHistoryJson',
    'agentTasksJson',
    'agentMemoryJson',
    'agentHistorySummary',
    'agentBubblePos',
    'uiMaterial',
    'uiLayout',
    'liteMode',
    'lightMode',
    'featuresOff',
    'closeToTray',
    'settingsLayout',
    'uiScale',
    'mapType',
    'updateChannel',
    'heatLevel',
    'updatePkgAction',
    'mapLabelsAlways',
    'mapRecentHours',
    'stationSort',
    'stationFilterJson',
    'mapHiddenTypes',
    'propOverlayConfig',
    'applyFilterToMap',
    'mapFollowMode',
    'tileCacheOn',
    'offlineOnly',
    'offlineRegions',
    'adifMode',
    'adifSubMode',
    'adifBand',
    'adifFreq',
    'adifStripSsid',
    'locationMode',
    'useSimLocation',
    'gpsIntervalSec',
    'gpsAdaptive',
    'autoPerfMode',
    'clockModeJson',
    'powerSave',
    'powerSaveNotice',
    'lowBatteryAsk',
    'filterLat',
    'filterLng',
    'filterRadius',
    'maxStations',
    'maxPackets',
    'onlineWindowMin',
    'maxTrackPts',
    'filterFollow',
    'stationRetentionDays',
    'receiveCountries',
    'receiveOthers',
    'labLandscape',
    'oobeDone',
    'guideSeen',
    'packetSearchHistory',
    'serverHistory',
    'sensorAssist',
    'server',
    'port',
    'statusIntervalSec',
    'dataSource',
    'dataSourceMsg',
    'posTxExtra',
    'enabledSources',
    'advChannels',
    'aprsAccount',
    'acnAccount',
    'acnOn',
    'acnServer',
    'acnPort',
    'acnHttpPort',
    'rigOn',
    'rigHost',
    'rigPort',
    'rigKeyTx',
    'rigTxFreqHz',
    'rigTxMode',
    'rigLocalOn',
    'rigReuseExisting',
    'rigLocalModel',
    'rigLocalDevice',
    'rigLocalBaud',
    'rigLocalPttType',
    'rigLocalPort',
    'onAirOn',
    'onAirFreq',
    'onAirMode',
    'onAirExtra',
    'onAirLegacyCompat',
    'onAirTtlMinutes',
    'onAirMaxKm',
    'onAirShowCard',
    'mapOnlyOnAir',
    'satQsoOn',
    'satName',
    'satTleText',
    'satSyncedAt',
    'satelliteMode',
    'satPath',
    'satTone',
    'satUpMhz',
    'satDownMhz',
    'satFavorites',
    'satAutoDoppler',
    'satPassIndex',
    'miniItems',
    'miniStyle',
    'satCustomTles',
    'igateEnabled',
    'igateTwoWay',
    'igateAllowOwn',
    'k10IgateNeedsRadioIdentity',
    'quickTexts',
    'myLat',
    'myLng',
    'tncConfigJson',
    'tncDeviceJson',
    'audioConfigJson',
    'pkwdwplConfigJson',
    'pkwdwplDeviceJson',
    'boxConfigJson',
    'boxDeviceJson',
    'gpsConfigJson',
    'gpsDeviceJson',
    'k10ConfigJson',
    'k10DeviceJson',
    'k10AutoFollow',
    'k10AutoIntervalSec',
    'k10Mode',
    'k10AutoFeed',
  ]),
  BackupGroupSpec(BackupCategory.stations, [
    'stations',
    'ignoredStations',
    'subscriptions',
  ]),
  BackupGroupSpec(BackupCategory.messages, [
    'messages',
    'readAt',
    'groupReadAt',
  ]),
  BackupGroupSpec(BackupCategory.chats, ['chatGroups', 'strategyItems']),
  BackupGroupSpec(
    BackupCategory.translate,
    ['translateConfigJson'],
    prefixes: ['transPref_'],
  ),
  BackupGroupSpec(
    BackupCategory.honors,
    [
      'achievements',
      'achCounts',
      'firstFixHolders',
      'honorDefsJson',
      'honorsCacheJson',
      'primariesJson',
      'honorSeenKeys',
    ],
    prefixes: ['honorPrimary_'],
  ),
  BackupGroupSpec(BackupCategory.theme, ['themeBundle']),
];

BackupGroupSpec backupGroupSpec(BackupCategory id) =>
    kBackupGroups.firstWhere((g) => g.id == id);

bool backupKeyAllowed(BackupCategory id, String key) {
  final spec = backupGroupSpec(id);
  if (spec.keys.contains(key)) return true;
  for (final p in spec.prefixes) {
    if (key.startsWith(p)) return true;
  }
  return false;
}

class BackupData {
  final int schema;
  final String appVersion;
  final DateTime? exportedAt;
  final String platform;

  final Map<BackupCategory, Map<String, Object?>> groups;

  final Map<String, Object?> trackDays;

  final int skippedKeys;

  const BackupData({
    required this.schema,
    required this.appVersion,
    required this.exportedAt,
    required this.platform,
    required this.groups,
    this.trackDays = const {},
    this.skippedKeys = 0,
  });

  int get totalKeys => groups.values.fold(0, (sum, g) => sum + g.length);

  List<BackupCategory> get categories {
    return kBackupGroups.map((g) => g.id).where(groups.containsKey).toList();
  }

  int countOf(BackupCategory id) => groups[id]?.length ?? 0;

  int displayCountOf(BackupCategory id) =>
      countOf(id) + (id == BackupCategory.settings ? trackDays.length : 0);
}

enum BackupErrorCode { notJson, notBackup, schemaNewer, empty }

class BackupException implements Exception {
  final BackupErrorCode code;

  final String? detail;

  const BackupException(this.code, [this.detail]);

  @override
  String toString() =>
      'BackupException($code${detail == null ? '' : ': $detail'})';
}

class BackupApplyResult {
  final int applied;
  final int skipped;
  final Set<BackupCategory> groups;

  const BackupApplyResult({
    required this.applied,
    required this.skipped,
    required this.groups,
  });
}
