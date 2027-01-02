import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/radio/path_loss_colormap.dart';
import 'package:aprslocus/domain/radio/path_loss_engine.dart';
import 'package:aprslocus/domain/radio/path_loss_grid.dart';
import 'package:aprslocus/model/propagation_overlay_settings.dart';

void main() {
  group('PathLossColormap', () {
    test('renders tight-fit stepped coverage and vector contours', () {
      final rf = BandRfConfig.preset(PropagationBand.m2).copyWith(
        txGainDbi: 0.0,
        rxGainDbi: 0.0,
        cableLossDb: 0.0,
        rxSensitivityDbm: -120.0,
        noiseEnv: NoiseEnvironment.quietRural,
      );
      final effSens = rf.effectiveRxSensitivityDbm;
      const azCount = 36;
      const rSteps = 20;
      final radialLoss = Float32List(azCount * rSteps);
      for (var az = 0; az < azCount; az++) {
        for (var s = 0; s < rSteps; s++) {
          final db = 20.0 + s * 4.5 - effSens;
          radialLoss[az * rSteps + s] = db;
        }
      }
      final bounds = PathLossEngine.boundsForRadius(39.9, 116.4, 80.0);
      final grid = PathLossGrid(
        originLat: 39.9,
        originLng: 116.4,
        originElevationM: 45.0,
        bounds: bounds,
        azimuthCount: azCount,
        radialSteps: rSteps,
        radialGamma: 1.5,
        freqMhz: 144.64,
        txHeightM: 10.0,
        rxHeightM: 2.0,
        radiusKm: 80.0,
        noiseEnv: NoiseEnvironment.quietRural,
        atmosphere: AtmosphereProfile.standard(DateTime.utc(2027, 1, 1)),
        radialLossDb: radialLoss,
      );
      final theme = PropagationVisualTheme.plumOrchidBlushLight();
      final rendered = PathLossColormap.renderSteppedCoverage(
        grid: grid,
        rf: rf,
        mode: PropagationMode.rx,
        rxTiers: [
          RxPowerTier(maxWatts: 1.0),
          RxPowerTier(maxWatts: 5.0),
          RxPowerTier(maxWatts: 50.0),
        ],
        theme: theme,
        rasterSize: 64,
        contourGridSize: 48,
      );
      expect(rendered.width, 64);
      expect(rendered.height, 64);
      expect(rendered.rgba.length, 64 * 64 * 4);
      expect(rendered.bounds.latSpan, lessThan(bounds.latSpan));
      expect(rendered.contours, isNotEmpty);
      expect(rendered.contours.any((c) => c.latLngSegments.isNotEmpty), isTrue);
      expect(rendered.theme.id, theme.id);
      final centerIdx = (32 * 64 + 32) * 4;
      expect(rendered.rgba[centerIdx + 3], greaterThan(0));
      expect(rendered.rgba[3], 0);
    });

    test('builds expected RX legend labels from data-driven theme', () {
      final tiers = PathLossColormap.legendTiers(
        mode: PropagationMode.rx,
        rxTiers: PropagationOverlayConfig.defaultRxTiers(),
        theme: PropagationVisualTheme.plumOrchidBlushLight(),
      );
      expect(tiers.map((t) => t.label).toList(), [
        '≤1W',
        '1W–5W',
        '5W–25W',
        '25W–50W',
        '50W–100W',
      ]);
      expect(tiers[0].isDashed, isFalse);
      expect(tiers[3].isDashed, isTrue);
      expect(tiers[4].isDashed, isTrue);
      expect(tiers[0].fillAlpha, greaterThan(tiers[4].fillAlpha));
    });

    test('round-trips custom PropagationVisualTheme JSON and basemap presets',
        () {
      final dark = PropagationVisualTheme.forBasemap(darkBasemap: true);
      expect(dark.blendMode, PropagationBlendMode.screen);
      expect(dark.contourCasing, isTrue);

      final restored = PropagationVisualTheme.fromJson(dark.toJson());
      expect(restored.id, dark.id);
      expect(restored.blendMode, dark.blendMode);
      expect(restored.contourCasing, dark.contourCasing);
      expect(restored.tiers.length, dark.tiers.length);
      expect(restored.tiers.first.fillRgb, dark.tiers.first.fillRgb);
      expect(restored.tiers.last.dashLength, dark.tiers.last.dashLength);
    });
  });
}
