import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/radio/path_loss_colormap.dart';
import '../../../domain/radio/path_loss_grid.dart';
import '../../../domain/radio/propagation_forecast.dart';
import '../../../utils/map_math.dart' show MapType;
import '../../theme/theme.dart';
import 'map_viewport.dart';

class VhfPropagationOverlayPainter extends CustomPainter {
  VhfPropagationOverlayPainter({
    required this.image,
    required this.bounds,
    required this.contours,
    required this.theme,
    required this.viewport,
    required this.mapType,
    this.previousImage,
    this.previousBounds,
    this.fadeAnimation,
    this.originLat,
    this.originLng,
    this.inspectedLat,
    this.inspectedLng,
    super.repaint,
  });

  final ui.Image image;
  final GeoBounds bounds;
  final List<ContourLayer> contours;
  final PropagationVisualTheme theme;
  final MapViewportController viewport;
  final MapType mapType;
  final ui.Image? previousImage;
  final GeoBounds? previousBounds;
  final Animation<double>? fadeAnimation;
  final double? originLat;
  final double? originLng;
  final double? inspectedLat;
  final double? inspectedLng;

  static const int _meshDivs = 12;
  static final Float64List _identityMatrix = Float64List.fromList([
    1.0, 0.0, 0.0, 0.0,
    0.0, 1.0, 0.0, 0.0,
    0.0, 0.0, 1.0, 0.0,
    0.0, 0.0, 0.0, 1.0,
  ]);

  static BlendMode _toCanvasBlendMode(PropagationBlendMode mode) =>
      switch (mode) {
        PropagationBlendMode.multiply => BlendMode.multiply,
        PropagationBlendMode.screen => BlendMode.screen,
        PropagationBlendMode.srcOver => BlendMode.srcOver,
      };

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final transform = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    final fadeT = (fadeAnimation?.value ?? 1.0).clamp(0.0, 1.0);
    if (fadeT < 1.0 && previousImage != null && previousBounds != null) {
      _drawCoverageMesh(
        canvas,
        transform,
        previousImage!,
        previousBounds!,
        1.0 - fadeT,
      );
    }
    _drawCoverageMesh(canvas, transform, image, bounds, fadeT);

    if (contours.isNotEmpty && fadeT > 0.01) {
      final contourPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      final casingAlpha = (((theme.casingArgb >> 24) & 0xFF) / 255.0) * fadeT;
      final casingPaint = theme.contourCasing
          ? (Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..isAntiAlias = true
            ..color = Color(theme.casingArgb).withValues(alpha: casingAlpha))
          : null;

      for (final layer in contours) {
        final segs = layer.latLngSegments;
        if (segs.isEmpty) continue;
        final style = layer.style;
        final path = Path();
        if (style.isDashed) {
          final dashLen = style.dashLength!;
          final strideLen = dashLen + style.dashGap!;
          var phase = 0.0;
          for (var i = 0; i + 3 < segs.length; i += 4) {
            final p0 = transform.latLngToScreen(segs[i], segs[i + 1]);
            final p1 = transform.latLngToScreen(segs[i + 2], segs[i + 3]);
            phase = _addDashedSegment(path, p0, p1, dashLen, strideLen, phase);
          }
        } else {
          for (var i = 0; i + 3 < segs.length; i += 4) {
            final p0 = transform.latLngToScreen(segs[i], segs[i + 1]);
            final p1 = transform.latLngToScreen(segs[i + 2], segs[i + 3]);
            path.moveTo(p0.dx, p0.dy);
            path.lineTo(p1.dx, p1.dy);
          }
        }
        if (casingPaint != null) {
          casingPaint.strokeWidth = style.strokeWidth + theme.casingWidthDelta;
          canvas.drawPath(path, casingPaint);
        }
        contourPaint
          ..strokeWidth = style.strokeWidth
          ..color = Color(style.strokeArgb)
              .withValues(alpha: style.strokeAlpha * fadeT);
        canvas.drawPath(path, contourPaint);
      }
    }

    if (originLat != null && originLng != null) {
      final p = transform.latLngToScreen(originLat!, originLng!);
      canvas.drawCircle(p, 5.5, Paint()..color = Color(theme.originRingArgb));
      canvas.drawCircle(p, 3.5, Paint()..color = Color(theme.originCoreArgb));
    }

    if (inspectedLat != null && inspectedLng != null) {
      final p = transform.latLngToScreen(inspectedLat!, inspectedLng!);
      canvas.drawCircle(
        p,
        6.0,
        Paint()
          ..color = Color(theme.inspectRingArgb)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      canvas.drawCircle(p, 3.0, Paint()..color = Color(theme.inspectCoreArgb));
    }
  }

  static double _addDashedSegment(
    Path path,
    Offset p0,
    Offset p1,
    double dashLen,
    double strideLen,
    double phase,
  ) {
    final dx = p1.dx - p0.dx;
    final dy = p1.dy - p0.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 0.5) return phase;
    final ux = dx / len;
    final uy = dy / len;
    var dist = 0.0;
    var curPhase = phase % strideLen;
    while (dist < len) {
      if (curPhase < dashLen) {
        final step = math.min(dashLen - curPhase, len - dist);
        path.moveTo(p0.dx + ux * dist, p0.dy + uy * dist);
        path.lineTo(p0.dx + ux * (dist + step), p0.dy + uy * (dist + step));
        dist += step;
        curPhase += step;
      } else {
        final step = math.min(strideLen - curPhase, len - dist);
        dist += step;
        curPhase += step;
      }
      if (curPhase >= strideLen - 1e-4) curPhase = 0.0;
    }
    return curPhase;
  }

  void _drawCoverageMesh(
    Canvas canvas,
    MapTransform transform,
    ui.Image img,
    GeoBounds b,
    double opacityFactor,
  ) {
    if (opacityFactor <= 0.001) return;
    final stride = _meshDivs + 1;
    final vertCount = stride * stride;
    final positions = Float32List(vertCount * 2);
    final texCoords = Float32List(vertCount * 2);
    final imgW = img.width.toDouble();
    final imgH = img.height.toDouble();

    for (var row = 0; row <= _meshDivs; row++) {
      final v = row / _meshDivs;
      final lat = b.north - v * b.latSpan;
      final ty = v * imgH;
      for (var col = 0; col <= _meshDivs; col++) {
        final u = col / _meshDivs;
        final lng = b.west + u * b.lngSpan;
        final pt = transform.latLngToScreen(lat, lng);
        final idx = (row * stride + col) * 2;
        positions[idx] = pt.dx;
        positions[idx + 1] = pt.dy;
        texCoords[idx] = u * imgW;
        texCoords[idx + 1] = ty;
      }
    }

    final indices = Uint16List(_meshDivs * _meshDivs * 6);
    var ptr = 0;
    for (var row = 0; row < _meshDivs; row++) {
      for (var col = 0; col < _meshDivs; col++) {
        final i00 = row * stride + col;
        final i10 = i00 + 1;
        final i01 = i00 + stride;
        final i11 = i01 + 1;
        indices[ptr++] = i00;
        indices[ptr++] = i10;
        indices[ptr++] = i11;
        indices[ptr++] = i00;
        indices[ptr++] = i11;
        indices[ptr++] = i01;
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: texCoords,
      indices: indices,
    );
    final shader = ui.ImageShader(
      img,
      TileMode.clamp,
      TileMode.clamp,
      _identityMatrix,
    );
    try {
      final paint = Paint()
        ..shader = shader
        ..blendMode = _toCanvasBlendMode(theme.blendMode)
        ..filterQuality = FilterQuality.medium
        ..isAntiAlias = true;
      if (opacityFactor < 0.999) {
        paint.colorFilter = ColorFilter.mode(
          Colors.white.withValues(alpha: opacityFactor),
          BlendMode.modulate,
        );
      }
      canvas.drawVertices(vertices, BlendMode.srcOver, paint);
    } finally {
      vertices.dispose();
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant VhfPropagationOverlayPainter old) =>
      !identical(old.image, image) ||
      old.bounds != bounds ||
      !identical(old.previousImage, previousImage) ||
      old.previousBounds != previousBounds ||
      !identical(old.fadeAnimation, fadeAnimation) ||
      !identical(old.contours, contours) ||
      old.theme.id != theme.id ||
      old.mapType != mapType ||
      old.originLat != originLat ||
      old.originLng != originLng ||
      old.inspectedLat != inspectedLat ||
      old.inspectedLng != inspectedLng;
}

class HfGraylineOverlayPainter extends CustomPainter {
  HfGraylineOverlayPainter({
    required this.forecast,
    required this.atUtc,
    required this.viewport,
    required this.mapType,
    required this.theme,
    super.repaint,
  });

  final PropagationForecast forecast;
  final DateTime atUtc;
  final MapViewportController viewport;
  final MapType mapType;
  final PropagationVisualTheme theme;

  static const int _cols = 72;
  static const int _rows = 36;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final transform = MapTransform(
      viewport: viewport.value,
      mapType: mapType,
      size: size,
    );
    final corners = [
      transform.pageToLatLng(Offset.zero, preferGcjDatum: false),
      transform.pageToLatLng(Offset(size.width, 0), preferGcjDatum: false),
      transform.pageToLatLng(
        Offset(size.width, size.height),
        preferGcjDatum: false,
      ),
      transform.pageToLatLng(Offset(0, size.height), preferGcjDatum: false),
    ];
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
    south = south.clamp(-85.0, 85.0).toDouble();
    north = north.clamp(-85.0, 85.0).toDouble();
    if (north <= south || east <= west) return;

    final latStep = (north - south) / _rows;
    final lngStep = (east - west) / _cols;
    final probPaint = Paint()
      ..isAntiAlias = false
      ..blendMode = switch (theme.blendMode) {
        PropagationBlendMode.multiply => BlendMode.multiply,
        PropagationBlendMode.screen => BlendMode.screen,
        PropagationBlendMode.srcOver => BlendMode.srcOver,
      };
    final nightPaint = Paint()
      ..isAntiAlias = false
      ..color = C.indigo.withValues(alpha: 0.08);
    final graylinePaint = Paint()
      ..isAntiAlias = false
      ..color = C.orange.withValues(alpha: 0.14);

    for (var r = 0; r < _rows; r++) {
      final lat0 = south + r * latStep;
      final lat1 = lat0 + latStep;
      final latMid = (lat0 + lat1) * 0.5;
      for (var c = 0; c < _cols; c++) {
        final lng0 = west + c * lngStep;
        final lng1 = lng0 + lngStep;
        final lngMid = _wrapLng((lng0 + lng1) * 0.5);
        final sample = forecast.sample(latMid, lngMid, atUtc);
        final prob = sample.reachability;
        if (prob < 0.14 && !sample.night && !sample.grayline) {
          continue;
        }
        final p00 = transform.latLngToScreen(lat0, lng0);
        final p01 = transform.latLngToScreen(lat0, lng1);
        final p11 = transform.latLngToScreen(lat1, lng1);
        final p10 = transform.latLngToScreen(lat1, lng0);
        final path = Path()
          ..moveTo(p00.dx, p00.dy)
          ..lineTo(p01.dx, p01.dy)
          ..lineTo(p11.dx, p11.dy)
          ..lineTo(p10.dx, p10.dy)
          ..close();
        if (prob >= 0.14) {
          final tierIdx = _probabilityTierIndex(prob);
          final style = theme.tierAt(tierIdx);
          probPaint.color = Color(style.fillArgb).withValues(
            alpha: (style.fillAlpha * 0.92).clamp(0.06, 0.34),
          );
          canvas.drawPath(path, probPaint);
        }
        if (sample.night) canvas.drawPath(path, nightPaint);
        if (sample.grayline) canvas.drawPath(path, graylinePaint);
      }
    }

    if (forecast.hasOrigin) {
      final center = transform.latLngToScreen(
        forecast.originLat!,
        forecast.originLng!,
      );
      canvas.drawCircle(
        center,
        6.5,
        Paint()..color = Color(theme.originRingArgb),
      );
      canvas.drawCircle(
        center,
        4.2,
        Paint()..color = Color(theme.originCoreArgb),
      );
    }
  }

  static int _probabilityTierIndex(double prob) {
    if (prob >= 0.78) return 0;
    if (prob >= 0.60) return 1;
    if (prob >= 0.42) return 2;
    if (prob >= 0.26) return 3;
    return 4;
  }

  static double _wrapLng(double lng) {
    var v = (lng + 180.0) % 360.0;
    if (v < 0) v += 360.0;
    return v - 180.0;
  }

  @override
  bool shouldRepaint(covariant HfGraylineOverlayPainter old) =>
      old.forecast.bandName != forecast.bandName ||
      old.forecast.freqMhz != forecast.freqMhz ||
      old.forecast.originLat != forecast.originLat ||
      old.forecast.originLng != forecast.originLng ||
      !identical(old.forecast.hf, forecast.hf) ||
      old.atUtc != atUtc ||
      old.theme.id != theme.id ||
      old.mapType != mapType;
}
