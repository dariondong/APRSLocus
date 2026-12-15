class AdifRecord {
  final String call;

  final DateTime timeOn;

  const AdifRecord({required this.call, required this.timeOn});
}

class AdifOptions {
  final String? mode;

  final bool subModeAprs;

  final String? band;

  final String? freq;

  final bool stripSsid;

  const AdifOptions({
    this.mode = 'PKT',
    this.subModeAprs = true,
    this.band,
    this.freq,
    this.stripSsid = false,
  });

  AdifOptions copyWith({
    Object? mode = _unset,
    bool? subModeAprs,
    Object? band = _unset,
    Object? freq = _unset,
    bool? stripSsid,
  }) => AdifOptions(
    mode: identical(mode, _unset) ? this.mode : mode as String?,
    subModeAprs: subModeAprs ?? this.subModeAprs,
    band: identical(band, _unset) ? this.band : band as String?,
    freq: identical(freq, _unset) ? this.freq : freq as String?,
    stripSsid: stripSsid ?? this.stripSsid,
  );

  static const _unset = Object();
}
