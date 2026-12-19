import '../utils/geo.dart';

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


String trackDayKey(DateTime t) {
  final m = t.month.toString().padLeft(2, '0');
  final d = t.day.toString().padLeft(2, '0');
  return '${t.year}-$m-$d';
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
