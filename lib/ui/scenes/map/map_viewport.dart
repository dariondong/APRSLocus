import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter/foundation.dart' show ValueNotifier;

import '../../../utils/coord.dart';
import '../../../utils/map_math.dart';

class MapViewport {
  final double zoom;
  final Offset pan;
  final double rot;
  final double rotCos;
  final double rotSin;

  MapViewport({
    required this.zoom,
    required this.pan,
    this.rot = 0.0,
  }) : rotCos = rot == 0 ? 1.0 : math.cos(rot),
       rotSin = rot == 0 ? 0.0 : math.sin(rot);

  MapViewport copyWith({
    double? zoom,
    Offset? pan,
    double? rot,
  }) => MapViewport(
    zoom: zoom ?? this.zoom,
    pan: pan ?? this.pan,
    rot: rot ?? this.rot,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapViewport &&
          other.zoom == zoom &&
          other.pan == pan &&
          other.rot == rot;

  @override
  int get hashCode => Object.hash(zoom, pan, rot);
}

class MapViewportController extends ValueNotifier<MapViewport> {
  MapViewportController(super.value);

  void panBy(Offset delta) {
    if (delta == Offset.zero) return;
    value = value.copyWith(pan: value.pan + delta);
  }

  void setView(double zoom, Offset pan) {
    if (value.zoom == zoom && value.pan == pan) return;
    value = value.copyWith(zoom: zoom, pan: pan);
  }

  void setPan(Offset pan) {
    if (value.pan == pan) return;
    value = value.copyWith(pan: pan);
  }

  void setRotation(double rot) {
    if (value.rot == rot) return;
    value = value.copyWith(rot: rot);
  }
}

class MapTransform {
  static const double baseLat = 39.9042;
  static const double baseLng = 116.4074;
  static final (double, double) gcjBase = Gcj.wgsToGcj(baseLat, baseLng);

  final MapViewport viewport;
  final MapType mapType;
  final Size size;
  final bool isGcjTile;
  final bool wrapWorld;
  final MapProjection proj;
  final (double, double) projBase;
  final double scale;
  final double worldWidthPx;
  final Offset basePx0;
  final double originX;
  final double originY;

  MapTransform._({
    required this.viewport,
    required this.mapType,
    required this.size,
    required this.isGcjTile,
    required this.wrapWorld,
    required this.proj,
    required this.projBase,
    required this.scale,
    required this.worldWidthPx,
    required this.basePx0,
    required this.originX,
    required this.originY,
  });

  factory MapTransform({
    required MapViewport viewport,
    required MapType mapType,
    required Size size,
  }) {
    final isGcjTile = isGcjMapType(mapType);
    final wrapWorld = !isBaiduMapType(mapType);
    final proj = projectionFor(mapType);
    final projBase = isGcjTile ? gcjBase : (baseLat, baseLng);
    final scale = math.pow(2, viewport.zoom).toDouble();
    final basePx0 = proj.latLngToPx(projBase.$1, projBase.$2, 0);
    return MapTransform._(
      viewport: viewport,
      mapType: mapType,
      size: size,
      isGcjTile: isGcjTile,
      wrapWorld: wrapWorld,
      proj: proj,
      projBase: projBase,
      scale: scale,
      worldWidthPx: 256.0 * scale,
      basePx0: basePx0,
      originX: size.width * 0.5 + viewport.pan.dx - basePx0.dx * scale,
      originY: size.height * 0.5 + viewport.pan.dy - basePx0.dy * scale,
    );
  }

  static Offset projectWorld0(double lat, double lng, MapType mapType) {
    final g = isGcjMapType(mapType) ? Gcj.wgsToGcj(lat, lng) : (lat, lng);
    return projectionFor(mapType).latLngToPx(g.$1, g.$2, 0);
  }

  static Offset panFor(double lat, double lng, double zoom, MapType mapType) {
    final isGcj = isGcjMapType(mapType);
    final proj = projectionFor(mapType);
    final base = isGcj ? gcjBase : (baseLat, baseLng);
    final basePx0 = proj.latLngToPx(base.$1, base.$2, 0);
    final p0 = projectWorld0(lat, lng, mapType);
    final scale = math.pow(2, zoom).toDouble();
    return (basePx0 - p0) * scale;
  }

  Offset world0ToCanvas(double wx0, double wy0) =>
      Offset(wx0 * scale + originX, wy0 * scale + originY);

  Offset spin(Offset p) {
    final c = size.center(Offset.zero);
    final d = p - c;
    return Offset(
      c.dx + d.dx * viewport.rotCos - d.dy * viewport.rotSin,
      c.dy + d.dx * viewport.rotSin + d.dy * viewport.rotCos,
    );
  }

  Offset world0ToScreen(double wx0, double wy0) {
    final p = world0ToCanvas(wx0, wy0);
    return viewport.rot == 0 ? p : spin(p);
  }

  Offset latLngToCanvas(double lat, double lng) {
    final p0 = projectWorld0(lat, lng, mapType);
    return world0ToCanvas(p0.dx, p0.dy);
  }

  Offset latLngToScreen(double lat, double lng) {
    final raw = latLngToCanvas(lat, lng);
    return viewport.rot == 0 ? raw : spin(raw);
  }

  (double, double) screenToLatLng(
    Offset screen, {
    required bool preferGcjDatum,
  }) {
    final c = basePx0 * scale;
    final p = Offset(
      screen.dx + c.dx - size.width / 2 - viewport.pan.dx,
      screen.dy + c.dy - size.height / 2 - viewport.pan.dy,
    );
    final g = proj.pxToLatLng(p, viewport.zoom);
    if (isGcjTile) {
      if (preferGcjDatum) return (g.$1, wrapLng(g.$2));
      final w = Gcj.gcjToWgs(g.$1, g.$2);
      return (w.$1, wrapLng(w.$2));
    }
    return (g.$1, wrapLng(g.$2));
  }

  (double, double) pageToLatLng(
    Offset pagePoint, {
    required bool preferGcjDatum,
  }) {
    if (viewport.rot == 0) {
      return screenToLatLng(pagePoint, preferGcjDatum: preferGcjDatum);
    }
    final c = size.center(Offset.zero);
    final d = pagePoint - c;
    return screenToLatLng(
      Offset(
        c.dx + d.dx * viewport.rotCos + d.dy * viewport.rotSin,
        c.dy - d.dx * viewport.rotSin + d.dy * viewport.rotCos,
      ),
      preferGcjDatum: preferGcjDatum,
    );
  }

  Offset canvasToPage(Offset local, double diag) {
    if (viewport.rot == 0 || diag <= 0) return local;
    final c = Offset(diag / 2, diag / 2);
    final d = local - c;
    final spun = Offset(
      c.dx + d.dx * viewport.rotCos - d.dy * viewport.rotSin,
      c.dy + d.dx * viewport.rotSin + d.dy * viewport.rotCos,
    );
    return size.center(Offset.zero) + (spun - c);
  }
}
