import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

class NoticeDoc {
  final String body;

  final DateTime? fetchedAt;

  final bool fromCache;

  const NoticeDoc(this.body, {this.fetchedAt, this.fromCache = false});
}

class NoticeStore {
  NoticeStore._();
  static final NoticeStore instance = NoticeStore._();

  static const String base = 'https://aprslocus.theez.top';

  static const Duration _timeout = Duration(seconds: 6);

  static const String _kCacheBody = 'noticeCacheBody';
  static const String _kCacheLang = 'noticeCacheLang';
  static const String _kCacheAt = 'noticeCacheAt';

  String? lastError;

  String _urlFor(String lang) =>
      '$base/notice/${lang.isEmpty ? 'en' : lang}.md';

  Future<NoticeDoc?> load({required String lang}) async {
    lastError = null;
    final tried = <String>[lang, 'en'];
    for (final l in tried) {
      final body = await _fetch(_urlFor(l));
      if (body != null && body.trim().isNotEmpty) {
        await _saveCache(body, l);
        return NoticeDoc(body, fetchedAt: DateTime.now());
      }
    }
    final cached = await _loadCache();
    if (cached != null) {
      lastError = 'offline';
      return cached;
    }
    lastError = 'unavailable';
    return null;
  }

  Future<NoticeDoc?> cachedOnly() => _loadCache();

  Future<String?> _fetch(String url) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = _timeout;
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
      final resp = await req.close();
      if (resp.statusCode != 200) return null;
      return await resp.transform(utf8.decoder).join();
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  Future<void> _saveCache(String body, String lang) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCacheBody, body);
      await p.setString(_kCacheLang, lang);
      await p.setInt(_kCacheAt, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {}
  }

  Future<NoticeDoc?> _loadCache() async {
    try {
      final p = await SharedPreferences.getInstance();
      final body = p.getString(_kCacheBody);
      if (body == null || body.trim().isEmpty) return null;
      final ms = p.getInt(_kCacheAt);
      return NoticeDoc(
        body,
        fetchedAt:
            ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
        fromCache: true,
      );
    } catch (_) {
      return null;
    }
  }

  static String summaryOf(String markdown) {
    for (final raw in markdown.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line == '---') continue;
      final text = stripInlineMarkdown(line.replaceFirst(RegExp(r'^#+\s*'), ''));
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  static String stripInlineMarkdown(String s) {
    var t = s;
    t = t.replaceAllMapped(
        RegExp(r'\[([^\]]*)\]\(([^)]*)\)'), (m) => m.group(1)!);
    t = t.replaceAll('`', '');
    t = t.replaceAll('**', '');
    t = t.replaceAll('~~', '');
    t = t.replaceAll(RegExp(r'(?<![*\w])\*(?!\*)'), '');
    return t.trim();
  }
}
