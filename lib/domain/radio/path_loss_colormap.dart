import 'dart:math' as math;
import 'dart:typed_data';

import '../../model/propagation_overlay_settings.dart';
import 'path_loss_engine.dart';
import 'path_loss_grid.dart';
import 'propagation_visual_theme.dart';

export 'propagation_visual_theme.dart';

class LegendTier {
  const LegendTier({
    required this.argb,
    required this.strokeArgb,
    required this.fillAlpha,
    required this.label,
    required this.isDashed,
  });

  final int argb;
  final int strokeArgb;
  final double fillAlpha;
  final String label;
  final bool isDashed;
}

class ContourLayer {
  const ContourLayer({
    required this.style,
    required this.latLngSegments,
  });

  final PropagationTierStyle style;
  final Float32List latLngSegments;

  int get argb => style.strokeArgb;
}

class RenderedCoverage {
  const RenderedCoverage({
    required this.bounds,
    required this.width,
    required this.height,
    required this.rgba,
    required this.contours,
    required this.theme,
  });

  final GeoBounds bounds;
  final int width;
  final int height;
  final Uint8List rgba;
  final List<ContourLayer> contours;
  final PropagationVisualTheme theme;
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
  static const List<double> txMarginThresholdsDb = [20.0, 12.0, 6.0, 0.0];

  static List<LegendTier> legendTiers({
    required PropagationMode mode,
    required List<RxPowerTier> rxTiers,
    PropagationVisualTheme? theme,
    bool darkBasemap = false,
  }) {
    final activeTheme =
        theme ?? PropagationVisualTheme.forBasemap(darkBasemap: darkBasemap);
    if (mode == PropagationMode.tx) {
      const labels = ['+20 dB', '+12 dB', '+6 dB', '0 dB'];
      return [
        for (var i = 0; i < labels.length; i++)
          _legendFromStyle(activeTheme.tierAt(i), labels[i]),
      ];
    }
    return [
      for (var i = 0; i < rxTiers.length; i++)
        _legendFromStyle(
          activeTheme.tierAt(i),
          i == 0
              ? '≤${_fmtWatts(rxTiers[i].maxWatts)}'
              : '${_fmtWatts(rxTiers[i - 1].maxWatts)}–${_fmtWatts(rxTiers[i].maxWatts)}',
        ),
    ];
  }

  static LegendTier _legendFromStyle(PropagationTierStyle style, String label) {
    return LegendTier(
      argb: style.fillArgb,
      strokeArgb: style.strokeArgb,
      fillAlpha: style.fillAlpha,
      label: label,
      isDashed: style.isDashed,
    );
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
    PropagationVisualTheme? theme,
    bool darkBasemap = false,
    int rasterSize = 512,
    int contourGridSize = 144,
  }) {
    final activeTheme =
        theme ?? PropagationVisualTheme.forBasemap(darkBasemap: darkBasemap);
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
        final style = activeTheme.tierAt(assigned);
        final rgb = style.fillRgb;
        final alpha = (style.fillAlpha * 255.0).round().clamp(10, 230);
        final p = (rowOff + x) * 4;
        rgba[p] = (rgb >> 16) & 0xFF;
        rgba[p + 1] = (rgb >> 8) & 0xFF;
        rgba[p + 2] = rgb & 0xFF;
        rgba[p + 3] = alpha;
      }
    }

    final contours = _extractContours(
      grid: grid,
      bounds: renderBounds,
      gridSize: contourGridSize,
      scoreOffset: scoreOffset,
      thresholds: thresholds,
      theme: activeTheme,
    );

    return RenderedCoverage(
      bounds: renderBounds,
      width: rasterSize,
      height: rasterSize,
      rgba: rgba,
      contours: contours,
      theme: activeTheme,
    );
  }

  static List<ContourLayer> _extractContours({
    required PathLossGrid grid,
    required GeoBounds bounds,
    required int gridSize,
    required double scoreOffset,
    required List<double> thresholds,
    required PropagationVisualTheme theme,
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
        field[rowOff + x] = (lb == null || !lb.isFinite)
            ? -9999.0
            : (scoreOffset - lb);
      }
    }

    final layers = <ContourLayer>[];
    for (var tIdx = 0; tIdx < thresholds.length; tIdx++) {
      final level = thresholds[tIdx];
      final segs = <double>[];
      for (var y = 0; y < gridSize - 1; y++) {
        final row0 = y * gridSize;
        final row1 = row0 + gridSize;
        final lat0 = lats[y];
        final lat1 = lats[y + 1];
        for (var x = 0; x < gridSize - 1; x++) {
          final v0 = field[row0 + x];
          final v1 = field[row0 + x + 1];
          final v2 = field[row1 + x + 1];
          final v3 = field[row1 + x];
          var mask = 0;
          if (v0 >= level) mask |= 1;
          if (v1 >= level) mask |= 2;
          if (v2 >= level) mask |= 4;
          if (v3 >= level) mask |= 8;
          if (mask == 0 || mask == 15) continue;

          final lng0 = lngs[x];
          final lng1 = lngs[x + 1];

          (double, double) edgePt(int edge) {
            return switch (edge) {
              0 => (lat0, _interp(lng0, lng1, v0, v1, level)),
              1 => (_interp(lat0, lat1, v1, v2, level), lng1),
              2 => (lat1, _interp(lng1, lng0, v2, v3, level)),
              _ => (_interp(lat1, lat0, v3, v0, level), lng0),
            };
          }

          void addSeg(int eA, int eB) {
            final a = edgePt(eA);
            final b = edgePt(eB);
            segs.add(a.$1);
            segs.add(a.$2);
            segs.add(b.$1);
            segs.add(b.$2);
          }

          switch (mask) {
            case 1:
            case 14:
              addSeg(3, 0);
            case 2:
            case 13:
              addSeg(0, 1);
            case 3:
            case 12:
              addSeg(3, 1);
            case 4:
            case 11:
              addSeg(1, 2);
            case 5:
              final center = 0.25 * (v0 + v1 + v2 + v3);
              if (center >= level) {
                addSeg(3, 2);
                addSeg(0, 1);
              } else {
                addSeg(3, 0);
                addSeg(1, 2);
              }
            case 6:
            case 9:
              addSeg(0, 2);
            case 7:
            case 8:
              addSeg(2, 3);
            case 10:
              final center = 0.25 * (v0 + v1 + v2 + v3);
              if (center >= level) {
                addSeg(3, 0);
                addSeg(1, 2);
              } else {
                addSeg(0, 1);
                addSeg(2, 3);
              }
          }
        }
      }
      layers.add(
        ContourLayer(
          style: theme.tierAt(tIdx),
          latLngSegments: Float32List.fromList(segs),
        ),
      );
    }
    return layers;
  }

  static double _interp(
    double a,
    double b,
    double va,
    double vb,
    double level,
  ) {
    final denom = vb - va;
    if (denom.abs() < 1e-6) return 0.5 * (a + b);
    final t = ((level - va) / denom).clamp(0.0, 1.0);
    return a + (b - a) * t;
  }

  static PointPropagationReadout? inspectPoint({
    required PathLossGrid grid,
    required BandRfConfig rf,
    required double lat,
    required double lng,
  }) {
    final lb = grid.sampleLossDb(lat, lng);
    if (lb == null || !lb.isFinite) return null;
    final dy = (lat - grid.originLat) * 111.32;
    final cosLat = math.max(0.15, math.cos(grid.originLat * math.pi / 180.0));
    final dx = (lng - grid.originLng) * 111.32 * cosLat;
    final distKm = math.sqrt(dx * dx + dy * dy);
    final bearing = (math.atan2(dx, dy) * 180.0 / math.pi + 360.0) % 360.0;
    final gainNet = rf.txGainDbi + rf.rxGainDbi - rf.cableLossDb;
    final rxDbm = rf.txPowerDbm + gainNet - lb;
    final effectiveSens = rf.effectiveRxSensitivityDbm;
    final marginDb = rxDbm - effectiveSens;
    final reqDbm = effectiveSens - gainNet + lb;
    final reqWatts = math.pow(10.0, (reqDbm - 30.0) / 10.0).toDouble();
    return PointPropagationReadout(
      lat: lat,
      lng: lng,
      distanceKm: distKm,
      bearingDeg: bearing,
      pathLossDb: lb,
      predictedRxDbm: rxDbm,
      txMarginDb: marginDb,
      requiredRemoteWatts: reqWatts,
    );
  }
}
