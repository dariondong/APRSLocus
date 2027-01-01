import 'dart:math' as math;
import 'dart:typed_data';

import '../../model/propagation_overlay_settings.dart';
import 'path_loss_grid.dart';

class LegendTier {
  const LegendTier({
    required this.argb,
    required this.label,
  });

  final int argb;
  final String label;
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
    0x22C55E,
    0x14B8A6,
    0xEAB308,
    0xF97316,
    0xEF4444,
    0xB91C1C,
  ];

  static const List<int> _colorblindRgb = [
    0x2B83BA,
    0x66C2A5,
    0xFEE08B,
    0xFDAE61,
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

  static void mapToRgba({
    required PathLossGrid grid,
    required BandRfConfig rf,
    required PropagationMode mode,
    required List<RxPowerTier> rxTiers,
    required PropagationPalette palette,
    required double opacity,
    required Uint8List outRgba,
  }) {
    final cols = grid.cols;
    final rows = grid.rows;
    final n = cols * rows;
    if (outRgba.length != n * 4) {
      throw ArgumentError('outRgba length ${outRgba.length} != ${n * 4}');
    }
    final tierIndex = Int8List(n);
    final loss = grid.lossDb;
    final colors = _rgbFor(palette);
    final fillAlpha = (opacity * 255.0).round().clamp(20, 230);
    final borderAlpha = ((opacity + 0.35) * 255.0).round().clamp(80, 255);

    if (mode == PropagationMode.tx) {
      final eirpPlusRx =
          rf.txPowerDbm + rf.txGainDbi + rf.rxGainDbi - rf.cableLossDb;
      final rxThresh = rf.rxSensitivityDbm;
      for (var i = 0; i < n; i++) {
        final lb = loss[i];
        if (!lb.isFinite) {
          tierIndex[i] = -1;
          continue;
        }
        final margin = (eirpPlusRx - lb) - rxThresh;
        if (margin >= txMarginThresholdsDb[0]) {
          tierIndex[i] = 0;
        } else if (margin >= txMarginThresholdsDb[1]) {
          tierIndex[i] = 1;
        } else if (margin >= txMarginThresholdsDb[2]) {
          tierIndex[i] = 2;
        } else if (margin >= txMarginThresholdsDb[3]) {
          tierIndex[i] = 3;
        } else {
          tierIndex[i] = -1;
        }
      }
    } else {
      final localEffSens = rf.effectiveRxSensitivityDbm;
      final rxGainNet = rf.txGainDbi + rf.rxGainDbi - rf.cableLossDb;
      final tierDbm = Float64List(rxTiers.length);
      for (var t = 0; t < rxTiers.length; t++) {
        tierDbm[t] = rxTiers[t].maxDbm;
      }
      for (var i = 0; i < n; i++) {
        final lb = loss[i];
        if (!lb.isFinite) {
          tierIndex[i] = -1;
          continue;
        }
        final reqDbm = localEffSens + lb - rxGainNet;
        var assigned = -1;
        for (var t = 0; t < tierDbm.length; t++) {
          if (reqDbm <= tierDbm[t]) {
            assigned = t;
            break;
          }
        }
        tierIndex[i] = assigned;
      }
    }

    for (var y = 0; y < rows; y++) {
      final rowOff = y * cols;
      for (var x = 0; x < cols; x++) {
        final idx = rowOff + x;
        final t = tierIndex[idx];
        final p = idx * 4;
        if (t < 0) {
          outRgba[p] = 0;
          outRgba[p + 1] = 0;
          outRgba[p + 2] = 0;
          outRgba[p + 3] = 0;
          continue;
        }
        final isBorder = (x > 0 && tierIndex[idx - 1] != t) ||
            (x + 1 < cols && tierIndex[idx + 1] != t) ||
            (y > 0 && tierIndex[idx - cols] != t) ||
            (y + 1 < rows && tierIndex[idx + cols] != t);
        final rgb = colors[t % colors.length];
        outRgba[p] = (rgb >> 16) & 0xFF;
        outRgba[p + 1] = (rgb >> 8) & 0xFF;
        outRgba[p + 2] = rgb & 0xFF;
        outRgba[p + 3] = isBorder ? borderAlpha : fillAlpha;
      }
    }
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
    final txMarginDb = predictedRxDbm - rf.rxSensitivityDbm;
    final reqDbm = rf.effectiveRxSensitivityDbm + lb - gainNet;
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
