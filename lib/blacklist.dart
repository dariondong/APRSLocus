import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class BlacklistEntry {
  final String? call;
  final String? device;
  final String reason;
  final String at;

  final bool hard;

  const BlacklistEntry({
    this.call,
    this.device,
    this.reason = '',
    this.at = '',
    this.hard = true,
  });

  bool get usable =>
      (call != null &&
          call!.replaceAll('*', '').replaceAll('-', '').isNotEmpty) ||
      (device != null && device!.isNotEmpty);

  bool hitsCall(String call) {
    final c = call.trim().toUpperCase();
    final p = this.call;
    if (p == null || p.isEmpty || c.isEmpty) return false;
    if (!p.contains('-') && !p.contains('*')) {
      return _withSsids(p, c);
    }
    if (!p.contains('*')) return p == c;
    final head = p.endsWith('-*') ? p.substring(0, p.length - 2) : null;
    if (head != null && head.isNotEmpty && !head.contains('*')) {
      return _withSsids(head, c);
    }
    return RegExp('^${p.split('*').map(RegExp.escape).join('.*')}\$')
        .hasMatch(c);
  }

  static bool _withSsids(String base, String call) =>
      call == base ||
      RegExp('^${RegExp.escape(base)}-[0-9]{1,2}\$').hasMatch(call);

  static BlacklistEntry? fromJson(Object? j) {
    if (j is! Map) return null;
    String? s(Object? v) {
      final t = v?.toString().trim() ?? '';
      return t.isEmpty ? null : t;
    }

    return BlacklistEntry(
      call: s(j['call'])?.toUpperCase(),
      device: s(j['device'])?.toLowerCase(),
      reason: j['reason']?.toString() ?? '',
      at: j['at']?.toString() ?? '',
      hard: j['hard'] is bool ? (j['hard'] as bool) : true,
    );
  }
}

class BlacklistHit {
  final String reason;
  final String matched;

  final bool hard;

  const BlacklistHit(this.reason, this.matched, {this.hard = true});
}

class Blacklist {
  static const String kBase = 'https://aprslocus.theez.top/';
  static const String kPath = 'assets/blacklist.json';

  static const String _kCache = 'blacklistCacheJson';
  static const String _kCheckedAt = 'blacklistCheckedAt';
  static const String _kDeviceId = 'blacklistDeviceId';
  static const String _kLocalExempt = 'blacklistLocalExempt';

  static const Duration kRefresh = Duration(hours: 6);

  final List<BlacklistEntry> entries;
  final String updated;

  const Blacklist(this.entries, {this.updated = ''});

  static Blacklist? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map) return null;
      final raw = j['entries'];
      if (raw is! List) return null;
      final out = <BlacklistEntry>[];
      for (final it in raw) {
        final e = BlacklistEntry.fromJson(it);
        if (e != null && e.usable) out.add(e);
      }
      return Blacklist(out, updated: j['updated']?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  BlacklistHit? match(String call, String deviceId, {bool exemptSoft = false}) {
    final d = deviceId.trim().toLowerCase();
    for (final e in entries) {
      if (exemptSoft && !e.hard) continue;
      if (e.hitsCall(call)) {
        return BlacklistHit(e.reason, e.call!, hard: e.hard);
      }
      if (e.device != null && e.device == d && d.isNotEmpty) {
        return BlacklistHit(e.reason, e.device!, hard: e.hard);
      }
    }
    return null;
  }

  static Future<bool> localExempt() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool(_kLocalExempt) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setLocalExempt(bool v) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kLocalExempt, v);
    } catch (_) {}
  }

  static Future<String> deviceId() async {
    try {
      final p = await SharedPreferences.getInstance();
      final cur = p.getString(_kDeviceId);
      if (cur != null && cur.isNotEmpty) return cur;
      final r = Random.secure();
      final id = List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
      await p.setString(_kDeviceId, id);
      return id;
    } catch (_) {
      return '';
    }
  }

  static Future<Blacklist?> cached() async {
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

  static Future<Blacklist?> fetch(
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
      final bl = parse(text);
      if (bl == null) return null;
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCache, text);
      await p.setInt(_kCheckedAt, DateTime.now().millisecondsSinceEpoch);
      return bl;
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }
}
