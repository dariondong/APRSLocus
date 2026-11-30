import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:url_launcher/url_launcher.dart';

import 'crac_cert.dart';
import 'entrance.dart';
import 'feature_page.dart';
import 'manual_page.dart';
import 'features.dart';
import 'notice.dart';
import 'notice_banner.dart';
import 'theme.dart';
import 'sponsor_page.dart';
import 'sport_rank_page.dart';
import 'guide.dart';
import 'tnc_page.dart';
import 'state.dart';
import 'widgets.dart';
import 'about_page.dart';
import 'check_update_page.dart';
import 'exit_app.dart';
import 'early_member.dart';
import 'honor_wall_page.dart';
import 'settings_pages.dart';
import 'subscriptions_page.dart';
import 'life_guard_page.dart';
import 'translate_page.dart';
import 'export_adif_page.dart';
import 'backup_page.dart';
import 'track_history_page.dart';
import 'theme_page.dart';
import 'theme_store.dart';
import 'theme_text.dart';

class SettingsPage extends StatefulWidget {
  final AppState state;

  /// 当前页签是不是本页（三套外壳都是 `IndexedStack` 常驻子页，见 [RiseIn.play]）。
  /// 默认 true：单独推入这个页面的地方不用管它。
  final bool isActive;

  const SettingsPage({super.key, required this.state, this.isActive = true});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AppState get st => widget.state;

  /// 公告入口正在取（见 [_openNotice]）：只用来在行尾换成一个转圈
  bool _noticeLoading = false;

  /// 设置搜索框。设置项多了之后，翻分类找一项比记住它在哪一页更难 ——
  /// 让它按标题/说明直接筛，比再分一层菜单有效。
  final TextEditingController _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SettingsPage old) {
    super.didUpdateWidget(old);
    // 离开设置页时清空搜索：下次进来看到的是完整目录，而不是上次的关键词。
    if (!widget.isActive && old.isActive) {
      _search.clear();
      _q = '';
    }
  }

  /// 按时段返回问候前缀（早上好/中午好/下午好/晚上好/夜深了）
  String get _greetingPrefix {
    final s = S.of(context);
    final h = DateTime.now().hour;
    if (h < 5) return s.greetNight;
    if (h < 11) return s.greetMorning;
    if (h < 13) return s.greetNoon;
    if (h < 18) return s.greetAfternoon;
    if (h < 22) return s.greetEvening;
    return s.greetNight;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final tx = Tx.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final query = _q.trim().toLowerCase();
        final searching = query.isNotEmpty;
        // 分组是这一页唯一的「目录」：电台/连接、显示、功能、系统、支持。
        // 每一项只出现一次，别再让同一个入口同时挂在分类卡和长列表里。
        final sections = <(String, List<_Entry>)>[
          (s.settingsSectionDaily, _dailyEntries(s, tx)),
          (s.settingsSectionDisplay, _displayEntries(s, tx)),
          (s.settingsSectionFeatures, _featureEntries(s, tx)),
          (s.settingsSectionSystem, _systemEntries(s, tx)),
          (s.settingsSectionSupport, _supportEntries(s, tx)),
        ];
        final results = <_Entry>[];
        if (searching) {
          for (final sec in sections) {
            for (final e in sec.$2) {
              if (e.matches(query)) results.add(e);
            }
          }
        }
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            // 卡片逐条淡入上移（`Column` 的替身，见 lib/entrance.dart）。
            // 现在一屏只有几个「分组卡」，比原先二十多张独立卡片轻得多。
            // 桌面窗口很宽时限制一列宽度，不然说明文字和右侧箭头会被拉得很散。
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: StaggerColumn(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  play: widget.isActive,
                  children: [
                // 页面标题：顶部栏已显示“设置”，这里用问候语（早上好，呼号）避免重复
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$_greetingPrefix${widget.state.myCall}',
                        style: T.h1,
                      ),
                    ),
                    // 早期成员徽标：呼号匹配时显示，点击打开专属会员卡页
                    SizedBox(width: 8),
                    HonorBadge(widget.state.myCall,
                        symbol: widget.state.mySymbol),
                  ],
                ),
                const SizedBox(height: 14),
                // 功能引导（首次进入显示；看过后不占位置）。搜索时先让位。
                if (!searching)
                  GuideTipCard(
                    guideId: 'settings',
                    state: widget.state,
                    margin: EdgeInsets.zero,
                  ),
                if (!searching) ...[
                  const SizedBox(height: 20),
                  // 操作证书那一小块：已认证 + 类别，姓名与证书编号打码
                  _certChip(),
                  // 连接状态横幅
                  _connBanner(),
                ],
                const SizedBox(height: 16),
                _searchField(s),
                const SizedBox(height: 18),
                if (searching)
                  results.isEmpty
                      ? _emptySearch(s)
                      : _group(s.settingsResults, results)
                else
                  for (final sec in sections) ...[
                    _group(sec.$1, sec.$2),
                    const SizedBox(height: 18),
                  ],
                if (!searching) ...[
                  if (defaultTargetPlatform != TargetPlatform.windows)
                    _backgroundTip(s),
                  // 退出应用（Android / 桌面）：结束后台服务并退出进程
                  if (canShowExitButton) ...[
                    const SizedBox(height: 16),
                    _exitButton(),
                  ],
                ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── 搜索框 ───

  Widget _searchField(S s) {
    return TextField(
      controller: _search,
      onChanged: (v) => setState(() => _q = v),
      textInputAction: TextInputAction.search,
      style: ts(13, w: FontWeight.w600),
      decoration: InputDecoration(
        hintText: s.settingsSearch,
        hintStyle: ts(13, c: C.grey),
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: C.grey),
        suffixIcon: _q.trim().isEmpty
            ? null
            : IconButton(
                tooltip: s.cancel,
                icon: Icon(Icons.close_rounded, size: 18, color: C.grey),
                onPressed: () {
                  _search.clear();
                  setState(() => _q = '');
                },
              ),
        isDense: true,
        filled: true,
        fillColor: C.surfaceFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: C.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: C.blue, width: 1.4),
        ),
      ),
    );
  }

  Widget _emptySearch(S s) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      decoration: cardDeco(),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 34, color: C.grey),
          const SizedBox(height: 10),
          Text(s.settingsSearchEmpty, style: ts(12.5, c: C.slate)),
        ],
      ),
    );
  }

  // ─── 入口定义（唯一的真源） ───

  List<_Entry> _dailyEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.person_rounded,
          color: C.blue,
          slot: 'catRadio',
          title: tx.byKey('radioCat'),
          desc: tx.byKey('radioCatDesc'),
          onTap: () => _push(StationSettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.my_location_rounded,
          color: C.green,
          slot: 'catBeacon',
          title: tx.byKey('beaconCat'),
          desc: tx.byKey('beaconCatDesc'),
          onTap: () => _push(BeaconSettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.wifi_rounded,
          color: C.purple,
          slot: 'catConnection',
          title: tx.byKey('connectionCat'),
          desc: tx.byKey('connectionCatDesc'),
          onTap: () => _push(ConnectionSettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.radio_rounded,
          color: C.indigo,
          slot: 'catDevice',
          title: tx.byKey('deviceCat'),
          desc: tx.byKey('deviceCatDesc'),
          onTap: () => _push(DeviceSettingsPage(state: st)),
        ),
      ];

  List<_Entry> _displayEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.palette_rounded,
          color: C.cyan,
          slot: 'catDisplay',
          title: tx.byKey('displayCat'),
          desc: tx.byKey('displayCatDesc'),
          onTap: () => _push(DisplaySettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.brush_rounded,
          color: const Color(0xFFDB2777),
          title: s.themeTitle,
          desc: s.themeDesc,
          onTap: () => _push(ThemePage(state: widget.state)),
        ),
        if (st.featureEnabled(AppFeature.tracks))
          _Entry(
            icon: Icons.route_rounded,
            color: C.green,
            title: s.historyTracks,
            desc: s.historyTracksDesc,
            onTap: () => _push(TrackHistoryPage(state: st)),
          ),
        if (st.featureEnabled(AppFeature.adif))
          _Entry(
            icon: Icons.file_download_rounded,
            color: const Color(0xFF16A34A),
            title: tx.byKey('exportAdif'),
            desc: s.exportAdifDesc,
            onTap: () => _push(ExportAdifPage(state: widget.state)),
          ),
      ];

  List<_Entry> _featureEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.tune_rounded,
          color: C.slate,
          title: s.featureModeTitle,
          desc: s.featureCatDesc,
          onTap: () => _push(FeaturePage(state: st)),
        ),
        if (st.featureEnabled(AppFeature.rank))
          _Entry(
            icon: Icons.leaderboard_rounded,
            color: const Color(0xFF16A34A),
            title: s.sportRank,
            desc: s.sportRankDesc,
            onTap: () => _push(SportRankPage(state: widget.state)),
          ),
        if (st.featureEnabled(AppFeature.honor))
          _Entry(
            icon: Icons.emoji_events_rounded,
            color: const Color(0xFFC9A227),
            title: s.honorWall,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => HonorWallPage(widget.state.myFullCall,
                      symbol: widget.state.mySymbol, symbolTable: '/')),
            ),
          ),
        if (st.featureEnabled(AppFeature.translate))
          _Entry(
            icon: Icons.translate_rounded,
            color: const Color(0xFF0E7490),
            title: s.translateSettings,
            onTap: () => _push(TranslateSettingsPage(state: st)),
          ),
        _Entry(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFEA580C),
          title: s.subsTitle,
          status: st.subUnread > 0 ? '${st.subUnread}' : null,
          onTap: () => _push(SubscriptionsPage(state: st)),
        ),
        if (st.featureEnabled(AppFeature.lifeGuard))
          _Entry(
            icon: Icons.health_and_safety_rounded,
            color: const Color(0xFFEF4444),
            title: s.lifeGuard,
            onTap: () => _push(LifeGuardPage(state: widget.state)),
          ),
      ];

  List<_Entry> _systemEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.tune_rounded,
          color: C.slate,
          slot: 'catAdvanced',
          title: tx.byKey('advancedCat'),
          desc: tx.byKey('advancedCatDesc'),
          onTap: () => _push(AdvancedSettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.storage_rounded,
          color: C.red,
          slot: 'catData',
          title: tx.byKey('dataCat'),
          desc: tx.byKey('dataCatDesc'),
          onTap: () => _push(DataSettingsPage(state: st)),
        ),
        _Entry(
          icon: Icons.system_update_rounded,
          color: const Color(0xFF0EA5A4),
          slot: 'catUpdate',
          title: tx.byKey('updateCat'),
          desc: tx.byKey('updateCatDesc'),
          onTap: () => _push(CheckUpdatePage(state: st)),
        ),
      ];

  List<_Entry> _supportEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.settings_backup_restore_rounded,
          color: const Color(0xFF7C3AED),
          title: tx.byKey('backupTitle'),
          desc: s.backupDesc,
          onTap: () => _push(BackupPage(state: widget.state)),
        ),
        _Entry(
          icon: Icons.campaign_rounded,
          color: const Color(0xFF0891B2),
          title: s.noticeTitle,
          desc: s.noticeEntryDesc,
          onTap: _openNotice,
          trailing: _noticeLoading
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
        _Entry(
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF2563EB),
          title: s.manualTitle,
          onTap: () => openManual(context),
        ),
        if (st.featureEnabled(AppFeature.sponsor))
          _Entry(
            icon: Icons.favorite_rounded,
            color: const Color(0xFFF59E0B),
            title: s.sponsorEntry,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SponsorPage()),
            ),
          ),
        _Entry(
          icon: Icons.info_rounded,
          color: const Color(0xFF0A5CFF),
          title: tx.byKey('about'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AboutPage()),
          ),
        ),
        _Entry(
          icon: Icons.feedback_rounded,
          color: const Color(0xFF0EA5E9),
          title: s.feedback,
          onTap: _openIssues,
        ),
      ];

  Widget _group(String title, List<_Entry> entries) {
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            title,
            style: ts(11, c: C.grey, w: FontWeight.w800, ls: 0.4),
          ),
        ),
        Container(
          decoration: cardDeco(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(C.radius),
            child: Column(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 54,
                      endIndent: 12,
                      color: C.border,
                    ),
                  _entryRow(entries[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _entryRow(_Entry e) {
    return InkWell(
      onTap: e.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: e.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: e.slot == null
                  ? Icon(e.icon, color: e.color, size: 17)
                  : ThemeController.instance.buildSlotIcon(
                      e.slot!,
                      size: 17,
                      color: e.color,
                      fallbackIcon: e.icon,
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    e.title,
                    style: ts(13, w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (e.desc != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      e.desc!,
                      style: ts(10.5, c: C.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (e.status != null) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: C.orangeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  e.status!,
                  style: ts(10, c: C.orange, w: FontWeight.w800),
                ),
              ),
            ],
            if (e.trailing != null) ...[
              const SizedBox(width: 6),
              e.trailing!,
            ],
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: C.grey, size: 18),
          ],
        ),
      ),
    );
  }

  /// 省电 / 后台提醒。原先散在设置页最底部的一整块，现在只在非 Windows
  /// 和其它入口并列；搜索时也隐藏，避免占满一屏。
  Widget _backgroundTip(S s) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: C.orangeBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.orange.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_clock_rounded, color: C.orange, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                s.backgroundRunTip,
                style: ts(11, c: C.orange, w: FontWeight.w600, h: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  /// 反馈入口：打开仓库的 Issue 列表（用户要求「添加一个反馈链接，路由到仓库的
  /// ISSUE」）。用外链而不是应用内 WebView —— 反馈往往要附截图/日志、也要能
  /// 登录 GitHub，外部浏览器/App 更顺手。
  Future<void> _openIssues() async {
    const url = 'https://github.com/dariondong/APRSLocus/issues';
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).openLinkFailed)),
      );
    }
  }

  /// 公告入口：点一下**当场去取**（先网络、失败退缓存），拿到了就弹底部弹层。
  ///
  /// 取不到就如实说「暂无公告」，不留白也不假装成功 —— 与横幅那条的
  /// 「暂无公告 + 重试」同一条原则（v1.6.109 只读模式起就定下的）。
  Future<void> _openNotice() async {
    // 防连点：不拦的话手抖两下会发两次请求、叠两层弹层
    if (_noticeLoading) return;
    setState(() => _noticeLoading = true);
    final d = await NoticeStore.instance.load(lang: noticeLangOf(context));
    if (!mounted) return;
    setState(() => _noticeLoading = false);
    if (d == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.of(context).noticeEmpty),
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    // 全文用**底部弹层**（用户明确要求不要整页）：与横幅点开的是同一个
    await showNoticeSheet(context,
        markdown: d.body, fetchedAt: d.fetchedAt, fromCache: d.fromCache);
  }

  /// 操作证书的小框：连接状态条上方一行，左边是「已认证 + 类别」，
  /// 右边是打码的姓名与证书编号。
  ///
  /// 为什么要打码：这一页很容易被截图发出去，姓名只留首字，编号只留开头几位。
  /// 没有记录、或记录不是当前呼号的，整块不出现。
  Widget _certChip() {
    final info = st.cracCert;
    if (info == null || info.call != st.myBaseCall) {
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    final masked = [maskCracName(info.name), maskCracCertNo(info.certNo)]
        .where((t) => t.isNotEmpty)
        .join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: C.greenBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: C.green.withValues(alpha: 0.35)),
        ),
        child: Row(children: [
          Icon(Icons.verified_rounded, size: 13, color: C.green),
          const SizedBox(width: 4),
          Text(
            info.typeLabel.isEmpty
                ? s.cracCertVerified
                : '${s.cracCertVerified} · ${info.typeLabel}',
            style: ts(11, c: C.green, w: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              masked,
              style: ts(10, c: C.slate),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _connBanner() {
    final col = st.connected
        ? C.green
        : st.connecting
        ? C.blue
        : C.red;
    final bg = st.connected
        ? C.greenBg
        : st.connecting
        ? C.blueBg
        : C.redBg;
    final icon = st.connected
        ? Icons.check_circle_rounded
        : st.connecting
        ? Icons.sync_rounded
        : Icons.cloud_off_rounded;
    // 连接状态面板：**整块可点** → 弹出「链路方式」浮动面板（数据来源快捷切换）。
    // 右侧那个播放/停止按钮仍是它自己的点击目标（InkWell 抢不走）。
    return InkWell(
      onTap: () => showLinkSheet(context, st),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: col, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    st.connected
                        ? S.of(context).connectedAprsIs
                        : st.connecting
                        ? S.of(context).connecting
                        : S.of(context).disconnected,
                    style: ts(13, c: col, w: FontWeight.w700),
                  ),
                  Text(
                    localizedConnectionInfo(context, st.connInfo),
                    style: ts(11, c: col.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            // 可点的视觉提示：向下的小箭头 = 会展开一块面板
            Icon(
              Icons.expand_more_rounded,
              size: 18,
              color: col.withValues(alpha: 0.7),
            ),
            IconButton(
              icon: Icon(
                st.connected
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline,
                color: st.connected ? C.red : C.green,
              ),
              onPressed: st.toggleConnect,
            ),
          ],
        ),
      ),
    );
  }

  /// 退出应用按钮：确认后保存设置、停止定位/后台服务并按平台退出进程
  Widget _exitButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _confirmExit,
        style: OutlinedButton.styleFrom(
          foregroundColor: C.red,
          side: BorderSide(color: C.red.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          textStyle: ts(13, w: FontWeight.w700),
        ),
        icon: const Icon(Icons.power_settings_new_rounded, size: 17),
        label: Text(S.of(context).quitApp),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(Icons.power_settings_new_rounded, color: C.red, size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(S.of(context).quitApp,
                style: ts(16, w: FontWeight.w700)),
          ),
        ]),
        content: Text(
          S.of(context).quitAppDesc,
          style: ts(13, h: 1.7),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.of(context).cancel,
                style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.of(context).logout, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await st.shutdownForExit();
    if (!mounted) return;
    await exitApplication();
  }

}

/// 设置主页的一条入口。标题/说明在 build 时按当前语言取好，
/// 搜索只比对这两个字符串，不碰各子页的内部文案。
class _Entry {
  const _Entry({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.desc,
    this.slot,
    this.status,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? desc;
  final String? slot;
  final String? status;
  final Widget? trailing;
  final VoidCallback onTap;

  bool matches(String q) {
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q)) return true;
    final d = desc;
    return d != null && d.toLowerCase().contains(q);
  }
}
