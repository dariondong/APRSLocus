import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'utils/geo.dart';

class TrackLogPoint {
  final double lat, lng;
  final DateTime time;

  final double speedKmh;

  final double? course;

  final double? alt;

  final double accuracyM;

  final int? hr;

  const TrackLogPoint({
    required this.lat,
    required this.lng,
    required this.time,
    this.speedKmh = 0,
    this.course,
    this.alt,
    this.accuracyM = 0,
    this.hr,
  });

  Map<String, dynamic> toJson() => {
        't': time.millisecondsSinceEpoch,
        'lat': lat,
        'lng': lng,
        if (speedKmh > 0) 'v': double.parse(speedKmh.toStringAsFixed(2)),
        if (course != null) 'c': course!.round(),
        if (alt != null) 'a': double.parse(alt!.toStringAsFixed(1)),
        if (accuracyM > 0) 'acc': accuracyM.round(),
        if (hr != null && hr! > 0) 'hr': hr,
      };

  static TrackLogPoint? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final t = raw['t'];
    final lat = raw['lat'];
    final lng = raw['lng'];
    if (t is! num || lat is! num || lng is! num) return null;
    return TrackLogPoint(
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      time: DateTime.fromMillisecondsSinceEpoch(t.toInt()),
      speedKmh: (raw['v'] as num?)?.toDouble() ?? 0,
      course: (raw['c'] as num?)?.toDouble(),
      alt: (raw['a'] as num?)?.toDouble(),
      accuracyM: (raw['acc'] as num?)?.toDouble() ?? 0,
      hr: (raw['hr'] as num?)?.toInt(),
    );
  }
}

class DayTrack {
  final String day;
  final List<TrackLogPoint> points;

  const DayTrack(this.day, this.points);

  bool get isEmpty => points.isEmpty;
  int get count => points.length;

  DateTime? get startTime => points.isEmpty ? null : points.first.time;
  DateTime? get endTime => points.isEmpty ? null : points.last.time;

  double get distanceKm {
    if (points.length < 2) return 0;
    var sum = 0.0;
    for (var i = 1; i < points.length; i++) {
      sum += haversine(
        points[i - 1].lat,
        points[i - 1].lng,
        points[i].lat,
        points[i].lng,
      );
    }
    return sum;
  }

  double get maxSpeedKmh {
    var m = 0.0;
    for (final p in points) {
      if (p.speedKmh > m) m = p.speedKmh;
    }
    return m;
  }

  Duration get movingTime {
    var sec = 0;
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final dt = b.time.difference(a.time).inSeconds;
      if (dt <= 0 || dt > 3600) continue;
      final d = haversine(a.lat, a.lng, b.lat, b.lng);
      if (d * 3600 / dt > 1.5) sec += dt;
    }
    return Duration(seconds: sec);
  }

  double get avgSpeedKmh {
    final h = movingTime.inSeconds / 3600;
    return h <= 0 ? 0 : distanceKm / h;
  }


  bool get hasHr => points.any((p) => p.hr != null && p.hr! > 0);

  int? get minHr => _hrReduce((a, b) => a < b ? a : b);
  int? get maxHr => _hrReduce((a, b) => a > b ? a : b);

  int? get avgHr {
    var sum = 0;
    var n = 0;
    for (final p in points) {
      final h = p.hr;
      if (h == null || h <= 0) continue;
      sum += h;
      n++;
    }
    return n == 0 ? null : (sum / n).round();
  }

  int? _hrReduce(int Function(int a, int b) pick) {
    int? acc;
    for (final p in points) {
      final h = p.hr;
      if (h == null || h <= 0) continue;
      acc = acc == null ? h : pick(acc, h);
    }
    return acc;
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'points': points.map((p) => p.toJson()).toList(),
      };

  static DayTrack? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final day = raw['day'];
    if (day is! String || day.isEmpty) return null;
    final list = raw['points'];
    final pts = <TrackLogPoint>[];
    if (list is List) {
      for (final e in list) {
        final p = TrackLogPoint.fromJson(e);
        if (p != null) pts.add(p);
      }
    }
    pts.sort((a, b) => a.time.compareTo(b.time));
    return DayTrack(day, pts);
  }
}

class _TrackFlushRequest {
  _TrackFlushRequest(this.day, this.generation);

  final DayTrack day;
  final int generation;
  final Completer<void> completer = Completer<void>();
}

class TrackLogStore {
  TrackLogStore._();
  static final TrackLogStore instance = TrackLogStore._();

  static const Duration _flushInterval = Duration(seconds: 8);

  static const int maxPointsPerDay = 40000;

  static final RegExp _dayRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Directory? _dir;
  bool get available => _dir != null;

  DayTrack? _today;
  DateTime _lastFlush = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _pending;
  final List<_TrackFlushRequest> _flushQueue = [];
  int _generation = 0;

  static String dayKey(DateTime t) {
    final m = t.month.toString().padLeft(2, '0');
    final d = t.day.toString().padLeft(2, '0');
    return '${t.year}-$m-$d';
  }

  Future<void> ensureInit() async {
    if (_dir != null) return;
    try {
      final base = await getApplicationSupportDirectory();
      final d = Directory('${base.path}${Platform.pathSeparator}tracklog');
      if (!await d.exists()) await d.create(recursive: true);
      _dir = d;
    } catch (_) {
      _dir = null;
    }
    await _loadToday();
  }

  Future<void> _loadToday() async {
    final f = _fileFor(dayKey(DateTime.now()));
    if (f == null) return;
    try {
      if (!await f.exists()) return;
      final day = DayTrack.fromJson(jsonDecode(await f.readAsString()));
      if (day != null && day.points.isNotEmpty) _today = day;
    } catch (_) {
    }
  }

  File? _fileFor(String day) {
    final d = _dir;
    if (d == null) return null;
    return File('${d.path}${Platform.pathSeparator}$day.json');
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
      unawaited(flush());
      _today = DayTrack(key, <TrackLogPoint>[]);
      _lastFlush = DateTime.fromMillisecondsSinceEpoch(0);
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
      if (dt < 900 &&
          haversine(last.lat, last.lng, lat, lng) * 1000 < 3) {
        return;
      }
    }
    day.points.add(p);
    if (now.difference(_lastFlush) >= _flushInterval) {
      unawaited(flush());
    }
  }

  Future<void> flush() {
    final day = _today;
    if (day == null || !available) return Future<void>.value();
    return _enqueueFlush(day, _generation);
  }

  Future<void> _enqueueFlush(DayTrack day, int generation) {
    if (generation != _generation) return Future<void>.value();
    final active = _pending;
    if (active == null && _flushQueue.isEmpty) {
      late final Future<void> task;
      task = _writeDay(day, generation).whenComplete(() {
        if (identical(_pending, task)) _pending = null;
        _pumpFlushQueue();
      });
      _pending = task;
      return task;
    }
    for (final request in _flushQueue) {
      if (identical(request.day, day) && request.generation == generation) {
        return request.completer.future;
      }
    }
    final request = _TrackFlushRequest(day, generation);
    _flushQueue.add(request);
    if (_pending == null) _pumpFlushQueue();
    return request.completer.future;
  }

  void _pumpFlushQueue() {
    if (_pending != null) return;
    if (_flushQueue.isEmpty) return;
    final request = _flushQueue.removeAt(0);
    late final Future<void> task;
    task = _writeDay(request.day, request.generation).whenComplete(() {
      if (!request.completer.isCompleted) request.completer.complete();
      if (identical(_pending, task)) _pending = null;
      _pumpFlushQueue();
    });
    _pending = task;
  }

  Future<void> _writeDay(DayTrack day, int generation) async {
    if (generation != _generation) return;
    final f = _fileFor(day.day);
    if (f == null) return;
    try {
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(day.toJson()), flush: true);
      if (generation != _generation) {
        try {
          if (await tmp.exists()) await tmp.delete();
        } catch (_) {}
        return;
      }
      await tmp.rename(f.path);
      _lastFlush = DateTime.now();
    } catch (_) {}
  }

  Future<List<DayTrack>> loadAll() async {
    await flush();
    final d = _dir;
    if (d == null) {
      final t = _today;
      return t == null || t.isEmpty ? const [] : [t];
    }
    final out = <DayTrack>[];
    try {
      if (!await d.exists()) return const [];
      await for (final e in d.list()) {
        if (e is! File || !e.path.endsWith('.json')) continue;
        try {
          final raw = jsonDecode(await e.readAsString());
          final day = DayTrack.fromJson(raw);
          if (day != null) out.add(day);
        } catch (_) {
        }
      }
    } catch (_) {}
    out.sort((a, b) => b.day.compareTo(a.day));
    return out;
  }

  Future<Set<String>> dayKeys() async {
    final out = <String>{};
    final today = _today;
    if (today != null && !today.isEmpty) out.add(today.day);
    final d = _dir;
    if (d == null) return out;
    try {
      if (!await d.exists()) return out;
      await for (final e in d.list()) {
        if (e is! File || !e.path.endsWith('.json')) continue;
        final day = _basename(e.path);
        if (_dayRe.hasMatch(day)) out.add(day);
      }
    } catch (_) {}
    return out;
  }

  Future<void> deleteDay(String day) async {
    if (_today?.day == day) _today = null;
    final f = _fileFor(day);
    if (f == null) return;
    try {
      if (await f.exists()) await f.delete();
      final tmp = File('${f.path}.tmp');
      if (await tmp.exists()) await tmp.delete();
    } catch (_) {}
  }

  Future<Map<String, Object?>> exportRawDays() async {
    await flush();
    final out = <String, Object?>{};
    final d = _dir;
    if (d == null) {
      final t = _today;
      if (t != null && !t.isEmpty) out[t.day] = t.toJson();
      return out;
    }
    try {
      if (!await d.exists()) return out;
      await for (final e in d.list()) {
        if (e is! File || !e.path.endsWith('.json')) continue;
        final day = _basename(e.path);
        try {
          final raw = jsonDecode(await e.readAsString());
          if (raw is Map) out[day] = raw;
        } catch (_) {
        }
      }
    } catch (_) {}
    return out;
  }

  Future<int> importRawDays(Map<String, Object?> raw) async {
    final d = _dir;
    if (d == null || raw.isEmpty) return 0;
    try {
      if (!await d.exists()) await d.create(recursive: true);
    } catch (_) {
      return 0;
    }
    var written = 0;
    for (final entry in raw.entries) {
      final day = entry.key;
      if (!_dayRe.hasMatch(day)) continue;
      final value = entry.value;
      if (value is! Map) continue;
      final dayTrack = DayTrack.fromJson(value);
      if (dayTrack == null || dayTrack.points.isEmpty) continue;
      final f = _fileFor(day);
      if (f == null) continue;
      try {
        final tmp = File('${f.path}.importtmp');
        await tmp.writeAsString(jsonEncode(dayTrack.toJson()), flush: true);
        await tmp.rename(f.path);
        written++;
      } catch (_) {
      }
    }
    await _loadToday();
    return written;
  }

  Future<DayTrack?> loadDay(String day) async {
    if (!_dayRe.hasMatch(day)) return null;
    await flush();
    if (_today?.day == day) return _today;
    final f = _fileFor(day);
    if (f == null) return null;
    try {
      if (!await f.exists()) return null;
      return DayTrack.fromJson(jsonDecode(await f.readAsString()));
    } catch (_) {
      return null;
    }
  }

  Future<int> mergeDayPoints(
      String day, List<Map<String, dynamic>> incoming) async {
    if (!available || !_dayRe.hasMatch(day) || incoming.isEmpty) return 0;
    final local = (await loadDay(day))?.points ?? const <TrackLogPoint>[];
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
    if (added == 0) return 0;

    final merged = DayTrack(day, out);
    final f = _fileFor(day);
    if (f == null) return 0;
    try {
      final tmp = File('${f.path}.synctmp');
      await tmp.writeAsString(jsonEncode(merged.toJson()), flush: true);
      await tmp.rename(f.path);
    } catch (_) {
      return 0;
    }
    if (_today?.day == day) _today = merged;
    return added;
  }

  static bool _sameSpot(TrackLogPoint a, TrackLogPoint b) {
    if (a.time.difference(b.time).inMilliseconds.abs() > 3000) return false;
    return haversine(a.lat, a.lng, b.lat, b.lng) * 1000 <= 50;
  }

  static String _basename(String path) {
    var s = path.replaceAll('\\', '/');
    final i = s.lastIndexOf('/');
    if (i >= 0) s = s.substring(i + 1);
    return s.endsWith('.json') ? s.substring(0, s.length - 5) : s;
  }

  Future<void> clearAll() async {
    _today = null;
    _generation++;
    final pending = _pending;
    final queued = List<_TrackFlushRequest>.of(_flushQueue);
    _flushQueue.clear();
    for (final request in queued) {
      if (!request.completer.isCompleted) request.completer.complete();
    }
    if (pending != null) {
      try {
        await pending;
      } catch (_) {}
    }
    final d = _dir;
    if (d == null) return;
    try {
      if (!await d.exists()) return;
      await for (final e in d.list()) {
        if (e is File) {
          try {
            await e.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }
}

String fmtKm(double km) {
  if (km <= 0) return '0 m';
  if (km < 1) return '${(km * 1000).round()} m';
  return '${km.toStringAsFixed(km >= 100 ? 0 : 1)} km';
}

String fmtDur(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m';
  return '${d.inSeconds}s';
}
