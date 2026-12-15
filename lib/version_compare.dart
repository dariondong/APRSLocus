int compareVersions(String a, String b) {
  final sa = a.replaceAll(RegExp('^v'), '').split(RegExp(r'[._-]'));
  final sb = b.replaceAll(RegExp('^v'), '').split(RegExp(r'[._-]'));
  const letters = 'abcdefghijklmnopqrstuvwxyz';
  final len = sa.length > sb.length ? sa.length : sb.length;
  for (var i = 0; i < len; i++) {
    final hasA = i < sa.length;
    final hasB = i < sb.length;
    if (!hasA && hasB) return -1;
    if (hasA && !hasB) return 1;
    final x = sa[i];
    final y = sb[i];
    final xv = int.tryParse(x);
    final yv = int.tryParse(y);
    if (xv != null && yv != null) {
      if (xv != yv) return xv - yv;
    } else if (xv != null && yv == null) {
      return 1;
    } else if (xv == null && yv != null) {
      return -1;
    } else {
      final xl = x.isNotEmpty ? letters.indexOf(x[0]) : -1;
      final yl = y.isNotEmpty ? letters.indexOf(y[0]) : -1;
      if (xl != yl) return xl - yl;
    }
  }
  return 0;
}
