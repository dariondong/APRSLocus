import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/radio/path_loss_colormap.dart';
import 'package:aprslocus/domain/radio/path_loss_grid.dart';
import 'package:aprslocus/model/propagation_overlay_settings.dart';

void main() {
  group('PathLossColormap', () {
    test('maps RX required power tiers and makes >max tier transparent', () {
      final rf = BandRfConfig.preset(PropagationBand.m2).copyWith(
        txGainDbi: 0.0,
        rxGainDbi: 0.0,
        cableLossDb: 0.0,
        rxSensitivityDbm: -120.0,
        noiseEnv: NoiseEnvironment.quietRural,
      );
      final effSens = rf.effectiveRxSensitivityDbm;
      final grid = PathLossGrid(
        originLat: 39.9,
        originLng: 116.4,
        originElevationM: 45.0,
        bounds: GeoBounds(south: 39.8, north: 40.0, west: 116.3, east: 116.5),
        cols: 2,
        rows: 2,
        freqMhz: 144.64,
        txHeightM: 10.0,
        rxHeightM: 2.0,
        radiusKm: 10.0,
        noiseEnv: NoiseEnvironment.quietRural,
        atmosphere: AtmosphereProfile.standard(DateTime.utc(2027, 1, 1)),
        lossDb: Float32List.fromList([
          25.0 - effSens,
          35.0 - effSens,
          45.0 - effSens,
          60.0 - effSens,
        ]),
      );
      final rgba = Uint8List(2 * 2 * 4);
      PathLossColormap.mapToRgba(
        grid: grid,
        rf: rf,
        mode: PropagationMode.rx,
        rxTiers: [
          RxPowerTier(maxWatts: 1.0),
          RxPowerTier(maxWatts: 5.0),
          RxPowerTier(maxWatts: 50.0),
        ],
        palette: PropagationPalette.standard,
        opacity: 0.45,
        outRgba: rgba,
      );
      expect(rgba[3], greaterThan(0));
      expect(rgba[7], greaterThan(0));
      expect(rgba[11], greaterThan(0));
      expect(rgba[15], 0);
    });

    test('builds expected RX legend labels', () {
      final tiers = PathLossColormap.legendTiers(
        mode: PropagationMode.rx,
        rxTiers: PropagationOverlayConfig.defaultRxTiers(),
        palette: PropagationPalette.standard,
      );
      expect(tiers.map((t) => t.label).toList(), [
        '≤1W',
        '1W–5W',
        '5W–25W',
        '25W–50W',
        '50W–100W',
      ]);
    });
  });
}
