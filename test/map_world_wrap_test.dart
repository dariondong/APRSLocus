import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/ui/scenes/map/station_density.dart';
import 'package:aprslocus/utils/map_math.dart';

void main() {
  test('worldCopyRange finds the wrapped copy across the seam', () {
    const w = 1024.0;
    // canonical copy sits far left; copy k=1 lands at 24 inside [-60, 200].
    expect(worldCopyRange(-1000, -60, 200, w), (1, 1));
    expect(worldCopyRange(100, -60, 200, w), (0, 0));
    // off screen to the right: empty range
    final off = worldCopyRange(500, -60, 200, w);
    expect(off.$1 > off.$2, isTrue);
    // viewport wider than one world sees k = -1, 0, 1
    expect(worldCopyRange(0, -1200, 1200, w), (-1, 1));
  });

  group('wrapLongitudeRange', () {
    test('plain interval is unchanged', () {
      final r = wrapLongitudeRange(-10, 10);
      expect(r.west, -10);
      expect(r.east, 10);
    });

    test('crossing the antimeridian yields west > east', () {
      final a = wrapLongitudeRange(170, 190);
      expect(a.west, 170);
      expect(a.east, closeTo(-170, 1e-9));
      final b = wrapLongitudeRange(-190, -170);
      expect(b.west, 170);
      expect(b.east, closeTo(-170, 1e-9));
      final c = wrapLongitudeRange(10, 350);
      expect(c.west, 10);
      expect(c.east, closeTo(-10, 1e-9));
    });

    test('span of at least 360 degrees becomes the full world', () {
      final r = wrapLongitudeRange(-200, 200);
      expect(r.west, -180);
      expect(r.east, 180);
      final full = wrapLongitudeRange(0, 360);
      expect(full.west, -180);
      expect(full.east, 180);
    });
  });

  group('StationDensity wrapped splat', () {
    test('point outside the grid is splatted through its world copy', () {
      const grid = DensityGridSpec(
        cols: 4,
        rows: 4,
        originX: 254,
        originY: 0,
        cell: 1,
      );
      // canonical x = 0; worldWidth 256 puts its copy at x = 256 inside grid.
      final pts = Float32List.fromList([0, 2]);
      final wrapped = StationDensity.splat(pts, grid, worldWidth: 256);
      expect(wrapped[1 * 4 + 1], closeTo(0.25, 1e-6));
      expect(wrapped[1 * 4 + 2], closeTo(0.25, 1e-6));
      expect(wrapped[2 * 4 + 1], closeTo(0.25, 1e-6));
      expect(wrapped[2 * 4 + 2], closeTo(0.25, 1e-6));

      final noWrap = StationDensity.splat(pts, grid);
      expect(noWrap.every((v) => v == 0), isTrue);
    });

    test('both copies are splatted when the grid covers both', () {
      const grid = DensityGridSpec(
        cols: 260,
        rows: 4,
        originX: 0,
        originY: 0,
        cell: 1,
      );
      final pts = Float32List.fromList([0, 2]);
      final f = StationDensity.splat(pts, grid, worldWidth: 256);
      expect(f[1 * 260 + 0], closeTo(0.25, 1e-6));
      expect(f[1 * 260 + 255], closeTo(0.25, 1e-6));
      expect(f[1 * 260 + 256], closeTo(0.25, 1e-6));
    });
  });
}
