import 'dart:math' as math;
import 'dart:typed_data';

import '../../model/propagation_overlay_settings.dart';

class GeoBounds {
  GeoBounds({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
  }) {
    if (!south.isFinite || !north.isFinite || !west.isFinite || !east.isFinite) {
      throw ArgumentError('GeoBounds coordinates must be finite');
    }
    if (south < -90.0 || north > 90.0 || north <= south) {
      throw RangeError('Invalid latitude bounds: [$south, $north]');
    }
    if (west < -180.0 || east > 180.0 || east <= west) {
      throw RangeError('Invalid longitude bounds: [$west, $east]');
    }
  }

  final double south;
  final double north;
  final double west;
  final double east;

  double get latSpan => north - south;
  double get lngSpan => east - west;

  bool contains(double lat, double lng) =>
      lat >= south && lat <= north && lng >= west && lng <= east;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoBounds &&
          other.south == south &&
          other.north == north &&
          other.west == west &&
          other.east == east;

  @override
  int get hashCode => Object.hash(south, north, west, east);
}

enum TropoCondition {
  subRefraction,
  standard,
  superRefraction,
  ductingLikely,
}

class AtmosphereProfile {
  AtmosphereProfile({
    required this.validTimeUtc,
    required this.surfaceRefractivityN0,
    required this.refractivityGradientDn,
    required this.hasInversion,
    required this.isStandardFallback,
  }) {
    if (!surfaceRefractivityN0.isFinite ||
        surfaceRefractivityN0 < 150.0 ||
        surfaceRefractivityN0 > 500.0) {
      throw RangeError.value(
        surfaceRefractivityN0,
        'surfaceRefractivityN0',
        'must be in [150, 500] N-units',
      );
    }
    if (!refractivityGradientDn.isFinite ||
        refractivityGradientDn < -100.0 ||
        refractivityGradientDn > 300.0) {
      throw RangeError.value(
        refractivityGradientDn,
        'refractivityGradientDn',
        'must be in [-100, 300] N/km',
      );
    }
  }

  factory AtmosphereProfile.standard(DateTime validTimeUtc) =>
      AtmosphereProfile(
        validTimeUtc: validTimeUtc.toUtc(),
        surfaceRefractivityN0: 315.0,
        refractivityGradientDn: 39.25,
        hasInversion: false,
        isStandardFallback: true,
      );

  final DateTime validTimeUtc;
  final double surfaceRefractivityN0;
  final double refractivityGradientDn;
  final bool hasInversion;
  final bool isStandardFallback;

  double get kFactor {
    final denom = 157.0 - refractivityGradientDn;
    if (denom <= 15.7) return 10.0;
    return 157.0 / denom;
  }

  TropoCondition get condition {
    if (refractivityGradientDn >= 157.0 ||
        (hasInversion && refractivityGradientDn >= 100.0)) {
      return TropoCondition.ductingLikely;
    }
    if (refractivityGradientDn >= 79.0) {
      return TropoCondition.superRefraction;
    }
    if (refractivityGradientDn < 20.0) {
      return TropoCondition.subRefraction;
    }
    return TropoCondition.standard;
  }
}

class DemElevationGrid {
  DemElevationGrid({
    required this.bounds,
    required this.cols,
    required this.rows,
    required this.elevationsM,
  }) {
    if (cols < 2 || rows < 2) {
      throw RangeError('DemElevationGrid requires at least 2x2 cells');
    }
    if (elevationsM.length != cols * rows) {
      throw ArgumentError(
        'elevationsM length ${elevationsM.length} != ${cols * rows}',
      );
    }
  }

  final GeoBounds bounds;
  final int cols;
  final int rows;
  final Float32List elevationsM;

  double sample(double lat, double lng) {
    final fx = ((lng - bounds.west) / bounds.lngSpan) * (cols - 1);
    final fy = ((bounds.north - lat) / bounds.latSpan) * (rows - 1);
    final x0 = fx.floor().clamp(0, cols - 2);
    final y0 = fy.floor().clamp(0, rows - 2);
    final tx = (fx - x0).clamp(0.0, 1.0);
    final ty = (fy - y0).clamp(0.0, 1.0);
    final i00 = y0 * cols + x0;
    final i10 = i00 + 1;
    final i01 = i00 + cols;
    final i11 = i01 + 1;
    final top = elevationsM[i00] * (1.0 - tx) + elevationsM[i10] * tx;
    final bot = elevationsM[i01] * (1.0 - tx) + elevationsM[i11] * tx;
    return top * (1.0 - ty) + bot * ty;
  }
}

class PathLossGrid {
  PathLossGrid({
    required this.originLat,
    required this.originLng,
    required this.originElevationM,
    required this.bounds,
    required this.azimuthCount,
    required this.radialSteps,
    required this.radialGamma,
    required this.freqMhz,
    required this.txHeightM,
    required this.rxHeightM,
    required this.radiusKm,
    required this.noiseEnv,
    required this.atmosphere,
    required this.radialLossDb,
  })  : _cosOriginLat = math.max(0.15, math.cos(originLat * math.pi / 180.0)),
        _invGamma = 1.0 / radialGamma,
        _nearLossDb = 32.45 +
            20.0 * (math.log(freqMhz) / math.ln10) +
            20.0 * (math.log(0.05) / math.ln10) {
    if (azimuthCount < 4 || radialSteps < 2) {
      throw RangeError('PathLossGrid requires >=4 azimuths and >=2 radial steps');
    }
    if (radialLossDb.length != azimuthCount * radialSteps) {
      throw ArgumentError(
        'radialLossDb length ${radialLossDb.length} != ${azimuthCount * radialSteps}',
      );
    }
  }

  final double originLat;
  final double originLng;
  final double originElevationM;
  final GeoBounds bounds;
  final int azimuthCount;
  final int radialSteps;
  final double radialGamma;
  final double freqMhz;
  final double txHeightM;
  final double rxHeightM;
  final double radiusKm;
  final NoiseEnvironment noiseEnv;
  final AtmosphereProfile atmosphere;
  final Float32List radialLossDb;

  final double _cosOriginLat;
  final double _invGamma;
  final double _nearLossDb;

  double distanceKmForStep(int stepIndex) {
    final frac = (stepIndex + 1) / radialSteps;
    return radiusKm * math.pow(frac, radialGamma).toDouble();
  }

  double? sampleLossDb(double lat, double lng) {
    final dyKm = (lat - originLat) * 111.32;
    final dxKm = (lng - originLng) * 111.32 * _cosOriginLat;
    final distKm = math.sqrt(dxKm * dxKm + dyKm * dyKm);
    if (distKm > radiusKm) return null;
    if (distKm <= 0.05) return _nearLossDb;

    var bearing = math.atan2(dxKm, dyKm);
    if (bearing < 0) bearing += 2.0 * math.pi;
    final fAz = (bearing / (2.0 * math.pi)) * azimuthCount;
    final azFloor = fAz.floor();
    final az0 = azFloor % azimuthCount;
    final az1 = (az0 + 1) % azimuthCount;
    final tAz = fAz - azFloor;

    final normR = (distKm / radiusKm).clamp(0.0, 1.0);
    final fStep = math.pow(normR, _invGamma).toDouble() * radialSteps - 1.0;
    if (fStep <= 0.0) {
      final v00 = radialLossDb[az0 * radialSteps];
      final v10 = radialLossDb[az1 * radialSteps];
      final edge = v00 + (v10 - v00) * tAz;
      final tNear = (fStep + 1.0).clamp(0.0, 1.0);
      return _nearLossDb + (edge - _nearLossDb) * tNear;
    }

    final s0 = fStep.floor().clamp(0, radialSteps - 1);
    final s1 = (s0 + 1).clamp(0, radialSteps - 1);
    final tS = (fStep - s0).clamp(0.0, 1.0);

    final off0 = az0 * radialSteps;
    final off1 = az1 * radialSteps;
    final v00 = radialLossDb[off0 + s0];
    final v10 = radialLossDb[off1 + s0];
    final v01 = radialLossDb[off0 + s1];
    final v11 = radialLossDb[off1 + s1];
    final v0 = v00 + (v10 - v00) * tAz;
    final v1 = v01 + (v11 - v01) * tAz;
    return v0 + (v1 - v0) * tS;
  }
}
