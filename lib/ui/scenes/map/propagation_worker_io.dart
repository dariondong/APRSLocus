import 'dart:isolate';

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
  final demTransfer = TransferableTypedData.fromList([dem.elevationsM]);
  final demSouth = dem.bounds.south;
  final demNorth = dem.bounds.north;
  final demWest = dem.bounds.west;
  final demEast = dem.bounds.east;
  final demCols = dem.cols;
  final demRows = dem.rows;
  final validTimeMs = atmosphere.validTimeUtc.millisecondsSinceEpoch;
  final n0 = atmosphere.surfaceRefractivityN0;
  final dn = atmosphere.refractivityGradientDn;
  final hasInversion = atmosphere.hasInversion;
  final isStandardFallback = atmosphere.isStandardFallback;
  final noiseWire = noiseEnv.wireName;

  final result = await Isolate.run(() {
    final demBytes = demTransfer.materialize();
    final demElev = demBytes.asFloat32List(0, demCols * demRows);
    final localDem = DemElevationGrid(
      bounds: GeoBounds(
        south: demSouth,
        north: demNorth,
        west: demWest,
        east: demEast,
      ),
      cols: demCols,
      rows: demRows,
      elevationsM: demElev,
    );
    final localAtmo = AtmosphereProfile(
      validTimeUtc: DateTime.fromMillisecondsSinceEpoch(validTimeMs, isUtc: true),
      surfaceRefractivityN0: n0,
      refractivityGradientDn: dn,
      hasInversion: hasInversion,
      isStandardFallback: isStandardFallback,
    );
    final localNoise = NoiseEnvironment.fromWireName(noiseWire);
    final grid = PathLossEngine.computePathLossGrid(
      originLat: originLat,
      originLng: originLng,
      freqMhz: freqMhz,
      txHeightM: txHeightM,
      rxHeightM: rxHeightM,
      radiusKm: radiusKm,
      dem: localDem,
      atmosphere: localAtmo,
      timePercent: timePercent,
      locationPercent: locationPercent,
      noiseEnv: localNoise,
      originElevationOverrideM: originElevationOverrideM,
      azimuthCount: azimuthCount,
      radialSteps: radialSteps,
      radialGamma: radialGamma,
    );
    return (
      south: grid.bounds.south,
      north: grid.bounds.north,
      west: grid.bounds.west,
      east: grid.bounds.east,
      originElevationM: grid.originElevationM,
      azimuthCount: grid.azimuthCount,
      radialSteps: grid.radialSteps,
      radialGamma: grid.radialGamma,
      lossTransfer: TransferableTypedData.fromList([grid.radialLossDb]),
    );
  });

  final lossBytes = result.lossTransfer.materialize();
  final radialLossDb = lossBytes.asFloat32List(
    0,
    result.azimuthCount * result.radialSteps,
  );
  return PathLossGrid(
    originLat: originLat,
    originLng: originLng,
    originElevationM: result.originElevationM,
    bounds: GeoBounds(
      south: result.south,
      north: result.north,
      west: result.west,
      east: result.east,
    ),
    azimuthCount: result.azimuthCount,
    radialSteps: result.radialSteps,
    radialGamma: result.radialGamma,
    freqMhz: freqMhz,
    txHeightM: txHeightM,
    rxHeightM: rxHeightM,
    radiusKm: radiusKm,
    noiseEnv: noiseEnv,
    atmosphere: atmosphere,
    radialLossDb: radialLossDb,
  );
}
