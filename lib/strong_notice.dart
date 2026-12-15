import 'dart:async';
import 'dart:convert';
import 'dart:io';

class StrongNotice {
  final String id;

  final String level;
  final String title;

  final String subtitle;

  final String body;
  final List<StrongNoticeAction> actions;

  final bool hard;

  final bool every;

  final String until;

  const StrongNotice({
    required this.id,
    required this.level,
    required this.title,
    required this.body,
    this.subtitle = '',
    this.actions = const [],
    this.hard = true,
    this.every = false,
    this.until = '',
  });

  static const String url = 'https://aprslocus.theez.top/assets/strong_notice.json';

  static const Duration refresh = Duration(hours: 6);

  String get key {
    final raw = '$id\u0001$title\u0001$subtitle\u0001$body';
    var h = 0;
    for (final c in raw.codeUnits) {
      h = (h * 31 + c) & 0x7FFFFFFF;
    }
    return '$id@${h.toRadixString(16).padLeft(8, '0')}';
  }

  bool worthShowing(Set<String> seen, {DateTime? now}) {
    if (id.isEmpty || title.trim().isEmpty || body.trim().isEmpty) return false;
    if (_expired(now ?? DateTime.now())) return false;
    if (!every && seen.contains(key)) return false;
    return true;
  }

  bool _expired(DateTime now) {
    final u = until.trim();
    if (u.isEmpty) return false;
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(u)) return false;
    final today = _beijingDate(now);
    return today.compareTo(u) > 0;
  }

  static List<StrongNotice> parseAll(String? text, String lang) {
    if (text == null || text.trim().isEmpty) return const [];
    try {
      final data = jsonDecode(text);
      if (data is! Map) return const [];
      final items = data['items'];
      if (items is! List) return const [];
      final out = <StrongNotice>[];
      for (final e in items) {
        if (e is! Map) continue;
        final n = _one(e, lang);
        if (n != null) out.add(n);
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static StrongNotice? pick(
    String? text,
    String lang,
    Set<String> seen, {
    DateTime? now,
  }) {
    for (final n in parseAll(text, lang)) {
      if (n.worthShowing(seen, now: now)) return n;
    }
    return null;
  }

  static StrongNotice? _one(Map raw, String lang) {
    final id = (raw['id'] ?? '').toString().trim();
    final title = textOf(raw['title'], lang);
    final subtitle = textOf(raw['subtitle'], lang);
    final body = textOf(raw['body'], lang);
    if (id.isEmpty || title.isEmpty || body.isEmpty) return null;
    final level = (raw['level'] ?? 'info').toString().trim().toLowerCase();
    final actions = <StrongNoticeAction>[];
    final rawActions = raw['actions'];
    if (rawActions is List) {
      for (final a in rawActions) {
        if (a is! Map) continue;
        final label = textOf(a['label'], lang);
        final url = (a['url'] ?? '').toString().trim();
        if (label.isEmpty) continue;
        actions.add(StrongNoticeAction(label: label, url: url));
      }
    }
    return StrongNotice(
      id: id,
      level: const ['info', 'warn', 'critical'].contains(level) ? level : 'info',
      title: title,
      subtitle: subtitle,
      body: body,
      actions: actions,
      hard: raw['hard'] is bool ? raw['hard'] as bool : true,
      every: raw['every'] is bool ? raw['every'] as bool : false,
      until: (raw['until'] ?? '').toString().trim(),
    );
  }

  static String textOf(Object? v, String lang) {
    if (v == null) return '';
    if (v is String) return v.trim();
    if (v is Map) {
      for (final k in _langChain(lang)) {
        final t = v[k];
        if (t is String && t.trim().isNotEmpty) return t.trim();
      }
      for (final e in v.values) {
        if (e is String && e.trim().isNotEmpty) return e.trim();
      }
    }
    return '';
  }

  static List<String> _langChain(String lang) {
    final l = lang.trim();
    if (l.isEmpty) return const ['zh', 'en'];
    final base = l.split(RegExp('[-_]')).first;
    final chain = <String>[l];
    if (base != l) chain.add(base);
    if (!chain.contains('en')) chain.add('en');
    return chain;
  }

  static String _beijingDate(DateTime now) {
    final bj = now.toUtc().add(const Duration(hours: 8));
    String two(int n) => n.toString().padLeft(2, '0');
    return '${bj.year}-${two(bj.month)}-${two(bj.day)}';
  }
}

class StrongNoticeAction {
  final String label;

  final String url;

  const StrongNoticeAction({required this.label, this.url = ''});
}

Future<String?> fetchStrongNoticeJson({
  required String userAgent,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client
        .getUrl(Uri.parse(StrongNotice.url))
        .timeout(timeout);
    req.headers.set(HttpHeaders.userAgentHeader, userAgent);
    req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    final resp = await req.close().timeout(timeout);
    if (resp.statusCode != 200) {
      await resp.drain<void>();
      return null;
    }
    return await resp.transform(utf8.decoder).join().timeout(timeout);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

enum NoticeBlockKind { heading, paragraph, bullet, mono }

class NoticeBlock {
  final NoticeBlockKind kind;
  final String text;

  const NoticeBlock(this.kind, this.text);
}

List<NoticeBlock> parseNoticeBody(String raw) {
  final out = <NoticeBlock>[];
  for (final line in raw.split('\n')) {
    final t = line.trim();
    if (t.isEmpty) continue;
    if (t.startsWith('【') && t.endsWith('】') && t.length > 2) {
      out.add(NoticeBlock(NoticeBlockKind.heading, t.substring(1, t.length - 1)));
      continue;
    }
    if ((t.startsWith('- ') || t.startsWith('· ')) && t.length > 2) {
      out.add(NoticeBlock(NoticeBlockKind.bullet, t.substring(2).trim()));
      continue;
    }
    if (t.startsWith('`') && t.endsWith('`') && t.length > 2) {
      out.add(NoticeBlock(NoticeBlockKind.mono, t.substring(1, t.length - 1)));
      continue;
    }
    out.add(NoticeBlock(NoticeBlockKind.paragraph, t));
  }
  return out;
}
