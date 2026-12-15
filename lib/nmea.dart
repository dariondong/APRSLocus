library;

import 'dart:convert';

class NmeaLineSplitter {
  NmeaLineSplitter({this.maxBuffer = 8192});

  final int maxBuffer;

  final List<int> _buf = <int>[];

  int overflows = 0;

  bool _resync = false;

  static const int _dollar = 0x24;

  List<String> feed(List<int> bytes) {
    final out = <String>[];
    for (final b in bytes) {
      final isTerminator = b == 0x0A || b == 0x0D;
      if (_resync) {
        if (isTerminator) {
          _resync = false;
        } else if (b == _dollar) {
          _resync = false;
          _buf.add(b);
        }
        continue;
      }
      if (isTerminator) {
        if (_buf.isEmpty) continue;
        final line = _decode(_buf);
        _buf.clear();
        final t = line.trim();
        if (t.isNotEmpty) out.add(t);
        continue;
      }
      _buf.add(b & 0xFF);
      if (_buf.length > maxBuffer) {
        overflows += _buf.length;
        _buf.clear();
        _resync = true;
      }
    }
    return out;
  }

  void reset() {
    _buf.clear();
    _resync = false;
  }

  static String _decode(List<int> bytes) {
    try {
      return latin1.decode(bytes, allowInvalid: true);
    } catch (_) {
      return '';
    }
  }
}

enum NmeaKind {
  rmc,

  gga,

  gll,

  zda,

  gsa,

  vtg,

  other,
}

enum NmeaErrorCode {
  notNmea,

  checksumMismatch,

  unknownSentence,

  tooFewFields,

  badCoordinate,

  noFix,
}

class NmeaParseResult {
  const NmeaParseResult.ok(NmeaSentence this.sentence)
      : error = null,
        detail = null;
  const NmeaParseResult.fail(
    NmeaErrorCode this.error, {
    this.detail,
    this.sentence,
  });

  final NmeaSentence? sentence;
  final NmeaErrorCode? error;

  final String? detail;

  bool get isOk => sentence != null;
}

class NmeaSentence {
  const NmeaSentence({
    required this.id,
    required this.talker,
    required this.type,
    required this.raw,
    required this.kind,
    required this.positionValid,
    this.checksumValid = false,
    this.checksumClaimed,
    this.checksumComputed = '',
    this.utcTime = '',
    this.utcDate = '',
    this.latitude,
    this.longitude,
    this.altitudeM,
    this.speedKnots,
    this.speedKmh,
    this.courseDegrees,
    this.hdop,
    this.satellites,
    this.fixQuality,
    this.fixType = '',
    this.status = '',
    this.mode = '',
    this.utc,
  });

  final String id;

  final String talker;

  final String type;

  final NmeaKind kind;

  final String raw;

  final bool positionValid;

  final bool checksumValid;
  final String? checksumClaimed;
  final String checksumComputed;

  final String utcTime;

  final String utcDate;

  final double? latitude;
  final double? longitude;
  final double? altitudeM;

  final double? speedKnots;

  final double? speedKmh;

  final double? courseDegrees;

  final double? hdop;

  final int? satellites;

  final int? fixQuality;

  final String fixType;

  final String status;

  final String mode;

  final DateTime? utc;

  bool get statusValid => status.isEmpty || status.toUpperCase() == 'A';
}

class NmeaChecksum {
  const NmeaChecksum._();

  static int compute(String body) {
    var xor = 0;
    for (final unit in body.codeUnits) {
      xor ^= unit & 0xFF;
    }
    return xor & 0xFF;
  }

  static String format(int value) =>
      value.toRadixString(16).toUpperCase().padLeft(2, '0');
}

double? nmeaDegrees(String raw, String hemisphere) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  final dot = s.indexOf('.');
  final intPart = dot >= 0 ? s.substring(0, dot) : s;
  final frac = dot >= 0 ? s.substring(dot) : '';
  if (intPart.length < 3 || !RegExp(r'^\d+$').hasMatch(intPart)) return null;
  final deg = int.tryParse(intPart.substring(0, intPart.length - 2));
  final minutes = double.tryParse(intPart.substring(intPart.length - 2) + frac);
  if (deg == null || minutes == null) return null;
  if (minutes >= 60) return null;
  var v = deg + minutes / 60;
  final h = hemisphere.trim().toUpperCase();
  if (h == 'S' || h == 'W') v = -v;
  return v;
}

DateTime? nmeaCombineUtc(String utcDate, String utcTime) {
  final d = utcDate.trim();
  final t = utcTime.trim();
  if (d.length < 6) return null;
  final day = int.tryParse(d.substring(0, 2));
  final month = int.tryParse(d.substring(2, 4));
  final yy = int.tryParse(d.substring(4, 6));
  if (day == null || month == null || yy == null) return null;
  if (day < 1 || day > 31 || month < 1 || month > 12) return null;
  var hour = 0, minute = 0, second = 0;
  if (t.length >= 6) {
    hour = int.tryParse(t.substring(0, 2)) ?? 0;
    minute = int.tryParse(t.substring(2, 4)) ?? 0;
    second = int.tryParse(t.substring(4, 6)) ?? 0;
  }
  final year = yy <= 79 ? 2000 + yy : 1900 + yy;
  if (hour > 23 || minute > 59 || second > 60) return null;
  return DateTime.utc(year, month, day, hour, minute, second);
}

class NmeaParser {
  const NmeaParser._();

  static final RegExp _idRe = RegExp(r'^\$([A-Za-z]{2})([A-Za-z]{3}),');
  static final RegExp _hex2Re = RegExp(r'^[0-9A-F]{2}$');

  static const Set<String> knownUnused = {
    'GSV', 'GSA', 'VTG', 'ZDA', 'GLL',
  };

  static NmeaKind kindOf(String type) {
    switch (type.toUpperCase()) {
      case 'RMC':
        return NmeaKind.rmc;
      case 'GGA':
        return NmeaKind.gga;
      case 'GLL':
        return NmeaKind.gll;
      case 'ZDA':
        return NmeaKind.zda;
      case 'GSA':
        return NmeaKind.gsa;
      case 'VTG':
        return NmeaKind.vtg;
      default:
        return NmeaKind.other;
    }
  }

  static NmeaParseResult parse(
    String line, {
    DateTime? now,
    bool strictChecksum = false,
  }) {
    final raw = line.trim();
    if (raw.length < 7 || !raw.startsWith(r'$')) {
      return const NmeaParseResult.fail(NmeaErrorCode.notNmea);
    }

    var body = raw.substring(1);
    String? claimed;
    final star = body.lastIndexOf('*');
    if (star >= 0) {
      claimed = body.substring(star + 1).trim().toUpperCase();
      body = body.substring(0, star);
    }
    final computed = NmeaChecksum.compute(body);
    final computedHex = NmeaChecksum.format(computed);
    final claimedOk = claimed != null && _hex2Re.hasMatch(claimed);
    final checksumValid =
        claimedOk && int.parse(claimed, radix: 16) == computed;
    if (!checksumValid && strictChecksum) {
      return NmeaParseResult.fail(
        NmeaErrorCode.checksumMismatch,
        detail: '${claimed ?? '-'} != $computedHex',
      );
    }

    final m = _idRe.firstMatch(raw);
    if (m == null) {
      return const NmeaParseResult.fail(NmeaErrorCode.notNmea);
    }
    final talker = m.group(1)!.toUpperCase();
    final type = m.group(2)!.toUpperCase();
    final kind = kindOf(type);
    if (kind == NmeaKind.other && !knownUnused.contains(type)) {
      return NmeaParseResult.fail(
        NmeaErrorCode.unknownSentence,
        detail: '$talker$type',
      );
    }

    final f = body.split(',');
    return _fields(kind, f, raw, talker, type, computedHex, checksumValid,
        claimed);
  }

  static String _f(List<String> f, int i) => i < f.length ? f[i].trim() : '';

  static double? _d(String s) => s.isEmpty ? null : double.tryParse(s);

  static int? _i(String s) => s.isEmpty ? null : int.tryParse(s);

  static NmeaParseResult _fields(
    NmeaKind kind,
    List<String> f,
    String raw,
    String talker,
    String type,
    String computedHex,
    bool checksumValid,
    String? claimedRaw,
  ) {
    NmeaSentence build({
      bool positionValid = false,
      String utcTime = '',
      String utcDate = '',
      double? lat,
      double? lng,
      double? altM,
      double? speedKnots,
      double? speedKmh,
      double? course,
      double? hdop,
      int? sats,
      int? quality,
      String fixType = '',
      String status = '',
      String mode = '',
      DateTime? utc,
    }) =>
        NmeaSentence(
          id: '$talker$type',
          talker: talker,
          type: type,
          raw: raw,
          kind: kind,
          positionValid: positionValid,
          checksumValid: checksumValid,
          checksumClaimed: claimedRaw,
          checksumComputed: computedHex,
          utcTime: utcTime,
          utcDate: utcDate,
          latitude: lat,
          longitude: lng,
          altitudeM: altM,
          speedKnots: speedKnots,
          speedKmh: speedKmh,
          courseDegrees: course,
          hdop: hdop,
          satellites: sats,
          fixQuality: quality,
          fixType: fixType,
          status: status,
          mode: mode,
          utc: utc,
        );

    switch (kind) {
      case NmeaKind.rmc:
        if (f.length < 10) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        final status = _f(f, 2);
        final lat = nmeaDegrees(_f(f, 3), _f(f, 4));
        final lng = nmeaDegrees(_f(f, 5), _f(f, 6));
        if (_f(f, 3).isNotEmpty && lat == null) {
          return NmeaParseResult.fail(
            NmeaErrorCode.badCoordinate,
            detail: '${_f(f, 3)}${_f(f, 4)}',
          );
        }
        if (_f(f, 5).isNotEmpty && lng == null) {
          return NmeaParseResult.fail(
            NmeaErrorCode.badCoordinate,
            detail: '${_f(f, 5)}${_f(f, 6)}',
          );
        }
        final utcTime = _f(f, 1);
        final utcDate = _f(f, 9);
        return NmeaParseResult.ok(build(
          positionValid:
              status.toUpperCase() == 'A' && lat != null && lng != null,
          utcTime: utcTime,
          utcDate: utcDate,
          lat: lat,
          lng: lng,
          speedKnots: _d(_f(f, 7)),
          course: _d(_f(f, 8)),
          status: status,
          mode: _f(f, 12),
          utc: nmeaCombineUtc(utcDate, utcTime),
        ));

      case NmeaKind.gga:
        if (f.length < 10) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        final lat = nmeaDegrees(_f(f, 2), _f(f, 3));
        final lng = nmeaDegrees(_f(f, 4), _f(f, 5));
        if (_f(f, 2).isNotEmpty && lat == null) {
          return NmeaParseResult.fail(
            NmeaErrorCode.badCoordinate,
            detail: '${_f(f, 2)}${_f(f, 3)}',
          );
        }
        if (_f(f, 4).isNotEmpty && lng == null) {
          return NmeaParseResult.fail(
            NmeaErrorCode.badCoordinate,
            detail: '${_f(f, 4)}${_f(f, 5)}',
          );
        }
        final quality = _i(_f(f, 6));
        return NmeaParseResult.ok(build(
          positionValid:
              quality != null && quality > 0 && lat != null && lng != null,
          utcTime: _f(f, 1),
          lat: lat,
          lng: lng,
          quality: quality,
          sats: _i(_f(f, 7)),
          hdop: _d(_f(f, 8)),
          altM: _d(_f(f, 9)),
        ));

      case NmeaKind.gll:
        if (f.length < 7) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        final lat = nmeaDegrees(_f(f, 1), _f(f, 2));
        final lng = nmeaDegrees(_f(f, 3), _f(f, 4));
        if (lat == null || lng == null) {
          return NmeaParseResult.fail(
            NmeaErrorCode.badCoordinate,
            detail: '${_f(f, 1)}${_f(f, 2)}/${_f(f, 3)}${_f(f, 4)}',
          );
        }
        final status = _f(f, 6);
        return NmeaParseResult.ok(build(
          positionValid: status.toUpperCase() == 'A',
          utcTime: _f(f, 5),
          lat: lat,
          lng: lng,
          status: status,
          mode: _f(f, 7),
        ));

      case NmeaKind.zda:
        if (f.length < 5) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        final day = _i(_f(f, 2));
        final month = _i(_f(f, 3));
        final year = _i(_f(f, 4));
        DateTime? utc;
        if (day != null && month != null && year != null) {
          final t = _f(f, 1);
          final hh = t.length >= 2 ? int.tryParse(t.substring(0, 2)) ?? 0 : 0;
          final mm = t.length >= 4 ? int.tryParse(t.substring(2, 4)) ?? 0 : 0;
          final ss = t.length >= 6 ? int.tryParse(t.substring(4, 6)) ?? 0 : 0;
          if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
            utc = DateTime.utc(year, month, day, hh, mm, ss);
          }
        }
        return NmeaParseResult.ok(build(
          utcTime: _f(f, 1),
          utcDate: (day != null && month != null && year != null)
              ? '${day.toString().padLeft(2, '0')}'
                  '${month.toString().padLeft(2, '0')}'
                  '${(year % 100).toString().padLeft(2, '0')}'
              : '',
          utc: utc,
        ));

      case NmeaKind.gsa:
        if (f.length < 18) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        return NmeaParseResult.ok(build(
          mode: _f(f, 1),
          fixType: _f(f, 2),
          hdop: _d(_f(f, 16)),
        ));

      case NmeaKind.vtg:
        if (f.length < 8) {
          return NmeaParseResult.fail(
            NmeaErrorCode.tooFewFields,
            detail: '$talker$type/${f.length}',
          );
        }
        return NmeaParseResult.ok(build(
          course: _d(_f(f, 1)),
          speedKnots: _d(_f(f, 5)),
          speedKmh: _d(_f(f, 7)),
        ));

      case NmeaKind.other:
        return NmeaParseResult.ok(build());
    }
  }
}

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

class NmeaAssembler {
  NmeaAssembler({this.strictChecksum = true});

  bool strictChecksum;

  static const double uereM = 5.0;

  NmeaErrorCode? lastError;

  String lastDetail = '';

  double? _speedKnots;
  double? _speedKmh;
  double? _course;
  double? _altM;
  double? _hdop;
  int? _satellites;
  int? _fixQuality;

  static const Duration _satsFresh = Duration(seconds: 15);

  final Map<String, int> _satsByTalker = <String, int>{};

  final Map<String, DateTime> _satsAt = <String, DateTime>{};

  String _fixType = '';
  String _utcTime = '';
  String _date = '';

  DateTime? _zdaUtc;

  NmeaFix? feed(String line, {DateTime? now}) {
    final r = NmeaParser.parse(line, strictChecksum: strictChecksum);
    if (!r.isOk) {
      lastError = r.error;
      lastDetail = r.detail ?? '';
      return null;
    }
    return accept(r.sentence!, now: now);
  }

  NmeaFix? accept(NmeaSentence s, {DateTime? now}) {
    lastError = null;
    lastDetail = '';
    switch (s.kind) {
      case NmeaKind.rmc:
        if (s.utcTime.isNotEmpty) _utcTime = s.utcTime;
        if (s.utcDate.isNotEmpty) _date = s.utcDate;
        if (s.speedKnots != null) _speedKnots = s.speedKnots;
        if (s.courseDegrees != null) _course = s.courseDegrees;
      case NmeaKind.gga:
        if (_utcTime.isEmpty && s.utcTime.isNotEmpty) _utcTime = s.utcTime;
        if (s.altitudeM != null) _altM = s.altitudeM;
        if (s.hdop != null) _hdop = s.hdop;
        if (s.satellites != null) {
          _satellites = s.satellites;
          _satsByTalker[s.talker] = s.satellites!;
          _satsAt[s.talker] = now ?? DateTime.now();
        }
        if (s.fixQuality != null) _fixQuality = s.fixQuality;
      case NmeaKind.gll:
        if (_utcTime.isEmpty && s.utcTime.isNotEmpty) _utcTime = s.utcTime;
      case NmeaKind.zda:
        if (s.utcTime.isNotEmpty) _utcTime = s.utcTime;
        if (s.utcDate.isNotEmpty) _date = s.utcDate;
        if (s.utc != null) _zdaUtc = s.utc;
      case NmeaKind.gsa:
        if (s.hdop != null) _hdop = s.hdop;
        if (s.fixType.isNotEmpty) _fixType = s.fixType;
      case NmeaKind.vtg:
        if (s.speedKnots != null) _speedKnots = s.speedKnots;
        if (s.speedKmh != null) _speedKmh = s.speedKmh;
        if (s.courseDegrees != null) _course = s.courseDegrees;
      case NmeaKind.other:
        return null;
    }

    if (!s.positionValid) {
      lastError = NmeaErrorCode.noFix;
      lastDetail = s.id;
      return null;
    }

    final hdop = s.hdop ?? _hdop;
    final double? speedKmh;
    if (s.speedKmh != null) {
      speedKmh = s.speedKmh;
    } else if (s.speedKnots != null) {
      speedKmh = s.speedKnots! * 1.852;
    } else {
      speedKmh =
          _speedKmh ?? (_speedKnots != null ? _speedKnots! * 1.852 : null);
    }
    return NmeaFix(
      at: now ?? DateTime.now(),
      lat: s.latitude!,
      lng: s.longitude!,
      altM: s.altitudeM ?? _altM,
      speedKmh: speedKmh,
      courseDeg: s.courseDegrees ?? _course,
      hdop: hdop,
      satellites: _combinedSats(now ?? DateTime.now()) ?? s.satellites,
      fixQuality: s.fixQuality ?? _fixQuality,
      accuracyM: (hdop != null && hdop > 0) ? hdop * uereM : null,
      utc: s.utc ?? _zdaUtc ?? nmeaCombineUtc(_date, _utcTime),
      source: s.id,
      raw: s.raw,
      checksumValid: s.checksumValid,
    );
  }

  String get fixType => _fixType;

  int? _combinedSats(DateTime now) {
    if (_satsByTalker.isEmpty) return _satellites;
    bool fresh(String talker) {
      final at = _satsAt[talker];
      return at == null || now.difference(at) <= _satsFresh;
    }

    final gn = _satsByTalker['GN'];
    if (gn != null && fresh('GN')) return gn;
    var sum = 0;
    var any = false;
    _satsByTalker.forEach((talker, n) {
      if (talker == 'GN' || !fresh(talker)) return;
      sum += n;
      any = true;
    });
    return any ? sum : _satellites;
  }

  void reset() {
    _speedKnots = null;
    _speedKmh = null;
    _course = null;
    _altM = null;
    _hdop = null;
    _satellites = null;
    _satsByTalker.clear();
    _satsAt.clear();
    _fixQuality = null;
    _fixType = '';
    _utcTime = '';
    _date = '';
    _zdaUtc = null;
    lastError = null;
    lastDetail = '';
  }
}
