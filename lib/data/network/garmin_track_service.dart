import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../model/garmin.dart';
import '../platform/garmin_fetch_io.dart'
    if (dart.library.html) '../platform/garmin_fetch_web.dart' as fetch;

bool get garminFetchSupported => fetch.supported;


class GarminTrackService with ChangeNotifier {
  GarminTrackService._();
  static final GarminTrackService instance = GarminTrackService._();

  static const int kMaxAgeSec = 120;
  static const int kBacklogResyncSec = 60;
  static const int kMinForwardGapSec = 10;

  String url = '';
  bool on = false;
  int pollSec = 5;

  DateTime? lastFetchAt;
  DateTime? lastPointAt;
  int forwarded = 0;
  int failedPolls = 0;
  String lastError = '';
  GarminPoint? latest;

  void Function(GarminPoint p)? onPoint;
  void Function()? onChanged;

  final StreamController<GarminPoint> _pointsController =
      StreamController<GarminPoint>.broadcast();

  Stream<GarminPoint> get points => _pointsController.stream;

  Timer? _timer;
  final Map<String, DateTime> _seen = {};
  DateTime? _lastForwardAt;

  int _epoch = 0;
  int? _activeFetchEpoch;

  void _changed() {
    onChanged?.call();
    notifyListeners();
  }

  bool get fresh {
    final at = lastPointAt ?? lastFetchAt;
    if (at == null) return false;
    return DateTime.now().difference(at).inSeconds <= kMaxAgeSec;
  }

  Future<bool> start(String raw, {bool persist = true}) async {
    final u = extractLiveTrackUrl(raw);
    if (u == null) {
      lastError = 'badurl';
      _changed();
      return false;
    }
    _epoch++;
    url = u;
    on = true;
    lastError = '';
    failedPolls = 0;
    _seen.clear();
    _lastForwardAt = null;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: pollSec), (_) => _tick());
    _changed();
    await _tick();
    return true;
  }

  void stop() {
    _epoch++;
    _timer?.cancel();
    _timer = null;
    _activeFetchEpoch = null;
    on = false;
    _changed();
  }

  // 单例服务可被重置后再次 start，不能永久销毁 ChangeNotifier。
  @override
  // ignore: must_call_super
  void dispose() {
    _epoch++;
    _timer?.cancel();
    _timer = null;
    _activeFetchEpoch = null;
    on = false;
    onPoint = null;
    onChanged = null;
    _seen.clear();
    _lastForwardAt = null;
    url = '';
    lastFetchAt = null;
    lastPointAt = null;
    latest = null;
    forwarded = 0;
    failedPolls = 0;
    lastError = '';
  }

  void setPollSec(int s) {
    final v = s.clamp(2, 60);
    if (v == pollSec) return;
    pollSec = v;
    if (on) {
      _timer?.cancel();
      _timer = Timer.periodic(Duration(seconds: pollSec), (_) => _tick());
    }
    _changed();
  }

  Future<void> _tick() async {
    if (!on || url.isEmpty || _activeFetchEpoch == _epoch) return;
    final epoch = _epoch;
    final targetUrl = url;
    _activeFetchEpoch = epoch;
    try {
      final doc = await fetch.httpGetText(targetUrl);
      if (!on || epoch != _epoch || url != targetUrl) return;
      final points = parseTrackPoints(doc);
      lastFetchAt = DateTime.now();
      failedPolls = 0;
      if (points.isEmpty) {
        _changed();
        return;
      }
      points.sort((a, b) => a.at.compareTo(b.at));
      _pruneSeen();
      final now = DateTime.now().toUtc();
      final fresh = points
          .where((p) =>
              !_seen.containsKey(p.at.toIso8601String()) &&
              now.difference(p.at).inSeconds <= kMaxAgeSec)
          .toList();
      if (fresh.isEmpty) {
        _changed();
        return;
      }
      var target = fresh.last;
      if (now.difference(fresh.first.at).inSeconds > kBacklogResyncSec) {
        target = fresh.last;
      }
      final last = _lastForwardAt;
      if (last != null &&
          now.difference(last).inSeconds < kMinForwardGapSec) {
        _changed();
        return;
      }
      for (final p in fresh) {
        _seen[p.at.toIso8601String()] = p.at;
      }
      _lastForwardAt = DateTime.now();
      lastPointAt = DateTime.now();
      latest = target;
      forwarded++;
      onPoint?.call(target);
      _pointsController.add(target);
      _changed();
    } catch (e) {
      if (!on || epoch != _epoch) return;
      failedPolls++;
      lastFetchAt = DateTime.now();
      lastError = '$e';
      _changed();
    } finally {
      if (_activeFetchEpoch == epoch) _activeFetchEpoch = null;
    }
  }

  void _pruneSeen() {
    if (_seen.length < 300) return;
    final keys = _seen.keys.toList()..sort();
    for (final k in keys.take(_seen.length - 200)) {
      _seen.remove(k);
    }
  }
}
