import '../../../model/aprs_telemetry.dart';
import '../../../model/parsed_position.dart';
import '../aprs_position_parser.dart';
import '../aprs_telemetry_parser.dart';

final RegExp _pathSepRe = RegExp(r'[, ]');
final RegExp _aprsLocusVerRe = RegExp(
  r'APRSLOCUS(?:\s+CONNECT)?\s*v?(\d[\d.]*)',
  caseSensitive: false,
);
final RegExp _aprsLocusPlatformRe = RegExp(
  r'APRSLOCUS(?:\s+CONNECT)?\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
  caseSensitive: false,
);
final RegExp _aprsLocusBatRe = RegExp(r'Bat:(\d+)%', caseSensitive: false);
final RegExp _fmoOnlineRe = RegExp(r'(\d+)/(\d+)');
final RegExp _fmoVerRe = RegExp(r'FMO-V(\d)');
final RegExp _cnRe = RegExp(r',CN,([^,]+)');
final RegExp _ipRe = RegExp(r'\d{1,3}(?:\.\d{1,3}){3}');
final RegExp _fmoPortRe = RegExp(r'P(\d+)');
final RegExp _fmoRangeRe = RegExp(
  r'[FR](\d{2,4})\s*KM',
  caseSensitive: false,
);
final RegExp _fmoRangeCnRe = RegExp(r'接收范围[：:]\s*(\d{2,4})');
final RegExp _fmoUsersRe = RegExp(r'U(\d+)/(\d+)');
final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');
final RegExp _telemetryMetaRe =
    RegExp(r'^(PARM|UNIT|EQNS|BITS)[.,]', caseSensitive: false);
final RegExp _statusTimeRe = RegExp(r'^\d{6}[zZhH/]');

const int _maxThirdPartyDepth = 3;

String aprsPacketType(String body) {
  if (body.startsWith(':')) return 'message';
  if (body.startsWith('_')) return 'weather';
  if (body.startsWith('>')) return 'status';
  if (body.startsWith('T#')) return 'telemetry';
  if (body.startsWith(';')) return 'object';
  return 'position';
}

bool isAprsPositionBody(String body) =>
    body.startsWith('!') ||
    body.startsWith('=') ||
    body.startsWith('/') ||
    body.startsWith('@') ||
    body.startsWith("'") ||
    body.startsWith('`');

String? parseAprsStatusText(String body) {
  var t = body.substring(1);
  if (_statusTimeRe.hasMatch(t)) t = t.substring(7);
  t = t.trim();
  if (t.isEmpty) return null;
  return t.replaceAll(_lineBreaksRe, ' ').trim();
}

({String src, String body, String path, String toCall}) splitAprsTnc2Header(
  String line,
) {
  final sep = line.indexOf('>');
  final bodySep = line.indexOf(':');
  if (sep <= 0 || bodySep < sep) {
    return (src: '', body: '', path: '', toCall: '');
  }
  final src = line.substring(0, sep).trim();
  final body = line.substring(bodySep + 1);
  var path = '';
  var toCall = '';
  if (bodySep > sep + 1) {
    path = line.substring(sep + 1, bodySep).trim();
    final first = path.split(_pathSepRe).first.trim().toUpperCase();
    if (first.isNotEmpty &&
        first != 'APRS' &&
        first != 'TCPIP*' &&
        first != 'BEACON' &&
        first != 'MAIL') {
      toCall = first;
    }
  }
  return (src: src, body: body, path: path, toCall: toCall);
}

({String src, String body, String path, String toCall, String relay})
    unwrapAprsThirdParty(
  ({String src, String body, String path, String toCall}) outer,
) {
  var h = outer;
  var relay = '';
  for (var depth = 0; depth < _maxThirdPartyDepth; depth++) {
    if (!h.body.startsWith('}')) break;
    final inner = splitAprsTnc2Header(h.body.substring(1).trim());
    if (inner.src.isEmpty || inner.body.isEmpty) break;
    relay = relay.isEmpty ? h.src : relay;
    h = inner;
  }
  return (
    src: h.src,
    body: h.body,
    path: h.path,
    toCall: h.toCall,
    relay: relay,
  );
}

Map<String, String>? parseAprsLocusStatus(String body) {
  final up = body.toUpperCase();
  if (!up.contains('APRSLOCUS') && !up.contains('APOLOCUS')) return null;
  final info = <String, String>{'软件': 'APRSlocus'};
  final vm = _aprsLocusVerRe.firstMatch(body);
  if (vm != null) info['版本'] = 'v${vm.group(1)}';
  final pm = _aprsLocusPlatformRe.firstMatch(body);
  if (pm != null) {
    final raw = pm.group(1)!;
    info['平台'] = raw.toLowerCase() == 'ios'
        ? 'iOS'
        : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
  return info;
}

Map<String, String>? parseFmoStatus(String body) {
  final text = body.substring(1).trim();
  if (text.isEmpty) return null;
  final parts = text.split(',').map((e) => e.trim()).toList();
  final info = <String, String>{};
  if (parts.isNotEmpty && parts[0].isNotEmpty) info['地区'] = parts[0];
  if (parts.length > 1 && parts[1].isNotEmpty) info['状态'] = parts[1];
  if (parts.length > 2 && parts[2].isNotEmpty) {
    final m = _fmoOnlineRe.firstMatch(parts[2]);
    if (m != null) {
      info['在线'] = m.group(1)!;
      info['峰值'] = m.group(2)!;
    }
  }
  if (parts.length > 3 && parts[3].isNotEmpty) info['描述'] = parts[3];
  return info;
}

Map<String, String> parseFmoPosInfo(String comment) {
  final info = <String, String>{};
  final vm = _fmoVerRe.firstMatch(comment);
  if (vm != null) info['版本'] = 'FMO-V${vm.group(1)}';
  final cn = _cnRe.firstMatch(comment);
  if (cn != null) info['地区'] = cn.group(1)!.trim();
  final ip = _ipRe.firstMatch(comment);
  if (ip != null) {
    final pm = _fmoPortRe.firstMatch(comment);
    info['服务器'] = pm != null ? '${ip.group(0)}:${pm.group(1)}' : ip.group(0)!;
  }
  final rng =
      _fmoRangeRe.firstMatch(comment) ?? _fmoRangeCnRe.firstMatch(comment);
  if (rng != null) info['接收范围'] = '${rng.group(1)}km';
  final um = _fmoUsersRe.firstMatch(comment);
  if (um != null) info['用户'] = '${um.group(1)}/${um.group(2)}';
  return info;
}

String? cleanFmoComment(String? c) {
  if (c == null) return null;
  final cn = _cnRe.firstMatch(c);
  if (cn != null) {
    final region = cn.group(1)!.trim();
    if (region.isNotEmpty) return region;
  }
  return 'FMO 台站';
}

Map<String, String> parseAprsLocusPosInfo(String comment, ParsedPos p) {
  final info = <String, String>{};
  final vm = _aprsLocusVerRe.firstMatch(comment);
  if (vm != null) info['版本'] = 'v${vm.group(1)}';
  info['软件'] = 'APRSlocus';
  final pm = _aprsLocusPlatformRe.firstMatch(comment);
  if (pm != null) {
    final raw = pm.group(1)!;
    info['平台'] = raw.toLowerCase() == 'ios'
        ? 'iOS'
        : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
  if (p.alt != null) info['高度'] = '${p.alt!.toStringAsFixed(0)}m';
  if (p.speed != null) info['速度'] = '${p.speed!.toStringAsFixed(0)}km/h';
  final bm = _aprsLocusBatRe.firstMatch(comment);
  if (bm != null) info['电量'] = '${bm.group(1)}%';
  return info;
}

({String to, String text})? parseTelemetryMeta(String body) {
  if (!body.startsWith(':')) return null;
  final rest = body.substring(1);
  final colon = rest.indexOf(':');
  if (colon < 0) return null;
  final to = rest.substring(0, colon).trim().toUpperCase();
  final text = rest.substring(colon + 1).trim();
  if (to.isEmpty || !_telemetryMetaRe.hasMatch(text)) return null;
  return (to: to, text: text);
}

bool detectFmoPosition({required String? raw, required ParsedPos p}) {
  final comment = p.comment;
  return (raw?.contains('APFMO') ?? false) ||
      p.symbol == 'i' ||
      (comment?.contains('FMO') ?? false) ||
      (comment?.contains('CERT:') ?? false) ||
      (comment?.contains('STATION') ?? false);
}

bool detectAprsLocusPosition({required String rawUp, required ParsedPos p}) {
  final commentUp = p.comment?.toUpperCase();
  return rawUp.contains('APALOC') ||
      rawUp.contains('APOLOCUS') ||
      rawUp.contains('APRSLOCUS') ||
      (commentUp?.contains('APRSLOCUS') ?? false) ||
      (commentUp?.contains('APOLOCUS') ?? false);
}

class ParsedAprsLine {
  const ParsedAprsLine({
    required this.raw,
    required this.rf,
    required this.source,
    required this.fromAcn,
    required this.receivedAtMs,
    required this.isServerLine,
    this.outerToCall = '',
    this.src = '',
    this.body = '',
    this.path = '',
    this.toCall = '',
    this.relay = '',
    this.type = '',
    this.statusText,
    this.apStatus,
    this.fmoStatus,
    this.telemetry,
    this.telemetryMeta,
    this.isPositionBody = false,
    this.position,
    this.isFmo = false,
    this.isAprslocus = false,
    this.cleanedComment,
    this.fmoPosInfo,
    this.apPosInfo,
  });

  final String raw;
  final bool rf;
  final String source;
  final bool fromAcn;
  final int receivedAtMs;
  final bool isServerLine;
  final String outerToCall;
  final String src;
  final String body;
  final String path;
  final String toCall;
  final String relay;
  final String type;
  final String? statusText;
  final Map<String, String>? apStatus;
  final Map<String, String>? fmoStatus;
  final AprsTelemetry? telemetry;
  final ({String to, String text})? telemetryMeta;
  final bool isPositionBody;
  final ParsedPos? position;
  final bool isFmo;
  final bool isAprslocus;
  final String? cleanedComment;
  final Map<String, String>? fmoPosInfo;
  final Map<String, String>? apPosInfo;
}

ParsedAprsLine parseAprsLine(
  String line, {
  required bool rf,
  required String source,
  bool fromAcn = false,
  int? receivedAtMs,
}) {
  final atMs = receivedAtMs ?? DateTime.now().millisecondsSinceEpoch;
  if (line.startsWith('#')) {
    return ParsedAprsLine(
      raw: line,
      rf: rf,
      source: source,
      fromAcn: fromAcn,
      receivedAtMs: atMs,
      isServerLine: true,
    );
  }
  final outer = splitAprsTnc2Header(line);
  final hdr = unwrapAprsThirdParty(outer);
  if (hdr.src.isEmpty) {
    return ParsedAprsLine(
      raw: line,
      rf: rf,
      source: source,
      fromAcn: fromAcn,
      receivedAtMs: atMs,
      isServerLine: false,
      outerToCall: outer.toCall,
    );
  }
  final src = hdr.src;
  final body = hdr.body;
  final path = hdr.path;
  final toCall = hdr.toCall;
  final relay = hdr.relay;
  final type = aprsPacketType(body);

  String? statusText;
  Map<String, String>? apStatus;
  Map<String, String>? fmoStatus;
  if (body.startsWith('>')) {
    statusText = parseAprsStatusText(body);
    apStatus = parseAprsLocusStatus(body);
    if (line.contains('APFMO')) {
      fmoStatus = parseFmoStatus(body);
    }
  }

  AprsTelemetry? telemetry;
  if (body.startsWith('T#')) {
    telemetry = parseTelemetryReport(body, call: src);
  }

  final telemetryMeta = body.startsWith(':') ? parseTelemetryMeta(body) : null;

  final isPos = isAprsPositionBody(body);
  ParsedPos? pos;
  var isFmo = false;
  var isAprslocus = false;
  String? cleanedComment;
  Map<String, String>? fmoPosInfo;
  Map<String, String>? apPosInfo;
  if (isPos) {
    pos = parseAprsPosition(body, dest: toCall);
    if (pos != null) {
      isFmo = detectFmoPosition(raw: line, p: pos);
      isAprslocus = detectAprsLocusPosition(rawUp: line.toUpperCase(), p: pos);
      cleanedComment = isFmo ? cleanFmoComment(pos.comment) : pos.comment;
      if (isFmo && pos.comment != null) {
        fmoPosInfo = parseFmoPosInfo(pos.comment!);
      }
      if (isAprslocus && pos.comment != null) {
        apPosInfo = parseAprsLocusPosInfo(pos.comment!, pos);
      }
    }
  }

  return ParsedAprsLine(
    raw: line,
    rf: rf,
    source: source,
    fromAcn: fromAcn,
    receivedAtMs: atMs,
    isServerLine: false,
    outerToCall: outer.toCall,
    src: src,
    body: body,
    path: path,
    toCall: toCall,
    relay: relay,
    type: type,
    statusText: statusText,
    apStatus: apStatus,
    fmoStatus: fmoStatus,
    telemetry: telemetry,
    telemetryMeta: telemetryMeta,
    isPositionBody: isPos,
    position: pos,
    isFmo: isFmo,
    isAprslocus: isAprslocus,
    cleanedComment: cleanedComment,
    fmoPosInfo: fmoPosInfo,
    apPosInfo: apPosInfo,
  );
}
