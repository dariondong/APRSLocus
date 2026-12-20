import 'package:flutter/material.dart';

import '../../../domain/radio/propagation_forecast.dart';
import '../../../model/hf_state.dart';
import '../../presentation/hf_presentation.dart';
import '../../theme/theme.dart';

class PropagationBounds {
  final double south;
  final double north;
  final double west;
  final double east;

  const PropagationBounds({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
  });

  factory PropagationBounds.fromCorners(Iterable<(double, double)> corners) {
    var south = double.infinity;
    var north = double.negativeInfinity;
    var west = double.infinity;
    var east = double.negativeInfinity;
    for (final (lat, lng) in corners) {
      if (lat < south) south = lat;
      if (lat > north) north = lat;
      if (lng < west) west = lng;
      if (lng > east) east = lng;
    }
    return PropagationBounds(
      south: south,
      north: north,
      west: west,
      east: east,
    );
  }

  bool get isValid => north > south && east >= west;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropagationBounds &&
          other.south == south &&
          other.north == north &&
          other.west == west &&
          other.east == east;

  @override
  int get hashCode => Object.hash(south, north, west, east);
}

class PropagationOverlayPainter extends CustomPainter {
  PropagationOverlayPainter({
    required this.forecast,
    required this.at,
    required this.bounds,
    required this.project,
  });

  static const int columns = 30;
  static const int rows = 22;

  final PropagationForecast forecast;
  final DateTime at;
  final PropagationBounds bounds;
  final Offset Function(double lat, double lng) project;

  @override
  void paint(Canvas canvas, Size size) {
    if (!bounds.isValid) return;
    final latStep = (bounds.north - bounds.south) / rows;
    final lngStep = (bounds.east - bounds.west) / columns;
    final qualityPaint = Paint()..isAntiAlias = false;
    final nightPaint = Paint()
      ..isAntiAlias = false
      ..color = C.indigo.withValues(alpha: 0.10);
    final graylinePaint = Paint()
      ..isAntiAlias = false
      ..color = C.orange.withValues(alpha: 0.18);
    final hasData = forecast.hasData;
    for (var r = 0; r < rows; r++) {
      final lat0 = bounds.south + r * latStep;
      final lat1 = lat0 + latStep;
      final latMid = (lat0 + lat1) / 2;
      for (var c = 0; c < columns; c++) {
        final lng0 = bounds.west + c * lngStep;
        final lng1 = lng0 + lngStep;
        final sample = forecast.sample(latMid, _wrapLng((lng0 + lng1) / 2), at);
        final q = hasData ? sample.quality : HfQuality.unknown;
        if (q == HfQuality.unknown && !sample.night && !sample.grayline) {
          continue;
        }
        final p00 = project(lat0, lng0);
        final p01 = project(lat0, lng1);
        final p11 = project(lat1, lng1);
        final p10 = project(lat1, lng0);
        final path = Path()
          ..moveTo(p00.dx, p00.dy)
          ..lineTo(p01.dx, p01.dy)
          ..lineTo(p11.dx, p11.dy)
          ..lineTo(p10.dx, p10.dy)
          ..close();
        if (q != HfQuality.unknown) {
          final alpha = switch (q) {
            HfQuality.good => 0.20,
            HfQuality.fair => 0.17,
            HfQuality.poor => 0.14,
            HfQuality.closed => 0.10,
            HfQuality.unknown => 0.0,
          };
          qualityPaint.color = hfQualityColor(q).withValues(alpha: alpha);
          canvas.drawPath(path, qualityPaint);
        }
        if (sample.night) canvas.drawPath(path, nightPaint);
        if (sample.grayline) canvas.drawPath(path, graylinePaint);
      }
    }
  }

  static double _wrapLng(double lng) {
    var v = (lng + 180) % 360;
    if (v < 0) v += 360;
    return v - 180;
  }

  @override
  bool shouldRepaint(covariant PropagationOverlayPainter old) =>
      old.forecast.bandName != forecast.bandName ||
      !identical(old.forecast.hf, forecast.hf) ||
      old.at != at ||
      old.bounds != bounds;
}
