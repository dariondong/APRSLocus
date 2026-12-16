class SatelliteSettings {
  final bool qsoOn;
  final String name;
  final int passIndex;
  final String tleText;
  final List<String> customTles;
  final String syncedAt;
  final bool mode;
  final String path;
  final String tone;
  final double upMhz;
  final double downMhz;
  final List<String> favorites;
  final bool autoDoppler;

  const SatelliteSettings({
    this.qsoOn = false,
    this.name = '',
    this.passIndex = 0,
    this.tleText = '',
    this.customTles = const [],
    this.syncedAt = '',
    this.mode = false,
    this.path = 'ARISS',
    this.tone = '',
    this.upMhz = 145.825,
    this.downMhz = 145.825,
    this.favorites = const [],
    this.autoDoppler = false,
  });
}
