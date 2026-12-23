import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:path_provider/path_provider.dart';

import '../../model/track_log.dart';
import '../../utils/geo.dart';
import '../contracts/track_log_dao.dart';
import 'track_log_dao_factory.dart';

final RegExp _trackDayRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

String _trackBasename(String path) {
  var s = path.replaceAll('\\', '/');
  final i = s.lastIndexOf('/');
  if (i >= 0) s = s.substring(i + 1);
  return s.endsWith('.json') ? s.substring(0, s.length - 5) : s;
}

Future<List<DayTrack>> _loadAllLegacyDaysTask(String dirPath) async {
  final d = Directory(dirPath);
  if (!await d.exists()) return const [];
  final out = <DayTrack>[];
  await for (final e in d.list()) {
    if (e is! File || !e.path.endsWith('.json')) continue;
    final dayKey = _trackBasename(e.path);
    if (!_trackDayRe.hasMatch(dayKey)) continue;
    try {
      final raw = jsonDecode(await e.readAsString());
      final day = DayTrack.fromJson(raw);
      if (day != null && day.points.isNotEmpty) out.add(day);
    } on FormatException {
      continue;
    } on FileSystemException {
      continue;
    }
  }
  out.sort((a, b) => a.day.compareTo(b.day));
  return out;
}

class TrackLogStore {
  TrackLogStore._() : _dao = createTrackLogDao();

  @visibleForTesting
  TrackLogStore.forDirectory(Directory dir, {TrackLogDao? dao})
      : _dir = dir,
        _dao = dao ??
            createTrackLogDao(
              path: '${dir.path}${Platform.pathSeparator}tracks.db',
            );

  static final TrackLogStore instance = TrackLogStore._();

  static const int maxPointsPerDay = 40000;

  static final RegExp _dayRe = _trackDayRe;

  final TrackLogDao _dao;
  Directory? _dir;
  String? lastError;

  bool get available => _dao.available;

  DayTrack? _today;
  int _generation = 0;

  static String dayKey(DateTime t) => trackDayKey(t);

  Future<void> ensureInit() async {
    if (_dir == null) {
      try {
        final base = await getApplicationSupportDirectory();
        final d = Directory('${base.path}${Platform.pathSeparator}tracklog');
        if (!await d.exists()) await d.create(recursive: true);
        _dir = d;
      } catch (e) {
        lastError = '$e';
      }
    }
    if (!_dao.available) {
      try {
        await _dao.init();
      } catch (e) {
        lastError = '$e';
      }
    }
    if (_dao.available) {
      await _migrateLegacyJsonIfNeeded();
    }
    await _loadToday();
  }

  Future<void> _migrateLegacyJsonIfNeeded() async {
    final d = _dir;
    if (d == null) return;
    try {
      if (!await d.exists()) return;
      final legacyFiles = <String, File>{};
      await for (final e in d.list()) {
        if (e is! File || !e.path.endsWith('.json')) continue;
        final key = _trackBasename(e.path);
        if (_dayRe.hasMatch(key)) legacyFiles[key] = e;
      }
      if (legacyFiles.isEmpty) return;
      final existing = await _dao.dayKeys();
      final legacy = await compute(_loadAllLegacyDaysTask, d.path);
      for (final day in legacy) {
        if (!existing.contains(day.day)) {
          await _dao.replaceDay(day.day, day.points);
        }
        final file = legacyFiles[day.day];
        if (file != null) {
          await _deleteLegacyDayFiles(file.path);
        }
      }
    } catch (e) {
      lastError = '$e';
    }
  }

  Future<void> _deleteLegacyDayFiles(String jsonPath) async {
    for (final path in [
      jsonPath,
      '$jsonPath.tmp',
      '$jsonPath.importtmp',
      '$jsonPath.synctmp',
    ]) {
      final f = File(path);
      try {
        if (await f.exists()) await f.delete();
      } on FileSystemException catch (err) {
        lastError = '$err';
      }
    }
  }

  Future<void> _deleteLegacyFiles(Directory d) async {
    await for (final e in d.list()) {
      if (e is! File) continue;
      final name = e.path.replaceAll('\\', '/').split('/').last;
      if (!name.endsWith('.json') &&
          !name.endsWith('.json.tmp') &&
          !name.endsWith('.json.importtmp') &&
          !name.endsWith('.json.synctmp')) {
        continue;
      }
      try {
        await e.delete();
      } on FileSystemException catch (err) {
        lastError = '$err';
      }
    }
  }

  Future<void> _loadToday() async {
    if (!_dao.available) return;
    try {
      final day = await _dao.loadDay(dayKey(DateTime.now()));
      _today = (day != null && day.points.isNotEmpty) ? day : null;
    } catch (e) {
      lastError = '$e';
    }
  }

  void record({
    required double lat,
    required double lng,
    required double speedKmh,
    double? course,
    double? alt,
    double accuracyM = 0,
    int? hr,
  }) {
    if (!available) return;
    final now = DateTime.now();
    final key = dayKey(now);
    if (_today != null && _today!.day != key) {
      if (_dao.available) unawaited(_dao.flush());
      _today = DayTrack(key, <TrackLogPoint>[]);
    }
    final day = _today ??= DayTrack(key, <TrackLogPoint>[]);
    if (day.points.length >= maxPointsPerDay) return;
    final p = TrackLogPoint(
      lat: lat,
      lng: lng,
      time: now,
      speedKmh: speedKmh,
      course: course,
      alt: alt,
      accuracyM: accuracyM,
      hr: hr,
    );
    if (day.points.isNotEmpty) {
      final last = day.points.last;
      final dt = now.difference(last.time).inMilliseconds;
      if (dt < 900 && haversine(last.lat, last.lng, lat, lng) * 1000 < 3) {
        return;
      }
    }
    day.points.add(p);
    if (_dao.available) {
      _dao.enqueuePoint(key, p);
    }
  }

  Future<void> flush() {
    if (!_dao.available) return Future<void>.value();
    return _dao.flush();
  }

  Future<List<DayTrack>> loadAll() async {
    if (!_dao.available) {
      final t = _today;
      return t == null || t.isEmpty ? const [] : [t];
    }
    try {
      return await _dao.loadAll();
    } catch (e) {
      lastError = '$e';
      return const [];
    }
  }

  Future<Set<String>> dayKeys() async {
    final out = <String>{};
    final today = _today;
    if (today != null && !today.isEmpty) out.add(today.day);
    if (!_dao.available) return out;
    try {
      out.addAll(await _dao.dayKeys());
    } catch (e) {
      lastError = '$e';
    }
    return out;
  }

  Future<void> deleteDay(String day) async {
    _generation++;
    if (_today?.day == day) _today = null;
    if (_dao.available) {
      try {
        await _dao.deleteDay(day);
      } catch (e) {
        lastError = '$e';
      }
    }
    final d = _dir;
    if (d == null) return;
    final legacy = File('${d.path}${Platform.pathSeparator}$day.json');
    try {
      if (await legacy.exists()) await legacy.delete();
    } on FileSystemException catch (e) {
      lastError = '$e';
    }
  }

  Future<Map<String, Object?>> exportRawDays() async {
    final days = await loadAll();
    return {
      for (final d in days)
        if (!d.isEmpty) d.day: d.toJson(),
    };
  }

  Future<int> importRawDays(Map<String, Object?> raw) async {
    if (!_dao.available || raw.isEmpty) return 0;
    final generation = _generation;
    var written = 0;
    for (final entry in raw.entries) {
      if (generation != _generation) return written;
      final day = entry.key;
      if (!_dayRe.hasMatch(day)) continue;
      final value = entry.value;
      if (value is! Map) continue;
      final dayTrack = DayTrack.fromJson(value);
      if (dayTrack == null || dayTrack.points.isEmpty) continue;
      try {
        await _dao.replaceDay(day, dayTrack.points);
        written++;
      } catch (e) {
        lastError = '$e';
      }
    }
    if (generation == _generation) await _loadToday();
    return written;
  }

  Future<DayTrack?> loadDay(String day) async {
    if (!_dayRe.hasMatch(day)) return null;
    await flush();
    if (_today?.day == day) return _today;
    if (!_dao.available) return null;
    try {
      return await _dao.loadDay(day);
    } catch (e) {
      lastError = '$e';
      return null;
    }
  }

  Future<int> mergeDayPoints(
    String day,
    List<Map<String, dynamic>> incoming,
  ) async {
    if (!_dao.available || !_dayRe.hasMatch(day) || incoming.isEmpty) return 0;
    final generation = _generation;
    final local = (await loadDay(day))?.points ?? const <TrackLogPoint>[];
    final localSnapshotLen = local.length;
    if (generation != _generation) return 0;
    final fresh = <TrackLogPoint>[];
    for (final raw in incoming) {
      final point = TrackLogPoint.fromJson(raw);
      if (point != null) fresh.add(point);
    }
    if (fresh.isEmpty) return 0;
    fresh.sort((a, b) => a.time.compareTo(b.time));

    final out = <TrackLogPoint>[];
    var added = 0;
    void take(TrackLogPoint point, bool fromCloud) {
      if (out.isNotEmpty && _sameSpot(out.last, point)) {
        if (fromCloud && out.last.hr == null && point.hr != null) {
          out[out.length - 1] = point;
        }
        return;
      }
      out.add(point);
      if (fromCloud) added++;
    }

    var i = 0;
    var j = 0;
    while (i < local.length && j < fresh.length) {
      if (!local[i].time.isAfter(fresh[j].time)) {
        take(local[i++], false);
      } else {
        take(fresh[j++], true);
      }
    }
    while (i < local.length) {
      take(local[i++], false);
    }
    while (j < fresh.length) {
      take(fresh[j++], true);
    }
    if (added == 0 || generation != _generation) return 0;

    final liveToday = _today;
    if (liveToday != null &&
        liveToday.day == day &&
        liveToday.points.length > localSnapshotLen) {
      for (var k = localSnapshotLen; k < liveToday.points.length; k++) {
        out.add(liveToday.points[k]);
      }
    }

    final merged = DayTrack(day, out);
    try {
      await _dao.replaceDay(day, out);
    } catch (e) {
      lastError = '$e';
      return 0;
    }
    if (generation == _generation && _today?.day == day) _today = merged;
    return added;
  }

  static bool _sameSpot(TrackLogPoint a, TrackLogPoint b) {
    if (a.time.difference(b.time).inMilliseconds.abs() > 3000) return false;
    return haversine(a.lat, a.lng, b.lat, b.lng) * 1000 <= 50;
  }

  Future<void> clearAll() async {
    _today = null;
    _generation++;
    if (_dao.available) {
      try {
        await _dao.clear();
      } catch (e) {
        lastError = '$e';
      }
    }
    final d = _dir;
    if (d == null) return;
    try {
      if (!await d.exists()) return;
      await _deleteLegacyFiles(d);
    } catch (e) {
      lastError = '$e';
    }
  }

  Future<void> close() => _dao.close();
}
