class Tle {
  final String name;

  final String line1;
  final String line2;

  final double inclinationDeg;
  final double raanDeg;
  final double eccentricity;
  final double argPerigeeDeg;
  final double meanAnomalyDeg;

  final double meanMotion;

  final DateTime epoch;

  const Tle({
    required this.name,
    required this.line1,
    required this.line2,
    required this.inclinationDeg,
    required this.raanDeg,
    required this.eccentricity,
    required this.argPerigeeDeg,
    required this.meanAnomalyDeg,
    required this.meanMotion,
    required this.epoch,
  });

  double get periodMinutes => meanMotion > 0 ? 1440.0 / meanMotion : 0;

  static Tle? parse(String name, String l1, String l2) {
    if (!l1.startsWith('1 ') || !l2.startsWith('2 ')) return null;
    if (l1.length < 63 || l2.length < 63) return null;
    try {
      final yy = int.parse(l1.substring(18, 20).trim());
      final doy = double.parse(l1.substring(20, 32).trim());
      final year = yy < 57 ? 2000 + yy : 1900 + yy;
      final epoch = DateTime.utc(year).add(
        Duration(microseconds: ((doy - 1) * 86400 * 1000000).round()),
      );
      final inc = double.parse(l2.substring(8, 16).trim());
      final raan = double.parse(l2.substring(17, 25).trim());
      final ecc = double.parse('0.${l2.substring(26, 33).trim()}');
      final argp = double.parse(l2.substring(34, 42).trim());
      final ma = double.parse(l2.substring(43, 51).trim());
      final mm = double.parse(l2.substring(52, 63).trim());
      if (mm <= 0) return null;
      return Tle(
        name: name.trim(),
        line1: l1,
        line2: l2,
        inclinationDeg: inc,
        raanDeg: raan,
        eccentricity: ecc,
        argPerigeeDeg: argp,
        meanAnomalyDeg: ma,
        meanMotion: mm,
        epoch: epoch,
      );
    } catch (_) {
      return null;
    }
  }

  static List<Tle> parseList(String text) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trimRight())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final out = <Tle>[];
    for (var i = 0; i + 2 < lines.length; i++) {
      final n = lines[i];
      final l1 = lines[i + 1];
      final l2 = lines[i + 2];
      if (!l1.startsWith('1 ') || !l2.startsWith('2 ')) continue;
      final t = Tle.parse(n, l1, l2);
      if (t != null) out.add(t);
      i += 2;
    }
    return out;
  }
}

class SatSubPoint {
  final double lat;
  final double lng;

  final double altKm;
  const SatSubPoint(this.lat, this.lng, this.altKm);
}

class SatPass {
  final DateTime aos;

  final DateTime tca;

  final DateTime los;

  final double maxElevation;

  const SatPass({
    required this.aos,
    required this.tca,
    required this.los,
    required this.maxElevation,
  });

  Duration get duration => los.difference(aos);
}


class SatLook {
  final double azimuthDeg;

  final double elevationDeg;

  final double rangeKm;

  final double rangeRateKmS;

  const SatLook({
    required this.azimuthDeg,
    required this.elevationDeg,
    required this.rangeKm,
    required this.rangeRateKmS,
  });
}


class SkyPoint {
  final DateTime at;
  final double azimuthDeg;
  final double elevationDeg;
  const SkyPoint({
    required this.at,
    required this.azimuthDeg,
    required this.elevationDeg,
  });
}


class SatQso {
  final String name;

  final String hhmm;

  const SatQso({required this.name, required this.hhmm});

  static const String mark = 'OAS:';

  static SatQso? of(String name, DateTime at) {
    final n = normalizeSatName(name);
    if (n.isEmpty) return null;
    final u = at.toUtc();
    final hh = u.hour.toString().padLeft(2, '0');
    final mm = u.minute.toString().padLeft(2, '0');
    return SatQso(name: n, hhmm: '$hh$mm');
  }

  String encode() => '$mark$name:${hhmm}Z';

  String get label =>
      hhmm.length == 4 ? '${hhmm.substring(0, 2)}:${hhmm.substring(2)}Z' : hhmm;

  static SatQso? decode(String? comment) {
    if (comment == null) return null;
    final i = comment.indexOf(mark);
    if (i < 0) return null;
    final rest = comment.substring(i + mark.length).trim();
    final c = rest.indexOf(':');
    if (c <= 0) return null;
    final name = normalizeSatName(rest.substring(0, c));
    if (name.isEmpty) return null;
    var time = rest.substring(c + 1).trim();
    final sp = time.indexOf(' ');
    if (sp > 0) time = time.substring(0, sp);
    time = time.toUpperCase().replaceAll('Z', '');
    if (!RegExp(r'^\d{4}$').hasMatch(time)) return null;
    final hh = int.parse(time.substring(0, 2));
    final mm = int.parse(time.substring(2));
    if (hh > 23 || mm > 59) return null;
    return SatQso(name: name, hhmm: time);
  }
}

String normalizeSatName(String raw) {
  var t = raw.trim().toUpperCase();
  final p = t.indexOf('(');
  if (p > 0) t = t.substring(0, p);
  t = t.replaceAll(RegExp(r'[^A-Z0-9-]'), '');
  if (t.length > 12) t = t.substring(0, 12);
  return t;
}
