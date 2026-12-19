import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../model/min_version.dart';

class MinVersionStore {
  static const String kBase = 'https://aprslocus.theez.top/';
  static const String kPath = 'assets/min_version.json';

  static const String _kCache = 'minVersionCacheJson';
  static const String _kCheckedAt = 'minVersionCheckedAt';

  static const Duration kRefresh = Duration(hours: 6);

  static Future<MinVersion?> cached() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_kCache);
      if (s == null || s.isEmpty) return null;
      return MinVersion.parse(s);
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
      final mv = MinVersion.parse(text);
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
