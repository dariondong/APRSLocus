import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

class AgentAllowEntry {
  final String call;
  final String note;
  final String at;

  const AgentAllowEntry({required this.call, this.note = '', this.at = ''});

  bool get usable => call.replaceAll('*', '').replaceAll('-', '').isNotEmpty;

  bool hitsCall(String call) {
    final c = call.trim().toUpperCase();
    final p = this.call;
    if (p.isEmpty || c.isEmpty) return false;
    if (!p.contains('-') && !p.contains('*')) return _withSsids(p, c);
    if (!p.contains('*')) return p == c;
    final head = p.endsWith('-*') ? p.substring(0, p.length - 2) : null;
    if (head != null && head.isNotEmpty && !head.contains('*')) {
      return _withSsids(head, c);
    }
    return RegExp('^${p.split('*').map(RegExp.escape).join('.*')}\$').hasMatch(c);
  }

  static bool _withSsids(String base, String call) =>
      call == base ||
      RegExp('^${RegExp.escape(base)}-[0-9]{1,2}\$').hasMatch(call);

  static AgentAllowEntry? fromJson(Object? j) {
    if (j is! Map) return null;
    final call = j['call']?.toString().trim().toUpperCase() ?? '';
    if (call.isEmpty) return null;
    return AgentAllowEntry(
      call: call,
      note: j['note']?.toString() ?? '',
      at: j['at']?.toString() ?? '',
    );
  }
}

class AgentAllow {
  static const String kBase = 'https://aprslocus.theez.top/';
  static const String kPath = 'assets/agent_allow.json';

  static const String kApplyEmail = 'mc081208@163.com';

  static const String kCommitmentZh = 'assets/agent_commitment_zh.txt';
  static const String kCommitmentEn = 'assets/agent_commitment_en.txt';

  static const String _kCache = 'agentAllowCacheJson';
  static const String _kCheckedAt = 'agentAllowCheckedAt';

  static const Duration kRefresh = Duration(hours: 6);

  final List<AgentAllowEntry> entries;
  final String updated;

  const AgentAllow(this.entries, {this.updated = ''});

  static AgentAllow? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! Map) return null;
      final raw = j['entries'];
      if (raw is! List) return null;
      final out = <AgentAllowEntry>[];
      for (final it in raw) {
        final e = AgentAllowEntry.fromJson(it);
        if (e != null && e.usable) out.add(e);
      }
      return AgentAllow(out, updated: j['updated']?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  bool allows(String call) {
    final c = call.trim();
    if (c.isEmpty) return false;
    for (final e in entries) {
      if (e.hitsCall(c)) return true;
    }
    return false;
  }

  static Future<AgentAllow?> cached() async {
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

  static Future<AgentAllow?> fetch(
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
      final al = parse(text);
      if (al == null) return null;
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCache, text);
      await p.setInt(_kCheckedAt, DateTime.now().millisecondsSinceEpoch);
      return al;
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }
}
