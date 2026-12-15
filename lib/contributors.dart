import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'net/http_send.dart';

class Contributor {
  final String login;

  final int commits;

  final String avatar;

  const Contributor(this.login, this.commits, {this.avatar = ''});

  Map<String, dynamic> toJson() =>
      {'login': login, 'contributions': commits, 'avatar_url': avatar};

  static Contributor? fromJson(Object? j) {
    if (j is! Map) return null;
    final login = (j['login'] ?? '').toString().trim();
    if (login.isEmpty) return null;
    final raw = j['contributions'];
    final n = raw is int ? raw : int.tryParse('$raw') ?? 0;
    return Contributor(
      login,
      n < 0 ? 0 : n,
      avatar: (j['avatar_url'] ?? '').toString().trim(),
    );
  }
}

class Contributors {
  static const String kApi =
      'https://api.github.com/repos/dariondong/APRSLocus/contributors?per_page=100';

  static const Duration kRefresh = Duration(hours: 6);

  static const String kOwner = 'dariondong';

  static const String _kCache = 'contributorsCacheJson';
  static const String _kCheckedAt = 'contributorsCheckedAt';

  static const List<Contributor> kSnapshot = [
    Contributor(
      'nimenhagg',
      44,
      avatar: 'https://avatars.githubusercontent.com/u/119995761?v=4',
    ),
    Contributor(
      'xaxovo',
      5,
      avatar: 'https://avatars.githubusercontent.com/u/224216966?v=4',
    ),
    Contributor(
      'FengziLeo',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/115516738?v=4',
    ),
    Contributor(
      'ju1c3rSH',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/88557604?v=4',
    ),
    Contributor(
      'zhwb187',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/40254842?v=4',
    ),
    Contributor(
      'guanzi008',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/20619190?v=4',
    ),
    Contributor(
      'Liyuchen0118',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/49066016?v=4',
    ),
  ];

  static const Map<String, String> kAvatarAssets = {
    'nimenhagg': 'assets/avatars/nimenhagg.png',
    'xaxovo': 'assets/avatars/xaxovo.png',
    'fengzileo': 'assets/avatars/fengzileo.jpg',
    'ju1c3rsh': 'assets/avatars/ju1c3rsh.png',
    'zhwb187': 'assets/avatars/zhwb187.png',
    'guanzi008': 'assets/avatars/guanzi008.png',
    'liyuchen0118': 'assets/avatars/liyuchen0118.jpg',
  };

  static String? localAvatarOf(String login) =>
      kAvatarAssets[login.toLowerCase()];

  static List<Contributor>? parse(String text) {
    try {
      final j = jsonDecode(text);
      if (j is! List) return null;
      final out = <Contributor>[];
      for (final it in j) {
        final c = Contributor.fromJson(it);
        if (c == null) continue;
        final l = c.login.toLowerCase();
        if (l == kOwner || l.endsWith('[bot]') || l == 'web-flow') continue;
        out.add(c);
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  static Future<List<Contributor>?> cached() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_kCache);
      if (s == null || s.isEmpty) return null;
      final list = parse(s);
      return (list == null || list.isEmpty) ? null : list;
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

  static Future<List<Contributor>?> fetch({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final text = await httpSend(
        'GET',
        Uri.parse(kApi),
        headers: const {
          'User-Agent': 'APRSLocus',
          'Accept': 'application/vnd.github+json',
        },
        timeout: timeout,
      );
      final list = parse(text);
      if (list == null || list.isEmpty) return null;
      final p = await SharedPreferences.getInstance();
      await p.setString(
        _kCache,
        jsonEncode(list.map((e) => e.toJson()).toList()),
      );
      await p.setInt(_kCheckedAt, DateTime.now().millisecondsSinceEpoch);
      return list;
    } catch (_) {
      return null;
    }
  }

  static Future<List<Contributor>?> refreshIfStale({bool force = false}) async {
    if (!force) {
      final at = await lastChecked();
      if (at != null && DateTime.now().difference(at) < kRefresh) return null;
    }
    return fetch();
  }
}
