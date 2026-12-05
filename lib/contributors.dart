import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'net/http_send.dart';

/// ─── 关于页「代码贡献」的名单来源 ───
///
/// 名单**不手抄在代码里**：从 GitHub 仓库的 contributors 接口拉，新 PR 合并后
/// 自动出现，不用每次发版前再去改关于页。
///
/// 三条与仓库里其它远程名单（黑名单 / 最低版本 / 强提醒）一致的做法：
///
///  1. **拉不到就用内置快照**（[kSnapshot]）：离线、被墙、GitHub 限流都不该让
///     「关于页」空一块。快照就是上一次拉到的样子，只在真拉到时更新。
///  2. **缓存 + 节流**：GitHub 匿名接口按 IP 限流（60 次/小时），而且关于页可能
///     被反复打开，所以成功结果落本地、6 小时内不重复拉（[kRefresh]）。
///  3. **拉到了才覆盖缓存**：失败不写缓存（否则一次网络抖动会把好名单冲成空）。
///
/// 为什么名单里要过滤掉几类账号（[parse]）：`web-flow` 是网页编辑时的提交者，
/// `*[bot]` 是机器人，仓库所有者自己已经在关于页名片卡上，不必再列一遍。
class Contributor {
  /// GitHub 账号（登录名）
  final String login;

  /// 该账号在仓库里的提交数（GitHub 的 `contributions`）
  final int commits;

  /// GitHub 头像地址（`avatar_url`）。可能为空（老缓存 / 匿名条目），
  /// 界面此时退回「账号首字符」的色块。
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
  /// GitHub 接口（与更新检查走同一个域；仓库是公开的，不需要 token）
  static const String kApi =
      'https://api.github.com/repos/dariondong/APRSLocus/contributors?per_page=100';

  /// 成功拉到后多久再拉一次（匿名接口按 IP 限流，别把额度和流量浪费在关于页上）
  static const Duration kRefresh = Duration(hours: 6);

  /// 仓库所有者：关于页名片卡已经写了作者，名单里不重复列
  static const String kOwner = 'dariondong';

  static const String _kCache = 'contributorsCacheJson';
  static const String _kCheckedAt = 'contributorsCheckedAt';

  /// 内置快照：**拉不到时用**，内容 = 上一次从 GitHub 拉到的名单（按提交数）。
  /// 新增贡献者后不需要手改这里 —— 下次联网成功自然会被 GitHub 名单覆盖；
  /// 只有想改「离线时的默认值」时才动它。
  ///
  /// 头像地址一并写死：离线时即便图片拉不到（会退回首字符色块），也尽量保留
  /// 上一次能显示的样子；这几个 u/<id> 是 GitHub 的稳定地址。
  static const List<Contributor> kSnapshot = [
    Contributor(
      'nimenhagg',
      44,
      avatar: 'https://avatars.githubusercontent.com/u/119995761?v=4',
    ), // BD3QID：WLAN 电台直连 · 国际化
    Contributor(
      'xaxovo',
      5,
      avatar: 'https://avatars.githubusercontent.com/u/224216966?v=4',
    ), // 清零（BG2HCB）：设置页 / 更新通道 / 彩蛋
    Contributor(
      'FengziLeo',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/115516738?v=4',
    ), // BH7GZB：位置报文数据扩展
    Contributor(
      'ju1c3rSH',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/88557604?v=4',
    ), // BA7KSM：繁體中文協議
    Contributor(
      'zhwb187',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/40254842?v=4',
    ), // BG7PFE：中文编码兼容
    Contributor(
      'guanzi008',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/20619190?v=4',
    ), // UV-K10 Pro 蓝牙解包
    Contributor(
      'Liyuchen0118',
      1,
      avatar: 'https://avatars.githubusercontent.com/u/49066016?v=4',
    ), // BA4UAX：繁體中文翻譯
  ];

  /// 已知贡献者的头像**随包携带**（`assets/avatars/<login>.*`）。
  ///
  /// 为什么不只依赖 `avatars.githubusercontent.com`：国内网络下它时通时不通，
  /// 而「头像榜」最怕的是一屏彩色首字母 —— 那看起来就像功能没做完。
  /// 包里这 7 张是打包时从 GitHub 取的同款头像（120px，共约 100KB）。
  static const Map<String, String> kAvatarAssets = {
    'nimenhagg': 'assets/avatars/nimenhagg.png',
    'xaxovo': 'assets/avatars/xaxovo.png',
    'fengzileo': 'assets/avatars/fengzileo.jpg',
    'ju1c3rsh': 'assets/avatars/ju1c3rsh.png',
    'zhwb187': 'assets/avatars/zhwb187.png',
    'guanzi008': 'assets/avatars/guanzi008.png',
    'liyuchen0118': 'assets/avatars/liyuchen0118.jpg',
  };

  /// 已知账号的随包头像路径（没有 → null，界面退回网络头像 / 首字母色块）。
  static String? localAvatarOf(String login) =>
      kAvatarAssets[login.toLowerCase()];

  /// 解析 GitHub 的 contributors 响应（也用于解析本地缓存）。
  ///
  /// 坏 JSON / 不是数组 → null（调用方按「拉不到」处理，回退快照）。
  /// 过滤：仓库所有者、机器人、`web-flow`（网页编辑的提交者，不是人）。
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

  /// 读本地缓存（没有 / 坏了 → null）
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

  /// 上次成功拉取的时间（给节流用）
  static Future<DateTime?> lastChecked() async {
    try {
      final p = await SharedPreferences.getInstance();
      final ms = p.getInt(_kCheckedAt);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  /// 拉一次 GitHub。失败返回 null（**不写缓存**，见类注释第 3 条）。
  static Future<List<Contributor>?> fetch({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final text = await httpSend(
        'GET',
        Uri.parse(kApi),
        headers: const {
          // GitHub API 要求带 User-Agent；Accept 固定 v3 JSON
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
      return null; // 离线 / 被墙 / 限流 / Web 上不支持 → 回退缓存或快照
    }
  }

  /// 给界面用：节流内的直接返回 null（表示「不用刷新」），否则拉一次。
  ///
  /// 调用方先 [cached] 把界面填上，再调本方法；返回非 null 时才需要 setState。
  static Future<List<Contributor>?> refreshIfStale({bool force = false}) async {
    if (!force) {
      final at = await lastChecked();
      if (at != null && DateTime.now().difference(at) < kRefresh) return null;
    }
    return fetch();
  }
}
