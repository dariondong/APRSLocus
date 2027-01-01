import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/radio/path_loss_engine.dart';
import 'package:aprslocus/domain/radio/path_loss_grid.dart';

void main() {
  group('PathLossEngine', () {
    test('standard atmosphere refractivity and k-factor', () {
      final atmo = AtmosphereProfile.standard(DateTime.utc(2027, 1, 1));
      expect(atmo.kFactor, closeTo(1.333, 0.01));
      expect(atmo.condition, TropoCondition.standard);
    });

    test('filters below-ground pressure levels on high plateau', () {
      final profile = PathLossEngine.computeAtmosphereProfile(
        validTimeUtc: DateTime.utc(2027, 1, 1, 12),
        groundElevationM: 3659.0,
        surfacePressureHpa: 652.0,
        surfaceTempC: 5.0,
        surfaceRhPct: 30.0,
        upperLevels: [
          PressureLevelSample(
            pressureHpa: 1000.0,
            geopotentialHeightM: 120.0,
            temperatureC: 25.0,
            relativeHumidityPct: 70.0,
          ),
          PressureLevelSample(
            pressureHpa: 850.0,
            geopotentialHeightM: 1500.0,
            temperatureC: 18.0,
            relativeHumidityPct: 50.0,
          ),
          PressureLevelSample(
            pressureHpa: 600.0,
            geopotentialHeightM: 4350.0,
            temperatureC: -1.0,
            relativeHumidityPct: 35.0,
          ),
          PressureLevelSample(
            pressureHpa: 500.0,
            geopotentialHeightM: 5650.0,
            temperatureC: -10.0,
            relativeHumidityPct: 25.0,
          ),
        ],
      );
      expect(profile.surfaceRefractivityN0, inInclusiveRange(180.0, 260.0));
      expect(profile.refractivityGradientDn, inInclusiveRange(10.0, 60.0));
      expect(profile.hasInversion, isFalse);
    });

    test('mountain obstacle increases diffraction loss over flat terrain', () {
      final atmo = AtmosphereProfile.standard(DateTime.utc(2027, 1, 1));
      final flat = Float32List(21);
      final mountain = Float32List(21);
      mountain[10] = 500.0;

      final flatLoss = PathLossEngine.computePathLossDb(
        freqMhz: 144.64,
        distanceKm: 20.0,
        txHeightM: 10.0,
        rxHeightM: 2.0,
        profileElevM: flat,
        atmosphere: atmo,
        timePercent: 50.0,
        locationPercent: 50.0,
      );
      final blockedLoss = PathLossEngine.computePathLossDb(
        freqMhz: 144.64,
        distanceKm: 20.0,
        txHeightM: 10.0,
        rxHeightM: 2.0,
        profileElevM: mountain,
        atmosphere: atmo,
        timePercent: 50.0,
        locationPercent: 50.0,
      );
      expect(blockedLoss, greaterThan(flatLoss + 15.0));
    });

    test('computes valid PathLossGrid over flat DEM', () {
      final bounds = PathLossEngine.boundsForRadius(39.9, 116.4, 30.0);
      final dem = DemElevationGrid(
        bounds: bounds,
        cols: 16,
        rows: 16,
        elevationsM: Float32List(16 * 16),
      );
      final grid = PathLossEngine.computePathLossGrid(
        originLat: 39.9,
        originLng: 116.4,
        freqMhz: 144.64,
        txHeightM: 10.0,
        rxHeightM: 2.0,
        radiusKm: 30.0,
        dem: dem,
        atmosphere: AtmosphereProfile.standard(DateTime.utc(2027, 1, 1)),
        timePercent: 50.0,
        locationPercent: 50.0,
        gridSize: 32,
        azimuthCount: 36,
        radialSteps: 16,
      );
      final nearLoss = grid.sampleLossDb(39.91, 116.4);
      final farLoss = grid.sampleLossDb(40.10, 116.4);
      expect(nearLoss, isNotNull);
      expect(farLoss, isNotNull);
      expect(farLoss!, greaterThan(nearLoss!));
    });
  });
}
