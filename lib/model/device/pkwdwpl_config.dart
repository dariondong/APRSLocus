import '../../domain/radio/nmea_parser.dart';
export '../../domain/radio/nmea_parser.dart' show NmeaLineSplitter;

enum PkwdwplErrorCode {
  notPkwdwpl,

  checksumMismatch,

  tooFewFields,

  badCoordinate,

  noCallsign,
}

class PkwdwplParseResult {
  const PkwdwplParseResult.ok(PkwdwplFix this.fix)
      : error = null,
        detail = null;
  const PkwdwplParseResult.fail(
    PkwdwplErrorCode this.error, {
    this.detail,
    this.fix,
  });

  final PkwdwplFix? fix;
  final PkwdwplErrorCode? error;

  final String? detail;

  bool get isOk => fix != null;
}

enum WplFormat {
  kenwood,

  nmea,
}

class PkwdwplFix {
  const PkwdwplFix({
    required this.raw,
    required this.callsign,
    required this.latitude,
    required this.longitude,
    required this.icon,
    required this.statusRaw,
    required this.utcTime,
    required this.utcDate,
    required this.receivedAt,
    this.altitudeMeters,
    this.courseDegrees,
    this.distanceRaw = '',
    this.checksumClaimed,
    this.checksumComputed = '',
    this.checksumValid = false,
    this.callsignSuspicious = false,
    this.fieldCountAnomaly = false,
    this.parsedFieldCount = 0,
    this.format = WplFormat.kenwood,
  });

  final String raw;

  final String callsign;

  final double latitude;

  final double longitude;

  final String icon;

  final String statusRaw;

  final String utcTime;

  final String utcDate;

  final DateTime receivedAt;

  final double? altitudeMeters;

  final double? courseDegrees;

  final String distanceRaw;

  final String? checksumClaimed;
  final String checksumComputed;
  final bool checksumValid;

  final bool callsignSuspicious;

  final bool fieldCountAnomaly;

  final int parsedFieldCount;

  final WplFormat format;

  bool get statusValid => statusRaw.toUpperCase() == 'A';

  String get symbolTable => icon.isEmpty ? '/' : icon[0];

  String get symbolCode =>
      icon.length >= 2 ? icon[1] : (icon.isEmpty ? '>' : '>');

  String get comment {
    final parts = <String>[format == WplFormat.nmea ? 'WPL' : 'PKWDWPL'];
    if (!statusValid) parts.add('status:V');
    if (altitudeMeters != null) {
      parts.add('Alt:${altitudeMeters!.toStringAsFixed(0)}m');
    }
    if (courseDegrees != null) {
      parts.add('Crs:${courseDegrees!.toStringAsFixed(0)}');
    }
    if (distanceRaw.trim().isNotEmpty) parts.add('Dist:${distanceRaw.trim()}');
    if (utcTime.isNotEmpty || utcDate.isNotEmpty) {
      parts.add('T:$utcTime/$utcDate');
    }
    return parts.join(' ');
  }

  DateTime? get utcDateTime => combineUtc(utcDate, utcTime);
}

DateTime? combineUtc(String utcDate, String utcTime) =>
    nmeaCombineUtc(utcDate, utcTime);

class PkwdwplParser {
  const PkwdwplParser._();

  static const int standardFieldCount = 12;
  static const String prefix = r'$PKWDWPL';

  static final RegExp nmeaWplRe = RegExp(r'^\$[A-Z]{2}WPL(,|$)');

  static bool isWaypointLine(String line) {
    final s =
        line.replaceAll(RegExp(r'[\x00-\x1F]'), '').trim().toUpperCase();
    return s.startsWith(prefix) || nmeaWplRe.hasMatch(s);
  }

  static final RegExp callsignRe =
      RegExp(r'^[A-Z0-9]{1,3}[0-9][A-Z]{1,3}(-[0-9]{1,2})?$');

  static final RegExp _dateRe = RegExp(r'^\d{6}$');

  static PkwdwplParseResult parse(
    String line, {
    DateTime? now,
    bool strictChecksum = false,
  }) {
    final raw = line.replaceAll(RegExp(r'[\x00-\x1F]'), '').trim();
    if (raw.isEmpty) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.tooFewFields);
    }
    final upper = raw.toUpperCase();
    final isNmeaWpl = nmeaWplRe.hasMatch(upper);
    if (!upper.startsWith(prefix) && !isNmeaWpl) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.notPkwdwpl);
    }

    var body = raw.substring(1);
    String? claimed;
    final star = body.lastIndexOf('*');
    if (star >= 0) {
      claimed = body.substring(star + 1).trim().toUpperCase();
      body = body.substring(0, star);
    }
    final computed = PkwdwplChecksum.compute(body);
    final computedHex = PkwdwplChecksum.format(computed);
    final claimedLooksValid =
        claimed != null && RegExp(r'^[0-9A-F]{2}$').hasMatch(claimed);
    final valid =
        claimedLooksValid && int.parse(claimed, radix: 16) == computed;
    if (!valid && strictChecksum) {
      return PkwdwplParseResult.fail(
        PkwdwplErrorCode.checksumMismatch,
        detail: '${claimed ?? '-'} != $computedHex',
      );
    }

    final parts = body.split(',');
    if (isNmeaWpl) {
      return _parseNmeaWpl(
        raw: raw,
        parts: parts,
        claimed: claimedLooksValid ? claimed : null,
        computedHex: computedHex,
        valid: valid,
        now: now,
      );
    }
    if (parts.length < 9) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.tooFewFields);
    }
    final utcTime = parts[1].trim();
    final status = parts[2].trim();
    final latRaw = parts[3].trim();
    final ns = parts[4].trim().toUpperCase();
    final lonRaw = parts[5].trim();
    final ew = parts[6].trim().toUpperCase();

    final lat = dmToDecimal(latRaw, ns);
    final lng = dmToDecimal(lonRaw, ew);
    if (lat == null || lng == null) {
      return PkwdwplParseResult.fail(
        PkwdwplErrorCode.badCoordinate,
        detail: '$latRaw$ns/$lonRaw$ew',
      );
    }

    final icon = parts.last.trim();
    var callIdx = parts.length - 2;
    if (icon.isEmpty && callIdx >= 0) {
    }
    final callsign = callIdx >= 0 ? parts[callIdx].trim() : '';
    if (callsign.isEmpty) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.noCallsign);
    }

    int dateIdx = -1;
    for (var i = 7; i < callIdx; i++) {
      if (_dateRe.hasMatch(parts[i].trim())) {
        dateIdx = i;
        break;
      }
    }
    final middleEnd = dateIdx >= 0 ? dateIdx : callIdx;
    final altRaw = 7 < middleEnd ? parts[7].trim() : '';
    final crsRaw = 8 < middleEnd ? parts[8].trim() : '';
    final distanceRaw =
        dateIdx >= 0 && dateIdx + 1 < callIdx ? parts[dateIdx + 1].trim() : '';
    final utcDate = dateIdx >= 0 ? parts[dateIdx].trim() : '';

    final fieldCount = parts.length - 1;
    return PkwdwplParseResult.ok(PkwdwplFix(
      raw: raw,
      callsign: callsign.toUpperCase(),
      latitude: lat,
      longitude: lng,
      icon: icon,
      statusRaw: status,
      utcTime: utcTime,
      utcDate: utcDate,
      receivedAt: now ?? DateTime.now(),
      altitudeMeters: double.tryParse(altRaw),
      courseDegrees: double.tryParse(crsRaw),
      distanceRaw: distanceRaw,
      checksumClaimed: claimedLooksValid ? claimed : null,
      checksumComputed: computedHex,
      checksumValid: valid,
      callsignSuspicious: !callsignRe.hasMatch(callsign.toUpperCase()),
      fieldCountAnomaly: fieldCount != standardFieldCount,
      parsedFieldCount: fieldCount,
    ));
  }

  static PkwdwplParseResult _parseNmeaWpl({
    required String raw,
    required List<String> parts,
    required String? claimed,
    required String computedHex,
    required bool valid,
    DateTime? now,
  }) {
    if (parts.length < 6) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.tooFewFields);
    }
    final latRaw = parts[1].trim();
    final ns = parts[2].trim().toUpperCase();
    final lonRaw = parts[3].trim();
    final ew = parts[4].trim().toUpperCase();
    final call = parts[5].trim().toUpperCase();
    final lat = dmToDecimal(latRaw, ns);
    final lng = dmToDecimal(lonRaw, ew);
    if (lat == null || lng == null) {
      return PkwdwplParseResult.fail(
        PkwdwplErrorCode.badCoordinate,
        detail: '$latRaw$ns/$lonRaw$ew',
      );
    }
    if (call.isEmpty) {
      return const PkwdwplParseResult.fail(PkwdwplErrorCode.noCallsign);
    }
    final at = now ?? DateTime.now();
    final utc = at.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return PkwdwplParseResult.ok(PkwdwplFix(
      raw: raw,
      callsign: call,
      latitude: lat,
      longitude: lng,
      icon: '',
      statusRaw: 'A',
      utcTime: '${two(utc.hour)}${two(utc.minute)}${two(utc.second)}',
      utcDate: '${two(utc.day)}${two(utc.month)}${two(utc.year % 100)}',
      receivedAt: at,
      checksumClaimed: claimed,
      checksumComputed: computedHex,
      checksumValid: valid,
      callsignSuspicious: !callsignRe.hasMatch(call),
      parsedFieldCount: parts.length - 1,
      format: WplFormat.nmea,
    ));
  }

  static double? dmToDecimal(String raw, String hemisphere) {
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
    if (hemisphere == 'S' || hemisphere == 'W') v = -v;
    return v;
  }

  static String decimalToDm(double value, {required bool isLatitude}) {
    final abs = value.abs();
    var deg = abs.floor();
    var min = (abs - deg) * 60;
    min = (min * 100).round() / 100;
    if (min >= 60) {
      deg += 1;
      min -= 60;
    }
    final degWidth = isLatitude ? 2 : 3;
    final degStr = deg.toString().padLeft(degWidth, '0');
    final minStr = min.toStringAsFixed(2).padLeft(5, '0');
    return '$degStr$minStr';
  }
}

class PkwdwplChecksum {
  const PkwdwplChecksum._();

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


class PkwdwplStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

class PkwdwplConfig {
  bool strictChecksum;

  bool autoReconnect;

  PkwdwplConfig({
    this.strictChecksum = false,
    this.autoReconnect = true,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'strictChecksum': strictChecksum,
        'autoReconnect': autoReconnect,
      };

  static PkwdwplConfig fromJson(Object? j) {
    final c = PkwdwplConfig();
    if (j is! Map) return c;
    if (j['strictChecksum'] is bool) c.strictChecksum = j['strictChecksum'] as bool;
    if (j['autoReconnect'] is bool) c.autoReconnect = j['autoReconnect'] as bool;
    return c;
  }
}
