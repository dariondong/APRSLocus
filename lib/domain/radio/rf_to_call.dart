class RfToCall {
  static const String apaloc = 'APALOC';

  static final RegExp pattern =
      RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');

  static final RegExp _wsRe = RegExp(r'\s+');

  static String? normalize(String raw) {
    final v = raw.trim().toUpperCase().replaceAll(_wsRe, '');
    if (v.isEmpty) return apaloc;
    if (!pattern.hasMatch(v)) return null;
    return v;
  }
}
