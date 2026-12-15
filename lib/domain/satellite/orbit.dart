import 'dart:math' as math;

import '../../model/satellite.dart';

const double _mu = 398600.4418;
const double _earthR = 6378.137;
const double _flat = 1 / 298.257223563;
const double _deg = 180 / math.pi;

double _gmstDeg(DateTime utc) {
  final jd = _julian(utc);
  final d = jd - 2451545.0;
  final t = d / 36525.0;
  var th = 280.46061837 +
      360.98564736629 * d +
      0.000387933 * t * t -
      t * t * t / 38710000.0;
  th %= 360.0;
  if (th < 0) th += 360.0;
  return th;
}

double _julian(DateTime utc) {
  final u = utc.toUtc();
  final y = u.year;
  final m = u.month;
  final d = u.day +
      (u.hour + u.minute / 60.0 + (u.second + u.millisecond / 1000.0) / 3600.0) /
          24.0;
  var yy = y;
  var mm = m;
  if (mm <= 2) {
    yy -= 1;
    mm += 12;
  }
  final a = (yy / 100).floor();
  final b = 2 - a + (a / 4).floor();
  return (365.25 * (yy + 4716)).floor() +
      (30.6001 * (mm + 1)).floor() +
      d +
      b -
      1524.5;
}

List<double> _ecef(Tle t, DateTime at) {
  final dt = at.toUtc().difference(t.epoch).inMicroseconds / 1000000.0;
  final n = t.meanMotion * 2 * math.pi / 86400.0;
  final a = math.pow(_mu / (n * n), 1 / 3).toDouble();
  final m = t.meanAnomalyDeg / _deg + n * dt;
  final e = t.eccentricity;
  var ecc = m;
  for (var i = 0; i < 8; i++) {
    final f = ecc - e * math.sin(ecc) - m;
    final fp = 1 - e * math.cos(ecc);
    final step = f / fp;
    ecc -= step;
    if (step.abs() < 1e-12) break;
  }
  final r = a * (1 - e * math.cos(ecc));
  final nu = 2 *
      math.atan2(
        math.sqrt(1 + e) * math.sin(ecc / 2),
        math.sqrt(1 - e) * math.cos(ecc / 2),
      );
  final u = t.argPerigeeDeg / _deg + nu;
  final i = t.inclinationDeg / _deg;
  final om = t.raanDeg / _deg;
  final xp = r * math.cos(u);
  final yp = r * math.sin(u);
  final x = xp * math.cos(om) - yp * math.cos(i) * math.sin(om);
  final y = xp * math.sin(om) + yp * math.cos(i) * math.cos(om);
  final z = yp * math.sin(i);
  final th = _gmstDeg(at) / _deg;
  return [
    x * math.cos(th) + y * math.sin(th),
    -x * math.sin(th) + y * math.cos(th),
    z,
  ];
}

SatSubPoint subPoint(Tle t, DateTime at) {
  final p = _ecef(t, at);
  final rxy = math.sqrt(p[0] * p[0] + p[1] * p[1]);
  final lat = math.atan2(p[2], rxy) * _deg;
  final lng = math.atan2(p[1], p[0]) * _deg;
  final r = math.sqrt(p[0] * p[0] + p[1] * p[1] + p[2] * p[2]);
  return SatSubPoint(lat, lng, r - _earthR);
}

List<double> _observer(double latDeg, double lngDeg) {
  final lat = latDeg / _deg;
  final lng = lngDeg / _deg;
  final e2 = _flat * (2 - _flat);
  final n = _earthR / math.sqrt(1 - e2 * math.sin(lat) * math.sin(lat));
  return [
    n * math.cos(lat) * math.cos(lng),
    n * math.cos(lat) * math.sin(lng),
    n * (1 - e2) * math.sin(lat),
  ];
}

double elevationDeg(Tle t, double obsLat, double obsLng, DateTime at) {
  final p = _ecef(t, at);
  final o = _observer(obsLat, obsLng);
  final dx = p[0] - o[0];
  final dy = p[1] - o[1];
  final dz = p[2] - o[2];
  final lat = obsLat / _deg;
  final lng = obsLng / _deg;
  final sinLat = math.sin(lat);
  final cosLat = math.cos(lat);
  final sinLng = math.sin(lng);
  final cosLng = math.cos(lng);
  final east = -sinLng * dx + cosLng * dy;
  final north = -sinLat * cosLng * dx -
      sinLat * sinLng * dy +
      cosLat * dz;
  final up = cosLat * cosLng * dx + cosLat * sinLng * dy + sinLat * dz;
  final range = math.sqrt(east * east + north * north + up * up);
  if (range == 0) return 90;
  return math.asin(up / range) * _deg;
}


SatLook lookAt(Tle t, double obsLat, double obsLng, DateTime at) {
  final p = _ecef(t, at);
  final o = _observer(obsLat, obsLng);
  final dx = p[0] - o[0];
  final dy = p[1] - o[1];
  final dz = p[2] - o[2];
  final lat = obsLat / _deg;
  final lng = obsLng / _deg;
  final sinLat = math.sin(lat);
  final cosLat = math.cos(lat);
  final sinLng = math.sin(lng);
  final cosLng = math.cos(lng);
  final east = -sinLng * dx + cosLng * dy;
  final north = -sinLat * cosLng * dx - sinLat * sinLng * dy + cosLat * dz;
  final up = cosLat * cosLng * dx + cosLat * sinLng * dy + sinLat * dz;
  final range = math.sqrt(east * east + north * north + up * up);
  final el = range == 0 ? 90.0 : math.asin(up / range) * _deg;
  var az = math.atan2(east, north) * _deg;
  if (az < 0) az += 360;

  final dt = const Duration(milliseconds: 500);
  double rangeAt(DateTime x) {
    final q = _ecef(t, x);
    final ex = q[0] - o[0];
    final ey = q[1] - o[1];
    final ez = q[2] - o[2];
    return math.sqrt(ex * ex + ey * ey + ez * ez);
  }

  final rr = rangeAt(at.add(dt)) - rangeAt(at.subtract(dt));
  return SatLook(
    azimuthDeg: az,
    elevationDeg: el,
    rangeKm: range,
    rangeRateKmS: rr,
  );
}


List<SkyPoint> passTrack(
  Tle t,
  double obsLat,
  double obsLng,
  SatPass pass, {
  int stepSec = 20,
}) {
  final out = <SkyPoint>[];
  final step = Duration(seconds: stepSec.clamp(5, 120));
  var at = pass.aos;
  while (!at.isAfter(pass.los) && out.length < 120) {
    final l = lookAt(t, obsLat, obsLng, at);
    out.add(SkyPoint(
      at: at,
      azimuthDeg: l.azimuthDeg,
      elevationDeg: l.elevationDeg,
    ));
    at = at.add(step);
  }
  final end = lookAt(t, obsLat, obsLng, pass.los);
  out.add(SkyPoint(
    at: pass.los,
    azimuthDeg: end.azimuthDeg,
    elevationDeg: end.elevationDeg,
  ));
  return out;
}

double dopplerHz(double freqMhz, double rangeRateKmS) =>
    -freqMhz * 1e6 * rangeRateKmS * 1000 / 299792458.0;

SatPass? nextPass(
  Tle t,
  double obsLat,
  double obsLng, {
  DateTime? from,
  Duration within = const Duration(hours: 24),
  double minElevationDeg = 0,
}) {
  final start = (from ?? DateTime.now()).toUtc();
  final end = start.add(within);
  const step = Duration(seconds: 30);
  double elAt(DateTime x) => elevationDeg(t, obsLat, obsLng, x);

  DateTime? aos;
  var prev = start;
  var prevEl = elAt(start);
  if (prevEl >= minElevationDeg) {
    aos = start;
  }
  var cur = start;
  while (aos == null && cur.isBefore(end)) {
    cur = cur.add(step);
    final e = elAt(cur);
    if (prevEl < minElevationDeg && e >= minElevationDeg) {
      aos = _bisect(t, obsLat, obsLng, prev, cur, minElevationDeg);
      break;
    }
    prev = cur;
    prevEl = e;
  }
  if (aos == null) return null;

  var los = end;
  var p = aos;
  var pEl = elAt(aos);
  var found = false;
  while (p.isBefore(end)) {
    final q = p.add(step);
    final qEl = elAt(q);
    if (qEl < minElevationDeg) {
      los = _bisect(t, obsLat, obsLng, p, q, minElevationDeg);
      found = true;
      break;
    }
    p = q;
    pEl = qEl;
  }
  if (!found && pEl < minElevationDeg) los = p;

  var best = aos;
  var bestEl = elAt(aos);
  var s = aos;
  while (s.isBefore(los)) {
    s = s.add(const Duration(seconds: 10));
    if (s.isAfter(los)) break;
    final e = elAt(s);
    if (e > bestEl) {
      bestEl = e;
      best = s;
    }
  }
  var tca = best;
  var lo = best.subtract(const Duration(seconds: 10));
  var hi = best.add(const Duration(seconds: 10));
  if (lo.isBefore(aos)) lo = aos;
  if (hi.isAfter(los)) hi = los;
  for (var i = 0; i < 6; i++) {
    final m1 = lo.add(Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 3));
    final m2 = hi.subtract(Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 3));
    if (elAt(m1) < elAt(m2)) {
      lo = m1;
      tca = m2;
    } else {
      hi = m2;
      tca = m1;
    }
  }
  bestEl = elAt(tca);
  return SatPass(aos: aos, tca: tca, los: los, maxElevation: bestEl);
}

List<SatPass> passesWithin(
  Tle t,
  double obsLat,
  double obsLng, {
  DateTime? from,
  Duration within = const Duration(days: 3),
  double minElevationDeg = 0,
  int maxPasses = 24,
}) {
  final out = <SatPass>[];
  var cursor = (from ?? DateTime.now()).toUtc();
  final end = cursor.add(within);
  while (out.length < maxPasses) {
    final p = nextPass(
      t,
      obsLat,
      obsLng,
      from: cursor,
      within: end.difference(cursor),
      minElevationDeg: minElevationDeg,
    );
    if (p == null) break;
    out.add(p);
    final next = p.los.add(const Duration(seconds: 1));
    cursor = next.isAfter(cursor) ? next : cursor.add(const Duration(seconds: 1));
    if (!cursor.isBefore(end)) break;
  }
  return out;
}

DateTime _bisect(
  Tle t,
  double lat,
  double lng,
  DateTime a,
  DateTime b,
  double minEl,
) {
  var lo = a;
  var hi = b;
  if (elevationDeg(t, lat, lng, lo) >= minEl) {
    final tmp = lo;
    lo = hi;
    hi = tmp;
  }
  for (var i = 0; i < 12; i++) {
    final mid = lo.add(Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 2));
    if (elevationDeg(t, lat, lng, mid) >= minEl) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  return hi;
}
