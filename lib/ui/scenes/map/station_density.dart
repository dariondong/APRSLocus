import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../domain/station/station_density.dart';

export '../../../domain/station/station_density.dart';

Future<ui.Image> densityImageFromRgba(Uint8List rgba, int w, int h) {
  final c = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    rgba,
    w,
    h,
    ui.PixelFormat.rgba8888,
    c.complete,
  );
  return c.future;
}

void paintDensityImage(
  ui.Canvas canvas,
  ui.Image image,
  ui.Offset origin,
  ui.Offset ex,
  ui.Offset ey, {
  double opacity = 1,
}) {
  if (opacity <= 0.001) return;
  final w = image.width.toDouble();
  final h = image.height.toDouble();
  if (w <= 0 || h <= 0) return;
  final m = Float64List(16);
  m[0] = ex.dx / w;
  m[1] = ex.dy / w;
  m[4] = ey.dx / h;
  m[5] = ey.dy / h;
  m[10] = 1;
  m[12] = origin.dx;
  m[13] = origin.dy;
  m[15] = 1;
  final a = (opacity.clamp(0.0, 1.0) * 255).round();
  canvas.save();
  canvas.transform(m);
  canvas.drawImage(
    image,
    ui.Offset.zero,
    ui.Paint()
      ..filterQuality = ui.FilterQuality.low
      ..color = ui.Color.fromARGB(a, 255, 255, 255),
  );
  canvas.restore();
}

void paintDensityLayer(
  ui.Canvas canvas,
  ui.Image? image,
  DensityGridSpec? grid,
  ui.Image? previousImage,
  DensityGridSpec? previousGrid,
  double transition,
  ui.Offset Function(double wx, double wy) worldToScreen,
) {
  if (image == null || grid == null) return;
  final t = transition.clamp(0.0, 1.0);
  if (previousImage != null && previousGrid != null && t < 1) {
    _paintGrid(canvas, previousImage, previousGrid, 1 - t, worldToScreen);
    if (t > 0) _paintGrid(canvas, image, grid, t, worldToScreen);
  } else {
    _paintGrid(canvas, image, grid, t, worldToScreen);
  }
}

void _paintGrid(
  ui.Canvas canvas,
  ui.Image image,
  DensityGridSpec grid,
  double opacity,
  ui.Offset Function(double wx, double wy) worldToScreen,
) {
  final origin = worldToScreen(grid.originX, grid.originY);
  final ex = worldToScreen(grid.originX + grid.worldWidth, grid.originY) - origin;
  final ey = worldToScreen(grid.originX, grid.originY + grid.worldHeight) - origin;
  paintDensityImage(canvas, image, origin, ex, ey, opacity: opacity);
}
