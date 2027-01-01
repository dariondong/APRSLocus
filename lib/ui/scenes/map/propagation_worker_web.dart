import '../../../domain/radio/path_loss_engine.dart';
import '../../../domain/radio/path_loss_grid.dart';

Future<PathLossGrid> computePathLossGridAsync({
  required double originLat,
  required double originLng,
  required double freqMhz,
  required double txHeightM,
  required double rxHeightM,
  required double radiusKm,
  required DemElevationGrid dem,
  required AtmosphereProfile atmosphere,
  required double timePercent,
  required double locationPercent,
  int gridSize = 180,
  int azimuthCount = 180,
  int radialSteps = 90,
}) async {
  return PathLossEngine.computePathLossGrid(
    originLat: originLat,
    originLng: originLng,
    freqMhz: freqMhz,
    txHeightM: txHeightM,
    rxHeightM: rxHeightM,
    radiusKm: radiusKm,
    dem: dem,
    atmosphere: atmosphere,
    timePercent: timePercent,
    locationPercent: locationPercent,
    gridSize: gridSize,
    azimuthCount: azimuthCount,
    radialSteps: radialSteps,
  );
}
