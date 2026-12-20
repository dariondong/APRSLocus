import 'dart:convert';
import 'dart:math' as math;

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
