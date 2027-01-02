import 'dart:math' as math;

enum PropagationMode {
  tx('tx'),
  rx('rx');

  const PropagationMode(this.wireName);

  final String wireName;

  static PropagationMode fromWireName(String raw) {
    return switch (raw) {
      'tx' => PropagationMode.tx,
      'rx' => PropagationMode.rx,
      _ => throw FormatException('Unknown PropagationMode: $raw'),
    };
  }
}

enum PropagationBand {
  m6('6m', '6m', 50.62, false),
  m2('2m', '2m', 144.64, false),
  m125('1.25m', '1.25m', 223.50, false),
  cm70('70cm', '70cm', 431.04, false),
  cm33('33cm', '33cm', 915.00, false),
  cm23('23cm', '23cm', 1294.00, false),
  cm13('13cm', '13cm', 2400.00, false),
  hf3m('80m', '80m', 3.50, true, hamqslBand: '80m-40m'),
  hf7m('40m', '40m', 7.05, true, hamqslBand: '80m-40m'),
  hf14m('20m', '20m', 14.10, true, hamqslBand: '30m-20m'),
  hf21m('15m', '15m', 21.10, true, hamqslBand: '17m-15m'),
  hf29m('10m', '10m', 29.60, true, hamqslBand: '12m-10m');

  const PropagationBand(
    this.wireName,
    this.label,
    this.defaultFreqMhz,
    this.isHf, {
    this.hamqslBand,
  });

  final String wireName;
  final String label;
  final double defaultFreqMhz;
  final bool isHf;
  final String? hamqslBand;

  String get forecastBandName => hamqslBand ?? wireName;

  static const List<PropagationBand> vhfUhfBands = [
    m6,
    m2,
    m125,
    cm70,
    cm33,
    cm23,
    cm13,
  ];

  static const List<PropagationBand> hfBands = [
    hf3m,
    hf7m,
    hf14m,
    hf21m,
    hf29m,
  ];

  static PropagationBand fromWireName(String raw) {
    for (final band in values) {
      if (band.wireName == raw) return band;
    }
    return switch (raw) {
      '80m-40m' => hf7m,
      '30m-20m' => hf14m,
      '17m-15m' => hf21m,
      '12m-10m' => hf29m,
      _ => throw FormatException('Unknown PropagationBand: $raw'),
    };
  }
}

enum NoiseEnvironment {
  quietRural('quiet_rural', 53.6, 28.6),
  rural('rural', 67.2, 27.7),
  suburban('suburban', 72.5, 27.7),
  urban('urban', 76.8, 27.7);

  const NoiseEnvironment(this.wireName, this.c, this.d);

  final String wireName;
  final double c;
  final double d;

  double manMadeNoiseFigureDb(double freqMhz) {
    if (!freqMhz.isFinite || freqMhz <= 0) {
      throw RangeError.value(freqMhz, 'freqMhz', 'must be positive and finite');
    }
    return c - d * (math.log(freqMhz) / math.ln10);
  }

  static NoiseEnvironment fromWireName(String raw) {
    for (final env in values) {
      if (env.wireName == raw) return env;
    }
    throw FormatException('Unknown NoiseEnvironment: $raw');
  }
}

enum PropagationPalette {
  standard('standard'),
  colorblind('colorblind');

  const PropagationPalette(this.wireName);

  final String wireName;

  static PropagationPalette fromWireName(String raw) {
    return switch (raw) {
      'standard' => PropagationPalette.standard,
      'colorblind' => PropagationPalette.colorblind,
      _ => throw FormatException('Unknown PropagationPalette: $raw'),
    };
  }
}

class RxPowerTier {
  RxPowerTier({required this.maxWatts}) {
    if (!maxWatts.isFinite || maxWatts <= 0) {
      throw RangeError.value(maxWatts, 'maxWatts', 'must be positive and finite');
    }
  }

  final double maxWatts;

  double get maxDbm => 30.0 + 10.0 * (math.log(maxWatts) / math.ln10);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RxPowerTier && other.maxWatts == maxWatts;

  @override
  int get hashCode => maxWatts.hashCode;
}

class BandRfConfig {
  BandRfConfig({
    required this.freqMhz,
    required this.txPowerWatts,
    required this.antennaLengthCm,
    required this.txHeightM,
    required this.rxHeightM,
    required this.txGainDbi,
    required this.rxGainDbi,
    required this.cableLossDb,
    required this.rxSensitivityDbm,
    required this.noiseEnv,
  }) {
    if (!freqMhz.isFinite || freqMhz < 0.1 || freqMhz > 300000.0) {
      throw RangeError.value(freqMhz, 'freqMhz', 'must be in [0.1, 300000] MHz');
    }
    if (!txPowerWatts.isFinite || txPowerWatts <= 0 || txPowerWatts > 100000.0) {
      throw RangeError.value(
        txPowerWatts,
        'txPowerWatts',
        'must be in (0, 100000] W',
      );
    }
    if (!antennaLengthCm.isFinite ||
        antennaLengthCm < 0.1 ||
        antennaLengthCm > 100000.0) {
      throw RangeError.value(
        antennaLengthCm,
        'antennaLengthCm',
        'must be in [0.1, 100000] cm',
      );
    }
    if (!txHeightM.isFinite || txHeightM < 0.0 || txHeightM > 50000.0) {
      throw RangeError.value(txHeightM, 'txHeightM', 'must be in [0, 50000] m');
    }
    if (!rxHeightM.isFinite || rxHeightM < 0.0 || rxHeightM > 50000.0) {
      throw RangeError.value(rxHeightM, 'rxHeightM', 'must be in [0, 50000] m');
    }
    if (!txGainDbi.isFinite || txGainDbi < -30.0 || txGainDbi > 60.0) {
      throw RangeError.value(txGainDbi, 'txGainDbi', 'must be in [-30, 60] dBi');
    }
    if (!rxGainDbi.isFinite || rxGainDbi < -30.0 || rxGainDbi > 60.0) {
      throw RangeError.value(rxGainDbi, 'rxGainDbi', 'must be in [-30, 60] dBi');
    }
    if (!cableLossDb.isFinite || cableLossDb < 0.0 || cableLossDb > 100.0) {
      throw RangeError.value(cableLossDb, 'cableLossDb', 'must be in [0, 100] dB');
    }
    if (!rxSensitivityDbm.isFinite ||
        rxSensitivityDbm < -174.0 ||
        rxSensitivityDbm > 0.0) {
      throw RangeError.value(
        rxSensitivityDbm,
        'rxSensitivityDbm',
        'must be in [-174, 0] dBm',
      );
    }
  }

  static double wavelengthCm(double freqMhz) => 29979.2458 / freqMhz;

  static double quarterWaveCm(double freqMhz) {
    final raw = wavelengthCm(freqMhz) * 0.2375;
    return ((raw * 10.0).round() / 10.0).clamp(0.1, 100000.0).toDouble();
  }

  static double estimateGainDbiFromLength(double lengthCm, double freqMhz) {
    final lambdaCm = wavelengthCm(freqMhz);
    final ratio = lengthCm / lambdaCm;
    double gain;
    if (ratio < 0.2375) {
      gain = 20.0 * (math.log(math.max(0.02, ratio / 0.2375)) / math.ln10);
    } else if (ratio <= 0.5) {
      final t = (ratio - 0.2375) / (0.5 - 0.2375);
      gain = t * 2.15;
    } else if (ratio <= 0.625) {
      final t = (ratio - 0.5) / (0.625 - 0.5);
      gain = 2.15 + t * 1.05;
    } else {
      gain = 3.2 + 3.2 * (math.log(ratio / 0.625) / math.log(4.0));
    }
    final clamped = gain.clamp(-10.0, 12.0).toDouble();
    return (clamped * 10.0).round() / 10.0;
  }

  factory BandRfConfig.preset(PropagationBand band) {
    return switch (band) {
      PropagationBand.m6 => BandRfConfig(
          freqMhz: 50.62,
          txPowerWatts: 25.0,
          antennaLengthCm: 141.0,
          txHeightM: 5.0,
          rxHeightM: 1.5,
          txGainDbi: 0.0,
          rxGainDbi: 0.0,
          cableLossDb: 0.8,
          rxSensitivityDbm: -116.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.m2 => BandRfConfig(
          freqMhz: 144.64,
          txPowerWatts: 5.0,
          antennaLengthCm: 49.0,
          txHeightM: 3.0,
          rxHeightM: 1.5,
          txGainDbi: 0.0,
          rxGainDbi: 0.0,
          cableLossDb: 1.5,
          rxSensitivityDbm: -116.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.m125 => BandRfConfig(
          freqMhz: 223.50,
          txPowerWatts: 5.0,
          antennaLengthCm: 32.0,
          txHeightM: 3.0,
          rxHeightM: 1.5,
          txGainDbi: 0.0,
          rxGainDbi: 0.0,
          cableLossDb: 2.0,
          rxSensitivityDbm: -116.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.cm70 => BandRfConfig(
          freqMhz: 431.04,
          txPowerWatts: 5.0,
          antennaLengthCm: 35.0,
          txHeightM: 3.0,
          rxHeightM: 1.5,
          txGainDbi: 2.2,
          rxGainDbi: 0.0,
          cableLossDb: 2.5,
          rxSensitivityDbm: -116.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.cm33 => BandRfConfig(
          freqMhz: 915.00,
          txPowerWatts: 1.0,
          antennaLengthCm: 16.5,
          txHeightM: 3.0,
          rxHeightM: 1.5,
          txGainDbi: 2.2,
          rxGainDbi: 0.0,
          cableLossDb: 3.0,
          rxSensitivityDbm: -120.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.cm23 => BandRfConfig(
          freqMhz: 1294.00,
          txPowerWatts: 10.0,
          antennaLengthCm: 11.5,
          txHeightM: 5.0,
          rxHeightM: 1.5,
          txGainDbi: 2.2,
          rxGainDbi: 0.0,
          cableLossDb: 4.0,
          rxSensitivityDbm: -115.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.cm13 => BandRfConfig(
          freqMhz: 2400.00,
          txPowerWatts: 1.0,
          antennaLengthCm: 12.5,
          txHeightM: 5.0,
          rxHeightM: 1.5,
          txGainDbi: 4.3,
          rxGainDbi: 0.0,
          cableLossDb: 5.0,
          rxSensitivityDbm: -112.0,
          noiseEnv: NoiseEnvironment.suburban,
        ),
      PropagationBand.hf3m ||
      PropagationBand.hf7m ||
      PropagationBand.hf14m ||
      PropagationBand.hf21m ||
      PropagationBand.hf29m =>
        throw ArgumentError.value(band, 'band', 'BandRfConfig is VHF/UHF only'),
    };
  }

  final double freqMhz;
  final double txPowerWatts;
  final double antennaLengthCm;
  final double txHeightM;
  final double rxHeightM;
  final double txGainDbi;
  final double rxGainDbi;
  final double cableLossDb;
  final double rxSensitivityDbm;
  final NoiseEnvironment noiseEnv;

  double get txPowerDbm =>
      30.0 + 10.0 * (math.log(txPowerWatts) / math.ln10);

  double get effectiveRxSensitivityDbm {
    const double channelBandwidthHz = 12500.0;
    const double sinadMarginDb = 12.0;
    const double rxInternalNfDb = 6.0;
    final double thermalDbm =
        -174.0 + 10.0 * (math.log(channelBandwidthHz) / math.ln10);
    final double famDb = noiseEnv.manMadeNoiseFigureDb(freqMhz);
    final double extLinear = math.pow(10.0, famDb / 10.0).toDouble();
    final double intLinear = math.pow(10.0, rxInternalNfDb / 10.0).toDouble();
    final double totalNfDb =
        10.0 * (math.log(math.max(1.0, extLinear + intLinear - 1.0)) / math.ln10);
    final double noiseLimitedDbm = thermalDbm + totalNfDb + sinadMarginDb;
    return math.max(rxSensitivityDbm, noiseLimitedDbm);
  }

  BandRfConfig copyWith({
    double? freqMhz,
    double? txPowerWatts,
    double? antennaLengthCm,
    double? txHeightM,
    double? rxHeightM,
    double? txGainDbi,
    double? rxGainDbi,
    double? cableLossDb,
    double? rxSensitivityDbm,
    NoiseEnvironment? noiseEnv,
  }) {
    return BandRfConfig(
      freqMhz: freqMhz ?? this.freqMhz,
      txPowerWatts: txPowerWatts ?? this.txPowerWatts,
      antennaLengthCm: antennaLengthCm ?? this.antennaLengthCm,
      txHeightM: txHeightM ?? this.txHeightM,
      rxHeightM: rxHeightM ?? this.rxHeightM,
      txGainDbi: txGainDbi ?? this.txGainDbi,
      rxGainDbi: rxGainDbi ?? this.rxGainDbi,
      cableLossDb: cableLossDb ?? this.cableLossDb,
      rxSensitivityDbm: rxSensitivityDbm ?? this.rxSensitivityDbm,
      noiseEnv: noiseEnv ?? this.noiseEnv,
    );
  }

  Map<String, Object> toJson() => {
        'freqMhz': freqMhz,
        'txPowerWatts': txPowerWatts,
        'antennaLengthCm': antennaLengthCm,
        'txHeightM': txHeightM,
        'rxHeightM': rxHeightM,
        'txGainDbi': txGainDbi,
        'rxGainDbi': rxGainDbi,
        'cableLossDb': cableLossDb,
        'rxSensitivityDbm': rxSensitivityDbm,
        'noiseEnv': noiseEnv.wireName,
      };

  static BandRfConfig fromJson(Map<String, dynamic> map) {
    final freq = (map['freqMhz'] as num).toDouble();
    final rawLen = map['antennaLengthCm'] as num?;
    return BandRfConfig(
      freqMhz: freq,
      txPowerWatts: (map['txPowerWatts'] as num).toDouble(),
      antennaLengthCm:
          rawLen != null ? rawLen.toDouble() : quarterWaveCm(freq),
      txHeightM: (map['txHeightM'] as num).toDouble(),
      rxHeightM: (map['rxHeightM'] as num).toDouble(),
      txGainDbi: (map['txGainDbi'] as num).toDouble(),
      rxGainDbi: (map['rxGainDbi'] as num).toDouble(),
      cableLossDb: (map['cableLossDb'] as num).toDouble(),
      rxSensitivityDbm: (map['rxSensitivityDbm'] as num).toDouble(),
      noiseEnv: NoiseEnvironment.fromWireName(map['noiseEnv'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BandRfConfig &&
          other.freqMhz == freqMhz &&
          other.txPowerWatts == txPowerWatts &&
          other.antennaLengthCm == antennaLengthCm &&
          other.txHeightM == txHeightM &&
          other.rxHeightM == rxHeightM &&
          other.txGainDbi == txGainDbi &&
          other.rxGainDbi == rxGainDbi &&
          other.cableLossDb == cableLossDb &&
          other.rxSensitivityDbm == rxSensitivityDbm &&
          other.noiseEnv == noiseEnv;

  @override
  int get hashCode => Object.hash(
        freqMhz,
        txPowerWatts,
        antennaLengthCm,
        txHeightM,
        rxHeightM,
        txGainDbi,
        rxGainDbi,
        cableLossDb,
        rxSensitivityDbm,
        noiseEnv,
      );
}

class PropagationOverlayConfig {
  PropagationOverlayConfig({
    required this.vhfEnabled,
    required this.hfEnabled,
    required this.activeVhfBand,
    required this.activeHfBand,
    required this.mode,
    required this.opacity,
    required this.palette,
    required this.rxTiers,
    required this.perBandConfigs,
    required this.radiusKm,
    required this.timePercent,
    required this.locationPercent,
    required this.demUrlTemplate,
    this.stationElevationOverrideM,
  }) {
    if (activeVhfBand.isHf) {
      throw ArgumentError.value(activeVhfBand, 'activeVhfBand', 'must be VHF/UHF');
    }
    if (!activeHfBand.isHf) {
      throw ArgumentError.value(activeHfBand, 'activeHfBand', 'must be HF');
    }
    if (!opacity.isFinite || opacity < 0.05 || opacity > 0.85) {
      throw RangeError.value(opacity, 'opacity', 'must be in [0.05, 0.85]');
    }
    if (rxTiers.length < 2 || rxTiers.length > 6) {
      throw RangeError.value(rxTiers.length, 'rxTiers', 'must have 2..6 tiers');
    }
    for (var i = 1; i < rxTiers.length; i++) {
      if (rxTiers[i].maxWatts <= rxTiers[i - 1].maxWatts) {
        throw ArgumentError('rxTiers must be strictly ascending');
      }
    }
    for (final b in PropagationBand.vhfUhfBands) {
      if (!perBandConfigs.containsKey(b)) {
        throw ArgumentError('Missing BandRfConfig for ${b.wireName}');
      }
    }
    if (!radiusKm.isFinite || radiusKm < 1.0) {
      throw RangeError.value(radiusKm, 'radiusKm', 'must be >= 1 km');
    }
    if (!timePercent.isFinite || timePercent < 1.0 || timePercent > 50.0) {
      throw RangeError.value(timePercent, 'timePercent', 'must be in [1, 50]');
    }
    if (!locationPercent.isFinite ||
        locationPercent < 1.0 ||
        locationPercent > 99.0) {
      throw RangeError.value(
        locationPercent,
        'locationPercent',
        'must be in [1, 99]',
      );
    }
    if (demUrlTemplate.isEmpty) {
      throw ArgumentError.value(demUrlTemplate, 'demUrlTemplate', 'non-empty');
    }
    final elev = stationElevationOverrideM;
    if (elev != null && (!elev.isFinite || elev < -500.0 || elev > 100000.0)) {
      throw RangeError.value(
        elev,
        'stationElevationOverrideM',
        'must be in [-500, 100000] m',
      );
    }
  }

  static const String defaultDemUrlTemplate =
      'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png';

  static List<RxPowerTier> defaultRxTiers() => [
        RxPowerTier(maxWatts: 1.0),
        RxPowerTier(maxWatts: 5.0),
        RxPowerTier(maxWatts: 25.0),
        RxPowerTier(maxWatts: 50.0),
        RxPowerTier(maxWatts: 100.0),
      ];

  factory PropagationOverlayConfig.defaults() {
    return PropagationOverlayConfig(
      vhfEnabled: false,
      hfEnabled: false,
      activeVhfBand: PropagationBand.m2,
      activeHfBand: PropagationBand.hf14m,
      mode: PropagationMode.rx,
      opacity: 0.26,
      palette: PropagationPalette.standard,
      rxTiers: defaultRxTiers(),
      perBandConfigs: {
        for (final b in PropagationBand.vhfUhfBands) b: BandRfConfig.preset(b),
      },
      radiusKm: 80.0,
      timePercent: 50.0,
      locationPercent: 70.0,
      demUrlTemplate: defaultDemUrlTemplate,
      stationElevationOverrideM: null,
    );
  }

  final bool vhfEnabled;
  final bool hfEnabled;
  final PropagationBand activeVhfBand;
  final PropagationBand activeHfBand;
  final PropagationMode mode;
  final double opacity;
  final PropagationPalette palette;
  final List<RxPowerTier> rxTiers;
  final Map<PropagationBand, BandRfConfig> perBandConfigs;
  final double radiusKm;
  final double timePercent;
  final double locationPercent;
  final String demUrlTemplate;
  final double? stationElevationOverrideM;

  bool get anyEnabled => vhfEnabled || hfEnabled;

  BandRfConfig get activeBandConfig => perBandConfigs[activeVhfBand]!;

  PropagationOverlayConfig copyWith({
    bool? vhfEnabled,
    bool? hfEnabled,
    PropagationBand? activeVhfBand,
    PropagationBand? activeHfBand,
    PropagationMode? mode,
    double? opacity,
    PropagationPalette? palette,
    List<RxPowerTier>? rxTiers,
    Map<PropagationBand, BandRfConfig>? perBandConfigs,
    double? radiusKm,
    double? timePercent,
    double? locationPercent,
    String? demUrlTemplate,
    double? stationElevationOverrideM,
    bool clearStationElevationOverride = false,
  }) {
    return PropagationOverlayConfig(
      vhfEnabled: vhfEnabled ?? this.vhfEnabled,
      hfEnabled: hfEnabled ?? this.hfEnabled,
      activeVhfBand: activeVhfBand ?? this.activeVhfBand,
      activeHfBand: activeHfBand ?? this.activeHfBand,
      mode: mode ?? this.mode,
      opacity: opacity ?? this.opacity,
      palette: palette ?? this.palette,
      rxTiers: rxTiers ?? this.rxTiers,
      perBandConfigs: perBandConfigs ?? this.perBandConfigs,
      radiusKm: radiusKm ?? this.radiusKm,
      timePercent: timePercent ?? this.timePercent,
      locationPercent: locationPercent ?? this.locationPercent,
      demUrlTemplate: demUrlTemplate ?? this.demUrlTemplate,
      stationElevationOverrideM: clearStationElevationOverride
          ? null
          : (stationElevationOverrideM ?? this.stationElevationOverrideM),
    );
  }

  PropagationOverlayConfig withActiveBandConfig(BandRfConfig updated) {
    final next = Map<PropagationBand, BandRfConfig>.of(perBandConfigs);
    next[activeVhfBand] = updated;
    return copyWith(perBandConfigs: next);
  }

  Map<String, Object?> toJson() => {
        'vhfEnabled': vhfEnabled,
        'hfEnabled': hfEnabled,
        'activeVhfBand': activeVhfBand.wireName,
        'activeHfBand': activeHfBand.wireName,
        'mode': mode.wireName,
        'opacity': opacity,
        'palette': palette.wireName,
        'rxTiers': [for (final t in rxTiers) t.maxWatts],
        'perBandConfigs': {
          for (final entry in perBandConfigs.entries)
            entry.key.wireName: entry.value.toJson(),
        },
        'radiusKm': radiusKm,
        'timePercent': timePercent,
        'locationPercent': locationPercent,
        'demUrlTemplate': demUrlTemplate,
        if (stationElevationOverrideM != null)
          'stationElevationOverrideM': stationElevationOverrideM,
      };

  static PropagationOverlayConfig fromJson(Map<String, dynamic> map) {
    final rawTiers = (map['rxTiers'] as List<dynamic>)
        .map((v) => RxPowerTier(maxWatts: (v as num).toDouble()))
        .toList();
    final rawBands = map['perBandConfigs'] as Map<String, dynamic>;
    final perBand = <PropagationBand, BandRfConfig>{};
    for (final entry in rawBands.entries) {
      final band = PropagationBand.fromWireName(entry.key);
      perBand[band] = BandRfConfig.fromJson(
        entry.value as Map<String, dynamic>,
      );
    }
    for (final band in PropagationBand.vhfUhfBands) {
      perBand.putIfAbsent(band, () => BandRfConfig.preset(band));
    }
    final rawElev = map['stationElevationOverrideM'] as num?;
    return PropagationOverlayConfig(
      vhfEnabled: map['vhfEnabled'] as bool,
      hfEnabled: map['hfEnabled'] as bool,
      activeVhfBand: PropagationBand.fromWireName(map['activeVhfBand'] as String),
      activeHfBand: PropagationBand.fromWireName(map['activeHfBand'] as String),
      mode: PropagationMode.fromWireName(map['mode'] as String),
      opacity: (map['opacity'] as num).toDouble().clamp(0.05, 0.85).toDouble(),
      palette: PropagationPalette.fromWireName(map['palette'] as String),
      rxTiers: rawTiers,
      perBandConfigs: perBand,
      radiusKm: (map['radiusKm'] as num).toDouble(),
      timePercent: (map['timePercent'] as num).toDouble(),
      locationPercent: (map['locationPercent'] as num).toDouble(),
      demUrlTemplate: map['demUrlTemplate'] as String,
      stationElevationOverrideM: rawElev?.toDouble(),
    );
  }
}
