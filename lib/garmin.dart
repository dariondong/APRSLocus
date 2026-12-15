import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'data/platform/garmin_fetch_io.dart'
    if (dart.library.html) 'garmin_fetch_web.dart' as fetch;

double? bearingDeg(double lat1, double lng1, double lat2, double lng2) {
  const rad = 0.017453292519943295;
  final phi1 = lat1 * rad, phi2 = lat2 * rad;
  final dLambda = (lng2 - lng1) * rad;
  final y = math.sin(dLambda) * math.cos(phi2);
  final x = math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);
  if (x.abs() < 1e-12 && y.abs() < 1e-12) return null;
  return (math.atan2(y, x) / rad + 360) % 360;
}

bool get garminFetchSupported => fetch.supported;

class GarminPoint {
  final DateTime at;
  final double lat;
  final double lng;
  final double? altM;
  final double? speedMps;
  final int? hr;
  const GarminPoint({
    required this.at,
    required this.lat,
    required this.lng,
    this.altM,
    this.speedMps,
    this.hr,
  });
}

final RegExp _longRe = RegExp(
  r'https?://livetrack\.garmin\.(?:com|cn|com\.cn)'
  r'/session/[0-9a-fA-F-]{36}/token/[0-9A-Fa-f]+',
);

final RegExp _shortRe = RegExp(
  r'https?://gar\.mn/[A-Za-z0-9_-]+',
  caseSensitive: false,
);

final RegExp _bareShortRe = RegExp(
  r'(?<![\w./-])gar\.mn/[A-Za-z0-9_-]+',
  caseSensitive: false,
);

final RegExp _bareGarminRe = RegExp(
  r"(?<![\w./-])(?:[\w-]+\.)*garmin\.(?:com\.cn|com|cn)/[^\s<>'\x22]+",
  caseSensitive: false,
);

String maskLiveTrackUrl(String url) => url.replaceAllMapped(
      RegExp(r'(token/)([0-9A-Fa-f]+)'),
      (m) => '${m[1]}${m[2]!.substring(0, m[2]!.length < 8 ? m[2]!.length : 8)}…',
    );

String? extractLiveTrackUrl(String raw) {
  final text = raw.trim();
  final long = _longRe.firstMatch(text);
  if (long != null) return long.group(0);
  final short = _shortRe.firstMatch(text);
  if (short != null) return short.group(0);
  final bare = _bareShortRe.firstMatch(text);
  if (bare != null) return 'https://${bare.group(0)}';
  final anyGarmin =
      RegExp(r"https?://[\w.-]*\bgarmin\.(?:com|cn|com\.cn)/[^\s<>'\x22]+")
          .firstMatch(text);
  if (anyGarmin != null) return anyGarmin.group(0);
  final bareGarmin = _bareGarminRe.firstMatch(text);
  if (bareGarmin != null) return 'https://${bareGarmin.group(0)}';
  return null;
}

final RegExp _fragRe = RegExp(
  r'<script>self\.__next_f\.push\((.*?)\)</script>',
  dotAll: true,
);

List<GarminPoint> parseTrackPoints(String document) {
  for (final m in _fragRe.allMatches(document)) {
    final encoded = m.group(1);
    if (encoded == null) continue;
    dynamic fragment;
    try {
      fragment = jsonDecode(encoded);
    } catch (_) {
      continue;
    }
    if (fragment is! List || fragment.length < 2) continue;
    final text = fragment[1];
    if (text is! String) continue;
    final i = text.indexOf('"trackPoints":');
    if (i < 0) continue;
    final out = _pointsOf(
      _decodeFirstJsonValue(text.substring(i + '"trackPoints":'.length)),
    );
    if (out.isNotEmpty) return out;
  }
  final i = document.indexOf('"trackPoints":');
  if (i >= 0) {
    final out = _pointsOf(
      _decodeFirstJsonValue(document.substring(i + '"trackPoints":'.length)),
    );
    if (out.isNotEmpty) return out;
  }
  return const [];
}

List<GarminPoint> _pointsOf(dynamic arr) {
  if (arr is! List) return const [];
  final out = <GarminPoint>[];
  for (final e in arr) {
    if (e is! Map) continue;
    final p = _pointOf(e);
    if (p != null) out.add(p);
  }
  return out;
}

dynamic _decodeFirstJsonValue(String s) {
  final start = s.indexOf('[');
  if (start < 0) return null;
  var depth = 0;
  var inStr = false;
  var esc = false;
  for (var i = start; i < s.length; i++) {
    final c = s[i];
    if (inStr) {
      if (esc) {
        esc = false;
      } else if (c == r'\') {
        esc = true;
      } else if (c == '"') {
        inStr = false;
      }
      continue;
    }
    if (c == '"') {
      inStr = true;
    } else if (c == '[' || c == '{') {
      depth++;
    } else if (c == ']' || c == '}') {
      depth--;
      if (depth == 0) {
        try {
          return jsonDecode(s.substring(start, i + 1));
        } catch (_) {
          return null;
        }
      }
    }
  }
  return null;
}

double? _num(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _intOrNull(dynamic v) {
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v);
  return null;
}

GarminPoint? _pointOf(Map e) {
  final pos = e['position'];
  if (pos is! Map) return null;
  final lat = _num(pos['lat']);
  final lng = _num(pos['lon']);
  if (lat == null || lng == null) return null;
  final at = DateTime.tryParse('${e['dateTime']}');
  if (at == null) return null;
  return GarminPoint(
    at: at.toUtc(),
    lat: lat,
    lng: lng,
    altM: _num(e['altitude']),
    speedMps: _num(e['speedMetersPerSec'] ?? e['speed']),
    hr: _intOrNull(e['heartRateBeatsPerMin']),
  );
}

class GarminTrackService {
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

  Timer? _timer;
  final Map<String, DateTime> _seen = {};
  DateTime? _lastForwardAt;

  int _epoch = 0;
  int? _activeFetchEpoch;

  void _changed() => onChanged?.call();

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
