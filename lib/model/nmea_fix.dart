class NmeaFix {
  const NmeaFix({
    required this.at,
    required this.lat,
    required this.lng,
    required this.source,
    required this.raw,
    this.altM,
    this.speedKmh,
    this.courseDeg,
    this.hdop,
    this.satellites,
    this.fixQuality,
    this.accuracyM,
    this.utc,
    this.checksumValid = true,
  });

  final DateTime at;

  final double lat;
  final double lng;
  final double? altM;

  final double? speedKmh;

  final double? courseDeg;

  final double? hdop;

  final int? satellites;

  final int? fixQuality;

  final double? accuracyM;

  final DateTime? utc;

  final String source;

  final String raw;

  final bool checksumValid;
}
