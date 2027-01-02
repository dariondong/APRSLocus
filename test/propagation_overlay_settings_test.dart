import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/propagation_overlay_settings.dart';

void main() {
  group('PropagationOverlayConfig', () {
    test('defaults round-trip through JSON with all 7 VHF/UHF/SHF bands', () {
      final cfg = PropagationOverlayConfig.defaults().copyWith(
        stationElevationOverrideM: 128.5,
      );
      final decoded = PropagationOverlayConfig.fromJson(cfg.toJson());
      expect(decoded.vhfEnabled, cfg.vhfEnabled);
      expect(decoded.hfEnabled, cfg.hfEnabled);
      expect(decoded.activeVhfBand, cfg.activeVhfBand);
      expect(decoded.activeHfBand, cfg.activeHfBand);
      expect(decoded.mode, cfg.mode);
      expect(decoded.opacity, cfg.opacity);
      expect(decoded.palette, cfg.palette);
      expect(decoded.rxTiers, cfg.rxTiers);
      expect(decoded.radiusKm, cfg.radiusKm);
      expect(decoded.stationElevationOverrideM, 128.5);
      expect(decoded.activeBandConfig, cfg.activeBandConfig);
      for (final b in PropagationBand.vhfUhfBands) {
        expect(decoded.perBandConfigs.containsKey(b), isTrue);
      }
    });

    test('estimates realistic gain from antenna length', () {
      final shortWhip = BandRfConfig.estimateGainDbiFromLength(15.0, 144.64);
      final quarterWave = BandRfConfig.estimateGainDbiFromLength(49.0, 144.64);
      final fiveEighths = BandRfConfig.estimateGainDbiFromLength(130.0, 144.64);
      expect(shortWhip, lessThan(-5.0));
      expect(quarterWave, closeTo(0.0, 0.3));
      expect(fiveEighths, greaterThan(2.5));
    });

    test('rejects non-ascending rxTiers', () {
      final cfg = PropagationOverlayConfig.defaults();
      expect(
        () => cfg.copyWith(
          rxTiers: [
            RxPowerTier(maxWatts: 5.0),
            RxPowerTier(maxWatts: 5.0),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('allows wide frequency, height, and radius while rejecting non-physical values', () {
      final preset = BandRfConfig.preset(PropagationBand.m2);
      final hfCustom = preset.copyWith(
        freqMhz: 7.05,
        txPowerWatts: 100.0,
        txHeightM: 0.0,
        antennaLengthCm: 1000.0,
      );
      expect(hfCustom.freqMhz, 7.05);
      final wideCfg = PropagationOverlayConfig.defaults().copyWith(
        radiusKm: 15000.0,
        stationElevationOverrideM: 3650.0,
      );
      expect(wideCfg.radiusKm, 15000.0);

      expect(() => preset.copyWith(txPowerWatts: 0.0), throwsRangeError);
      expect(() => preset.copyWith(txPowerWatts: 200000.0), throwsRangeError);
      expect(() => preset.copyWith(freqMhz: 0.05), throwsRangeError);
      expect(() => preset.copyWith(antennaLengthCm: 0.05), throwsRangeError);
    });

    test('ITU-R P.372-17 noise degrades effective RX sensitivity in urban 2m', () {
      final quiet = BandRfConfig.preset(PropagationBand.m2)
          .copyWith(noiseEnv: NoiseEnvironment.quietRural);
      final urban = BandRfConfig.preset(PropagationBand.m2)
          .copyWith(noiseEnv: NoiseEnvironment.urban);
      expect(
        urban.effectiveRxSensitivityDbm,
        greaterThan(quiet.effectiveRxSensitivityDbm + 5.0),
      );
    });

    test('lists 3M/7M/14M/21M/29M HF bands and decodes legacy wire names', () {
      expect(
        PropagationBand.hfBands.map((b) => b.label).toList(),
        ['80m', '40m', '20m', '15m', '10m'],
      );
      expect(PropagationBand.hf3m.forecastBandName, '80m-40m');
      expect(PropagationBand.hf7m.forecastBandName, '80m-40m');
      expect(PropagationBand.hf14m.forecastBandName, '30m-20m');
      expect(PropagationBand.hf21m.forecastBandName, '17m-15m');
      expect(PropagationBand.hf29m.forecastBandName, '12m-10m');
      expect(PropagationBand.fromWireName('80m-40m'), PropagationBand.hf7m);
      expect(PropagationBand.fromWireName('30m-20m'), PropagationBand.hf14m);
      expect(PropagationBand.fromWireName('17m-15m'), PropagationBand.hf21m);
      expect(PropagationBand.fromWireName('12m-10m'), PropagationBand.hf29m);
    });
  });
}
