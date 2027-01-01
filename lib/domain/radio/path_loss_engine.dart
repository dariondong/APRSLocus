import 'dart:math' as math;
import 'dart:typed_data';

import 'path_loss_grid.dart';

class PressureLevelSample {
  PressureLevelSample({
    required this.pressureHpa,
    required this.geopotentialHeightM,
    required this.temperatureC,
    required this.relativeHumidityPct,
  }) {
    if (!pressureHpa.isFinite || pressureHpa <= 0) {
      throw RangeError.value(pressureHpa, 'pressureHpa');
    }
    if (!geopotentialHeightM.isFinite) {
      throw RangeError.value(geopotentialHeightM, 'geopotentialHeightM');
    }
    if (!temperatureC.isFinite) {
      throw RangeError.value(temperatureC, 'temperatureC');
    }
    if (!relativeHumidityPct.isFinite ||
        relativeHumidityPct < 0.0 ||
        relativeHumidityPct > 100.0) {
      throw RangeError.value(relativeHumidityPct, 'relativeHumidityPct');
    }
  }

  final double pressureHpa;
  final double geopotentialHeightM;
  final double temperatureC;
  final double relativeHumidityPct;
}

class PathLossEngine {
  static const double earthRadiusKm = 6371.0;

  static double radioRefractivityN({
    required double pressureHpa,
    required double temperatureC,
    required double relativeHumidityPct,
  }) {
    final tK = temperatureC + 273.15;
    final esHpa =
        6.112 * math.exp((17.67 * temperatureC) / (temperatureC + 243.5));
    final eHpa = (relativeHumidityPct / 100.0) * esHpa;
    return 77.6 * (pressureHpa / tK) + 3.73e5 * (eHpa / (tK * tK));
  }

  static AtmosphereProfile computeAtmosphereProfile({
    required DateTime validTimeUtc,
    required double groundElevationM,
    required double surfacePressureHpa,
    required double surfaceTempC,
    required double surfaceRhPct,
    required List<PressureLevelSample> upperLevels,
  }) {
    final n0 = radioRefractivityN(
      pressureHpa: surfacePressureHpa,
      temperatureC: surfaceTempC,
      relativeHumidityPct: surfaceRhPct,
    );
    final validUpper = <PressureLevelSample>[
      for (final level in upperLevels)
        if (level.pressureHpa < surfacePressureHpa - 5.0 &&
            level.geopotentialHeightM > groundElevationM + 50.0)
          level,
    ]..sort((a, b) => a.geopotentialHeightM.compareTo(b.geopotentialHeightM));

    if (validUpper.isEmpty) {
      return AtmosphereProfile(
        validTimeUtc: validTimeUtc.toUtc(),
        surfaceRefractivityN0: n0,
        refractivityGradientDn: 39.25,
        hasInversion: false,
        isStandardFallback: true,
      );
    }

    var hasInversion = false;
    var prevTemp = surfaceTempC;
    PressureLevelSample? target1km;
    for (final level in validUpper) {
      final aglM = level.geopotentialHeightM - groundElevationM;
      if (aglM <= 2000.0 && level.temperatureC > prevTemp + 0.5) {
        hasInversion = true;
      }
      prevTemp = level.temperatureC;
      if (target1km == null && aglM >= 600.0) {
        target1km = level;
      }
    }
    target1km ??= validUpper.last;

    final nUpper = radioRefractivityN(
      pressureHpa: target1km.pressureHpa,
      temperatureC: target1km.temperatureC,
      relativeHumidityPct: target1km.relativeHumidityPct,
    );
    final dhKm = (target1km.geopotentialHeightM - groundElevationM) / 1000.0;
    final dn = ((n0 - nUpper) / dhKm).clamp(-50.0, 250.0).toDouble();

    return AtmosphereProfile(
      validTimeUtc: validTimeUtc.toUtc(),
      surfaceRefractivityN0: n0,
      refractivityGradientDn: dn,
      hasInversion: hasInversion,
      isStandardFallback: false,
    );
  }

  static double knifeEdgeLossDb(double v) {
    if (v <= -0.78) return 0.0;
    final term = math.sqrt((v - 0.1) * (v - 0.1) + 1.0) + v - 0.1;
    return 6.9 + 20.0 * (math.log(term) / math.ln10);
  }

  static double computePathLossDb({
    required double freqMhz,
    required double distanceKm,
    required double txHeightM,
    required double rxHeightM,
    required Float32List profileElevM,
    required AtmosphereProfile atmosphere,
    required double timePercent,
    required double locationPercent,
  }) {
    if (distanceKm <= 0.05) {
      return 32.45 +
          20.0 * (math.log(freqMhz) / math.ln10) +
          20.0 * (math.log(0.05) / math.ln10);
    }
    final nPts = profileElevM.length;
    if (nPts < 2) {
      throw ArgumentError('profileElevM requires at least 2 samples');
    }

    final fGhz = freqMhz / 1000.0;
    final lambdaM = 0.299792458 / fGhz;
    final aeKm = earthRadiusKm * atmosphere.kFactor;
    final dTotalM = distanceKm * 1000.0;

    final hTxAbs = profileElevM[0] + txHeightM;
    final hRxAbs = profileElevM[nPts - 1] + rxHeightM;

    final lbfs = 92.44 +
        20.0 * (math.log(fGhz) / math.ln10) +
        20.0 * (math.log(distanceKm) / math.ln10);

    final lDiffActual = _bullingtonLossDb(
      profileElevM: profileElevM,
      hTxAbs: hTxAbs,
      hRxAbs: hRxAbs,
      distanceKm: distanceKm,
      aeKm: aeKm,
      lambdaM: lambdaM,
    );

    final smoothProfile = Float32List(nPts);
    final h0 = profileElevM[0];
    final h1 = profileElevM[nPts - 1];
    for (var i = 0; i < nPts; i++) {
      final frac = i / (nPts - 1);
      smoothProfile[i] = h0 + (h1 - h0) * frac;
    }
    final lDiffSmooth = _bullingtonLossDb(
      profileElevM: smoothProfile,
      hTxAbs: hTxAbs,
      hRxAbs: hRxAbs,
      distanceKm: distanceKm,
      aeKm: aeKm,
      lambdaM: lambdaM,
    );
    final lSph = _sphericalEarthLossDb(
      distanceKm: distanceKm,
      hTxM: txHeightM,
      hRxM: rxHeightM,
      aeKm: aeKm,
      freqMhz: freqMhz,
    );
    final lDiff = math.max(0.0, lDiffActual + math.max(0.0, lSph - lDiffSmooth));

    final lLosDiff = lbfs + lDiff;

    final thetaRad = _horizonAngleSumRad(
      profileElevM: profileElevM,
      hTxAbs: hTxAbs,
      hRxAbs: hRxAbs,
      distanceKm: distanceKm,
      aeKm: aeKm,
    );
    final lTropo = _troposcatterLossDb(
      freqMhz: freqMhz,
      distanceKm: distanceKm,
      thetaRad: thetaRad,
      n0: atmosphere.surfaceRefractivityN0,
      timePercent: timePercent,
    );

    final lAnomalous = _anomalousLossDb(
      freqMhz: freqMhz,
      distanceKm: distanceKm,
      dn: atmosphere.refractivityGradientDn,
      timePercent: timePercent,
      hasInversion: atmosphere.hasInversion,
    );

    final combined = _combineLossesDb(lLosDiff, lTropo, lAnomalous);

    final sigmaL = 0.024 * freqMhz > 5.5 ? 5.5 : (3.5 + 0.005 * freqMhz);
    final locMargin = -sigmaL * _invNormCdf(locationPercent / 100.0);
    final total = combined + locMargin;
    if (dTotalM > 0 && total < lbfs) return lbfs;
    return total;
  }

  static double _bullingtonLossDb({
    required Float32List profileElevM,
    required double hTxAbs,
    required double hRxAbs,
    required double distanceKm,
    required double aeKm,
    required double lambdaM,
  }) {
    final nPts = profileElevM.length;
    if (nPts <= 2) return 0.0;
    final ce = 1.0 / (2.0 * aeKm);

    var sTim = double.negativeInfinity;
    var sRim = double.negativeInfinity;
    for (var i = 1; i < nPts - 1; i++) {
      final diKm = distanceKm * (i / (nPts - 1));
      final drKm = distanceKm - diKm;
      final bulgeM = (diKm * drKm * ce) * 1000.0;
      final hi = profileElevM[i] + bulgeM;
      final st = (hi - hTxAbs) / diKm;
      if (st > sTim) sTim = st;
      final sr = (hi - hRxAbs) / drKm;
      if (sr > sRim) sRim = sr;
    }

    final sTr = (hRxAbs - hTxAbs) / distanceKm;
    if (sTim < sTr) {
      var vMax = double.negativeInfinity;
      for (var i = 1; i < nPts - 1; i++) {
        final diKm = distanceKm * (i / (nPts - 1));
        final drKm = distanceKm - diKm;
        final bulgeM = (diKm * drKm * ce) * 1000.0;
        final hLos = hTxAbs + sTr * diKm;
        final hDiff = profileElevM[i] + bulgeM - hLos;
        final v = hDiff *
            math.sqrt(
              (2.0 * distanceKm * 1000.0) /
                  (lambdaM * diKm * 1000.0 * drKm * 1000.0),
            );
        if (v > vMax) vMax = v;
      }
      return knifeEdgeLossDb(vMax);
    }

    final denom = sTim + sRim;
    if (denom <= 1e-9) return 0.0;
    final dbKm = ((hRxAbs - hTxAbs + sRim * distanceKm) / denom)
        .clamp(0.01 * distanceKm, 0.99 * distanceKm)
        .toDouble();
    final hb = hTxAbs + sTim * dbKm;
    final hLosAtB = hTxAbs + sTr * dbKm;
    final drbKm = distanceKm - dbKm;
    final vB = (hb - hLosAtB) *
        math.sqrt(
          (2.0 * distanceKm * 1000.0) /
              (lambdaM * dbKm * 1000.0 * drbKm * 1000.0),
        );
    return knifeEdgeLossDb(vB);
  }

  static double _sphericalEarthLossDb({
    required double distanceKm,
    required double hTxM,
    required double hRxM,
    required double aeKm,
    required double freqMhz,
  }) {
    final dLosKm = math.sqrt(2.0 * aeKm * hTxM / 1000.0) +
        math.sqrt(2.0 * aeKm * hRxM / 1000.0);
    if (distanceKm <= dLosKm) return 0.0;
    final dBeyondKm = distanceKm - dLosKm;
    final beta = 0.00005 *
        math.pow(freqMhz, 1.0 / 3.0) *
        math.pow(aeKm / 8500.0, -2.0 / 3.0);
    return (beta * dBeyondKm * 1000.0).clamp(0.0, 90.0).toDouble();
  }

  static double _horizonAngleSumRad({
    required Float32List profileElevM,
    required double hTxAbs,
    required double hRxAbs,
    required double distanceKm,
    required double aeKm,
  }) {
    final nPts = profileElevM.length;
    var thetaT = (hRxAbs - hTxAbs) / (distanceKm * 1000.0) -
        distanceKm / (2.0 * aeKm);
    var thetaR = (hTxAbs - hRxAbs) / (distanceKm * 1000.0) -
        distanceKm / (2.0 * aeKm);
    for (var i = 1; i < nPts - 1; i++) {
      final diKm = distanceKm * (i / (nPts - 1));
      final drKm = distanceKm - diKm;
      final t1 = (profileElevM[i] - hTxAbs) / (diKm * 1000.0) -
          diKm / (2.0 * aeKm);
      if (t1 > thetaT) thetaT = t1;
      final t2 = (profileElevM[i] - hRxAbs) / (drKm * 1000.0) -
          drKm / (2.0 * aeKm);
      if (t2 > thetaR) thetaR = t2;
    }
    return math.max(0.0001, distanceKm / aeKm + thetaT + thetaR);
  }

  static double _troposcatterLossDb({
    required double freqMhz,
    required double distanceKm,
    required double thetaRad,
    required double n0,
    required double timePercent,
  }) {
    final thetaMrad = math.max(1.0, thetaRad * 1000.0);
    final lf = 25.0 * (math.log(freqMhz) / math.ln10) -
        2.5 * math.pow((math.log(freqMhz / 2.0) / math.ln10), 2.0);
    final y90 = -2.2 -
        (8.1 - 0.00023 * math.min(freqMhz, 4000.0)) *
            math.exp(-0.137 * (distanceKm / 100.0));
    final timeAdj = y90.abs() * (_invNormCdf(timePercent / 100.0) / 1.28155);
    return 190.1 +
        lf +
        20.0 * (math.log(distanceKm) / math.ln10) +
        0.573 * thetaMrad -
        0.15 * n0 +
        timeAdj;
  }

  static double _anomalousLossDb({
    required double freqMhz,
    required double distanceKm,
    required double dn,
    required double timePercent,
    required bool hasInversion,
  }) {
    if (dn < 75.0 && !hasInversion) return 999.0;
    final excess = math.max(0.0, dn - 65.0) + (hasInversion ? 25.0 : 0.0);
    final fGhz = freqMhz / 1000.0;
    final coupling = 102.45 +
        20.0 * (math.log(fGhz) / math.ln10) +
        20.0 * (math.log(distanceKm) / math.ln10);
    final ductAttenPerKm =
        (0.03 + 0.08 * math.pow(fGhz, 0.33)) * (120.0 / (excess + 30.0));
    final timePenalty = 12.0 * (math.log(timePercent) / math.ln10);
    return coupling + ductAttenPerKm * distanceKm + math.max(0.0, timePenalty);
  }

  static double _combineLossesDb(double a, double b, double c) {
    final m = math.min(a, math.min(b, c));
    final p = math.pow(10.0, -(a - m) / 10.0).toDouble() +
        math.pow(10.0, -(b - m) / 10.0).toDouble() +
        math.pow(10.0, -(c - m) / 10.0).toDouble();
    return m - 10.0 * (math.log(p) / math.ln10);
  }

  static double _invNormCdf(double p) {
    final q = p.clamp(0.001, 0.999).toDouble();
    if (q == 0.5) return 0.0;
    final sign = q < 0.5 ? -1.0 : 1.0;
    final r = q < 0.5 ? q : 1.0 - q;
    final t = math.sqrt(-2.0 * math.log(r));
    const c0 = 2.515517;
    const c1 = 0.802853;
    const c2 = 0.010328;
    const d1 = 1.432788;
    const d2 = 0.189269;
    const d3 = 0.001308;
    final x = t - (c0 + c1 * t + c2 * t * t) /
        (1.0 + d1 * t + d2 * t * t + d3 * t * t * t);
    return sign * x;
  }

  static GeoBounds boundsForRadius(double lat, double lng, double radiusKm) {
    final dLat = radiusKm / 111.32;
    final cosLat = math.max(0.15, math.cos(lat * math.pi / 180.0));
    final dLng = radiusKm / (111.32 * cosLat);
    return GeoBounds(
      south: (lat - dLat).clamp(-85.0, 85.0).toDouble(),
      north: (lat + dLat).clamp(-85.0, 85.0).toDouble(),
      west: (lng - dLng).clamp(-179.9, 179.9).toDouble(),
      east: (lng + dLng).clamp(-179.9, 179.9).toDouble(),
    );
  }

  static PathLossGrid computePathLossGrid({
    required double originLat,
    required double originLng,
    required double freqMhz,
    required double txHeightM,
    required double rxHeightM,
    required double radiusKm,
    required DemElevationGrid dem,
    required AtmosphereProfile atmosphere,
    required double timePercent,
    required double locationPercent,
    int gridSize = 180,
    int azimuthCount = 180,
    int radialSteps = 90,
  }) {
    final bounds = boundsForRadius(originLat, originLng, radiusKm);
    final radialLoss = Float32List(azimuthCount * radialSteps);
    final profileBuf = Float32List(radialSteps + 1);
    final cosOriginLat = math.max(0.15, math.cos(originLat * math.pi / 180.0));
    final originElev = dem.sample(originLat, originLng);

    for (var az = 0; az < azimuthCount; az++) {
      final bearing = (az * 2.0 * math.pi) / azimuthCount;
      final sinB = math.sin(bearing);
      final cosB = math.cos(bearing);
      profileBuf[0] = originElev;

      for (var step = 1; step <= radialSteps; step++) {
        final distKm = (radiusKm * step) / radialSteps;
        final lat = originLat + (distKm * cosB) / 111.32;
        final lng = originLng + (distKm * sinB) / (111.32 * cosOriginLat);
        profileBuf[step] = dem.sample(lat, lng);

        final subProfile = Float32List.sublistView(profileBuf, 0, step + 1);
        radialLoss[az * radialSteps + (step - 1)] = computePathLossDb(
          freqMhz: freqMhz,
          distanceKm: distKm,
          txHeightM: txHeightM,
          rxHeightM: rxHeightM,
          profileElevM: subProfile,
          atmosphere: atmosphere,
          timePercent: timePercent,
          locationPercent: locationPercent,
        );
      }
    }

    final lossDb = Float32List(gridSize * gridSize);
    for (var y = 0; y < gridSize; y++) {
      final lat = bounds.north - (y / (gridSize - 1)) * bounds.latSpan;
      final dyKm = (lat - originLat) * 111.32;
      for (var x = 0; x < gridSize; x++) {
        final lng = bounds.west + (x / (gridSize - 1)) * bounds.lngSpan;
        final dxKm = (lng - originLng) * 111.32 * cosOriginLat;
        final distKm = math.sqrt(dxKm * dxKm + dyKm * dyKm);
        if (distKm > radiusKm) {
          lossDb[y * gridSize + x] = double.nan;
          continue;
        }
        if (distKm <= 0.05) {
          lossDb[y * gridSize + x] = 32.45 +
              20.0 * (math.log(freqMhz) / math.ln10) +
              20.0 * (math.log(0.05) / math.ln10);
          continue;
        }
        var bearing = math.atan2(dxKm, dyKm);
        if (bearing < 0) bearing += 2.0 * math.pi;
        final fAz = (bearing / (2.0 * math.pi)) * azimuthCount;
        final az0 = fAz.floor() % azimuthCount;
        final az1 = (az0 + 1) % azimuthCount;
        final tAz = fAz - fAz.floor();

        final fStep = (distKm / radiusKm) * radialSteps - 1.0;
        final s0 = fStep.floor().clamp(0, radialSteps - 1);
        final s1 = (s0 + 1).clamp(0, radialSteps - 1);
        final tS = (fStep - s0).clamp(0.0, 1.0);

        final v00 = radialLoss[az0 * radialSteps + s0];
        final v10 = radialLoss[az1 * radialSteps + s0];
        final v01 = radialLoss[az0 * radialSteps + s1];
        final v11 = radialLoss[az1 * radialSteps + s1];
        final v0 = v00 * (1.0 - tAz) + v10 * tAz;
        final v1 = v01 * (1.0 - tAz) + v11 * tAz;
        lossDb[y * gridSize + x] = v0 * (1.0 - tS) + v1 * tS;
      }
    }

    return PathLossGrid(
      originLat: originLat,
      originLng: originLng,
      bounds: bounds,
      cols: gridSize,
      rows: gridSize,
      freqMhz: freqMhz,
      txHeightM: txHeightM,
      rxHeightM: rxHeightM,
      radiusKm: radiusKm,
      atmosphere: atmosphere,
      lossDb: lossDb,
    );
  }
}
