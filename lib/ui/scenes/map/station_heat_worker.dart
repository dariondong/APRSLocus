import 'dart:typed_data';

import '../../../domain/station/station_density.dart';
import 'station_heat_worker_web.dart'
    if (dart.library.io) 'station_heat_worker_io.dart' as impl;

Future<Uint8List> buildDensityRgbaAsync(
  Float32List pts,
  DensityGridSpec grid,
  int blurWidth, {
  double worldWidth = 0,
}) =>
    impl.buildDensityRgbaAsync(
      pts,
      grid,
      blurWidth,
      worldWidth: worldWidth,
    );
