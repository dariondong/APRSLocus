import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:shared_preferences/shared_preferences.dart';

import '../../model/backup.dart';
import 'translate_service.dart';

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

class _BackupBuildArgs {
  final Map<String, Object?> snapshot;
  final Set<BackupCategory> categories;
  final String appVersion;
  final String platform;
  final DateTime? now;
  final Map<String, Object?> trackDays;

  const _BackupBuildArgs({
    required this.snapshot,
    required this.categories,
    required this.appVersion,
    required this.platform,
    this.now,
    this.trackDays = const {},
  });
}

String _buildBackupJsonTask(_BackupBuildArgs a) => buildBackupJson(
      snapshot: a.snapshot,
      categories: a.categories,
      appVersion: a.appVersion,
      platform: a.platform,
      now: a.now,
      trackDays: a.trackDays,
    );

BackupData _parseBackupJsonTask(String text) => parseBackupJson(text);

Future<String> buildBackupJsonAsync({
  required Map<String, Object?> snapshot,
  required Set<BackupCategory> categories,
  required String appVersion,
  required String platform,
  DateTime? now,
  Map<String, Object?> trackDays = const {},
}) =>
    compute(
      _buildBackupJsonTask,
      _BackupBuildArgs(
        snapshot: snapshot,
        categories: categories,
        appVersion: appVersion,
        platform: platform,
        now: now,
        trackDays: trackDays,
      ),
    );

Future<BackupData> parseBackupJsonAsync(String text) =>
    compute(_parseBackupJsonTask, text);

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
