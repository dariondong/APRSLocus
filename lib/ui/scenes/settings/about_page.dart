import 'dart:async';
import 'dart:math';
import '../../../model/terms_version.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../state.dart';

import 'sponsor_page.dart';
import 'terms_page.dart';
import 'story_page.dart';
import '../../widgets/app_surface.dart';
import '../../../data/sources/blacklist_store.dart';
import '../../../model/contributor.dart';
import '../../../data/sources/contributors_store.dart';



class AboutPage extends StatefulWidget {
  const AboutPage({super.key});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with TickerProviderStateMixin {
  static const String _authorAvatarAsset = 'assets/avatars/dariondong.jpg';

  static const _shareChannel = MethodChannel('com.aprslocus/share');

  String _deviceId = '';

  List<Contributor> _contributors = Contributors.kSnapshot;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  String get _shareText => S.of(context).shareText;

  Future<void> _shareToSystem() async {
    if (_isAndroid) {
      try {
        await _shareChannel.invokeMethod('shareText', {'text': _shareText});
        return;
      } catch (_) {}
    }
    await _copyShareText();
  }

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

  void _openDownload() {
    launchUrl(
      Uri.parse('https://github.com/dariondong/APRSLocus/releases'),
      mode: LaunchMode.externalApplication,
    );
  }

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

  final ValueNotifier<double> _heroScroll = ValueNotifier<double>(0);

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

  void _heroTapped() {
    if (_flipped) {
      _unflipHeroEgg();
      return;
    }
    HapticFeedback.mediumImpact();
    _shakeCtrl.forward(from: 0);
    _activateHeroEgg();
  }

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
    _storyTimer?.cancel();
    _storyTimer = null;
    HapticFeedback.selectionClick();
    _flipCtrl.reverse().then((_) {
      if (mounted) setState(() => _flipped = false);
    });
  }

  static double _shakeOffset(double t) {
    if (t <= 0) return 0;
    return sin(t * pi * 9) * 6.0 * (1 - t);
  }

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
    Blacklist.deviceId().then((v) {
      if (mounted && v.isNotEmpty) setState(() => _deviceId = v);
    });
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

  static (String, String) _contributorMeta(S t, String login) {
    switch (login.toLowerCase()) {
      case 'nimenhagg':
        return (
          'BD3QID',
          '${t.codeContributionIcomLan} · ${t.codeContributionI18n}',
        );
      case 'liyuchen0118':
        return ('BA4UAX', t.codeContributionZhTw);
      case 'ju1c3rsh':
        return ('BA7KSM', t.codeContributionTranslation);
      case 'xaxovo':
        return ('清零（BG2HCB）', t.settingsContribCodeOptimization);
      case 'fengzileo':
        return ('BH7GZB', t.codeContribution);
      case 'zhwb187':
        return ('BG7PFE', t.codeContributionEncoding);
      case 'guanzi008':
        return ('guanzi008', t.codeContributionK10);
      default:
        return (login, t.codeContribution);
    }
  }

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

  Widget _contributorAvatar(Contributor c) {
    const size = 40.0;
    final fallback = _initialAvatar(c, size);
    final local = Contributors.localAvatarOf(c.login);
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

  Widget _buildBody(BuildContext context) {
    final t = S.of(context);
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            _heroScroll.value = n.metrics.pixels.clamp(0.0, 240.0);
            return false;
          },
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 44),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroCard(context),

                        const SizedBox(height: 14),
                        _profileCard(context),
                        const SizedBox(height: 22),

                        _sectionHeader(
                          t.codeContributions,
                          Icons.code_rounded,
                          C.purple,
                        ),
                        const SizedBox(height: 12),
                        SoftCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (final c in _orderedContributors())
                                _contributorRow(t, c),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 2),
                                child: Text(t.codeContributionsSource,
                                    style: ts(11, c: C.grey, h: 1.5)),
                              ),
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
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.aiSupport, style: ts(10.5, c: C.greyLight)),
                                    const SizedBox(height: 8),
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

  Widget _heroCard(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, cons) {
        final h = _heroHeightFor(cons.maxWidth);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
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
                    AnimatedBuilder(
                      animation: _heroScroll,
                      builder: (_, __) => Transform.scale(
                        scale: 1.12,
                        child: Transform.translate(
                          offset: Offset(0, -_heroScroll.value * 0.035),
                          child: Image.asset(
                            'assets/about_hero.jpg',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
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

  Widget _profileCard(BuildContext context) {
    final t = S.of(context);
    return Container(
      decoration: cardDeco(r: 20),
      child: Column(
        children: [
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

  Widget _authorAvatar() {
    const size = 44.0;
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

  Widget _iconChip({required IconData icon, required String url}) {
    return Tooltip(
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

  Widget _footer(BuildContext context) {
    final t = S.of(context);
    return Column(
      children: [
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
        Text(
          '封面摄影 · BA4JLD',
          textAlign: TextAlign.center,
          style: ts(9.5, c: C.greyLight, ls: 0.2),
        ),
      ],
    );
  }


  double _heroHeightFor(double w) => (w * 0.64).clamp(196.0, 300.0);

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
        Expanded(child: Container(height: 1, color: C.border)),
      ],
    );
  }

  Widget _idRow(BuildContext context) {
    final short = _deviceId.isEmpty
        ? '…'
        : '${_deviceId.substring(0, 8)}…'
              '${_deviceId.substring(_deviceId.length - 6)}';
    return InkWell(
      onTap: _copyId,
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
            Flexible(
              child: Text(
                value,
                style: ts(12, c: C.blue, w: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.open_in_new_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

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

  Widget _ossGrid(BuildContext context) {
    final t = S.of(context);
    Widget row(Widget left, Widget right) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Expanded(child: left), Expanded(child: right)],
          ),
        );
    return Column(
      children: [
        row(
          _ossCell(
            icon: Icons.flutter_dash,
            color: C.blue,
            title: t.osFlutter,
            desc: t.osFlutterDesc,
            right: true,
          ),
          _ossCell(
            icon: Icons.map_rounded,
            color: C.green,
            title: t.osMapSources,
            desc: t.osMapSourcesDesc,
          ),
        ),
        row(
          _ossCell(
            icon: Icons.cell_tower_rounded,
            color: C.purple,
            title: t.osAprs,
            desc: t.osAprsDesc,
            right: true,
          ),
          _ossCell(
            icon: Icons.group_rounded,
            color: C.orange,
            title: t.osHam,
            desc: t.osHamDesc,
          ),
        ),
      ],
    );
  }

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
          Text(
            desc,
            style: ts(11, c: C.grey, h: 1.4),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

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
      final dy = center.dy + pt.dy * p + 80 * p * p;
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
