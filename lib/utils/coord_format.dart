import 'coord.dart';

enum CoordFormat {
  dec,

  dm,

  dms,
}

CoordFormat coordFormatOf(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'dm':
      return CoordFormat.dm;
    case 'dms':
      return CoordFormat.dms;
  }
  return CoordFormat.dec;
}

String coordFormatName(CoordFormat f) {
  switch (f) {
    case CoordFormat.dm:
      return 'dm';
    case CoordFormat.dms:
      return 'dms';
    case CoordFormat.dec:
      return 'dec';
  }
}

String fmtLat(double lat, CoordFormat f) =>
    _fmt(lat, f, lat < 0 ? 'S' : 'N');

String fmtLng(double lng, CoordFormat f) {
  final v = wrapLng(lng);
  return _fmt(v, f, v < 0 ? 'W' : 'E');
}

String fmtLatLng(double lat, double lng, CoordFormat f) =>
    '${fmtLat(lat, f)}  ${fmtLng(lng, f)}';

String _fmt(double v, CoordFormat f, String hemi) {
  final a = v.abs();
  switch (f) {
    case CoordFormat.dec:
      return '${a.toStringAsFixed(5)}°$hemi';
    case CoordFormat.dm:
      var d = a.floor();
      var m = double.parse(((a - d) * 60).toStringAsFixed(3));
      if (m >= 60) {
        d += 1;
        m = 0;
      }
      final mt = m.toStringAsFixed(3).padLeft(6, '0');
      return '$d°$mt′$hemi';
    case CoordFormat.dms:
      var d = a.floor();
      final mf = (a - d) * 60;
      var m = mf.floor();
      var s = ((mf - m) * 60).round();
      if (s >= 60) {
        s -= 60;
        m += 1;
      }
      if (m >= 60) {
        m -= 60;
        d += 1;
      }
      final mt = '$m'.padLeft(2, '0');
      final st = '$s'.padLeft(2, '0');
      return '$d°$mt′$st″$hemi';
  }
}
