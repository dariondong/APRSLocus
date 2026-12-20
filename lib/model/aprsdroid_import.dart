library;

import 'dart:convert';

class AprsdroidProfile {
  const AprsdroidProfile({
    required this.callsign,
    this.ssid = '',
    this.passcode = '',
    this.symbol = '',
    this.server = '',
    this.port = 14580,
  });

  final String callsign;

  final String ssid;

  final String passcode;

  final String symbol;

  final String server;
  final int port;

  String get fullCall => ssid.isEmpty ? callsign : '$callsign-$ssid';
}

AprsdroidProfile? parseAprsdroidProfile(String text) {
  final raw = text.trim();
  if (raw.isEmpty) return null;
  Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } catch (_) {
    return null;
  }
  if (decoded is! Map) return null;
  final map = <String, Object?>{};
  decoded.forEach((k, v) => map[k.toString()] = v);

  var call = _str(map['callsign']).toUpperCase().replaceAll(RegExp(r'\s+'), '');
  var ssid = _str(map['ssid']);
  final dash = call.indexOf('-');
  if (dash > 0) {
    if (ssid.isEmpty) ssid = call.substring(dash + 1);
    call = call.substring(0, dash);
  }
  if (call.isEmpty) return null;

  return AprsdroidProfile(
    callsign: call,
    ssid: _normalizeSsid(ssid),
    passcode: _str(map['passcode']),
    symbol: _symbolCode(_str(map['symbol'])),
    server: _isAprsIs(map) ? _splitHostPort(_str(map['tcp.server'])).$1 : '',
    port: _isAprsIs(map) ? _splitHostPort(_str(map['tcp.server'])).$2 : 14580,
  );
}

bool _isAprsIs(Map<String, Object?> map) {
  final proto = _str(map['proto']).toLowerCase();
  return proto.isEmpty || proto == 'aprsis';
}

String _str(Object? v) {
  if (v == null) return '';
  if (v is String) return v.trim();
  return v.toString().trim();
}

String _normalizeSsid(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return '';
  final n = int.tryParse(t);
  if (n == null || n < 0 || n > 15) return '';
  return '$n';
}

String _symbolCode(String raw) {
  if (raw.length < 2) return '';
  if (raw[0] != '/') return '';
  final code = raw.substring(1, 2);
  if (code.trim().isEmpty) return '';
  return code;
}

(String, int) _splitHostPort(String raw) {
  final v = raw.trim();
  if (v.isEmpty) return ('', 14580);
  if (v.startsWith('[')) {
    final end = v.indexOf(']');
    if (end > 0) {
      final host = v.substring(1, end);
      final rest = v.substring(end + 1);
      final port = rest.startsWith(':')
          ? (int.tryParse(rest.substring(1)) ?? 14580)
          : 14580;
      return (host.trim(), _validPort(port));
    }
  }
  final first = v.indexOf(':');
  if (first > 0 && first == v.lastIndexOf(':')) {
    final port = int.tryParse(v.substring(first + 1));
    if (port != null) return (v.substring(0, first).trim(), _validPort(port));
  }
  return (v, 14580);
}

int _validPort(int p) => p > 0 && p <= 65535 ? p : 14580;
