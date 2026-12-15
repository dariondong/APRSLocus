import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/version_compare.dart';

class MinVersion {
  static const String kBase = 'https://aprslocus.theez.top/';
  static const String kPath = 'assets/min_version.json';

  static const String _kCache = 'minVersionCacheJson';
  static const String _kCheckedAt = 'minVersionCheckedAt';

  static const Duration kRefresh = Duration(hours: 6);

  final String minVersion;

  final String reason;

  final String updated;

  const MinVersion({this.minVersion = '', this.reason = '', this.updated = ''});

  bool get active => minVersion.isNotEmpty;

  bool blocks(String current) =>
      active && compareVersions(current, minVersion) < 0;

  static String _norm(Object? v) =>
      (v?.toString() ?? '').trim().replaceFirst(RegExp('^[Vv]'), '');

  static MinVersion? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map) return null;
      return MinVersion(
        minVersion: _norm(j['minVersion'] ?? j['min_version']),
        reason: (j['reason'] ?? '').toString().trim(),
        updated: (j['updated'] ?? '').toString().trim(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<MinVersion?> cached() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_kCache);
      if (s == null || s.isEmpty) return null;
      return parse(s);
    } catch (_) {
      return null;
    }
  }

  static Future<DateTime?> lastChecked() async {
    try {
      final p = await SharedPreferences.getInstance();
      final ms = p.getInt(_kCheckedAt);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  static Future<MinVersion?> fetch(
      {Duration timeout = const Duration(seconds: 8)}) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = timeout;
      final url = Uri.parse(kBase).resolve(kPath).toString();
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
      final res = await req.close();
      if (res.statusCode != 200) return null;
      final text = await res.transform(utf8.decoder).join().timeout(timeout);
      final mv = parse(text);
      if (mv == null) return null;
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCache, text);
      await p.setInt(_kCheckedAt, DateTime.now().millisecondsSinceEpoch);
      return mv;
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }
}
