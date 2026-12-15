import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'utils/map_math.dart';
import 'tile_cache.dart';
import 'net/http_send.dart';


enum OfflineStatus { pending, running, paused, done, canceled, failed }

extension OfflineStatusX on OfflineStatus {
  String get key => name;

  bool get active => this == OfflineStatus.running || this == OfflineStatus.paused;

  bool get resumable =>
      this == OfflineStatus.pending ||
      this == OfflineStatus.paused ||
      this == OfflineStatus.canceled ||
      this == OfflineStatus.failed;

  static OfflineStatus parse(String s) => OfflineStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => OfflineStatus.pending,
      );
}

class OfflineRegion {
  final String id;
  String name;

  final String mapType;

  final GeoBounds bounds;

  final int minZoom, maxZoom;
  final DateTime createdAt;

  DateTime updatedAt;

  int total;
  int done;
  int bytes;
  int failed;

  String error;

  OfflineStatus status;

  OfflineRegion({
    required this.id,
    required this.name,
    required this.mapType,
    required this.bounds,
    required this.minZoom,
    required this.maxZoom,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.total = 0,
    this.done = 0,
    this.bytes = 0,
    this.failed = 0,
    this.error = '',
    this.status = OfflineStatus.pending,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  MapType get type => mapTypeByName(mapType);

  GeoBounds get tileSpaceBounds {
    if (isBaiduMapType(type)) return bounds.toBd09();
    return isGcjMapType(type) ? bounds.toGcj() : bounds;
  }

  MapProjection get tileProjection => projectionFor(type);

  int get tileCount =>
      countTilesIn(tileSpaceBounds, minZoom, maxZoom, tileProjection);

  double get progress => total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);

  int get sizeBytes =>
      bytes > 0 ? bytes : (total > 0 ? total : tileCount) * kTileBytesEstimate;

  bool get finished => status == OfflineStatus.done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mapType': mapType,
        'bounds': bounds.toJson(),
        'minZoom': minZoom,
        'maxZoom': maxZoom,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'total': total,
        'done': done,
        'bytes': bytes,
        'failed': failed,
        'error': error,
        'status': status.name,
      };

  static OfflineRegion fromJson(Map<String, dynamic> j) {
    final status = OfflineStatusX.parse('${j['status']}');
    return OfflineRegion(
      id: '${j['id']}',
      name: '${j['name']}',
      mapType: '${j['mapType']}',
      bounds: GeoBounds.fromJson((j['bounds'] as Map).cast<String, dynamic>()),
      minZoom: (j['minZoom'] as num).toInt(),
      maxZoom: (j['maxZoom'] as num).toInt(),
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
      updatedAt: DateTime.tryParse('${j['updatedAt']}') ?? DateTime.now(),
      total: (j['total'] as num?)?.toInt() ?? 0,
      done: (j['done'] as num?)?.toInt() ?? 0,
      bytes: (j['bytes'] as num?)?.toInt() ?? 0,
      failed: (j['failed'] as num?)?.toInt() ?? 0,
      error: '${j['error'] ?? ''}',
      status: status == OfflineStatus.running ? OfflineStatus.paused : status,
    );
  }
}

class OfflineMapStore extends ChangeNotifier {
  static const String kRegionsKey = 'offlineRegions';

  static final OfflineMapStore instance = OfflineMapStore();

  List<OfflineRegion> _regions = [];
  bool _loaded = false;
  Future<void>? _loading;
  Timer? _saveTimer;
  int _generation = 0;

  List<OfflineRegion> get regions => List.unmodifiable(_regions);

  bool get loaded => _loaded;

  void touch() => notifyListeners();

  Future<void> load({bool force = false}) async {
    if (_loaded && !force) return;
    final pending = _loading;
    if (pending != null) return pending;
    final future = _doLoad(_generation);
    _loading = future;
    try {
      await future;
    } finally {
      if (identical(_loading, future)) _loading = null;
    }
  }

  Future<void> _doLoad(int generation) async {
    var parsed = <OfflineRegion>[];
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(kRegionsKey);
      if (raw != null && raw.isNotEmpty) {
        final list = (jsonDecode(raw) as List).cast<Map>();
        parsed = list
            .map((e) => OfflineRegion.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
    } catch (_) {
      parsed = [];
    }
    if (generation != _generation) return;
    _regions = parsed;
    _regions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _loaded = true;
    notifyListeners();
  }

  void reset() {
    OfflineDownloader.instance.cancel();
    _generation++;
    _saveTimer?.cancel();
    _saveTimer = null;
    _loading = null;
    _regions = [];
    _loaded = true;
    notifyListeners();
  }

  OfflineRegion? byId(String id) {
    for (final r in _regions) {
      if (r.id == id) return r;
    }
    return null;
  }

  void saveDebounced() {
    _saveTimer?.cancel();
    final generation = _generation;
    _saveTimer = Timer(const Duration(seconds: 2), () {
      if (generation == _generation) save();
    });
  }

  Future<void> save() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    final generation = _generation;
    try {
      final p = await SharedPreferences.getInstance();
      if (generation != _generation) return;
      await p.setString(
        kRegionsKey,
        jsonEncode(_regions.map((r) => r.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> add(OfflineRegion r) async {
    _regions.insert(0, r);
    notifyListeners();
    await save();
  }

  Future<void> remove(String id) async {
    _regions.removeWhere((r) => r.id == id);
    notifyListeners();
    await save();
  }

  (int, int) get totals {
    var tiles = 0;
    var bytes = 0;
    for (final r in _regions) {
      tiles += r.done;
      bytes += r.bytes;
    }
    return (tiles, bytes);
  }
}

String newOfflineRegionId() =>
    '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
    '-${math.Random().nextInt(1 << 20).toRadixString(36)}';

const int kOfflineConcurrency = 6;

const double kOfflineTilesPerSecond = 20;

const int kMinTileBytes = 300;

const int kDeleteConcurrency = 16;

class _RateLimiter {
  _RateLimiter(this.rps, {double? burst}) : _tokens = burst ?? rps;

  final double rps;
  double _tokens;
  DateTime _last = DateTime.now();

  Future<void> acquire() async {
    while (true) {
      final now = DateTime.now();
      final dt = now.difference(_last).inMicroseconds / 1e6;
      _last = now;
      _tokens = math.min(rps, _tokens + dt * rps);
      if (_tokens >= 1) {
        _tokens -= 1;
        return;
      }
      final waitMs = ((1 - _tokens) / rps * 1000).ceil();
      await Future.delayed(Duration(milliseconds: waitMs.clamp(5, 500)));
    }
  }
}

class _Semaphore {
  _Semaphore(this._free);

  int _free;
  final List<Completer<void>> _waiters = [];

  Future<void> acquire() {
    if (_free > 0) {
      _free--;
      return Future.value();
    }
    final c = Completer<void>();
    _waiters.add(c);
    return c.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete();
    } else {
      _free++;
    }
  }
}

class _Task {
  _Task(this.region);

  final OfflineRegion region;
  final _RateLimiter rate = _RateLimiter(kOfflineTilesPerSecond);
  bool paused = false;
  bool canceled = false;
  int failStreak = 0;
  Completer<void>? _resumeGate;
  Timer? notifyTimer;
  Timer? saveTimer;

  Future<void> gate() {
    if (!paused) return Future.value();
    _resumeGate ??= Completer<void>();
    return _resumeGate!.future;
  }

  void pause() {
    if (canceled) return;
    paused = true;
  }

  void resume() {
    paused = false;
    final g = _resumeGate;
    _resumeGate = null;
    if (g != null && !g.isCompleted) g.complete();
  }

  void cancel() {
    canceled = true;
    resume();
  }

  void disposeTimers() {
    notifyTimer?.cancel();
    notifyTimer = null;
    saveTimer?.cancel();
    saveTimer = null;
  }
}

class OfflineDownloader extends ChangeNotifier {
  static final OfflineDownloader instance = OfflineDownloader._();

  OfflineDownloader._();

  _Task? _task;

  OfflineRegion? get active => _task?.region;

  bool get busy => _task != null;

  bool get paused => _task?.paused ?? false;

  bool get canceling => _task?.canceled ?? false;

  bool start(OfflineRegion r) {
    if (_task != null) return false;
    final t = _Task(r);
    _task = t;
    notifyListeners();
    unawaited(_run(t));
    return true;
  }

  void pause() {
    final t = _task;
    if (t == null || t.paused || t.canceled) return;
    t.pause();
    t.region.status = OfflineStatus.paused;
    t.region.updatedAt = DateTime.now();
    OfflineMapStore.instance.touch();
    OfflineMapStore.instance.saveDebounced();
    notifyListeners();
  }

  void resume() {
    final t = _task;
    if (t == null || !t.paused) return;
    t.resume();
    t.region.status = OfflineStatus.running;
    OfflineMapStore.instance.touch();
    notifyListeners();
  }

  void cancel() {
    final t = _task;
    if (t == null) return;
    t.cancel();
    t.region.status = OfflineStatus.canceled;
    t.region.updatedAt = DateTime.now();
    OfflineMapStore.instance.touch();
    OfflineMapStore.instance.saveDebounced();
    notifyListeners();
  }

  void _bumpNotify(_Task t) {
    if (t.notifyTimer?.isActive ?? false) return;
    t.notifyTimer = Timer(const Duration(milliseconds: 150), () {
      if (t.canceled) return;
      OfflineMapStore.instance.touch();
      notifyListeners();
    });
    if (t.saveTimer?.isActive ?? false) return;
    t.saveTimer = Timer(const Duration(seconds: 3), () {
      OfflineMapStore.instance.save();
    });
  }

  Future<void> _run(_Task t) async {
    final r = t.region;
    final store = OfflineMapStore.instance;
    r.status = OfflineStatus.running;
    r.error = '';
    r.total = r.tileCount;
    r.done = 0;
    r.bytes = 0;
    r.failed = 0;
    r.updatedAt = DateTime.now();
    store.touch();
    notifyListeners();

    final sem = _Semaphore(kOfflineConcurrency);
    final inflight = <Future<void>>[];

    Future<void> drain() async {
      if (inflight.length < kOfflineConcurrency * 2) return;
      final batch = inflight.sublist(0, kOfflineConcurrency);
      inflight.removeRange(0, kOfflineConcurrency);
      await Future.wait(batch);
    }

    Future<void> one(int z, int x, int y) async {
      if (t.canceled) return;
      final annLayer = annotationLayerOf(r.type);
      if (TileCache.available &&
          await TileCache.get(r.mapType, z, x, y) != null &&
          (annLayer == null ||
              await TileCache.get(annotationSourceName(r.type), z, x, y) !=
                  null)) {
        r.done++;
        _bumpNotify(t);
        return;
      }
      if (t.canceled) return;
      final url = tileUrl(r.type, x, y, z);
      if (url.isEmpty) {
        r.failed++;
        return;
      }
      await t.rate.acquire();
      if (t.canceled) return;
      try {
        final bytes = await httpGetBytes(
          Uri.parse(url),
          headers: tileHeaders,
          timeout: const Duration(seconds: 20),
        );
        if (t.canceled) return;
        if (bytes.length < kMinTileBytes || !looksLikeImage(bytes)) {
          r.failed++;
          return;
        }
        final ok = await TileCache.put(r.mapType, z, x, y, bytes);
        if (!ok) {
          r.failed++;
          return;
        }
        if (annLayer != null) {
          final aurl = annotationUrl(r.type, x, y, z);
          if (aurl.isNotEmpty) {
            try {
              final ab = await httpGetBytes(
                Uri.parse(aurl),
                headers: tileHeaders,
                timeout: const Duration(seconds: 20),
              );
              if (looksLikeImage(ab)) {
                await TileCache.put(
                    annotationSourceName(r.type), z, x, y, ab);
              }
            } catch (_) {
            }
            if (t.canceled) return;
          }
        }
        t.failStreak = 0;
        r.done++;
        r.bytes += bytes.length;
        _bumpNotify(t);
      } on HttpStatusError catch (e) {
        t.failStreak++;
        if (e.status == 429 || e.status == 503) {
          final ms = math.min(30000, 1500 * t.failStreak * t.failStreak);
          await Future.delayed(Duration(milliseconds: ms));
        }
        r.failed++;
        _bumpNotify(t);
      } catch (e) {
        t.failStreak++;
        if (t.failStreak >= 12) {
          r.error = 'network';
        }
        r.failed++;
        _bumpNotify(t);
      }
    }

    try {
      final tb = r.tileSpaceBounds;
      outer:
      for (var z = r.minZoom; z <= r.maxZoom; z++) {
        final n = 1 << z;
        final rng = tileRange(tb, z, r.tileProjection);
        for (var y = rng.y0; y <= rng.y1; y++) {
          for (var x = rng.x0; x <= rng.x1; x++) {
            if (t.canceled) break outer;
            final wx = ((x % n) + n) % n;
            await t.gate();
            if (t.canceled) break outer;
            await drain();
            await sem.acquire();
            inflight.add(one(z, wx, y).whenComplete(sem.release));
          }
        }
      }
      await Future.wait(inflight);
    } catch (e) {
      r.error = '$e';
    } finally {
      t.disposeTimers();
      if (t.canceled) {
        r.status = OfflineStatus.canceled;
      } else if (r.failed > 0 && r.done == 0) {
        r.status = OfflineStatus.failed;
      } else {
        r.status = OfflineStatus.done;
      }
      r.updatedAt = DateTime.now();
      _task = null;
      await store.save();
      store.touch();
      notifyListeners();
    }
  }

  Future<void> deleteTiles(OfflineRegion r,
      {void Function(int done, int total)? onProgress}) async {
    if (!TileCache.available) return;
    final tb = r.tileSpaceBounds;
    final total = r.tileCount;
    var done = 0;
    final pending = <Future<void>>[];
    Future<void> flush() async {
      if (pending.length < kDeleteConcurrency * 2) return;
      final batch = pending.sublist(0, kDeleteConcurrency);
      pending.removeRange(0, kDeleteConcurrency);
      await Future.wait(batch);
    }

    final annRemove = annotationLayerOf(r.type) != null;
    for (var z = r.minZoom; z <= r.maxZoom; z++) {
      final n = 1 << z;
      final rng = tileRange(tb, z, r.tileProjection);
      for (var y = rng.y0; y <= rng.y1; y++) {
        for (var x = rng.x0; x <= rng.x1; x++) {
          final wx = ((x % n) + n) % n;
          pending.add(TileCache.remove(r.mapType, z, wx, y));
          if (annRemove) {
            pending.add(
                TileCache.remove(annotationSourceName(r.type), z, wx, y));
          }
          await flush();
          done++;
          if (done % 200 == 0) {
            onProgress?.call(done, total);
            await Future.delayed(Duration.zero);
          }
        }
      }
    }
    await Future.wait(pending);
    onProgress?.call(total, total);
    r.bytes = 0;
    r.done = 0;
    r.total = total;
    r.status = OfflineStatus.pending;
    r.updatedAt = DateTime.now();
  }
}
