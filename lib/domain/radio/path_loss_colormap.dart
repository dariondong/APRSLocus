import 'dart:math' as math;
import 'dart:typed_data';

import '../../model/propagation_overlay_settings.dart';
import 'path_loss_engine.dart';
import 'path_loss_grid.dart';

class LegendTier {
  const LegendTier({
    required this.argb,
    required this.label,
  });

  final int argb;
  final String label;
}

class ContourLayer {
  const ContourLayer({
    required this.argb,
    required this.latLngSegments,
  });

  final int argb;
  final Float32List latLngSegments;
}

class RenderedCoverage {
  const RenderedCoverage({
    required this.bounds,
    required this.width,
    required this.height,
    required this.rgba,
    required this.contours,
  });

  final GeoBounds bounds;
  final int width;
  final int height;
  final Uint8List rgba;
  final List<ContourLayer> contours;
}

class PointPropagationReadout {
  const PointPropagationReadout({
    required this.lat,
    required this.lng,
    required this.distanceKm,
    required this.bearingDeg,
    required this.pathLossDb,
    required this.predictedRxDbm,
    required this.txMarginDb,
    required this.requiredRemoteWatts,
  });

  final double lat;
  final double lng;
  final double distanceKm;
  final double bearingDeg;
  final double pathLossDb;
  final double predictedRxDbm;
  final double txMarginDb;
  final double requiredRemoteWatts;
}

class PathLossColormap {
  static const List<int> _standardRgb = [
    0x10B981,
    0x0EA5E9,
    0xF59E0B,
    0xF97316,
    0xEF4444,
    0xB91C1C,
  ];

  static const List<int> _colorblindRgb = [
    0x2B83BA,
    0x66C2A5,
    0xEAB308,
    0xF97316,
    0xD7191C,
    0x8E0152,
  ];

  static const List<double> txMarginThresholdsDb = [20.0, 12.0, 6.0, 0.0];

  static List<int> _rgbFor(PropagationPalette palette) =>
      palette == PropagationPalette.colorblind ? _colorblindRgb : _standardRgb;

  static List<LegendTier> legendTiers({
    required PropagationMode mode,
    required List<RxPowerTier> rxTiers,
    required PropagationPalette palette,
  }) {
    final colors = _rgbFor(palette);
    if (mode == PropagationMode.tx) {
      return [
        LegendTier(argb: 0xFF000000 | colors[0], label: '+20 dB'),
        LegendTier(argb: 0xFF000000 | colors[1], label: '+12 dB'),
        LegendTier(argb: 0xFF000000 | colors[2], label: '+6 dB'),
        LegendTier(argb: 0xFF000000 | colors[3], label: '0 dB'),
      ];
    }
    return [
      for (var i = 0; i < rxTiers.length; i++)
        LegendTier(
          argb: 0xFF000000 | colors[i % colors.length],
          label: i == 0
              ? '≤${_fmtWatts(rxTiers[i].maxWatts)}'
              : '${_fmtWatts(rxTiers[i - 1].maxWatts)}–${_fmtWatts(rxTiers[i].maxWatts)}',
        ),
    ];
  }

  static String _fmtWatts(double w) {
    if (w >= 10.0 || w == w.roundToDouble()) {
      return '${w.round()}W';
    }
    return '${w.toStringAsFixed(1)}W';
  }

  static RenderedCoverage renderSteppedCoverage({
    required PathLossGrid grid,
    required BandRfConfig rf,
    required PropagationMode mode,
    required List<RxPowerTier> rxTiers,
    required PropagationPalette palette,
    required double opacity,
    int rasterSize = 512,
    int contourGridSize = 144,
  }) {
    final colors = _rgbFor(palette);
    final effectiveSens = rf.effectiveRxSensitivityDbm;
    final gainNet = rf.txGainDbi + rf.rxGainDbi - rf.cableLossDb;

    final List<double> thresholds;
    final double scoreOffset;
    if (mode == PropagationMode.tx) {
      scoreOffset = rf.txPowerDbm + gainNet - effectiveSens;
      thresholds = txMarginThresholdsDb;
    } else {
      scoreOffset = gainNet - effectiveSens;
      thresholds = [for (final t in rxTiers) -t.maxDbm];
    }
    final minThreshold = thresholds.last;

    var maxActiveStep = -1;
    final azCount = grid.azimuthCount;
    final rSteps = grid.radialSteps;
    final radial = grid.radialLossDb;
    for (var az = 0; az < azCount; az++) {
      final rowOff = az * rSteps;
      for (var s = rSteps - 1; s > maxActiveStep; s--) {
        final lb = radial[rowOff + s];
        if (lb.isFinite && (scoreOffset - lb) >= minThreshold) {
          maxActiveStep = s;
          break;
        }
      }
    }

    final activeRadiusKm = maxActiveStep < 0
        ? math.min(2.0, grid.radiusKm)
        : (grid.distanceKmForStep(maxActiveStep) * 1.12)
            .clamp(math.min(1.0, grid.radiusKm), grid.radiusKm)
            .toDouble();
    final renderBounds = PathLossEngine.boundsForRadius(
      grid.originLat,
      grid.originLng,
      activeRadiusKm,
    );

    final fillAlpha = (opacity * 255.0).round().clamp(12, 220);
    final rgba = Uint8List(rasterSize * rasterSize * 4);
    final invSpan = 1.0 / (rasterSize - 1);
    final latSpan = renderBounds.latSpan;
    final lngSpan = renderBounds.lngSpan;
    final nTiers = thresholds.length;

    for (var y = 0; y < rasterSize; y++) {
      final lat = renderBounds.north - (y * invSpan) * latSpan;
      final rowOff = y * rasterSize;
      for (var x = 0; x < rasterSize; x++) {
        final lng = renderBounds.west + (x * invSpan) * lngSpan;
        final lb = grid.sampleLossDb(lat, lng);
        if (lb == null || !lb.isFinite) continue;
        final score = scoreOffset - lb;
        if (score < minThreshold) continue;
        var assigned = nTiers - 1;
        for (var t = 0; t < nTiers; t++) {
          if (score >= thresholds[t]) {
            assigned = t;
            break;
          }
        }
        final rgb = colors[assigned % colors.length];
        final p = (rowOff + x) * 4;
        rgba[p] = (rgb >> 16) & 0xFF;
        rgba[p + 1] = (rgb >> 8) & 0xFF;
        rgba[p + 2] = rgb & 0xFF;
        rgba[p + 3] = fillAlpha;
      }
    }

    final contours = _extractContours(
      grid: grid,
      bounds: renderBounds,
      gridSize: contourGridSize,
      scoreOffset: scoreOffset,
      thresholds: thresholds,
      colors: colors,
    );

    return RenderedCoverage(
      bounds: renderBounds,
      width: rasterSize,
      height: rasterSize,
      rgba: rgba,
      contours: contours,
    );
  }

  static List<ContourLayer> _extractContours({
    required PathLossGrid grid,
    required GeoBounds bounds,
    required int gridSize,
    required double scoreOffset,
    required List<double> thresholds,
    required List<int> colors,
  }) {
    final field = Float32List(gridSize * gridSize);
    final lats = Float64List(gridSize);
    final lngs = Float64List(gridSize);
    final inv = 1.0 / (gridSize - 1);
    for (var i = 0; i < gridSize; i++) {
      lats[i] = bounds.north - (i * inv) * bounds.latSpan;
      lngs[i] = bounds.west + (i * inv) * bounds.lngSpan;
    }
    for (var y = 0; y < gridSize; y++) {
      final lat = lats[y];
      final rowOff = y * gridSize;
      for (var x = 0; x < gridSize; x++) {
        final lb = grid.sampleLossDb(lat, lngs[x]);
        field[rowOff + x] =
            (lb == null || !lb.isFinite) ? -999.0 : (scoreOffset - lb);
      }
    }

    final layers = <ContourLayer>[];
    for (var tIdx = 0; tIdx < thresholds.length; tIdx++) {
      final thr = thresholds[tIdx];
      final segs = <double>[];

      for (var y = 0; y < gridSize - 1; y++) {
        final row0 = y * gridSize;
        final row1 = row0 + gridSize;
        final lat0 = lats[y];
        final lat1 = lats[y + 1];
        for (var x = 0; x < gridSize - 1; x++) {
          final v00 = field[row0 + x];
          final v10 = field[row0 + x + 1];
          final v11 = field[row1 + x + 1];
          final v01 = field[row1 + x];

          var code = 0;
          if (v00 >= thr) code |= 8;
          if (v10 >= thr) code |= 4;
          if (v11 >= thr) code |= 2;
          if (v01 >= thr) code |= 1;
          if (code == 0 || code == 15) continue;

          final lng0 = lngs[x];
          final lng1 = lngs[x + 1];

          (double, double) edgePt(int edge) {
            return switch (edge) {
              0 => (lat0, lng0 + _frac(v00, v10, thr) * (lng1 - lng0)),
              1 => (lat0 + _frac(v10, v11, thr) * (lat1 - lat0), lng1),
              2 => (lat1, lng0 + _frac(v01, v11, thr) * (lng1 - lng0)),
              _ => (lat0 + _frac(v00, v01, thr) * (lat1 - lat0), lng0),
            };
          }

          void addSeg(int eA, int eB) {
            final pA = edgePt(eA);
            final pB = edgePt(eB);
            segs.add(pA.$1);
            segs.add(pA.$2);
            segs.add(pB.$1);
            segs.add(pB.$2);
          }

          switch (code) {
            case 1 || 14:
              addSeg(3, 2);
            case 2 || 13:
              addSeg(2, 1);
            case 3 || 12:
              addSeg(3, 1);
            case 4 || 11:
              addSeg(0, 1);
            case 5:
              final center = 0.25 * (v00 + v10 + v11 + v01);
              if (center >= thr) {
                addSeg(0, 3);
                addSeg(2, 1);
              } else {
                addSeg(0, 1);
                addSeg(3, 2);
              }
            case 6 || 9:
              addSeg(0, 2);
            case 7 || 8:
              addSeg(0, 3);
            case 10:
              final center = 0.25 * (v00 + v10 + v11 + v01);
              if (center >= thr) {
                addSeg(0, 1);
                addSeg(3, 2);
              } else {
                addSeg(0, 3);
                addSeg(2, 1);
              }
          }
        }
      }

      layers.add(
        ContourLayer(
          argb: 0xFF000000 | colors[tIdx % colors.length],
          latLngSegments: Float32List.fromList(segs),
        ),
      );
    }
    return layers;
  }

  static double _frac(double va, double vb, double thr) {
    final denom = vb - va;
    if (denom.abs() < 1e-6) return 0.5;
    return ((thr - va) / denom).clamp(0.0, 1.0).toDouble();
  }

  static PointPropagationReadout? inspectPoint({
    required PathLossGrid grid,
    required BandRfConfig rf,
    required double lat,
    required double lng,
  }) {
    final lb = grid.sampleLossDb(lat, lng);
    if (lb == null) return null;
    final cosLat = math.max(0.15, math.cos(grid.originLat * math.pi / 180.0));
    final dyKm = (lat - grid.originLat) * 111.32;
    final dxKm = (lng - grid.originLng) * 111.32 * cosLat;
    final distKm = math.sqrt(dxKm * dxKm + dyKm * dyKm);
    var bearingDeg = math.atan2(dxKm, dyKm) * 180.0 / math.pi;
    if (bearingDeg < 0) bearingDeg += 360.0;

    final gainNet = rf.txGainDbi + rf.rxGainDbi - rf.cableLossDb;
    final predictedRxDbm = rf.txPowerDbm + gainNet - lb;
    final effectiveSens = rf.effectiveRxSensitivityDbm;
    final txMarginDb = predictedRxDbm - effectiveSens;
    final reqDbm = effectiveSens + lb - gainNet;
    final reqWatts = math.pow(10.0, (reqDbm - 30.0) / 10.0).toDouble();

    return PointPropagationReadout(
      lat: lat,
      lng: lng,
      distanceKm: distKm,
      bearingDeg: bearingDeg,
      pathLossDb: lb,
      predictedRxDbm: predictedRxDbm,
      txMarginDb: txMarginDb,
      requiredRemoteWatts: reqWatts,
    );
  }
}
