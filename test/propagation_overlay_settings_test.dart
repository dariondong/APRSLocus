import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/propagation_overlay_settings.dart';

void main() {
  group('PropagationOverlayConfig', () {
    test('defaults round-trip through JSON', () {
      final cfg = PropagationOverlayConfig.defaults();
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
      expect(decoded.activeBandConfig, cfg.activeBandConfig);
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

    test('rejects invalid power and frequency', () {
      final preset = BandRfConfig.preset(PropagationBand.m2);
      expect(() => preset.copyWith(txPowerWatts: 0.0), throwsRangeError);
      expect(() => preset.copyWith(txPowerWatts: 2500.0), throwsRangeError);
      expect(() => preset.copyWith(freqMhz: 10.0), throwsRangeError);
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
  });
}
