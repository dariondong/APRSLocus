import 'dart:async';
import 'dart:math';
import 'terms_version.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme.dart';
import 'widgets.dart';
import 'state.dart';
import 'blacklist.dart';
import 'sponsor_page.dart';
import 'terms_page.dart';
import 'story_page.dart';
import 'material.dart';
import 'contributors.dart';

/// 彩蛋呼号 → 台词

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with TickerProviderStateMixin {
  /// 作者本人头像（随包携带：与「代码贡献」那块同一套思路 ——
  /// avatars.githubusercontent.com 国内时通时不通，头像榜不能整屏首字母）。
  static const String _authorAvatarAsset = 'assets/avatars/dariondong.jpg';

  /// 分享通道：Android 调用系统分享面板（ACTION_SEND）
  static const _shareChannel = MethodChannel('com.aprslocus/share');

  /// 本机安装标识：与远程限制名单里比对的是**同一个值**（只在本机生成，不上传）
  String _deviceId = '';

  /// 「代码贡献」名单：默认内置快照，打开页面时先用缓存、再按需从 GitHub 更新。
  List<Contributor> _contributors = Contributors.kSnapshot;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// 分享文案
  String get _shareText => S.of(context).shareText;

  /// 分享到系统：Android 弹系统分享面板，其他平台复制文案
  Future<void> _shareToSystem() async {
    if (_isAndroid) {
      try {
        await _shareChannel.invokeMethod('shareText', {'text': _shareText});
        return;
      } catch (_) {}
    }
    await _copyShareText();
  }

  /// 复制分享文案到剪贴板
  Future<void> _copyShareText() async {
    await Clipboard.setData(ClipboardData(text: _shareText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).shareTextCopied),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: C.ink,
      ),
    );
  }

  /// 打开下载页（GitHub Releases）
  void _openDownload() {
    launchUrl(
      Uri.parse('https://github.com/dariondong/APRSLocus/releases'),
      mode: LaunchMode.externalApplication,
    );
  }

  /// 分享面板
  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 头部
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: C.blueBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.share_rounded, color: C.blue, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).shareApp,
                            style: ts(16, w: FontWeight.w800),
                          ),
                          // 标题与副标题之间必须留一行间隙：原来两行贴着（0px），
                          // 「分享 APRSLocus」下面紧接着「APRSlocus · v1.6.x」，
                          // 看起来就是被挤在一起（用户反馈「APRSlocus 的下面太挤了」）。
                          const SizedBox(height: 3),
                          Text(
                            'APRSlocus · v${AppState.appVersion}',
                            style: ts(11, c: C.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: C.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // 分享到系统（仅 Android：调系统分享面板）
                if (_isAndroid) ...[
                  _shareOption(
                    icon: Icons.send_rounded,
                    color: C.green,
                    title: S.of(context).shareToSystem,
                    subtitle: S.of(context).shareToSystemDesc,
                    onTap: () {
                      Navigator.pop(context);
                      _shareToSystem();
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                // 复制分享文案
                _shareOption(
                  icon: Icons.copy_rounded,
                  color: C.blue,
                  title: S.of(context).copyShareText,
                  subtitle: 'Android / Windows / iOS',
                  onTap: () {
                    Navigator.pop(context);
                    _copyShareText();
                  },
                ),
                const SizedBox(height: 10),
                // 打开下载页
                _shareOption(
                  icon: Icons.download_rounded,
                  color: C.orange,
                  title: S.of(context).openDownload,
                  subtitle: 'github.com/dariondong/APRSLocus/releases',
                  onTap: () {
                    Navigator.pop(context);
                    _openDownload();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shareOption({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: C.bgSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(13, w: FontWeight.w700)),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: ts(10, c: C.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 17, color: C.greyLight),
            ],
          ),
        ),
      ),
    );
  }

  /// Hero 底图视差量（0~240，随滚动量变化）
  final ValueNotifier<double> _heroScroll = ValueNotifier<double>(0);

  // ─── 封面彩蛋：点一下抖一下 → 翻面 → 把那一页故事递过来 ───
  // 抖动（damped 正弦）与翻牌各占一个控制值；`_flipped` 是逻辑上的「已翻面」。
  // 翻牌过程因为要按角度换内容（正面/背面），所以自己 setState，不用 AnimatedBuilder。
  late final AnimationController _shakeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _flipCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );
  bool _flipped = false;
  Timer? _storyTimer;
  Offset _eggPos = Offset.zero;

  /// 点击封面：**一次点击就是一次激活** —— 抖一下，翻过面，接着把那一页故事
  /// 递过去（[_activateHeroEgg]）。
  ///
  /// 这里原本是「点一下，等 5 秒再翻面」。等待只会让人以为点坏了：那 5 秒里
  /// 屏幕一动不动，谁也看不出这是彩蛋还是卡住了。现在翻牌动画一走完就走。
  void _heroTapped() {
    if (_flipped) {
      _unflipHeroEgg();
      return;
    }
    HapticFeedback.mediumImpact();
    _shakeCtrl.forward(from: 0);
    _activateHeroEgg();
  }

  /// 翻到背面 → 等翻牌动画走完 → 打开那一页故事（[openStory]：能内嵌的平台在
  /// 应用内整屏翻开，不能的交给浏览器）。
  ///
  /// 为什么还留着这 0.72 秒：先让人看见「翻过来了」，再把故事递过去；一点就走
  /// 的话，抖动与翻面这两下就白做了。这期间再点一次（[_unflipHeroEgg]）会把
  /// 这次打开取消掉。
  void _activateHeroEgg() {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null) _eggPos = box.size.center(Offset.zero);
    _flipped = true;
    _fireParticles(_eggPos);
    HapticFeedback.heavyImpact();
    _flipCtrl.forward(from: 0);
    _storyTimer?.cancel();
    _storyTimer = Timer(const Duration(milliseconds: 720), () {
      _storyTimer = null;
      if (!mounted) return;
      openStory(context);
    });
  }

  void _unflipHeroEgg() {
    // 翻回正面 = 放弃这次彩蛋，顺带取消还没打开的那一页
    _storyTimer?.cancel();
    _storyTimer = null;
    HapticFeedback.selectionClick();
    _flipCtrl.reverse().then((_) {
      if (mounted) setState(() => _flipped = false);
    });
  }

  /// 抖动位移：0→6px 的正弦衰减，只在每次点击后的 0.7 秒里跑。
  static double _shakeOffset(double t) {
    if (t <= 0) return 0;
    return sin(t * pi * 9) * 6.0 * (1 - t);
  }

  // ─── 粒子动画 ───
  AnimationController? _ctrl;
  final List<_Particle> _particles = [];
  Offset _particleCenter = Offset.zero;
  bool _showParticles = false;
  OverlayEntry? _particleOverlay;

  void _fireParticles(Offset center) {
    final rng = Random();
    _particles.clear();
    for (var i = 0; i < 28; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 80.0 + rng.nextDouble() * 160.0;
      _particles.add(
        _Particle(
          color: [
            Colors.red,
            Colors.orange,
            Colors.blue,
            Colors.green,
            Colors.purple,
            Colors.pink,
          ][rng.nextInt(6)],
          dx: cos(angle) * speed,
          dy: sin(angle) * speed - 60,
          size: 3.0 + rng.nextDouble() * 5.0,
        ),
      );
    }
    _particleCenter = center;
    _showParticles = true;
    _ctrl?.forward(from: 0);
  }

  void _fireEmojiParticles(Offset center) {
    final rng = Random();
    _particles.clear();
    for (var i = 0; i < 30; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 90.0 + rng.nextDouble() * 180.0;
      _particles.add(
        _Particle(
          color: Colors.transparent,
          dx: cos(angle) * speed,
          dy: sin(angle) * speed - 70,
          size: 16.0 + rng.nextDouble() * 8.0,
          emoji: i.isEven ? '🐱' : '❤️',
        ),
      );
    }
    _particleCenter = center;
    _showParticles = true;
    _particleOverlay?.remove();
    _particleOverlay = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl!,
          builder: (_, __) => SizedBox.expand(
            child: CustomPaint(
              painter: _ParticlePainter(
                center: _particleCenter,
                progress: _ctrl!.value,
                particles: _particles,
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_particleOverlay!);
    _ctrl?.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    // 取一次本机安装标识。为什么要放在能看到的地方：被限制的人只会看到拦截页，
    // 而"想核对 / 想申诉"的人得先能看到它 —— 支持往来里我们只认这个值。
    Blacklist.deviceId().then((v) {
      if (mounted && v.isNotEmpty) setState(() => _deviceId = v);
    });
    // 「代码贡献」名单：先用缓存/快照把界面填上，再按需（6 小时内不重复）拉 GitHub。
    unawaited(_loadContributors());
    _ctrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1200),
        )..addListener(
          () => setState(() {
            if (_ctrl!.isCompleted) {
              _showParticles = false;
              _particleOverlay?.remove();
              _particleOverlay = null;
            }
          }),
        );
  }

  @override
  void dispose() {
    _storyTimer?.cancel();
    _particleOverlay?.remove();
    _particleOverlay = null;
    _ctrl?.dispose();
    _shakeCtrl.dispose();
    _flipCtrl.dispose();
    _heroScroll.dispose();
    super.dispose();
  }

  /// 拉一次「代码贡献」名单：先把缓存填上，再按需（6 小时内不重复）从 GitHub 更新。
  ///
  /// 失败不做事 —— 界面继续用内置快照（见 lib/contributors.dart 的类注释）。
  Future<void> _loadContributors() async {
    final cached = await Contributors.cached();
    if (!mounted) return;
    if (cached != null && cached.isNotEmpty) {
      setState(() => _contributors = cached);
    }
    final fresh = await Contributors.refreshIfStale();
    if (mounted && fresh != null && fresh.isNotEmpty) {
      setState(() => _contributors = fresh);
    }
  }

  /// 「代码贡献」一行的文案：GitHub 账号 → (呼号, 贡献内容)。
  ///
  /// 已知账号在这里配好 —— 改名单时**两边一起改**（GitHub 账号 + 呼号 / 贡献）；
  /// 没登记过的新贡献者显示账号 + 通用「贡献代码」：名字已经由 GitHub 自动带出来，
  /// 不会漏人，只是文案朴素一点。
  static (String, String) _contributorMeta(S t, String login) {
    switch (login.toLowerCase()) {
      // nimenhagg：PR #1 英文界面；#29 / #30 WLAN 电台直连与泛化型号支持。
      case 'nimenhagg':
        return (
          'BD3QID',
          '${t.codeContributionIcomLan} · ${t.codeContributionI18n}',
        );
      // Liyuchen0118：PR #7 Docs / i18n zh-TW（繁中翻譯）。
      case 'liyuchen0118':
        return ('BA4UAX', t.codeContributionZhTw);
      // ju1c3rSH：PR #10 协议页支持繁體中文（繁中翻譯）。
      case 'ju1c3rsh':
        return ('BA7KSM', t.codeContributionTranslation);
      // xaxovo：PR #2 设置页 UI 统一；#4 / #5 BG2HCB 彩蛋；#34 清零更新通道。
      case 'xaxovo':
        return ('清零（BG2HCB）', t.settingsContribCodeOptimization);
      // FengziLeo：PR #11 位置报文数据扩展与独立状态报文。
      case 'fengzileo':
        return ('BH7GZB', t.codeContribution);
      // zhwb187：PR #38 UTF-8 / GBK 自动识别。
      case 'zhwb187':
        return ('BG7PFE', t.codeContributionEncoding);
      // guanzi008：PR #41 UV-K10 Pro 的 BLE 订阅与原生 0x02E1 解包。
      case 'guanzi008':
        return ('guanzi008', t.codeContributionK10);
      default:
        return (login, t.codeContribution);
    }
  }

  /// 名单展示顺序：已知贡献者按固定顺序（与 GitHub 上出现先后一致，不会因为
  /// 提交数变化而跳来跳去），新账号按提交数从多到少接在后面。
  List<Contributor> _orderedContributors() {
    const known = [
      'nimenhagg',
      'liyuchen0118',
      'ju1c3rsh',
      'xaxovo',
      'fengzileo',
      'zhwb187',
      'guanzi008',
    ];
    final byLogin = <String, Contributor>{
      for (final c in _contributors) c.login.toLowerCase(): c,
    };
    final out = <Contributor>[];
    for (final l in known) {
      final c = byLogin.remove(l);
      if (c != null) out.add(c);
    }
    final rest = byLogin.values.toList()
      ..sort((a, b) => b.commits.compareTo(a.commits));
    return out..addAll(rest);
  }

  /// 一位贡献者一行（GitHub 头像版）：头像 + 呼号 + 贡献内容。
  ///
  /// 头像走 `avatars.githubusercontent.com`（GitHub 的 `avatar_url`）；拉不到时
  /// 退回「账号首字符」的色块 —— 离线 / 被墙都不该让这一行空成灰条。
  /// 清零（BG2HCB）保留长按彩蛋。
  Widget _contributorRow(S t, Contributor c) {
    final (call, role) = _contributorMeta(t, c.login);
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Row(
        children: [
          _contributorAvatar(c),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  call,
                  style: ts(13, w: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  role,
                  style: ts(11, c: C.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (c.login.toLowerCase() == 'xaxovo') {
      return GestureDetector(
        onLongPress: () => _onEggTap('BG2HCB'),
        child: row,
      );
    }
    return row;
  }

  /// 头像：40 的圆，加载中 / 失败都先给首字符色块（不闪白）。
  /// 头像：**已知账号优先用随包资源**（国内网络下 avatars.githubusercontent.com
  /// 时通时不通，若只走网络就会整屏首字母）；没有随包头像的新贡献者走网络，
  /// 再失败才退回首字符色块。
  Widget _contributorAvatar(Contributor c) {
    const size = 40.0;
    final fallback = _initialAvatar(c, size);
    final local = Contributors.localAvatarOf(c.login);
    // 头像只有 40 逻辑像素：解码时按 3 倍密度裁，别把整张原图读进内存。
    // （Image(image:) 没有 cacheWidth 参数，要包一层 ResizeImage ——
    //   Image.network/asset 的 cacheWidth 只是它的语法糖。）
    final int cache = (size * 3).round();
    final ImageProvider? provider = local != null
        ? ResizeImage(AssetImage(local), width: cache)
        : (c.avatar.isEmpty
            ? null
            : ResizeImage(NetworkImage(c.avatar), width: cache));
    if (provider == null) return fallback;
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image(
          image: provider,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
          frameBuilder: (context, child, frame, wasSync) =>
              frame == null && !wasSync ? fallback : child,
        ),
      ),
    );
  }

  /// 首字符色块：颜色按账号散列固定（同一账号每次都是同一种颜色）。
  Widget _initialAvatar(Contributor c, double size) {
    final name = c.login.trim();
    final ch = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    final hue = (name.toLowerCase().hashCode.abs() % 360).toDouble();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: HSLColor.fromAHSL(1, hue, 0.5, 0.55).toColor(),
      ),
      alignment: Alignment.center,
      child: Text(
        ch,
        style: ts(15, c: Colors.white, w: FontWeight.w700),
      ),
    );
  }

  void _onEggTap(String call) {
    final l10n = S.of(context);
    final msg = switch (call) {
      'BG7LZQ' => l10n.eggBg7lzq,
      'BG7PGW' => l10n.eggBg7pgw,
      'BG7LMW' => l10n.eggBg7lmw,
      'BG7OSL' => l10n.eggBg7osl,
      'BG2HCB' => l10n.eggBg2hcb,
      _ => null,
    };
    if (msg == null) return;
    HapticFeedback.mediumImpact();
    if (call == 'BG7OSL' || call == 'BG2HCB') {
      // 图片彩蛋：OSL 袋鼠 / BG2HCB 专属
      final eggAsset = call == 'BG7OSL'
          ? 'assets/osl.png'
          : 'assets/bg2hcb.jpg';
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                eggAsset,
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 12),
              Text(
                call,
                style: ts(13, c: C.blue, w: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                msg,
                style: ts(16, w: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).close, style: ts(13, c: C.grey)),
            ),
          ],
        ),
      );
      if (call == 'BG2HCB') {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          _fireEmojiParticles(box.size.center(Offset.zero));
        }
      }
      return;
    }
    // 弹提示框
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              call,
              style: ts(13, c: C.blue, w: FontWeight.w700),
            ),
            SizedBox(height: 10),
            Text(
              msg,
              style: ts(16, w: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).ok, style: ts(13, c: C.blue)),
          ),
        ],
      ),
    );
    // 粒子从屏幕中央爆发
    final box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      _fireParticles(box.size.center(Offset.zero));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(S.of(context).about, style: ts(16, w: FontWeight.w700)),
          centerTitle: true,
        ),
      ),
      body: _buildBody(context),
    );
  }

  /// 整页内容。
  ///
  /// 拆出来是因为 Hero 有自己的入场动画与视差，跟下面这堆静态分节混在一起
  /// 之后，`build` 一眼看不到结构。
  Widget _buildBody(BuildContext context) {
    final t = S.of(context);
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            // 只把滚动量喂给底图视差，不 setState：整页不重建
            _heroScroll.value = n.metrics.pixels.clamp(0.0, 240.0);
            return false;
          },
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // 封面、名片卡与各分节共用**同一个限宽容器**：桌面宽屏下它们同宽，
              // 边缘才对得齐（以前正文 640、封面 560，宽屏上两套宽度错开一截）
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 44),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroCard(context),

                        // 名片卡放在封面**下方**，不压封面：早先让它上骑 14px 压住照片
                        // 下缘，结果照片被挡掉一条，看着像没对齐。现在留 14px 间隙。
                        const SizedBox(height: 14),
                        _profileCard(context),
                        // 名片卡 → 下面第一个板块：原来只有 0（名片卡下面直接就是
                        // 「代码贡献」的节标题），用户反馈「名片跟下面那个板块靠太近」。
                        // 22 与其它节之间的间距一致（节间距本来就是 22）。
                        const SizedBox(height: 22),

                        // ── 代码贡献 ──
                        _sectionHeader(
                          t.codeContributions,
                          Icons.code_rounded,
                          C.purple,
                        ),
                        // 节标题与卡片之间留 12：原来是 8，标题那行自带 24 高的图标底托，
                        // 8px 会让标题看起来「贴在卡片上」（用户反馈空隙不够）。
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              // 名单**从 GitHub 拉**（见 lib/contributors.dart）：拉到
                              // 就用 GitHub 的，拉不到（离线 / 被墙 / 限流）用内置快照。
                              // 新 PR 合并后不用再改这里 —— 名单会自己长出来。
                              for (final c in _orderedContributors())
                                _contributorRow(t, c),
                              // 说明来源：避免「为什么这里没有我」的疑问。
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 2),
                                child: Text(t.codeContributionsSource,
                                    style: ts(11, c: C.grey, h: 1.5)),
                              ),
                              // 再给一个 GitHub 上的完整入口（头像版 / 提交数）。
                              _linkRow(
                                icon: Icons.code_rounded,
                                label: t.codeContributions,
                                value: 'GitHub',
                                url:
                                    'https://github.com/dariondong/APRSLocus/graphs/contributors',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // ── 开源与许可（原「开源致谢」+「许可证声明」并成一节） ──
                        _sectionHeader(
                          t.ossLicenseSection,
                          Icons.favorite_rounded,
                          C.red,
                        ),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _ossGrid(context),
                              _linkRow(
                                icon: Icons.description_rounded,
                                label: t.licenseName,
                                value: 'GPL-3.0',
                                url:
                                    'https://github.com/dariondong/APRSLocus/blob/main/LICENSE',
                              ),
                              // 随包发的第三方程序与全部依赖包的许可。
                              // Hamlib 那行是必须的：Windows 安装包里带着它的
                              // rigctld（GPL），GPL 要求把出处与许可写清楚。
                              _linkRow(
                                icon: Icons.settings_remote_rounded,
                                label: t.ossHamlib,
                                value: 'GPL-2.0-or-later',
                                url: 'https://github.com/Hamlib/Hamlib',
                              ),
                              _linkRow(
                                icon: Icons.article_rounded,
                                label: t.ossAllLicenses,
                                value: t.ossView,
                                onTap: () => showLicensePage(
                                  context: context,
                                  applicationName: 'APRSLocus',
                                  applicationVersion: AppState.appVersion,
                                  applicationLegalese:
                                      'GNU GPL v3 · Copyright © BG7LZQ',
                                ),
                              ),
                              _termsRow(context),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 0),
                                child: Text(
                                  t.ossBundledNote,
                                  style: ts(11, c: C.grey, h: 1.5),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 12),
                                child: Text(
                                  t.licenseStatement,
                                  style: ts(11, c: C.grey, h: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // ── 地图数据来源（**不止高德**：国内高德/腾讯/百度 +
                        // 天地图 + 国际 OSM/CARTO/Esri/OpenTopo，各图源都要写清楚）──
                        _sectionHeader(
                          t.mapSourcesTitle,
                          Icons.map_rounded,
                          C.blue,
                        ),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              // 品牌名保留原文（商标），右侧放域名，点击进官网
                              _linkRow(
                                icon: Icons.map_outlined,
                                label: 'Amap',
                                value: 'lbs.amap.com',
                                url: 'https://lbs.amap.com/',
                              ),
                              _linkRow(
                                icon: Icons.map_outlined,
                                label: 'Tencent Maps',
                                value: 'lbs.qq.com',
                                url: 'https://lbs.qq.com/',
                              ),
                              _linkRow(
                                icon: Icons.map_outlined,
                                label: 'Baidu Maps',
                                value: 'lbsyun.baidu.com',
                                url: 'https://lbsyun.baidu.com/',
                              ),
                              _linkRow(
                                icon: Icons.map_outlined,
                                label: 'Tianditu',
                                value: 'tianditu.gov.cn',
                                url: 'https://www.tianditu.gov.cn/',
                              ),
                              _linkRow(
                                icon: Icons.public_rounded,
                                label: 'OpenStreetMap',
                                value: 'openstreetmap.org',
                                url: 'https://www.openstreetmap.org/copyright',
                              ),
                              _linkRow(
                                icon: Icons.public_rounded,
                                label: 'CARTO',
                                value: 'carto.com',
                                url: 'https://carto.com/attributions',
                              ),
                              _linkRow(
                                icon: Icons.public_rounded,
                                label: 'Esri',
                                value: 'esri.com',
                                url: 'https://www.esri.com/',
                              ),
                              _linkRow(
                                icon: Icons.terrain_rounded,
                                label: 'OpenTopoMap',
                                value: 'opentopomap.org',
                                url: 'https://opentopomap.org/',
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 2),
                                child: Text(
                                  t.mapSourcesDesc,
                                  style: ts(11, c: C.grey, h: 1.5),
                                ),
                              ),
                              // 版权声明本身是法律文本，按各图源要求原样保留
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 2, 14, 12),
                                child: Text(
                                  '© OpenStreetMap contributors (ODbL) · '
                                  '© CARTO · © Esri · '
                                  '© OpenTopoMap (CC-BY-SA) · '
                                  'Tianditu © NGCC',
                                  style: ts(9.5, c: C.greyLight, h: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // ── 致谢名单（测试成员 + AI 算力 + 赞助入口并成一节） ──
                        _sectionHeader(
                          t.creditsSection,
                          Icons.group_rounded,
                          C.green,
                        ),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 14, 14, 0),
                                child: Text(t.testMembers, style: ts(11, c: C.grey)),
                              ),
                              // 标签 → 呼号胶囊：8 → 11（胶囊本身有 6 的上下内边距，
                              // 8 会让它看起来黏在标签下面）
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 11, 14, 12),
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _memberChip('BG7PGW'),
                                    _memberChip('BG7LMW'),
                                    _memberChip('BG7OSL'),
                                    _memberChip('BD3QID'),
                                    _memberChip('BG4LZY'),
                                  ],
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 6, 14, 14),
                                // BA3RZL **必须单独一行**（用户明确要求，且说「这很重要」）。
                                // 原来写成一整行『AI 算力支持 · BA3RZL 养生』：扫过去只看到
                                // 那个「标签」，提供算力的人被 `·` 混在句子中间、一眼看不见。
                                // 现在标签一行、呼号胶囊一行 —— 谁做了什么是两行分别可读的。
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.aiSupport, style: ts(10.5, c: C.greyLight)),
                                    const SizedBox(height: 8),
                                    // **与上面测试成员同一套呼号胶囊**。
                                    //
                                    // 用户原话：「关于页 BA3RZL 单独一行 这很重要！」→
                                    // 接着又问「跟上面呼号一样吗，这是个重要人物」——
                                    // 也就是说：光把 `AI 算力支持 · BA3RZL 养生` 拆成一行
                                    // 普通文字还不够，**样式也得和上面那几个呼号一致**，
                                    // 否则他在这一节里看着仍然不像「被点名的人」。
                                    // 所以这里用同一个 `_memberChip`（同一颗绿色胶囊 +
                                    // 天线图标），把「养生」留作胶囊后面的小字备注。
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        _memberChip('BA3RZL'),
                                        Text('养生', style: ts(11, c: C.grey)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              _sponsorRow(context),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // ── 用户反馈 ──
                        _sectionHeader(
                          t.feedback,
                          Icons.forum_rounded,
                          C.orange,
                        ),
                        const SizedBox(height: 8),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              _linkRow(
                                icon: Icons.public_rounded,
                                label: t.officialWebsite,
                                value: 'aprslocus.theez.top',
                                url: 'https://aprslocus.theez.top/',
                              ),
                              _linkRow(
                                icon: Icons.link_rounded,
                                label: t.projectRepo,
                                value: 'GitCode',
                                url: 'https://gitcode.com/DarionDong/APRSLocus',
                              ),
                              _linkRow(
                                icon: Icons.code_rounded,
                                label: t.projectRepo,
                                value: 'GitHub',
                                url: 'https://github.com/dariondong/APRSLocus',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // ── 伙伴 ──
                        _sectionHeader(
                          t.partners,
                          Icons.handshake_rounded,
                          C.blue,
                        ),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: _partnerRow(
                            name: 'APRSNET.CN',
                            desc: t.partnerAprsnetCnDesc,
                            url: 'https://aprsnet.cn/',
                          ),
                        ),

                        const SizedBox(height: 28),
                        const SizedBox(height: 22),

                        // ── 本机安装标识 ──
                        // 放在这里而不是只放拦截页：被限制的人才会看到拦截页，
                        // 而"想核对 / 想申诉"的人必须先能**看到**它。
                        _sectionHeader(t.blId, Icons.fingerprint_rounded, C.blue),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _idRow(context),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                                child: Text(
                                  t.blContact,
                                  style: ts(11, c: C.grey, h: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _footer(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ─── 粒子层 ───
        if (_showParticles)
          IgnorePointer(
            child: CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ParticlePainter(
                center: _particleCenter,
                progress: _ctrl!.value,
                particles: _particles,
              ),
            ),
          ),
      ],
    );
  }

  /// 封面：常态是 [_heroFront]，点击触发彩蛋后翻到背面 [_heroBack]。
  ///
  /// 翻牌用透视 + 绕 Y 轴旋转；转过 90° 时把内容换成背面并再做一次水平镜像，
  /// 背面的文字才不会左右反着显示。抖动只作用在最外层位移上，不影响旋转。
  Widget _heroCard(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, cons) {
        final h = _heroHeightFor(cons.maxWidth);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          // 点一次抖一次、翻面，然后打开那一页故事；翻到背面后再点一下翻回正面
          onTap: _heroTapped,
          child: SizedBox(
            height: h,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: Listenable.merge([_shakeCtrl, _flipCtrl]),
              builder: (_, _) {
                final angle = _flipCtrl.value * pi;
                final showBack = angle > pi / 2;
                final content = showBack
                    ? _heroBack(context)
                    : _heroFront(context);
                return Transform.translate(
                  offset: Offset(_shakeOffset(_shakeCtrl.value), 0),
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(angle),
                    child: showBack
                        ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(pi),
                            child: content,
                          )
                        : content,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// 封面背面（彩蛋）：深色卡片 + 一句「保持好奇心」。
  Widget _heroBack(BuildContext context) {
    final t = S.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2440), Color(0xFF2B2A55), Color(0xFF3A2350)],
        ),
        boxShadow: [
          BoxShadow(
            color: C.ink.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            // 两团柔光，给纯深色底一点层次（不引新 token，用白低透明度）
            Positioned(
              top: -50,
              right: -40,
              child: _heroGlow(140, 0.10),
            ),
            Positioned(
              bottom: -60,
              left: -30,
              child: _heroGlow(160, 0.07),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(height: 18),
                    Text(
                      t.eggCuriosityWorld,
                      textAlign: TextAlign.center,
                      style: ts(
                        20,
                        w: FontWeight.w800,
                        ls: 0.2,
                        c: Colors.white,
                        h: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'APRSlocus',
                      style: ts(
                        11,
                        c: Colors.white.withValues(alpha: 0.55),
                        ls: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 提示可以点回正面（不给文案，省一个 l10n 键）
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Icon(
                Icons.touch_app_rounded,
                size: 17,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroGlow(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );

  /// 封面正面：实景照片 + 玻璃质感标题（[_heroCard] 未翻转时显示）。
  ///
  /// 高度随宽度走（[_heroHeightFor]）：底图是 3:2，固定高度在桌面宽屏下会被
  /// `cover` 裁得只剩中间一条，山峰就切出去了。
  Widget _heroFront(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: C.ink.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: C.ink.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: LayoutBuilder(
            builder: (ctx, cons) {
              final h = _heroHeightFor(cons.maxWidth);
              return SizedBox(
                height: h,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 底图：随滚动轻微视差（放大 12% 留出位移余量）
                    AnimatedBuilder(
                      animation: _heroScroll,
                      builder: (_, __) => Transform.scale(
                        scale: 1.12,
                        child: Transform.translate(
                          offset: Offset(0, -_heroScroll.value * 0.035),
                          child: Image.asset(
                            // 封面照片由 BA4JLD 提供（飞机：西部航空 A320）。
                            'assets/about_hero.jpg',
                            // **永远 cover**：不让底图两侧留空。
                            //
                            // 早先的超宽屏分支用 `BoxFit.contain`（怕裁掉主体），
                            // 但卡片高度有 300 的上限、而容器宽到 600 —— 也就是
                            // 「容器比例 2.0 > 图片比例 1.5」在任何 ≥600 宽的屏幕上
                            // 都成立，于是**每次**都走 contain：照片缩成中间一条，
                            // 两侧各空 75px。后果在横屏最明显 —— Logo 那张玻璃卡
                            // 坐在左边空白上（用户报的「logo 背景没有完全填充」）。
                            //
                            // 改成 cover + `Alignment.center`：铺满整张卡，同时把
                            // 飞机完整留在可视区（这张图主体在正中，顶对齐会切掉
                            // 起落架；被裁掉的是画面最上/最下的纯天空）。
                            // 视差把底图放大 12%（上下各多出 6%），足够容纳最大
                            // 8.4px 的上移，不会露边。
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                    // 顶部压暗 + 底部渐隐：白字压在亮天空上也能读清
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          // 底部要**尽早**压暗：标题落在 ~70% 高度，
                          // 那里还压着明亮的山体，0.30 的白字根本立不住。
                          // 因此从 55% 就开始起色，到 78% 已经够深。
                          colors: [
                            Colors.black.withValues(alpha: 0.26),
                            Colors.transparent,
                            C.ink.withValues(alpha: 0.58),
                            C.ink.withValues(alpha: 0.94),
                          ],
                          stops: const [0.0, 0.30, 0.55, 1.0],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Spacer(),
                              _glassBox(
                                radius: 99,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                child: Text(
                                  'v${AppState.appVersion}',
                                  style: ts(
                                    10.5,
                                    c: Colors.white,
                                    w: FontWeight.w700,
                                    ls: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              _glassBox(
                                radius: 16,
                                padding: const EdgeInsets.all(5),
                                child: AppLogo(size: 40),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'APRSlocus',
                                      style: ts(
                                        24,
                                        w: FontWeight.w800,
                                        ls: -0.6,
                                        c: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      S.of(context).aboutSubtitle,
                                      style: ts(
                                        12,
                                        c: Colors.white.withValues(
                                          alpha: 0.90,
                                        ),
                                        h: 1.3,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // 内侧极细描边：卡片与照片之间多一道光边
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                            width: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// 名片卡：封面下方的一张小卡，把「身份 + 官网 + 分享」收在一处。
  ///
  /// 以前这三样拆成「作者」分节 + 一张独立的分享卡，一页光这两块就占两个分节；
  /// 并成一张卡之后整页少一个分节，封面与身份也连成了一体。
  /// **不放作者个人站**：那是作者自己的站，跟 App 官网不是一回事，这里只留官网。
  ///
  /// v1.6.163 重排了一圈留白（用户反馈「名片有点太挤」）：原来头部内边距是
  /// `14/12/10`、两行文字之间只有 2px、右边那颗官网图标离卡片边缘也只有 12 ——
  /// 窄屏（两行文字 + 图标挤在一行）上整块看着像被压扁了。现在按「每行都有自己的
  /// 呼吸」给：标题/副标题间距 4px，头部 16/15/14/13，分享行 16/13，并把官网图标
  /// 放到 34×34 加 tooltip（顺带给桌面端鼠标悬停一个「这是官网」的说明）。
  Widget _profileCard(BuildContext context) {
    final t = S.of(context);
    return Container(
      decoration: cardDeco(r: 20),
      child: Column(
        children: [
          // 头部：呼号 · 名字（长按呼号仍是彩蛋）
          GestureDetector(
            onLongPress: () => _onEggTap('BG7LZQ'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 14, 13),
              child: Row(
                children: [
                  _authorAvatar(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'BG7LZQ · Darion',
                          style: ts(14.5, w: FontWeight.w700, ls: -0.1),
                        ),
                        const SizedBox(height: 4),
                        Text(t.author, style: ts(11, c: C.grey)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _iconChip(
                    icon: Icons.language_rounded,
                    url: 'https://aprslocus.theez.top/',
                  ),
                ],
              ),
            ),
          ),
          // 分享入口：整行可点。分享只留这一处（右上角不再放重复的图标按钮）
          InkWell(
            onTap: _showShareSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: C.border, width: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.share_rounded, size: 15, color: C.blue),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(t.shareApp, style: ts(12, c: C.slate)),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 17, color: C.grey),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 作者头像：44 的圆，外面一圈细边（与卡片描边同色），加载失败退回首字母。
  Widget _authorAvatar() {
    const size = 44.0;
    // 内圈实际可用尺寸 = 44 - 2 * 1.5（描边内边距），fallback 按它给，
    // 否则在 ClipOval 里会溢出（debug 下会报 overflow 斑马条）。
    final inner = size - 3;
    final fallback = Container(
      width: inner,
      height: inner,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: C.indigo.withValues(alpha: 0.9),
      ),
      alignment: Alignment.center,
      child: Text('D', style: ts(16, c: Colors.white, w: FontWeight.w700)),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(1.5),
      child: ClipOval(
        child: Image.asset(
          _authorAvatarAsset,
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }

  /// 名片卡右上角的小图标按钮（官网入口）
  Widget _iconChip({required IconData icon, required String url}) {
    return Tooltip(
      // 只图标不带字，桌面端悬停能看出它指向哪
      message: url.replaceFirst(RegExp(r'^https?://'), '').replaceAll('/', ''),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: C.blueBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 17, color: C.blue),
        ),
      ),
    );
  }

  /// 赞助与鸣谢入口行（并进「致谢名单」卡）
  Widget _sponsorRow(BuildContext context) {
    final t = S.of(context);
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SponsorPage()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8C00), Color(0xFFEA580C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Text(t.sponsors, style: ts(12, c: C.slate)),
            // 值右对齐并允许省略：西语那版「查看作者与赞助详情」很长，
            // 硬塞会直接撑出 RenderFlex 溢出条
            Expanded(
              child: Text(
                t.viewSponsorDetails,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(12, c: C.blue, w: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 页脚：法律声明 + 复制应用信息 + 摄影署名。
  Widget _footer(BuildContext context) {
    final t = S.of(context);
    return Column(
      children: [
        // 一条细分割线收尾
        Container(height: 1, color: C.border),
        const SizedBox(height: 18),
        Text(
          t.usageNotice,
          textAlign: TextAlign.center,
          style: ts(11, c: C.grey, h: 1.7),
        ),
        const SizedBox(height: 10),
        Text(
          t.licenseNotice,
          textAlign: TextAlign.center,
          style: ts(10, c: C.greyLight, h: 1.7),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () {
            // 顺带带上本机安装标识：用户报问题时复制一次就带全了
            final info = t.appInfoText(AppState.appVersion) +
                (_deviceId.isEmpty ? '' : '\n${t.blId}: $_deviceId');
            Clipboard.setData(ClipboardData(text: info));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.appInfoCopied),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: C.ink,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: C.greyBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.copy_rounded, size: 14, color: C.grey),
                const SizedBox(width: 6),
                Text(t.copyAppInfo, style: ts(12, c: C.slate)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        // 摄影署名（与关于页 Hero 底图对应）：照片换了，署名跟着换 ——
        // 关于页只在页脚保留这一处，不在封面上再压一条重复的。
        Text(
          '封面摄影 · BA4JLD',
          textAlign: TextAlign.center,
          style: ts(9.5, c: C.greyLight, ls: 0.2),
        ),
      ],
    );
  }

  // ── 组件 ──

  /// Hero 封面的高度。
  ///
  /// 底图是 3:2（1280×853），容器高度按宽度推：手机竖屏（~360 宽）大约
  /// 232；平板/桌面（≥600 宽）给到 300 封顶。
  double _heroHeightFor(double w) => (w * 0.64).clamp(196.0, 300.0);

  /// 玻璃质感。
  ///
  /// 这里**故意不做真模糊**：`BackdropFilter` 每帧都要把背后的照片离屏重画
  /// 一遍（见 lib/material.dart 顶部关于模糊代价的说明），而 Hero 底图还带
  /// 视差动画，套上去等于每帧多一次全层 saveLayer。半透明白 + 顶部高光 +
  /// 一道细描边在照片上已经足够像玻璃，代价为零。
  Widget _glassBox({
    required Widget child,
    double radius = 14,
    EdgeInsetsGeometry padding = const EdgeInsets.all(6),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.30),
          width: 0.8,
        ),
      ),
      child: child,
    );
  }

  Widget _sectionHeader(String title, IconData icon, Color c) {
    return Row(
      children: [
        // 淡色底托 + 彩色图标，比光秃秃一个图标更成体系
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: c),
        ),
        const SizedBox(width: 8),
        Text(title, style: ts(13, w: FontWeight.w800)),
        const SizedBox(width: 10),
        // 右侧细横线：把标题和内容一条条串起来
        Expanded(child: Container(height: 1, color: C.border)),
      ],
    );
  }

  /// 本机安装标识：短显示 + 点一下复制**全值**。
  ///
  /// 不整条显示的原因：32 位十六进制在窄屏上必然溢出（西语那版标签还长），
  /// 而这里要的是"一眼认得出、点一下能复制走"，不是给人念的。
  Widget _idRow(BuildContext context) {
    final short = _deviceId.isEmpty
        ? '…'
        : '${_deviceId.substring(0, 8)}…'
              '${_deviceId.substring(_deviceId.length - 6)}';
    return InkWell(
      onTap: _copyId,
      // 长按 = 切换**本地白名单**（本机豁免远程限制）。在拦截页长按是"解封"，
      // 这里长按是同一个开关 —— 否则一旦豁免就再也回不去，没法再自测封禁。
      onLongPress: _toggleLocalExempt,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.copy_rounded, size: 15, color: C.grey),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                short,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(
                  12,
                  w: FontWeight.w600,
                ).copyWith(fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 复制本机安装标识（申诉时把它发给我们即可核对）
  Future<void> _copyId() async {
    if (_deviceId.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _deviceId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).copiedClipboard),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: C.ink,
      ),
    );
  }

  /// 长按安装标识 → 切换本地白名单（本机豁免远程限制）。
  ///
  /// 按要求**不给任何提示**（静默切换）。在拦截页长按是"解封"，这里长按是同一个开关 ——
  /// 否则一旦豁免就再也回不去，没法再自测封禁。
  Future<void> _toggleLocalExempt() async {
    final on = await Blacklist.localExempt();
    await Blacklist.setLocalExempt(!on);
  }

  Widget _row(String label, String value, {VoidCallback? onLongPress}) {
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: ts(12, c: C.slate),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(value, style: ts(12, w: FontWeight.w600)),
          if (onLongPress != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ],
      ),
    );
    if (onLongPress != null) {
      return GestureDetector(onLongPress: onLongPress, child: row);
    }
    return row;
  }

  Widget _linkRow({
    required IconData icon,
    required String label,
    required String value,
    String? url,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ??
          (url == null
              ? null
              : () => launchUrl(Uri.parse(url),
                  mode: LaunchMode.externalApplication)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: C.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: ts(12, c: C.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: ts(12, c: C.blue, w: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Icon(Icons.open_in_new_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 伙伴行：站名 + 一句介绍。
  ///
  /// 为什么单开一行而不是复用 [_linkRow]：那些行的右边是「值」——短标签
  /// （GPL-3.0、GitHub）。伙伴这一行要说的是**一个站 + 它的那句话**，
  /// 塞进「左标签 + 右值」会把那句话挤成右边一小串。
  ///
  /// 用户明确要求那句描述**单独一行**：站名在上、描述在下，行尾一个外链箭头。
  Widget _partnerRow({
    required String name,
    required String desc,
    required String url,
  }) {
    return InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.public_rounded, size: 15, color: C.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: ts(12, w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(desc, style: ts(11, c: C.grey)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.open_in_new_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 用户协议入口行（App 内页面，非外链）
  Widget _termsRow(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TermsPage()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.assignment_rounded, size: 15, color: C.blue),
            SizedBox(width: 8),
            Text(S.of(context).userAgreement, style: ts(12, c: C.slate)),
            Spacer(),
            Text(
              kTermsVersion,
              style: ts(12, c: C.blue, w: FontWeight.w600),
            ),
            SizedBox(width: 2),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  /// 「开源与许可」卡顶部的 2×2 网格。
  ///
  /// 四个开源项原本是四行「图标 + 标题 + 说明」，白占四行高度；排成两列后高度
  /// 减半，宽屏下也不至于每行只有几个字。
  Widget _ossGrid(BuildContext context) {
    final t = S.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ossCell(
                icon: Icons.flutter_dash,
                color: C.blue,
                title: t.osFlutter,
                desc: t.osFlutterDesc,
                right: true,
              ),
            ),
            Expanded(
              child: _ossCell(
                icon: Icons.map_rounded,
                color: C.green,
                // 原来这里只写「高德地图」——实际用到的图源不止一家，改成
                // 「地图图源」并在说明里列全（详细官网链接见上一节）。
                title: t.osMapSources,
                desc: t.osMapSourcesDesc,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _ossCell(
                icon: Icons.cell_tower_rounded,
                color: C.purple,
                title: t.osAprs,
                desc: t.osAprsDesc,
                right: true,
              ),
            ),
            Expanded(
              child: _ossCell(
                icon: Icons.group_rounded,
                color: C.orange,
                title: t.osHam,
                desc: t.osHamDesc,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 2×2 网格里的一格：淡色底托图标 + 标题 + 说明。
  ///
  /// 格子之间用**边框**而不是竖直分割线：`Row` 里那条 `Container(width: 0.4)` 得
  /// 靠 `IntrinsicHeight` + `stretch` 才撑得满高（多一次固有尺寸测量），而两格的
  /// 说明文字行数未必一样——边框方案不受影响。
  Widget _ossCell({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    bool right = false,
    bool bottom = true,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        border: Border(
          right:
              right ? BorderSide(color: C.border, width: 0.4) : BorderSide.none,
          bottom: bottom
              ? BorderSide(color: C.border, width: 0.4)
              : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 13, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(12, w: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(desc, style: ts(11, c: C.grey, h: 1.4)),
        ],
      ),
    );
  }

  /// 测试成员呼号 chip（长按仍是彩蛋）
  Widget _memberChip(String call) {
    return GestureDetector(
      onLongPress: () => _onEggTap(call),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: C.green.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.settings_input_antenna_rounded,
              size: 12,
              color: C.green,
            ),
            const SizedBox(width: 5),
            Text(call, style: ts(11.5, c: C.green, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  /// 长按触发彩蛋的行
  Widget _eggRow(String label, String call) {
    return GestureDetector(
      onLongPress: () => _onEggTap(call),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: ts(12, c: C.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(call, style: ts(12, w: FontWeight.w600)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }
}

// ─── 粒子效果 ───

class _Particle {
  final Color color;
  final double dx, dy, size;
  final String? emoji;
  _Particle({
    required this.color,
    required this.dx,
    required this.dy,
    required this.size,
    this.emoji,
  });
}

class _ParticlePainter extends CustomPainter {
  final Offset center;
  final double progress;
  final List<_Particle> particles;

  _ParticlePainter({
    required this.center,
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress;
    final opacity = (1.0 - p).clamp(0.0, 1.0);
    for (final pt in particles) {
      final dx = center.dx + pt.dx * p;
      final dy = center.dy + pt.dy * p + 80 * p * p; // 重力
      final s = pt.size * (1.0 - p * 0.5);
      if (pt.emoji != null) {
        final tp = TextPainter(
          text: TextSpan(
            text: pt.emoji,
            style: TextStyle(
              fontSize: s,
              color: Colors.black.withValues(alpha: opacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(dx - tp.width / 2, dy - tp.height / 2));
      } else {
        final paint = Paint()
          ..color = pt.color.withValues(alpha: opacity)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(dx, dy), s, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}
