import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

class DensityGridSpec {
  final int cols, rows;
  final double originX, originY;
  final double cell;

  const DensityGridSpec({
    required this.cols,
    required this.rows,
    required this.originX,
    required this.originY,
    required this.cell,
  });

  double get worldWidth => cols * cell;
  double get worldHeight => rows * cell;

  bool covers(double left, double top, double right, double bottom) =>
      left >= originX &&
      top >= originY &&
      right <= originX + worldWidth &&
      bottom <= originY + worldHeight;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DensityGridSpec &&
          other.cols == cols &&
          other.rows == rows &&
          other.originX == originX &&
          other.originY == originY &&
          other.cell == cell;

  @override
  int get hashCode => Object.hash(cols, rows, originX, originY, cell);
}

class StationDensity {
  static const double cellScreenPx = 12.0;
  static const double margin = 0.35;
  static final Uint8List lut = _buildLut();

  static const List<int> _stops = [
    0xFF2563EB,
    0xFF06B6D4,
    0xFFFACC15,
    0xFFEF4444,
  ];

  static Uint8List _buildLut() {
    final out = Uint8List(256 * 4);
    for (var i = 0; i < 256; i++) {
      final u = i / 255.0;
      final t = math.sqrt(u);
      final x = t * (_stops.length - 1);
      final i0 = x.floor().clamp(0, _stops.length - 2);
      final f = x - i0;
      final c0 = _stops[i0];
      final c1 = _stops[i0 + 1];
      final r0 = (c0 >> 16) & 0xFF;
      final g0 = (c0 >> 8) & 0xFF;
      final b0 = c0 & 0xFF;
      final r1 = (c1 >> 16) & 0xFF;
      final g1 = (c1 >> 8) & 0xFF;
      final b1 = c1 & 0xFF;
      final r = (r0 + (r1 - r0) * f).round();
      final g = (g0 + (g1 - g0) * f).round();
      final b = (b0 + (b1 - b0) * f).round();
      final a = (t * 0.66 * 255).round();
      final o = i * 4;
      out[o] = (r * a / 255).round();
      out[o + 1] = (g * a / 255).round();
      out[o + 2] = (b * a / 255).round();
      out[o + 3] = a;
    }
    return out;
  }

  static int blurWidthForLevel(int level) =>
      level <= 0 ? 3 : (level == 1 ? 4 : 6);

  static DensityGridSpec specFor({
    required double left,
    required double top,
    required double right,
    required double bottom,
    required double cell,
    double margin = 0.35,
  }) {
    final vw = right - left;
    final vh = bottom - top;
    final l = left - vw * margin;
    final t = top - vh * margin;
    final r = right + vw * margin;
    final b = bottom + vh * margin;
    final originX = (l / cell).floor() * cell;
    final originY = (t / cell).floor() * cell;
    var cols = ((r - originX) / cell).ceil();
    var rows = ((b - originY) / cell).ceil();
    if (cols < 1) cols = 1;
    if (rows < 1) rows = 1;
    return DensityGridSpec(
      cols: cols,
      rows: rows,
      originX: originX,
      originY: originY,
      cell: cell,
    );
  }

  static Float32List splat(
    Float32List pts,
    DensityGridSpec grid, {
    double worldWidth = 0,
  }) {
    final out = Float32List(grid.cols * grid.rows);
    _splatInto(pts, grid, out, worldWidth: worldWidth);
    return out;
  }

  static void _splatInto(
    Float32List pts,
    DensityGridSpec grid,
    Float32List out, {
    double worldWidth = 0,
  }) {
    final cols = grid.cols;
    final rows = grid.rows;
    final cell = grid.cell;
    final ox = grid.originX;
    final oy = grid.originY;
    final worldW = grid.worldWidth;
    final worldH = grid.worldHeight;
    final copies = worldWidth > 0;
    final n = pts.length ~/ 2;
    for (var p = 0; p < n; p++) {
      final x = pts[p * 2];
      final y = pts[p * 2 + 1];
      if (!x.isFinite || !y.isFinite) continue;
      if (y < oy || y >= oy + worldH) continue;
      int k0;
      int k1;
      if (copies) {
        k0 = ((ox - x) / worldWidth).ceil();
        k1 = ((ox + worldW - x) / worldWidth).floor();
        if (k0 > k1) continue;
      } else {
        if (x < ox || x >= ox + worldW) continue;
        k0 = 0;
        k1 = 0;
      }
      for (var k = k0; k <= k1; k++) {
        final px = copies ? x + k * worldWidth : x;
        final fx = (px - ox) / cell - 0.5;
        final fy = (y - oy) / cell - 0.5;
        final ix = fx.floor();
        final iy = fy.floor();
        final tx = fx - ix;
        final ty = fy - iy;
        if (ix >= 0 && ix < cols) {
          if (iy >= 0 && iy < rows) {
            out[iy * cols + ix] += (1 - tx) * (1 - ty);
          }
          if (iy + 1 >= 0 && iy + 1 < rows) {
            out[(iy + 1) * cols + ix] += (1 - tx) * ty;
          }
        }
        if (ix + 1 >= 0 && ix + 1 < cols) {
          if (iy >= 0 && iy < rows) {
            out[iy * cols + ix + 1] += tx * (1 - ty);
          }
          if (iy + 1 >= 0 && iy + 1 < rows) {
            out[(iy + 1) * cols + ix + 1] += tx * ty;
          }
        }
      }
    }
  }

  static void blur(
    Float32List data,
    int cols,
    int rows,
    int width, {
    Float32List? tmp,
  }) {
    if (width <= 1 || cols <= 0 || rows <= 0) return;
    final len = cols * rows;
    final scratch =
        (tmp != null && tmp.length == len) ? tmp : Float32List(len);
    final inv = 1.0 / width;
    final h = (width - 1) ~/ 2;
    for (var pass = 0; pass < 3; pass++) {
      for (var y = 0; y < rows; y++) {
        final base = y * cols;
        var sum = 0.0;
        for (var k = 0; k < width; k++) {
          final idx = (-h + k).clamp(0, cols - 1);
          sum += data[base + idx];
        }
        scratch[base] = sum * inv;
        for (var x = 1; x < cols; x++) {
          final outIdx = (x - 1 - h).clamp(0, cols - 1);
          final inIdx = (x - h + width - 1).clamp(0, cols - 1);
          sum += data[base + inIdx] - data[base + outIdx];
          scratch[base + x] = sum * inv;
        }
      }
      for (var x = 0; x < cols; x++) {
        var sum = 0.0;
        for (var k = 0; k < width; k++) {
          final idx = (-h + k).clamp(0, rows - 1);
          sum += scratch[idx * cols + x];
        }
        data[x] = sum * inv;
        for (var y = 1; y < rows; y++) {
          final outIdx = (y - 1 - h).clamp(0, rows - 1);
          final inIdx = (y - h + width - 1).clamp(0, rows - 1);
          sum += scratch[inIdx * cols + x] - scratch[outIdx * cols + x];
          data[y * cols + x] = sum * inv;
        }
      }
    }
  }

  static Uint8List colorize(
    Float32List data,
    int cols,
    int rows,
    Uint8List lut, {
    Uint8List? out,
  }) {
    final len = cols * rows * 4;
    final dst = (out != null && out.length == len) ? out : Uint8List(len);
    dst.fillRange(0, len, 0);
    var max = 0.0;
    for (final v in data) {
      if (v > max) max = v;
    }
    if (max <= 0) return dst;
    final scale = 255.0 / max;
    final n = cols * rows;
    for (var i = 0; i < n; i++) {
      final v = data[i];
      if (v <= 0) continue;
      var idx = (v * scale).toInt();
      if (idx > 255) idx = 255;
      final lo = idx * 4;
      final o = i * 4;
      dst[o] = lut[lo];
      dst[o + 1] = lut[lo + 1];
      dst[o + 2] = lut[lo + 2];
      dst[o + 3] = lut[lo + 3];
    }
    return dst;
  }

  static Uint8List buildRgba(
    Float32List pts,
    DensityGridSpec grid,
    int blurWidth, {
    Float32List? field,
    Float32List? tmp,
    Uint8List? rgba,
    double worldWidth = 0,
  }) {
    final len = grid.cols * grid.rows;
    final Float32List f;
    if (field != null && field.length == len) {
      field.fillRange(0, len, 0);
      f = field;
    } else {
      f = Float32List(len);
    }
    _splatInto(pts, grid, f, worldWidth: worldWidth);
    blur(f, grid.cols, grid.rows, blurWidth, tmp: tmp);
    return colorize(f, grid.cols, grid.rows, lut, out: rgba);
  }
}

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
