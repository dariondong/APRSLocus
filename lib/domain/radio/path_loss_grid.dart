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
    required this.cols,
    required this.rows,
    required this.freqMhz,
    required this.txHeightM,
    required this.rxHeightM,
    required this.radiusKm,
    required this.noiseEnv,
    required this.atmosphere,
    required this.lossDb,
  }) {
    if (cols < 2 || rows < 2) {
      throw RangeError('PathLossGrid requires at least 2x2 cells');
    }
    if (lossDb.length != cols * rows) {
      throw ArgumentError(
        'lossDb length ${lossDb.length} != ${cols * rows}',
      );
    }
  }

  final double originLat;
  final double originLng;
  final double originElevationM;
  final GeoBounds bounds;
  final int cols;
  final int rows;
  final double freqMhz;
  final double txHeightM;
  final double rxHeightM;
  final double radiusKm;
  final NoiseEnvironment noiseEnv;
  final AtmosphereProfile atmosphere;
  final Float32List lossDb;

  double? sampleLossDb(double lat, double lng) {
    if (!bounds.contains(lat, lng)) return null;
    final fx = ((lng - bounds.west) / bounds.lngSpan) * (cols - 1);
    final fy = ((bounds.north - lat) / bounds.latSpan) * (rows - 1);
    final x = fx.round().clamp(0, cols - 1);
    final y = fy.round().clamp(0, rows - 1);
    final v = lossDb[y * cols + x];
    return v.isFinite ? v : null;
  }
}
