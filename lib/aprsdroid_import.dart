// SPDX-License-Identifier: GPL-2.0-or-later
/// 读 APRSdroid 导出的 `profile-*.aprs` 文件（其实是一份 JSON）。
///
/// APRSdroid 的「导出配置」把 SharedPreferences 原样写出来，键名见
/// `res/xml/preferences.xml` 与 `res/xml/backend_tcp.xml`：
/// `callsign` / `ssid` / `passcode` / `symbol` / `tcp.server`。
/// 我们只取首次引导真正需要的几项，其余一律忽略 —— 不要替用户决定
/// 信标间隔、地图、音频这些 APRSdroid 专属设置。
library;

import 'dart:convert';

/// 从 APRSdroid 配置里读出来的、本应用认识的字段。
class AprsdroidProfile {
  const AprsdroidProfile({
    required this.callsign,
    this.ssid = '',
    this.passcode = '',
    this.symbol = '',
    this.server = '',
    this.port = 14580,
  });

  /// 去掉 SSID 的呼号（大写）。
  final String callsign;

  /// 后缀（`'0'`–`'15'`，不含前导 `-`；空串 = 不带后缀）。
  final String ssid;

  /// APRS-IS passcode；`'-1'` 表示只接收。空串 = 文件里没写。
  final String passcode;

  /// APRS 符号代码（单个字符，表固定 `/`）。认不出时为空串。
  final String symbol;

  /// APRS-IS 服务器；空串 = 不导入服务器。
  final String server;
  final int port;

  String get fullCall => ssid.isEmpty ? callsign : '$callsign-$ssid';
}

/// 解析失败返回 null（不是 JSON、不是对象、没有呼号）。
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
  // 少数旧配置会把 SSID 直接写在呼号里（BG7LZQ-9）；拆出来，免得
  // 呼号校验把整串判成非法。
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
    // 只在它是 APRS-IS 配置时搬服务器：KISS/AFSK 的 `tcp.server`
    // 可能是以前留下的，照搬会连到用户没选过的地方。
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

/// APRSdroid 的 SSID 是 0–15；不合法就当没写（不擅自改成别的值）。
String _normalizeSsid(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return '';
  final n = int.tryParse(t);
  if (n == null || n < 0 || n > 15) return '';
  return '$n';
}

/// `symbol` 形如 `/>`（表 + 代码）。本应用只支持主表 `/`，
/// 其他表（`\`、覆盖字符）宁可不用默认符号也不要显示错图。
String _symbolCode(String raw) {
  if (raw.length < 2) return '';
  if (raw[0] != '/') return '';
  final code = raw.substring(1, 2);
  if (code.trim().isEmpty) return '';
  return code;
}

/// `host` / `host:port` / `[v6]:port` 三种写法。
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
