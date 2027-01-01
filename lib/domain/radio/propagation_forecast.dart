import 'dart:math' as math;

import '../../model/hf_state.dart';

class PropagationSample {
  final double elevationDeg;
  final bool night;
  final bool grayline;
  final HfQuality dayQuality;
  final HfQuality nightQuality;
  final double reachability;
  final double distanceKm;
  final int hops;

  const PropagationSample({
    required this.elevationDeg,
    required this.night,
    required this.grayline,
    required this.dayQuality,
    required this.nightQuality,
    this.reachability = 0.0,
    this.distanceKm = 0.0,
    this.hops = 1,
  });

  HfQuality get quality => night ? nightQuality : dayQuality;
}

class PropagationForecast {
  const PropagationForecast({
    this.hf,
    this.bandName = defaultBand,
    this.freqMhz = defaultFreqMhz,
    this.originLat,
    this.originLng,
  });

  static const String defaultBand = '30m-20m';
  static const double defaultFreqMhz = 14.10;

  static const List<String> bandNames = [
    '80m-40m',
    '30m-20m',
    '17m-15m',
    '12m-10m',
  ];

  static const double graylineBoundaryDeg = 6;
  static const double _earthRadiusKm = 6371.0;
  static const double _f2HeightKm = 300.0;
  static const double _maxSingleHopKm = 3600.0;

  final HfNow? hf;
  final String bandName;
  final double freqMhz;
  final double? originLat;
  final double? originLng;

  HfBand? get band => hf?.band(bandName);

  bool get hasData => band != null;

  bool get hasOrigin => originLat != null && originLng != null;

  HfQuality get dayQuality => hfQualityOf(band?.day ?? '');

  HfQuality get nightQuality => hfQualityOf(band?.night ?? '');

  String get bandLabel => band?.label ?? bandName.replaceAll('-', '/');

  PropagationForecast withBand(String name, {double? freqMhz}) =>
      PropagationForecast(
        hf: hf,
        bandName: name,
        freqMhz: freqMhz ?? this.freqMhz,
        originLat: originLat,
        originLng: originLng,
      );

  PropagationForecast withHf(HfNow? value) => PropagationForecast(
        hf: value,
        bandName: bandName,
        freqMhz: freqMhz,
        originLat: originLat,
        originLng: originLng,
      );

  PropagationSample sample(double lat, double lng, DateTime utc) {
    final elevation = solarElevationDeg(lat, lng, utc);
    final night = elevation < 0;
    final grayline = elevation.abs() <= graylineBoundaryDeg;
    if (!hasOrigin) {
      final q = night ? nightQuality : dayQuality;
      return PropagationSample(
        elevationDeg: elevation,
        night: night,
        grayline: grayline,
        dayQuality: dayQuality,
        nightQuality: nightQuality,
        reachability: _qualityFallbackReachability(q),
      );
    }

    final oLat = originLat!;
    final oLng = originLng!;
    final distKm = greatCircleKm(oLat, oLng, lat, lng);
    final hops = math.max(1, (distKm / _maxSingleHopKm).ceil());
    final hopDistKm = distKm / hops;
    final reachability = _estimateIonosphericReachability(
      oLat: oLat,
      oLng: oLng,
      tLat: lat,
      tLng: lng,
      distKm: distKm,
      hops: hops,
      hopDistKm: hopDistKm,
      utc: utc,
      targetNight: night,
    );

    return PropagationSample(
      elevationDeg: elevation,
      night: night,
      grayline: grayline,
      dayQuality: dayQuality,
      nightQuality: nightQuality,
      reachability: reachability,
      distanceKm: distKm,
      hops: hops,
    );
  }

  double _estimateIonosphericReachability({
    required double oLat,
    required double oLng,
    required double tLat,
    required double tLng,
    required double distKm,
    required int hops,
    required double hopDistKm,
    required DateTime utc,
    required bool targetNight,
  }) {
    final groundWaveKm = freqMhz <= 8.0 ? 80.0 : 35.0;
    if (distKm <= groundWaveKm) {
      return (0.92 - 0.15 * (distKm / groundWaveKm)).clamp(0.0, 1.0);
    }

    final sfi = (hf?.sfiValue ?? -1) > 0 ? hf!.sfiValue.toDouble() : 120.0;
    final kp = (hf?.kValue ?? -1) >= 0 ? hf!.kValue.toDouble() : 2.0;
    final foF2Peak = (4.6 + 0.044 * (sfi - 65.0).clamp(0.0, 220.0)).toDouble();

    final controlFracs = hops == 1 ? const [0.5] : const [0.25, 0.75];
    final obliquity = _obliquityFactor(hopDistKm);

    var minMuf = double.infinity;
    var maxAbsorption = 0.0;
    var graylineBonus = 0.0;

    for (final frac in controlFracs) {
      final (cLat, cLng) = _interpolateGreatCircle(oLat, oLng, tLat, tLng, frac);
      final solDeg = solarElevationDeg(cLat, cLng, utc);
      final sinSol = math.sin(solDeg * math.pi / 180.0);

      final latRad = cLat.abs() * math.pi / 180.0;
      final latFactor = (1.08 - 0.22 * math.sin(latRad)).clamp(0.75, 1.08);
      final diurnal = sinSol > 0
          ? 0.70 + 0.30 * math.pow(sinSol, 0.45).toDouble()
          : (0.42 + 0.28 * math.exp(solDeg / 18.0)).clamp(0.36, 0.70);

      final stormHighLat = cLat.abs() > 52.0 ? 1.5 : 1.0;
      final stormPenalty =
          kp >= 4.0 ? ((kp - 3.0) * 0.11 * stormHighLat).clamp(0.0, 0.55) : 0.0;

      final localFoF2 = foF2Peak * diurnal * latFactor * (1.0 - stormPenalty);
      final cpMuf = localFoF2 * obliquity;
      if (cpMuf < minMuf) minMuf = cpMuf;

      final dLayer = sinSol > 0
          ? (math.pow(sinSol, 0.75).toDouble() * 44.0) /
              math.pow(freqMhz + 1.4, 2.0).toDouble()
          : 0.0;
      if (dLayer > maxAbsorption) maxAbsorption = dLayer;

      if (solDeg.abs() <= 10.0) {
        graylineBonus = math.max(graylineBonus, 0.10);
      }
    }

    final mufRatio = freqMhz / math.max(0.5, minMuf);
    final double mufScore;
    if (mufRatio <= 0.85) {
      mufScore = 1.0;
    } else if (mufRatio <= 1.15) {
      mufScore = 1.0 - (mufRatio - 0.85) / 0.30 * 0.65;
    } else {
      mufScore = (0.35 * math.exp(-(mufRatio - 1.15) * 4.5)).clamp(0.0, 0.35);
    }

    final hopLoss = 0.075 * (hops - 1);
    final totalAbsorption =
        (maxAbsorption * (0.65 + 0.35 * hops)).clamp(0.0, 0.92);
    var prob = (mufScore * (1.0 - totalAbsorption) - hopLoss + graylineBonus)
        .clamp(0.0, 1.0);

    if (hasData) {
      final q = targetNight ? nightQuality : dayQuality;
      final qAnchor = _qualityFallbackReachability(q);
      if (qAnchor > 0.0) {
        prob = (prob * 0.82 + qAnchor * 0.18).clamp(0.0, 1.0);
      }
    }

    return prob;
  }

  static double _obliquityFactor(double hopDistKm) {
    final halfAngle = (hopDistKm * 0.5) / _earthRadiusKm;
    final sinHalf = math.sin(halfAngle);
    final cosHalf = math.cos(halfAngle);
    final slant = math.sqrt(
      _f2HeightKm * _f2HeightKm +
          2.0 * _earthRadiusKm * (_earthRadiusKm + _f2HeightKm) * (1.0 - cosHalf),
    );
    final sinPhi = (_earthRadiusKm * sinHalf) / math.max(1.0, slant);
    final cosPhi = math.sqrt(math.max(0.085, 1.0 - sinPhi * sinPhi));
    return (1.0 / cosPhi).clamp(1.0, 3.35).toDouble();
  }

  static double _qualityFallbackReachability(HfQuality q) => switch (q) {
        HfQuality.good => 0.82,
        HfQuality.fair => 0.54,
        HfQuality.poor => 0.26,
        HfQuality.closed => 0.05,
        HfQuality.unknown => 0.0,
      };

  static double greatCircleKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const degToRad = math.pi / 180.0;
    final dLat = (lat2 - lat1) * degToRad;
    final dLng = (lng2 - lng1) * degToRad;
    final a = math.sin(dLat * 0.5) * math.sin(dLat * 0.5) +
        math.cos(lat1 * degToRad) *
            math.cos(lat2 * degToRad) *
            math.sin(dLng * 0.5) *
            math.sin(dLng * 0.5);
    final c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));
    return _earthRadiusKm * c;
  }

  static (double, double) _interpolateGreatCircle(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
    double frac,
  ) {
    const degToRad = math.pi / 180.0;
    const radToDeg = 180.0 / math.pi;
    final p1 = lat1 * degToRad;
    final l1 = lng1 * degToRad;
    final p2 = lat2 * degToRad;
    final l2 = lng2 * degToRad;

    final x1 = math.cos(p1) * math.cos(l1);
    final y1 = math.cos(p1) * math.sin(l1);
    final z1 = math.sin(p1);
    final x2 = math.cos(p2) * math.cos(l2);
    final y2 = math.cos(p2) * math.sin(l2);
    final z2 = math.sin(p2);

    final dot = (x1 * x2 + y1 * y2 + z1 * z2).clamp(-1.0, 1.0);
    final omega = math.acos(dot);
    if (omega < 1e-6) return (lat1, lng1);
    final sinOmega = math.sin(omega);
    final w1 = math.sin((1.0 - frac) * omega) / sinOmega;
    final w2 = math.sin(frac * omega) / sinOmega;
    final x = w1 * x1 + w2 * x2;
    final y = w1 * y1 + w2 * y2;
    final z = w1 * z1 + w2 * z2;
    final lat = math.atan2(z, math.sqrt(x * x + y * y)) * radToDeg;
    final lng = math.atan2(y, x) * radToDeg;
    return (lat, lng);
  }

  static double solarElevationDeg(double lat, double lng, DateTime at) {
    final t = at.toUtc();
    final n = _dayOfYear(t);
    final hours = t.hour + t.minute / 60 + t.second / 3600;
    final b = 2 * math.pi * (n - 81) / 364;
    final eotMin =
        9.87 * math.sin(2 * b) - 7.53 * math.cos(b) - 1.5 * math.sin(b);
    final decl =
        23.44 * math.pi / 180 * math.sin(2 * math.pi * (n - 81) / 365);
    final solarHour = hours + lng / 15 + eotMin / 60;
    final hourAngle = (solarHour - 12) * 15 * math.pi / 180;
    final latRad = lat * math.pi / 180;
    final sinElev = math.sin(latRad) * math.sin(decl) +
        math.cos(latRad) * math.cos(decl) * math.cos(hourAngle);
    return math.asin(sinElev.clamp(-1.0, 1.0)) * 180 / math.pi;
  }

  static int _dayOfYear(DateTime t) {
    final day = DateTime.utc(t.year, t.month, t.day);
    return day.difference(DateTime.utc(t.year)).inDays + 1;
  }
}
