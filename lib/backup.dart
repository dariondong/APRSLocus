import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'translate.dart';


const String kBackupKind = 'aprslocus-backup';

const int kBackupSchema = 2;

const String kTrackPayloadKey = '__tracks';

enum BackupCategory { settings, stations, messages, chats, translate, honors, theme }

class BackupGroupSpec {
  final BackupCategory id;
  final List<String> keys;
  final List<String> prefixes;

  const BackupGroupSpec(this.id, this.keys, {this.prefixes = const []});
}

const List<BackupGroupSpec> kBackupGroups = [
  BackupGroupSpec(BackupCategory.settings, [
    'myCall', 'mySsid', 'mySymbol', 'myComment',
    'beacon', 'beaconAutoAsked', 'beaconInterval',
    'beaconNetInterval',
    'smartBeaconOn', 'smartTiers',
    'beaconIncludeSpeed', 'beaconIncludeCourse', 'beaconIncludeBattery',
    'beaconPowerW', 'beaconAntennaHeightFt', 'beaconGainDb', 'beaconAltOverrideM',
    'aprsStatusText',
    'beaconIncludeHr',
    'beaconBarDetailed',
    'trackLogOn',
    'syncMode', 'syncAccount', 'syncDeviceId', 'syncCall',
    'syncMsgAt', 'syncPullAt', 'syncTrackAt', 'syncMsgAllDone',
    'syncTrackSig', 'syncServerSig',
    'syncAutoMinutes', 'syncMessagesOn', 'syncTracksOn',
    'networkSymbol', 'extGpsStandby',
    'hrAlarmEnabled', 'hrAlarmHigh', 'hrAlarmLow',
    'crashDetectEnabled',
    'crashSensitivity',
    'beaconIncludeSteps',
    'beaconIncludeSats',
    'beaconIncludeDeskLoad',
    'acceptOtherSsidMsgs',
    'msgResend', 'msgResendGapSec', 'msgResendTimes',
    'subsNotify',
    'beaconAmbiguity',
    'notifStyle',
    'notifLiveText',
    'emergencyTel',
    'beaconIncludeTripMileage', 'beaconIncludeTotalMileage', 'totalMileageKm',
    'beaconForceCoarse',
    'bleHrId', 'bleHrName', 'garminUrl',
    'coordDatum', 'darkMode', 'weatherEnabled', 'locale', 'themeColor',
    'coordFormat',
    'mapCenterCoord',
    'noticeBanner',
    'updatePromptedVersion',
    'agentConfigJson', 'agentChatHistoryJson',
    'agentTasksJson',
    'agentMemoryJson', 'agentHistorySummary',
    'agentBubblePos',
    'uiMaterial',
    'uiLayout',
    'liteMode', 'lightMode', 'featuresOff',
    'closeToTray',
    'settingsLayout',
    'uiScale', 'mapType', 'updateChannel', 'heatLevel',
    'updatePkgAction',
    'mapLabelsAlways',
    'mapRecentHours',
    'stationSort',
    'stationFilterJson',
    'mapHiddenTypes', 'applyFilterToMap',
    'mapFollowMode',
    'tileCacheOn', 'offlineOnly', 'offlineRegions',
    'adifMode', 'adifSubMode', 'adifBand', 'adifFreq', 'adifStripSsid',
    'locationMode', 'useSimLocation',
    'gpsIntervalSec',
    'gpsAdaptive',
    'autoPerfMode',
    'clockModeJson',
    'powerSave',
    'powerSaveNotice',
    'lowBatteryAsk',
    'filterLat', 'filterLng', 'filterRadius', 'maxStations', 'maxPackets',
    'onlineWindowMin', 'maxTrackPts', 'filterFollow',
    'stationRetentionDays',
    'receiveCountries', 'receiveOthers', 'labLandscape', 'oobeDone',
    'guideSeen',
    'packetSearchHistory', 'serverHistory',
    'sensorAssist',
    'server', 'port', 'passcode', 'dataSource', 'dataSourceMsg',
    'posTxExtra', 'enabledSources', 'advChannels',
    'aprsAccount', 'aprsPassword',
    'acnAccount', 'acnPassword', 'acnPasscode', 'acnOn', 'acnServer', 'acnPort',
    'acnHttpPort',
    'rigOn', 'rigHost', 'rigPort', 'rigKeyTx', 'rigTxFreqHz', 'rigTxMode',
    'rigLocalOn', 'rigReuseExisting', 'rigLocalModel', 'rigLocalDevice', 'rigLocalBaud',
    'rigLocalPttType',
    'rigLocalPort',
    'onAirOn', 'onAirFreq', 'onAirMode', 'onAirExtra',
    'onAirLegacyCompat', 'onAirTtlMinutes', 'onAirMaxKm',
    'mapOnlyOnAir',
    'satQsoOn', 'satName', 'satTleText', 'satSyncedAt',
    'satelliteMode', 'satPath', 'satTone', 'satUpMhz', 'satDownMhz',
    'satFavorites', 'satAutoDoppler',
    'satPassIndex',
    'miniItems', 'miniStyle',
    'satCustomTles',
    'igateEnabled', 'igateTwoWay', 'igateAllowOwn',
    'quickTexts',
    'myLat', 'myLng',
    'tncConfigJson', 'tncDeviceJson',
    'audioConfigJson',
    'pkwdwplConfigJson', 'pkwdwplDeviceJson',
    'boxConfigJson', 'boxDeviceJson',
    'gpsConfigJson', 'gpsDeviceJson',
    'k10ConfigJson', 'k10DeviceJson',
    'k10AutoFollow', 'k10AutoIntervalSec', 'k10Mode', 'k10AutoFeed',
  ]),
  BackupGroupSpec(BackupCategory.stations, ['stations', 'ignoredStations', 'subscriptions']),
  BackupGroupSpec(BackupCategory.messages, ['messages', 'readAt', 'groupReadAt']),
  BackupGroupSpec(BackupCategory.chats, ['chatGroups', 'strategyItems']),
  BackupGroupSpec(
    BackupCategory.translate,
    ['translateConfigJson'],
    prefixes: ['transPref_'],
  ),
  BackupGroupSpec(
    BackupCategory.honors,
    [
      'achievements', 'achCounts', 'firstFixHolders',
      'honorDefsJson', 'honorsCacheJson', 'primariesJson',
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

  int get totalKeys =>
      groups.values.fold(0, (sum, g) => sum + g.length);

  List<BackupCategory> get categories {
    return kBackupGroups
        .map((g) => g.id)
        .where(groups.containsKey)
        .toList();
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
  String toString() => 'BackupException($code${detail == null ? '' : ': $detail'})';
}

String buildBackupJson({
  required Map<String, Object?> snapshot,
  required Set<BackupCategory> categories,
  required String appVersion,
  required String platform,
  DateTime? now,
  Map<String, Object?> trackDays = const {},
}) {
  final groups = <String, Map<String, Object?>>{};
  for (final spec in kBackupGroups) {
    if (!categories.contains(spec.id)) continue;
    final values = backupGroupValues(spec.id, snapshot);
    if (values.isEmpty) continue;
    final encoded = <String, Object?>{};
    values.forEach((k, v) {
      if (k == TranslateService.kCachePrefKey) return;
      final enc = encodeBackupValue(v);
      if (enc != null) encoded[k] = enc;
    });
    if (encoded.isEmpty) continue;
    groups[spec.id.name] = encoded;
  }
  if (categories.contains(BackupCategory.settings) && trackDays.isNotEmpty) {
    groups
        .putIfAbsent(BackupCategory.settings.name, () => <String, Object?>{})
        [kTrackPayloadKey] = trackDays;
  }
  final out = <String, Object?>{
    'kind': kBackupKind,
    'schema': kBackupSchema,
    'appVersion': appVersion,
    'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'platform': platform,
    'groups': groups,
  };
  return const JsonEncoder.withIndent('  ').convert(out);
}

Map<String, Object?> backupGroupValues(
  BackupCategory id,
  Map<String, Object?> snapshot,
) {
  final spec = backupGroupSpec(id);
  final out = <String, Object?>{};
  for (final k in spec.keys) {
    final v = snapshot[k];
    if (v != null) out[k] = v;
  }
  for (final k in snapshot.keys) {
    if (out.containsKey(k)) continue;
    var hit = false;
    for (final p in spec.prefixes) {
      if (k.startsWith(p)) {
        hit = true;
        break;
      }
    }
    if (hit && snapshot[k] != null) out[k] = snapshot[k];
  }
  return out;
}

Map<BackupCategory, int> backupCounts(
  Map<String, Object?> snapshot,
  Set<BackupCategory> categories,
) {
  final out = <BackupCategory, int>{};
  for (final spec in kBackupGroups) {
    if (!categories.contains(spec.id)) continue;
    out[spec.id] = backupGroupValues(spec.id, snapshot).length;
  }
  return out;
}

Object? encodeBackupValue(Object? v) {
  if (v is String) return {'s': v};
  if (v is bool) return {'b': v};
  if (v is int) return {'i': v};
  if (v is double) return {'d': v};
  if (v is List) {
    final out = <String>[];
    for (final e in v) {
      if (e is! String) return null;
      out.add(e);
    }
    return {'l': out};
  }
  return null;
}

Object? decodeBackupValue(Object? raw) {
  if (raw is! Map || raw.length != 1) return null;
  final e = raw.entries.first;
  final v = e.value;
  switch (e.key) {
    case 's':
      return v is String ? v : null;
    case 'b':
      return v is bool ? v : null;
    case 'i':
      return v is int ? v : null;
    case 'd':
      return v is num ? v.toDouble() : null;
    case 'l':
      if (v is! List) return null;
      final out = <String>[];
      for (final x in v) {
        if (x is! String) return null;
        out.add(x);
      }
      return out;
  }
  return null;
}

Map<String, Object?> snapshotFromPrefs(SharedPreferences p) {
  final out = <String, Object?>{};
  for (final k in p.getKeys()) {
    final v = p.get(k);
    if (v != null) out[k] = v;
  }
  return out;
}

BackupData parseBackupJson(String text) {
  Object? raw;
  try {
    raw = jsonDecode(text);
  } catch (e) {
    throw BackupException(BackupErrorCode.notJson, '$e');
  }
  if (raw is! Map) {
    throw const BackupException(BackupErrorCode.notBackup);
  }
  if (raw['kind'] != kBackupKind) {
    throw const BackupException(BackupErrorCode.notBackup);
  }
  final schema = raw['schema'];
  if (schema is! int) {
    throw const BackupException(BackupErrorCode.notBackup);
  }
  if (schema > kBackupSchema) {
    throw BackupException(BackupErrorCode.schemaNewer, 'schema=$schema');
  }
  final rawGroups = raw['groups'];
  if (rawGroups is! Map) {
    throw const BackupException(BackupErrorCode.notBackup);
  }

  final byName = {for (final g in kBackupGroups) g.id.name: g.id};
  final groups = <BackupCategory, Map<String, Object?>>{};
  final trackDays = <String, Object?>{};
  var skipped = 0;
  for (final entry in rawGroups.entries) {
    final id = byName['${entry.key}'];
    if (id == null) {
      skipped++;
      continue;
    }
    final m = entry.value;
    if (m is! Map) {
      skipped++;
      continue;
    }
    final values = <String, Object?>{};
    for (final kv in m.entries) {
      final key = '${kv.key}';
      if (id == BackupCategory.settings && key == kTrackPayloadKey) {
        final td = kv.value;
        if (td is Map) {
          td.forEach((k, v) {
            if (v is Map) trackDays['$k'] = v;
          });
        }
        continue;
      }
      final val = decodeBackupValue(kv.value);
      if (val == null || !backupKeyAllowed(id, key)) {
        skipped++;
        continue;
      }
      values[key] = val;
    }
    if (values.isNotEmpty) groups[id] = values;
  }
  if (trackDays.isNotEmpty) {
    groups.putIfAbsent(BackupCategory.settings, () => <String, Object?>{});
  }
  if (groups.isEmpty) {
    throw const BackupException(BackupErrorCode.empty);
  }

  final at = raw['exportedAt'];
  return BackupData(
    schema: schema,
    appVersion: '${raw['appVersion'] ?? ''}',
    exportedAt: at is String ? DateTime.tryParse(at) : null,
    platform: '${raw['platform'] ?? ''}',
    groups: groups,
    trackDays: trackDays,
    skippedKeys: skipped,
  );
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

Future<BackupApplyResult> applyBackup(
  BackupData data,
  Set<BackupCategory> categories, {
  SharedPreferences? prefs,
}) async {
  final p = prefs ?? await SharedPreferences.getInstance();
  var applied = 0;
  var skipped = 0;
  final done = <BackupCategory>{};
  for (final entry in data.groups.entries) {
    if (!categories.contains(entry.key)) continue;
    for (final kv in entry.value.entries) {
      if (!backupKeyAllowed(entry.key, kv.key)) {
        skipped++;
        continue;
      }
      final v = kv.value;
      try {
        if (v is String) {
          await p.setString(kv.key, v);
        } else if (v is bool) {
          await p.setBool(kv.key, v);
        } else if (v is int) {
          await p.setInt(kv.key, v);
        } else if (v is double) {
          await p.setDouble(kv.key, v);
        } else if (v is List<String>) {
          await p.setStringList(kv.key, v);
        } else {
          skipped++;
          continue;
        }
        applied++;
      } catch (_) {
        skipped++;
      }
    }
    done.add(entry.key);
  }
  return BackupApplyResult(applied: applied, skipped: skipped, groups: done);
}

String backupFileName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'APRSlocus_backup_${now.year}${two(now.month)}${two(now.day)}'
      '_${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
}
