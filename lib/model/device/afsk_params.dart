class AfskParams {
  final int sampleRate;

  final double baud;

  final double markHz;

  final double spaceHz;

  final int txDelayMs;

  final int tailFlags;

  final double amplitude;

  const AfskParams({
    this.sampleRate = 22050,
    this.baud = 1200,
    this.markHz = 1200,
    this.spaceHz = 2200,
    this.txDelayMs = 300,
    this.tailFlags = 2,
    this.amplitude = 0.6,
  });

  double get samplesPerBit => sampleRate / baud;

  int get preambleFlags {
    final n = (txDelayMs / 1000.0 * baud / 8).ceil();
    return n < 4 ? 4 : n;
  }

  AfskParams copyWith({
    int? sampleRate,
    double? baud,
    double? markHz,
    double? spaceHz,
    int? txDelayMs,
    int? tailFlags,
    double? amplitude,
  }) =>
      AfskParams(
        sampleRate: sampleRate ?? this.sampleRate,
        baud: baud ?? this.baud,
        markHz: markHz ?? this.markHz,
        spaceHz: spaceHz ?? this.spaceHz,
        txDelayMs: txDelayMs ?? this.txDelayMs,
        tailFlags: tailFlags ?? this.tailFlags,
        amplitude: amplitude ?? this.amplitude,
      );

  Map<String, dynamic> toJson() => {
        'sampleRate': sampleRate,
        'baud': baud,
        'markHz': markHz,
        'spaceHz': spaceHz,
        'txDelayMs': txDelayMs,
        'tailFlags': tailFlags,
        'amplitude': amplitude,
      };

  static AfskParams fromJson(Object? j) {
    if (j is! Map) return const AfskParams();
    double d(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    int i(Object? v, int fallback) => v is num ? v.toInt() : fallback;
    return AfskParams(
      sampleRate: i(j['sampleRate'], 22050).clamp(8000, 192000),
      baud: d(j['baud'], 1200).clamp(300, 9600),
      markHz: d(j['markHz'], 1200).clamp(300, 4000),
      spaceHz: d(j['spaceHz'], 2200).clamp(300, 4000),
      txDelayMs: i(j['txDelayMs'], 300).clamp(0, 2550),
      tailFlags: i(j['tailFlags'], 2).clamp(1, 16),
      amplitude: d(j['amplitude'], 0.6).clamp(0.05, 1.0),
    );
  }
}
