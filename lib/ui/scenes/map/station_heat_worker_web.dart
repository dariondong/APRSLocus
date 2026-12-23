import 'dart:typed_data';

import '../../../domain/station/station_density.dart';

Future<Uint8List> buildDensityRgbaAsync(
  Float32List pts,
  DensityGridSpec grid,
  int blurWidth, {
  double worldWidth = 0,
}) =>
    Future<Uint8List>.value(
      StationDensity.buildRgba(
        pts,
        grid,
        blurWidth,
        worldWidth: worldWidth,
      ),
    );
