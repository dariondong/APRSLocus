import 'dart:math' as math;

class ParsedPos {
  final double lat, lng;
  final String symbol;
  final String symbolTable;
  final String? comment;
  final double? speed;
  final double? course;
  final double? alt;
  final int posAmbiguity;
  final String format;

  final DateTime? fixTime;

  const ParsedPos({
    required this.lat,
    required this.lng,
    this.symbol = '>',
    this.symbolTable = '/',
    this.comment,
    this.speed,
    this.course,
    this.alt,
    this.posAmbiguity = 0,
    this.format = 'uncompressed',
    this.fixTime,
  });
}

ParsedPos? parseAprsPosition(String body, {String? dest}) {
  if (body.isEmpty) return null;
  final dti = body[0];

  if (dti == "'" || dti == '`') {
    final d = dest;
    if (d == null || d.isEmpty) return null;
    return parseMice(d, body);
  }

  if (dti != '!' && dti != '=' && dti != '/' && dti != '@') return null;

  var s = body.substring(1);

  DateTime? fixTime;
  if (dti == '/' || dti == '@') {
    if (s.length < 8) return null;
    fixTime = _parsePosTime(s.substring(0, 7));
    s = s.substring(7);
  }
  if (s.isEmpty) return null;

  final c = _parseCompressed(s, fixTime: fixTime);
  if (c != null) return c;

  return _parseNormal(s, fixTime: fixTime);
}

DateTime? _parsePosTime(String t) {
  if (t.length != 7) return null;
  final now = DateTime.now().toUtc();
  int two(int i) => int.tryParse(t.substring(i, i + 2)) ?? -1;
  final kind = t[6];
  final a = two(0), b = two(2), c = two(4);
  if (a < 0 || b < 0 || c < 0) return null;
  if (kind == 'z' || kind == 'Z') {
    if (a < 1 || a > 31 || b > 23 || c > 59) return null;
    var dt = DateTime.utc(now.year, now.month, a, b, c);
    if (dt.isAfter(now.add(const Duration(hours: 12)))) {
      dt = DateTime.utc(now.year, now.month - 1, a, b, c);
    }
    return dt;
  }
  if (kind == 'h' || kind == 'H') {
    if (a > 23 || b > 59 || c > 59) return null;
    return DateTime.utc(now.year, now.month, now.day, a, b, c);
  }
  if (kind == '/') {
    if (a < 1 || a > 31 || b > 23 || c > 59) return null;
    return DateTime(now.year, now.month, a, b, c).toUtc();
  }
  return null;
}


final RegExp _normalRe = RegExp(
  r'^(\d{2})([0-9 ]{2}\.[0-9 ]{2})([NnSs])([/\\0-9A-Z])'
  r'(\d{3})([0-9 ]{2}\.[0-9 ]{2})([EeWw])([\x21-\x7e])([\s\S]*)$',
);

ParsedPos? _parseNormal(String s, {DateTime? fixTime}) {
  final m = _normalRe.firstMatch(s);
  if (m == null) return null;

  final latDeg = int.parse(m.group(1)!);
  var latMin = m.group(2)!;
  final latDir = m.group(3)!;
  final symbolTable = m.group(4)!;
  final lngDeg = int.parse(m.group(5)!);
  var lngMin = m.group(6)!;
  final lngDir = m.group(7)!;
  final symbol = m.group(8)!;
  final rawComment = m.group(9)!;

  final amb = latMin.split('').where((c) => c == ' ').length;
  if (amb != lngMin.split('').where((c) => c == ' ').length) return null;
  if (amb >= 4) {
    latMin = '30';
    lngMin = '30';
  } else if (amb > 0) {
    latMin = latMin.replaceFirst(' ', '5');
    lngMin = lngMin.replaceFirst(' ', '5');
  }

  if (latDeg > 89 || lngDeg > 179) return null;

  var lat = latDeg + double.parse(latMin) / 60.0;
  var lng = lngDeg + double.parse(lngMin) / 60.0;
  if (latDir == 'S' || latDir == 's') lat = -lat;
  if (lngDir == 'W' || lngDir == 'w') lng = -lng;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;

  final ex = _parseExtras(rawComment);
  return ParsedPos(
    lat: lat,
    lng: lng,
    symbol: symbol,
    symbolTable: symbolTable,
    comment: ex.comment,
    speed: ex.speed,
    course: ex.course,
    alt: ex.alt,
    posAmbiguity: amb,
    format: 'uncompressed',
    fixTime: fixTime,
  );
}


final RegExp _compRe = RegExp(r'^[/\\A-Za-j][!-|]{8}[!-{}][ -|]{3}');

final RegExp _miceCallRe = RegExp(r'^[0-9A-Z]{3}[0-9L-Z]{3}$');
final RegExp _miceAmbRe = RegExp(r'^(\d+)( *)$');
final RegExp _miceTelemetryRe =
    RegExp(r"^('[0-9a-fA-F]{10}|`[0-9a-fA-F]{4})");
final RegExp _extrasAltRe = RegExp(r'^(.*?)/A=(-?\d{5,6})(.*)$');
final RegExp _extrasCourseRe = RegExp(r'^\s*(\d{3})/(\d{2,3})(?![0-9])');

ParsedPos? _parseCompressed(String s, {DateTime? fixTime}) {
  if (!_compRe.hasMatch(s) || s.length < 13) return null;
  final c = s.substring(0, 13);
  final rest = s.length > 13 ? s.substring(13) : '';

  final lat = 90 - (_b91Dec(c.substring(1, 5)) / 380926.0);
  final lng = -180 + (_b91Dec(c.substring(5, 9)) / 190463.0);
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;

  final c1 = c.codeUnitAt(10) - 33;
  final s1 = c.codeUnitAt(11) - 33;
  final ctype = c.codeUnitAt(12) - 33;

  double? course, speed, alt;
  if (c1 != -1 && s1 != -1) {
    if ((ctype & 0x18) == 0x10) {
      alt = (math.pow(1.002, c1 * 91 + s1) * 0.3048).toDouble();
    } else if (c1 >= 0 && c1 <= 89) {
      course = c1 == 0 ? 360.0 : (c1 * 4).toDouble();
      speed = ((math.pow(1.08, s1) - 1) * 1.852).toDouble();
    }
  }

  return ParsedPos(
    lat: lat,
    lng: lng,
    symbol: c[9],
    symbolTable: c[0],
    comment: _cleanComment(rest),
    speed: speed,
    course: course,
    alt: alt,
    format: 'compressed',
    fixTime: fixTime,
  );
}

int _b91Dec(String s) {
  var n = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s.codeUnitAt(i);
    if (c < 0x21 || c > 0x7B) return 0;
    n = n * 91 + (c - 33);
  }
  return n;
}


ParsedPos? parseMice(String destRaw, String body) {
  final dest = destRaw.split('-')[0];
  if (dest.length != 6) return null;
  if (!_miceCallRe.hasMatch(dest)) return null;
  if (body.isEmpty) return null;
  final info = body.substring(1);
  if (info.length < 8) return null;

  final b = StringBuffer();
  for (var i = 0; i < 6; i++) {
    final ch = dest[i];
    final o = ch.codeUnitAt(0);
    if (ch == 'K' || ch == 'L' || ch == 'Z') {
      b.write(' ');
    } else if (o > 76) {
      b.write(String.fromCharCode(o - 32));
    } else if (o > 57) {
      b.write(String.fromCharCode(o - 17));
    } else {
      b.write(ch);
    }
  }
  final ambM = _miceAmbRe.firstMatch(b.toString());
  if (ambM == null) return null;
  final amb = ambM.group(2)!.length;
  final dl = b.toString().split('');
  if (amb > 0) {
    if (amb >= 4) {
      dl[2] = '3';
    } else {
      dl[6 - amb] = '5';
    }
  }
  final d = dl.join();
  final latMin =
      double.parse('${d.substring(2, 4)}.${d.substring(4, 6)}'.replaceAll(' ', '0'));
  var lat = int.parse(d.substring(0, 2)) + latMin / 60.0;
  if (dest.codeUnitAt(3) <= 0x4C) lat = -lat;

  var lng = (info.codeUnitAt(0) - 28).toDouble();
  if (dest.codeUnitAt(4) >= 0x50) lng += 100;
  if (lng >= 180 && lng <= 189) lng -= 80;
  if (lng >= 190 && lng <= 199) lng -= 190;
  var lngMin = (info.codeUnitAt(1) - 28).toDouble();
  if (lngMin >= 60) lngMin -= 60;
  lngMin += (info.codeUnitAt(2) - 28) / 100.0;
  if (amb == 4) {
    lngMin = 30;
  } else if (amb == 3) {
    lngMin = ((lngMin ~/ 10) + 0.5) * 10;
  } else if (amb == 2) {
    lngMin = lngMin.floorToDouble() + 0.5;
  } else if (amb == 1) {
    lngMin = ((lngMin * 10).floorToDouble() + 0.5) / 10.0;
  }
  lng = lng + lngMin / 60.0;
  if (dest.codeUnitAt(5) >= 0x50) lng = -lng;
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;

  var speed = (info.codeUnitAt(3) - 28) * 10.0;
  var course = (info.codeUnitAt(4) - 28).toDouble();
  final q = (course / 10).floor();
  course = course - q * 10;
  course = course * 100 + (info.codeUnitAt(5) - 28);
  speed += q;
  if (speed >= 800) speed -= 800;
  if (course >= 400) course -= 400;
  speed *= 1.852;

  final symbol = info[6];
  final symbolTable = info[7];
  var rest = info.substring(8);
  final tel = _miceTelemetryRe.firstMatch(rest);
  if (tel != null) rest = rest.substring(tel.group(0)!.length);
  if (rest.isNotEmpty && (rest[0] == ']' || rest[0] == '}')) {
    rest = rest.substring(1);
  }

  return ParsedPos(
    lat: lat,
    lng: lng,
    symbol: symbol,
    symbolTable: symbolTable,
    comment: _cleanComment(rest),
    speed: speed,
    course: course,
    posAmbiguity: amb,
    format: 'mic-e',
  );
}


class _Extras {
  final String? comment;
  final double? speed;
  final double? course;
  final double? alt;
  const _Extras(this.comment, this.speed, this.course, this.alt);
}

_Extras _parseExtras(String c) {
  var body = c;
  double? alt;
  final am = _extrasAltRe.firstMatch(body);
  if (am != null) {
    final ft = int.tryParse(am.group(2)!);
    if (ft != null) alt = ft * 0.3048;
    body = am.group(1)! + am.group(3)!;
  }
  double? course, speed;
  final cm = _extrasCourseRe.firstMatch(body);
  if (cm != null) {
    final cs = cm.group(1)!;
    final sp = cm.group(2)!;
    final v = int.parse(cs);
    final spv = int.parse(sp);
    if (v >= 1 && v <= 360) course = v.toDouble();
    if (spv != 0) speed = spv * 1.852;
    body = body.replaceRange(cm.start, cm.end, '');
  }
  final s = body.trim();
  return _Extras(s.isEmpty ? null : s, speed, course, alt);
}


String? _cleanComment(String? c) {
  if (c == null) return null;
  final s = c.trim();
  return s.isEmpty ? null : s;
}
