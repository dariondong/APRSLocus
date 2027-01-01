import '../../../domain/radio/path_loss_engine.dart';
import '../../../domain/radio/path_loss_grid.dart';
import '../../../model/propagation_overlay_settings.dart';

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
  NoiseEnvironment noiseEnv = NoiseEnvironment.suburban,
  double? originElevationOverrideM,
  int azimuthCount = 360,
  int radialSteps = 160,
  double radialGamma = PathLossEngine.defaultRadialGamma,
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
    noiseEnv: noiseEnv,
    originElevationOverrideM: originElevationOverrideM,
    azimuthCount: azimuthCount,
    radialSteps: radialSteps,
    radialGamma: radialGamma,
  );
}
