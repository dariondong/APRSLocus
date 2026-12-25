import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/subscription_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../widgets/entrance.dart';
import 'feature_page.dart';
import 'manual_page.dart';
import '../../../utils/features.dart';

import '../../widgets/notice_banner.dart';
import '../../theme/theme.dart';
import '../../theme/theme_backdrop.dart';
import 'sponsor_page.dart';
import '../tracker/sport_rank_page.dart';
import '../../widgets/guide.dart';
import 'guide_center_page.dart';
import '../devices/tnc_page.dart';
import 'settings_view_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../../widgets/settings_widgets.dart';
import 'about_page.dart';
import 'check_update_page.dart';
import '../../../data/platform/exit_app.dart';
import '../home/honor_widgets.dart';
import '../home/honor_wall_page.dart';
import 'settings_pages.dart';
import 'subscriptions_page.dart';
import '../devices/life_guard_page.dart';
import '../agent/translate_page.dart';
import '../tracker/export_adif_page.dart';
import '../backup/backup_page.dart';
import '../tracker/track_history_page.dart';
import 'theme_page.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../theme/theme_text.dart';
import '../../../data/sources/notice_store.dart';

SettingsViewModel _createSettingsViewModel(BuildContext ctx) => SettingsViewModel(
      uiSettings: ctx.read<UiSettingsRepository>(),
      identity: ctx.read<IdentityRepository>(),
      feature: ctx.read<FeatureSettingsRepository>(),
      subscription: ctx.read<SubscriptionRepository>(),
      location: ctx.read<LocationRepository>(),
      deviceLinks: ctx.read<DeviceLinksRepository>(),
      aprsIs: ctx.read<AprsIsRepository>(),
      linkSource: ctx.read<LinkSourceRepository>(),
      lifecycle: ctx.read<AppLifecycleRepository>(),
    );

class SettingsPage extends StatelessWidget {
  final bool isActive;
  final SettingsViewModel? viewModel;

  const SettingsPage({super.key, this.isActive = true, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<SettingsViewModel>.value(
        value: vm,
        child: _SettingsView(isActive: isActive),
      );
    }
    return ChangeNotifierProvider<SettingsViewModel>(
      create: _createSettingsViewModel,
      child: _SettingsView(isActive: isActive),
    );
  }
}

class _SettingsView extends StatefulWidget {
  final bool isActive;

  const _SettingsView({required this.isActive});

  @override
  State<_SettingsView> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<_SettingsView> {
  SettingsViewModel get _vm => context.read<SettingsViewModel>();
  SettingsState get st => _vm.state;

  bool _noticeLoading = false;

  final TextEditingController _search = TextEditingController();
  final _scroll = SmoothScrollController();
  String _q = '';

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _SettingsView old) {
    super.didUpdateWidget(old);
    if (!widget.isActive && old.isActive) {
      _search.clear();
      _q = '';
    }
  }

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
    return SettingsStateBuilder(
      state: _vm,
      active: widget.isActive,
      builder: (context) {
        final query = _q.trim().toLowerCase();
        final searching = query.isNotEmpty;
        final classic = st.settingsLayout == 'classic';
        final sections = <(String, List<_Entry>)>[
          (s.settingsSectionDaily, _dailyEntries(s, tx)),
          (s.settingsSectionDisplay, _displayEntries(s, tx)),
          (s.settingsSectionFeatures, _featureEntries(s, tx)),
          (s.settingsSectionSystem, _systemEntries(s, tx)),
          (s.settingsSectionSupport, _supportEntries(s, tx)),
        ];
        final searchable = <_Entry>[
          for (final sec in sections) ...sec.$2,
          ..._subpageEntries(s, tx),
        ];
        final results = <_Entry>[];
        if (searching) {
          for (final e in searchable) {
            if (e.matches(query)) results.add(e);
          }
        }
        return SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: StaggerColumn(
                crossAxisAlignment: CrossAxisAlignment.start,
                play: widget.isActive,
                children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$_greetingPrefix${st.myCall}',
                        style: T.h1,
                      ),
                    ),
                    SizedBox(width: 8),
                    HonorBadge(st.myCall,
                        symbol: st.mySymbol),
                  ],
                ),
                const SizedBox(height: 14),
                if (!searching)
                  GuideTipCard(
                    guideId: 'settings',
                    margin: EdgeInsets.zero,
                  ),
                if (!searching) ...[
                  const SizedBox(height: 20),
                  _connBanner(),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _searchField(s)),
                    const SizedBox(width: 8),
                    _layoutToggle(s, classic),
                  ],
                ),
                const SizedBox(height: 18),
                if (searching)
                  results.isEmpty
                      ? _emptySearch(s)
                      : _group(s.settingsResults, results)
                else if (classic)
                  for (final sec in sections) ...[
                    _classicGroup(sec.$1, sec.$2),
                    const SizedBox(height: 18),
                  ]
                else
                  for (final sec in sections) ...[
                    _group(sec.$1, sec.$2),
                    const SizedBox(height: 18),
                  ],
                if (!searching) ...[
                  if (defaultTargetPlatform != TargetPlatform.windows)
                    _backgroundTip(s),
                  if (canShowExitButton) ...[
                    const SizedBox(height: 16),
                    _exitButton(),
                  ],
                ],
                  ],
                ),
              ),
            ),
          );
      },
    );
  }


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

  Widget _layoutToggle(S s, bool classic) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      child: PopupMenuButton<String>(
        tooltip: s.settingsLayoutTitle,
        padding: EdgeInsets.zero,
        initialValue: classic ? 'classic' : 'list',
        onSelected: _vm.setSettingsLayout,
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'list',
            child: Row(children: [
              Icon(Icons.view_list_rounded, size: 18, color: C.slate),
              const SizedBox(width: 10),
              Text(s.settingsLayoutList, style: ts(13)),
            ]),
          ),
          PopupMenuItem(
            value: 'classic',
            child: Row(children: [
              Icon(Icons.grid_view_rounded, size: 18, color: C.slate),
              const SizedBox(width: 10),
              Text(s.settingsLayoutClassic, style: ts(13)),
            ]),
          ),
        ],
        child: SizedBox(
          width: 46,
          height: 44,
          child: Icon(
            classic ? Icons.grid_view_rounded : Icons.view_list_rounded,
            size: 20,
            color: C.slate,
          ),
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


  List<_Entry> _dailyEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.person_rounded,
          color: C.blue,
          slot: 'catRadio',
          title: tx.byKey('radioCat'),
          desc: tx.byKey('radioCatDesc'),
          onTap: () => _push(StationSettingsPage()),
        ),
        _Entry(
          icon: Icons.my_location_rounded,
          color: C.green,
          slot: 'catBeacon',
          title: tx.byKey('beaconCat'),
          desc: tx.byKey('beaconCatDesc'),
          onTap: () => _push(BeaconSettingsPage()),
        ),
        _Entry(
          icon: Icons.wifi_rounded,
          color: C.purple,
          slot: 'catConnection',
          title: tx.byKey('connectionCat'),
          desc: tx.byKey('connectionCatDesc'),
          onTap: () => _push(ConnectionSettingsPage()),
        ),
        _Entry(
          icon: Icons.radio_rounded,
          color: C.indigo,
          slot: 'catDevice',
          title: tx.byKey('deviceCat'),
          desc: tx.byKey('deviceCatDesc'),
          onTap: () => _push(DeviceSettingsPage()),
        ),
      ];

  List<_Entry> _displayEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.palette_rounded,
          color: C.cyan,
          slot: 'catDisplay',
          title: tx.byKey('displayCat'),
          desc: tx.byKey('displayCatDesc'),
          onTap: () => _push(DisplaySettingsPage()),
        ),
        _Entry(
          icon: Icons.brush_rounded,
          color: const Color(0xFFDB2777),
          title: s.themeTitle,
          desc: s.themeDesc,
          onTap: () => _push(const ThemePage()),
        ),
        if (st.featureEnabled(AppFeature.tracks))
          _Entry(
            icon: Icons.route_rounded,
            color: C.green,
            title: s.historyTracks,
            desc: s.historyTracksDesc,
            onTap: () => _push(const TrackHistoryPage()),
          ),
        if (st.featureEnabled(AppFeature.adif))
          _Entry(
            icon: Icons.file_download_rounded,
            color: const Color(0xFF16A34A),
            title: tx.byKey('exportAdif'),
            desc: s.exportAdifDesc,
            onTap: () => _push(const ExportAdifPage()),
          ),
      ];

  List<_Entry> _featureEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.tune_rounded,
          color: C.slate,
          title: s.featureModeTitle,
          desc: s.featureCatDesc,
          onTap: () => _push(const FeaturePage()),
        ),
        if (st.featureEnabled(AppFeature.rank))
          _Entry(
            icon: Icons.leaderboard_rounded,
            color: const Color(0xFF16A34A),
            title: s.sportRank,
            desc: s.sportRankDesc,
            onTap: () => _push(const SportRankPage()),
          ),
        if (st.featureEnabled(AppFeature.honor))
          _Entry(
            icon: Icons.emoji_events_rounded,
            color: const Color(0xFFC9A227),
            title: s.honorWall,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => HonorWallPage(st.myFullCall,
                      symbol: st.mySymbol, symbolTable: '/')),
            ),
          ),
        if (st.featureEnabled(AppFeature.translate))
          _Entry(
            icon: Icons.translate_rounded,
            color: const Color(0xFF0E7490),
            title: s.translateSettings,
            onTap: () => _push(const TranslateSettingsPage()),
          ),
        _Entry(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFEA580C),
          title: s.subsTitle,
          status: st.subUnread > 0 ? '${st.subUnread}' : null,
          onTap: () => _push(const SubscriptionsPage()),
        ),
        if (st.featureEnabled(AppFeature.lifeGuard))
          _Entry(
            icon: Icons.health_and_safety_rounded,
            color: const Color(0xFFEF4444),
            title: s.lifeGuard,
            onTap: () => _push(const LifeGuardPage()),
          ),
      ];

  List<_Entry> _systemEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.tune_rounded,
          color: C.slate,
          slot: 'catAdvanced',
          title: tx.byKey('advancedCat'),
          desc: tx.byKey('advancedCatDesc'),
          onTap: () => _push(AdvancedSettingsPage()),
        ),
        _Entry(
          icon: Icons.storage_rounded,
          color: C.red,
          slot: 'catData',
          title: tx.byKey('dataCat'),
          desc: tx.byKey('dataCatDesc'),
          onTap: () => _push(DataSettingsPage()),
        ),
        _Entry(
          icon: Icons.system_update_rounded,
          color: const Color(0xFF0EA5A4),
          slot: 'catUpdate',
          title: tx.byKey('updateCat'),
          desc: tx.byKey('updateCatDesc'),
          onTap: () => _push(const CheckUpdatePage()),
        ),
      ];

  List<_Entry> _supportEntries(S s, Tx tx) => [
        _Entry(
          icon: Icons.settings_backup_restore_rounded,
          color: const Color(0xFF7C3AED),
          title: tx.byKey('backupTitle'),
          desc: s.backupDesc,
          onTap: () => _push(const BackupPage()),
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
          icon: Icons.explore_rounded,
          color: const Color(0xFF0EA5E9),
          title: s.guideTitle,
          onTap: () => _push(const GuideCenterPage()),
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

  _Entry _subpage(
    S s, {
    required String group,
    required String title,
    String? desc,
    required IconData icon,
    required Color color,
    List<String> keywords = const [],
    required Widget Function(String initial) build,
  }) {
    return _Entry(
      icon: icon,
      color: color,
      title: title,
      desc: desc,
      group: group,
      keywords: keywords,
      onTap: () => _push(build(title)),
    );
  }

  List<_Entry> _subpageEntries(S s, Tx tx) {
    final audioInitial =
        st.audioSource == AudioSource.icomLan
            ? s.icomLanHint
            : s.dataSourceAudioDesc;
    return [
      _subpage(
        s,
        group: s.radioCat,
        title: s.stationIdentity,
        desc: s.settingsStationIdentitySubtitle,
        icon: Icons.badge_rounded,
        color: C.blue,
        keywords: const ['呼号', 'ssid', '符号', 'callsign', 'call'],
        build: (i) => StationSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.radioCat,
        title: s.displayInfo,
        desc: s.settingsDisplayInfoSubtitle,
        icon: Icons.info_outline_rounded,
        color: C.purple,
        keywords: const ['符号', '经纬度', '网格'],
        build: (i) => StationSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.locationSource,
        desc: s.settingsLocSourceSubtitle,
        icon: Icons.gps_fixed_rounded,
        color: C.green,
        keywords: const ['gps', '定位', '模拟位置', '手动坐标'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      if (!st.useSimLocation)
        _subpage(
          s,
          group: s.beaconCat,
          title: s.locationMode,
          desc: s.settingsLocModeSubtitle,
          icon: Icons.satellite_alt_rounded,
          color: C.cyan,
          keywords: const ['gps', '定位模式', '外接'],
          build: (i) => BeaconSettingsPage(initialSection: i),
        ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.powerSave,
        icon: Icons.battery_saver_rounded,
        color: C.green,
        keywords: const ['省电', '电池', '动画'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.beaconingSection,
        icon: Icons.radio_rounded,
        color: C.blue,
        keywords: const ['信标', '间隔', '上报', 'beacon', '路径'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.beaconRateSection,
        icon: Icons.schedule_rounded,
        color: C.blue,
        keywords: const ['频率', '间隔', '智能信标', '速度', '上报'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.beaconContentSection,
        desc: s.beaconContentDesc,
        icon: Icons.notes_rounded,
        color: C.green,
        keywords: const ['内容', '速度', '电量', '步数', '卫星', '里程'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.beaconStatusSection,
        icon: Icons.monitor_heart_rounded,
        color: C.blue,
        keywords: const ['状态', '倒计时', '发送', '射频', '粗定位'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.beaconCat,
        title: s.consentSection,
        desc: s.consentSectionHint,
        icon: Icons.gavel_rounded,
        color: C.orange,
        keywords: const ['同意', '授权', '撤回'],
        build: (i) => BeaconSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.connectionCat,
        title: s.sourceGroupInternet,
        desc: s.channelsSubtitle,
        icon: Icons.dns_rounded,
        color: C.purple,
        keywords: const ['aprs-is', 'aprsnetcn', '服务器', 'passcode'],
        build: (i) => ConnectionSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.connectionCat,
        title: s.filter,
        desc: s.settingsFilterSubtitle,
        icon: Icons.filter_alt_rounded,
        color: C.cyan,
        keywords: const ['范围', '半径', '过滤', '距离'],
        build: (i) => ConnectionSettingsPage(initialSection: i),
      ),
      if (st.tncOn)
        _subpage(
          s,
          group: s.connectionCat,
          title: s.tncDeviceTitle,
          desc: s.dataSourceTncDesc,
          icon: Icons.settings_input_antenna_rounded,
          color: C.indigo,
          keywords: const ['tnc', 'kiss', '射频', '蓝牙'],
          build: (i) =>
              ConnectionSettingsPage(initialSection: s.dataSourceTncDesc),
        ),
      if (st.audioOn)
        _subpage(
          s,
          group: s.connectionCat,
          title: s.audioSettings,
          desc: audioInitial,
          icon: Icons.graphic_eq_rounded,
          color: C.cyan,
          keywords: const ['音频', '声卡', 'icom', 'wlan', '电台'],
          build: (i) =>
              ConnectionSettingsPage(initialSection: audioInitial),
        ),
      if (st.pkwdwplOn)
        _subpage(
          s,
          group: s.connectionCat,
          title: s.pkwdwplDeviceTitle,
          desc: s.dataSourcePkwdwplDesc,
          icon: Icons.route_rounded,
          color: C.green,
          keywords: const ['pkwdwpl', 'kenwood', '只读'],
          build: (i) => ConnectionSettingsPage(
              initialSection: s.dataSourcePkwdwplDesc),
        ),
      _subpage(
        s,
        group: s.connectionCat,
        title: s.msgRecvTitle,
        icon: Icons.forum_rounded,
        color: C.purple,
        keywords: const ['消息', '接收', 'ssid'],
        build: (i) => ConnectionSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.connectionCat,
        title: s.msgResend,
        icon: Icons.sync_rounded,
        color: C.blue,
        keywords: const ['消息', '重发', '回执'],
        build: (i) => ConnectionSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.connectionCat,
        title: s.receiveFilter,
        desc: s.settingsReceivePrefSubtitle,
        icon: Icons.public_rounded,
        color: C.cyan,
        keywords: const ['国家', '地区', '筛选', '接收'],
        build: (i) => ConnectionSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.displayCat,
        title: s.all,
        desc: s.settingsGeneralSubtitle,
        icon: Icons.display_settings_rounded,
        color: C.cyan,
        keywords: const ['单位', '坐标', '界面', '语言'],
        build: (i) => DisplaySettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.displayCat,
        title: s.map,
        desc: s.settingsMapSubtitle,
        icon: Icons.map_rounded,
        color: C.blue,
        keywords: const ['地图', '最近', '台站', '标记', '热力', '离线'],
        build: (i) => DisplaySettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.displayCat,
        title: s.themeTitle,
        desc: s.themeDesc,
        icon: Icons.brush_rounded,
        color: const Color(0xFFDB2777),
        keywords: const ['主题', '深色', '颜色', '图标', '字体', 'dark'],
        build: (i) => const ThemePage(),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.dataSourceTitle,
        icon: Icons.devices_other_rounded,
        color: C.indigo,
        keywords: const ['数据来源', 'tnc', '音频', 'icom', 'gps', 'aprs-is'],
        build: (i) => DeviceSettingsPage(),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.igateTitle,
        desc: s.igateSubtitle,
        icon: Icons.router_rounded,
        color: C.cyan,
        keywords: const ['igate', '网关', '转发'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.rfRelayTitle,
        icon: Icons.cell_tower_rounded,
        color: C.cyan,
        keywords: const ['中继', 'digipeater', 'relay', 'wide', 'ack', '反馈'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.deviceCurrentLink,
        icon: Icons.sensors_rounded,
        color: C.green,
        keywords: const ['链路', '状态', '连接'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.deviceEntries,
        icon: Icons.tune_rounded,
        color: C.cyan,
        keywords: const ['tnc', 'icom', '音频', 'pkwdwpl', 'gps', '心率', 'garmin'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.diagTitle,
        desc: s.diagSubtitle,
        icon: Icons.health_and_safety_rounded,
        color: C.cyan,
        keywords: const ['自检', '诊断', '测试'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.deviceCat,
        title: s.deviceLogTitle,
        desc: s.deviceLogDesc,
        icon: Icons.receipt_long_rounded,
        color: C.slate,
        keywords: const ['日志', 'log'],
        build: (i) => DeviceSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.storageLimit,
        desc: s.storageLimitSubtitle,
        icon: Icons.sd_storage_rounded,
        color: C.red,
        keywords: const ['上限', '缓存', '保留'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.chatRecords,
        desc: s.settingsChatManageSubtitle,
        icon: Icons.forum_rounded,
        color: C.purple,
        keywords: const ['聊天', '消息', '清除'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.stationList,
        desc: s.stationListDesc,
        icon: Icons.sensors_rounded,
        color: C.green,
        keywords: const ['台站', '清除'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.pruneOldData,
        desc: s.pruneOldDataDesc,
        icon: Icons.delete_sweep_rounded,
        color: C.orange,
        keywords: const ['清理', '过期', '天数', '保留'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.clearAllData,
        desc: s.settingsClearDataSubtitle,
        icon: Icons.delete_forever_rounded,
        color: C.red,
        keywords: const ['清除', '全部', '数据'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.factoryReset,
        desc: s.factoryResetDesc,
        icon: Icons.settings_backup_restore_rounded,
        color: C.red,
        keywords: const ['恢复出厂', '重置', '重新引导'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.dataCat,
        title: s.offlineMap,
        desc: s.offlineCacheUsageDesc,
        icon: Icons.download_for_offline_rounded,
        color: C.blue,
        keywords: const ['离线地图', '瓦片', '缓存'],
        build: (i) => DataSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.advancedCat,
        title: s.advancedCat,
        desc: s.settingsLabSubtitle,
        icon: Icons.science_rounded,
        color: C.cyan,
        keywords: const ['实验室', '横屏', '智能体'],
        build: (i) => AdvancedSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.advancedCat,
        title: s.devDesc,
        desc: s.settingsDevSubtitle,
        icon: Icons.bug_report_rounded,
        color: C.purple,
        keywords: const ['开发者', '模拟数据', '日志', '口令'],
        build: (i) => AdvancedSettingsPage(initialSection: i),
      ),
      _subpage(
        s,
        group: s.updateCat,
        title: s.updateCat,
        desc: s.updateCatDesc,
        icon: Icons.system_update_rounded,
        color: const Color(0xFF0EA5A4),
        keywords: const ['更新', '版本', '升级'],
        build: (i) => const CheckUpdatePage(),
      ),
    ];
  }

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

  Widget _classicGroup(String title, List<_Entry> entries) {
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
        LayoutBuilder(
          builder: (context, c) {
            final w = (c.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final e in entries)
                  SizedBox(width: w, child: _classicCard(e, c.maxWidth > 560)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _classicCard(_Entry e, bool wide) {
    return GestureDetector(
      onTap: e.onTap,
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: cardDeco(),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: e.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.title,
                    style: ts(12.5, w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (wide && e.desc != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      e.desc!,
                      style: ts(9.5, c: C.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (e.status != null) ...[
              const SizedBox(width: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: C.orangeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  e.status!,
                  style: ts(9.5, c: C.orange, w: FontWeight.w800),
                ),
              ),
            ],
            Icon(Icons.chevron_right_rounded, color: C.grey, size: 17),
          ],
        ),
      ),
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
            if (e.group != null) ...[
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 84),
                child: Text(
                  e.group!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(9.5, c: C.grey),
                ),
              ),
            ],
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

  Future<void> _openNotice() async {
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
    await showNoticeSheet(context,
        markdown: d.body, fetchedAt: d.fetchedAt, fromCache: d.fromCache);
  }

  Widget _connBanner() {
    if (!st.hasSources) return const SizedBox.shrink();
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
    return InkWell(
      onTap: () => showLinkSheet(context),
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
              onPressed: _vm.toggleConnect,
            ),
          ],
        ),
      ),
    );
  }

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
    await _vm.shutdownForExit();
    if (!mounted) return;
    await exitApplication();
  }

}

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
    this.group,
    this.keywords = const [],
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? desc;
  final String? slot;
  final String? status;
  final Widget? trailing;

  final String? group;

  final List<String> keywords;

  final VoidCallback onTap;

  bool matches(String q) {
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q)) return true;
    final d = desc;
    if (d != null && d.toLowerCase().contains(q)) return true;
    final g = group;
    if (g != null && g.toLowerCase().contains(q)) return true;
    return keywords.any((k) => k.toLowerCase().contains(q));
  }
}
