import 'dart:isolate';
import 'dart:typed_data';

import '../../../domain/station/station_density.dart';

Future<Uint8List> buildDensityRgbaAsync(
  Float32List pts,
  DensityGridSpec grid,
  int blurWidth, {
  double worldWidth = 0,
}) async {
  final packed = TransferableTypedData.fromList([pts]);
  final result = await Isolate.run<TransferableTypedData>(() {
    final localPts = packed.materialize().asFloat32List();
    final rgba = StationDensity.buildRgba(
      localPts,
      grid,
      blurWidth,
      worldWidth: worldWidth,
    );
    return TransferableTypedData.fromList([rgba]);
  });
  return result.materialize().asUint8List();
}
