class DeviceSources {
  static const String aprsIs = 'aprsis';
  static const String tnc = 'tnc';
  static const String audio = 'audio';
  static const String pkwdwpl = 'pkwdwpl';
  static const String k10 = 'k10';
  static const String k10History = 'k10-history';
  static const String nmeaGps = 'spp';
  static const String box = 'box';
  static const String acn = 'acn';
  static const Set<String> txCapableSources = {
    aprsIs,
    acn,
    tnc,
    audio,
    k10,
  };
  static bool canTransmit(String src) => txCapableSources.contains(src);
}
