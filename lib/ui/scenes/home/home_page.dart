import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../theme/theme_backdrop.dart';
import '../../widgets/app_surface.dart';
import '../devices/garmin_page.dart';
import '../../../state.dart';
import '../../widgets/common_widgets.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../theme/theme_text.dart';
import '../../theme/theme_icons.dart';
import '../devices/tnc_page.dart';
import '../map/map_page.dart';
import '../../widgets/notice_banner.dart';
import '../stations/stations_page.dart';
import '../messages/messages_page.dart';
import '../stations/packets_page.dart';
import '../settings/settings_page.dart';
import '../settings/clock_mode_page.dart';
import '../settings/settings_pages.dart';
import 'my_panel.dart';
import '../../widgets/weather_widget.dart';

class HomePage extends StatefulWidget {
  final AppState state;
  const HomePage({super.key, required this.state});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  String _search = '';
  int _lastFocusSeq = 0;
  int _lastPickSeq = 0;
  int _lastStrategyJumpSeq = 0;
  int _lastTabSeq = 0;
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  bool _showBubble = false;
  String _bubbleCall = '';
  String _bubbleText = '';
  Timer? _bubbleTimer;

  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _mapReady = true);
    });
    widget.state.addListener(_onStateChanged);
    widget.state.onGarminShareNoLink = () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).garminShareNoLink),
          behavior: SnackBarBehavior.floating,
        ),
      );
    };

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final n = widget.state.consumeShareNotice();
        if (n == null) return;
        final s = S.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(n.noLink ? s.garminShareNoLink : s.garminSharedToast),
            behavior: SnackBarBehavior.floating,
            action: n.noLink
                ? null
                : SnackBarAction(
                    label: s.garminOpen,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GarminTrackPage(state: widget.state),
                      ),
                    ),
                  ),
          ),
        );
      });

    widget.state.onGarminShared = (url) {
      if (!mounted) return;
      final s = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.garminSharedToast),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: s.garminOpen,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GarminTrackPage(state: widget.state),
              ),
            ),
          ),
        ),
      );
    };
    widget.state.addNewMessageListener(_onIncomingMessage);
    widget.state.onInviteReceived = (from, groupCall, groupName) {
      _showInviteDialog(from, groupCall, groupName);
    };
    widget.state.onGroupEvent = (groupCall, event) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '[$groupCall] ${localizedSystemMessage(context, event)}',
            ),
            backgroundColor: C.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    };
  }


  void _onStateChanged() {
    if (!mounted) return;
    setState(() {});
    if (widget.state.mapFocusSeq != _lastFocusSeq) {
      _lastFocusSeq = widget.state.mapFocusSeq;
      if (_tab != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _tab = 0);
        });
      }
    }
    if (widget.state.pickSeq != _lastPickSeq) {
      _lastPickSeq = widget.state.pickSeq;
      if (_tab != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _tab = 0);
        });
      }
    }
    if (widget.state.strategyJumpSeq != _lastStrategyJumpSeq) {
      _lastStrategyJumpSeq = widget.state.strategyJumpSeq;
      if (_tab != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _tab = 0);
        });
      }
    }
    if (widget.state.tabJumpSeq != _lastTabSeq) {
      _lastTabSeq = widget.state.tabJumpSeq;
      final target = widget.state.tabJumpIndex.clamp(0, 4);
      if (_tab != target) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _tab = target);
        });
      }
    }
  }

  void _showInviteDialog(String from, String groupCall, String groupName) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.group_add_rounded, color: C.orange, size: 20),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                S.of(context).groupInviteTitle,
                style: ts(16, w: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.of(context).groupInviteFrom(from), style: ts(13)),
            SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.bgSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context).groupNameValue(groupName),
                    style: ts(13, w: FontWeight.w600),
                  ),
                  SizedBox(height: 4),
                  Text(
                    S.of(context).groupCallsignValue(groupCall),
                    style: ts(12, c: C.orange, w: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              widget.state.sendJoinConfirm(from, groupCall);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).groupInviteAccepted(groupName)),
                  backgroundColor: C.green,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              S.of(context).accept,
              style: ts(13, c: C.green, w: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).groupInviteRejected(groupName)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(S.of(context).reject, style: ts(13, c: C.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    widget.state.removeListener(_onStateChanged);
    widget.state.onGarminShared = null;
    widget.state.onGarminShareNoLink = null;
    widget.state.removeNewMessageListener(_onIncomingMessage);
    widget.state.onInviteReceived = null;
    widget.state.onGroupEvent = null;
    widget.state.onAskBeaconAuto = null;
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onIncomingMessage(String src, String text, String? groupId) {
    String? groupName;
    if (groupId != null) {
      for (final g in widget.state.chatGroups) {
        if (g.id == groupId) {
          groupName = g.name;
          break;
        }
      }
    }
    _showBubble = true;
    _bubbleCall = groupName != null ? S.of(context).groupBubble(groupName) : src;
    _bubbleText = text;
    if (mounted) setState(() {});
    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showBubble = false);
    });
  }

  static const _navSlots = [
    ('navMap', 'map_rounded'),
    ('navStations', 'cell_tower_rounded'),
    ('navMessages', 'chat_bubble_rounded'),
    ('navPackets', 'cable_rounded'),
    ('navSettings', 'settings_rounded'),
  ];

  List<(String, String, String)> get _nav {
    final tx = Tx.of(context);
    return [
      for (final sl in _navSlots) (sl.$1, sl.$2, _navLabel(tx, sl.$1)),
    ];
  }

  String _navLabel(Tx tx, String slot) {
    switch (slot) {
      case 'navMap':
        return tx.navMap;
      case 'navStations':
        return tx.navStations;
      case 'navMessages':
        return tx.navMessages;
      case 'navPackets':
        return tx.navPackets;
      default:
        return tx.navSettings;
    }
  }

  Widget? _cachedPage;
  int _cachedPageTab = -1;
  String _cachedPageSearch = '';
  bool _cachedMapReady = false;
  bool _cachedNoticeOn = false;
  bool _cachedConnOn = false;

  bool get _connBannerOn {
    final st = widget.state;
    return !st.connected || (st.connected && st.passcodeInvalid);
  }

  Widget _page() {
    final noticeOn = widget.state.noticeBanner;
    final connOn = _connBannerOn;
    if (_cachedPageTab == _tab &&
        _cachedPageSearch == _search &&
        _cachedMapReady == _mapReady &&
        _cachedNoticeOn == noticeOn &&
        _cachedConnOn == connOn) {
      return _cachedPage!;
    }
    _cachedPageTab = _tab;
    _cachedPageSearch = _search;
    _cachedMapReady = _mapReady;
    _cachedNoticeOn = noticeOn;
    _cachedConnOn = connOn;

    final topInset = noticeOn ? NoticeBanner.stripHeight + 10 : 0.0;
    final bottomInset = connOn ? (_compact ? 64.0 : 72.0) : 0.0;
    Widget padRest(Widget w) => Padding(
          padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
          child: w,
        );
    _cachedPage = TweenAnimationBuilder<double>(
      key: ValueKey('tabfade-$_tab'),
      tween: Tween(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: IndexedStack(
        index: _tab,
        children: [
          _mapReady
              ? MapPage(
                  state: widget.state,
                  searchQuery: _search,
                  isActive: _tab == 0,
                  topInset: topInset,
                  bottomInset: bottomInset,
                )
              : const SizedBox.shrink(),
          padRest(StationsPage(state: widget.state, searchQuery: _search)),
          padRest(MessagesPage(state: widget.state, isActive: _tab == 2)),
          padRest(PacketsPage(state: widget.state)),
          padRest(SettingsPage(state: widget.state, isActive: _tab == 4)),
        ],
      ),
    );
    return _cachedPage!;
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final landscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final narrow = !landscape && w < 920;
    return Scaffold(
      backgroundColor: C.pageFill,
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                if (!narrow) _sidebar(),
                Expanded(
                  child: Column(
                    children: [
                      _topBar(),
                      Expanded(
                        child: Stack(
                          children: [
                            _page(),
                            Positioned(
                              top: 6,
                              left: 12,
                              right: 12,
                              child: NoticeBanner(state: widget.state),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: _connBanner(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_showBubble)
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: Center(child: _messageBubble()),
              ),
          ],
        ),
      ),
      bottomNavigationBar: narrow ? _bottomNav() : null,
    );
  }

  Widget _messageBubble() {
    return GestureDetector(
      onTap: () {
        setState(() => _showBubble = false);
        _bubbleTimer?.cancel();
        widget.state.clearUnread();
        if (_tab != 2) setState(() => _tab = 2);
      },
      child: MaterialSurface(
        radius: 16,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: C.surfaceFillStrong,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.blue.withValues(alpha: 0.3)),
            boxShadow: elev3(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: C.blueBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    _bubbleCall.length >= 2
                        ? _bubbleCall.substring(_bubbleCall.length - 2)
                        : _bubbleCall,
                    style: ts(9, c: C.blue, w: FontWeight.w700),
                  ),
                ),
              ),
              SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _bubbleCall,
                      style: ts(12, c: C.blue, w: FontWeight.w700),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _bubbleText,
                      style: ts(11, c: C.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.close_rounded, size: 14, color: C.greyLight),
            ],
          ),
        ),
      ),
    );
  }

  bool get _compact {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;
    return sw > sh && sw < 1024;
  }

  Widget _sidebar() {
    final compact = _compact;
    final sw = MediaQuery.of(context).size.width;
    final width = compact ? (sw * 0.20).clamp(120.0, 155.0) : 232.0;
    return MaterialSurface(
      overWallpaper: true,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          border: Border(right: BorderSide(color: C.border)),
        ),
        child: Column(
          children: [
            Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(18, 12, 18, 10)
                  : const EdgeInsets.fromLTRB(26, 20, 26, 16),
              child: Row(
                children: [
                  AppLogo(size: compact ? 30 : 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'APRSlocus',
                          style: ts(
                            compact ? 14 : 17,
                            w: FontWeight.w800,
                            ls: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (!compact) ...[
                          const SizedBox(height: 1),
                          Text(
                            S.of(context).appTagline,
                            style: ts(10, c: C.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 12,
                  vertical: 4,
                ),
                itemCount: _nav.length,
                separatorBuilder: (_, _) => SizedBox(height: 2),
                itemBuilder: (_, i) {
                  final sel = _tab == i;
                  final item = _nav[i];
                  final itemRadius = BorderRadius.circular(C.fieldRadius);
                  final itemAccent = ThemeController.instance.tabAccent(
                        item.$1,
                        isDark: C.dark,
                      ) ??
                      C.blue;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: sel
                          ? itemAccent.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: itemRadius,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: itemRadius,
                        onTap: () {
                          if (i == 2) widget.state.clearUnread();
                          setState(() => _tab = i);
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 10 : 14,
                            vertical: compact ? 8 : 11,
                          ),
                          child: Row(
                            children: [
                              ThemeController.instance.buildSlotIcon(
                                item.$1,
                                size: compact ? 18 : 20,
                                color: sel ? itemAccent : C.slate,
                                fallbackIcon: themeIconByName(item.$2),
                                selected: sel,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                item.$3,
                                style: ts(
                                  compact ? 12 : 13,
                                  c: sel ? itemAccent : C.ink,
                                  w: sel ? FontWeight.w600 : FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const Spacer(),
                              if (i == 2 && widget.state.unreadMessages > 0)
                                _unreadBadge(widget.state.unreadMessages),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!compact) MyPanel(state: widget.state),
          ],
        ),
      ),
    );
  }

  Widget _unreadBadge(int n) {
    if (n <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
      decoration: BoxDecoration(
        color: C.red,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          n > 99 ? '99+' : '$n',
          style: ts(9, c: Colors.white, w: FontWeight.w700),
        ),
      ),
    );
  }



  static const double _kTopCtrlH = 34;

  static const double _kTopGap = 8;

  Widget _topBar() {
    final compact = _compact;
    final st = widget.state;
    return MaterialSurface(
      overWallpaper: true,
      child: Container(
        height: compact ? 48 : 58,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 20),
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          border: Border(bottom: BorderSide(color: C.border)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 640;
            final showPackets = constraints.maxWidth > 860;
            final searchW = (constraints.maxWidth * 0.28).clamp(140.0, 260.0);
            return Row(
              children: [
                Expanded(
                  child: Text(
                    _nav[_tab].$3,
                    style: T.h2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (wide) ...[
                  _searchBox(searchW),
                  const SizedBox(width: _kTopGap),
                ],
                if (st.weatherEnabled) ...[
                  SizedBox(
                    height: _kTopCtrlH,
                    child: Center(child: WeatherBadge(state: st)),
                  ),
                  const SizedBox(width: _kTopGap),
                ],
                _statGroup(
                  moving: wide,
                  packets: wide && showPackets,
                ),
                const SizedBox(width: _kTopGap),
                PowerSaveHint(state: st),
                _quickPanelBtn(),
                const SizedBox(width: _kTopGap),
                _clockModeBtn(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _clockModeBtn() => Tooltip(
        message: S.of(context).clockMode,
        child: ClickCursor(
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ClockModePage(state: widget.state)),
            ),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: _kTopCtrlH,
              height: _kTopCtrlH,
              decoration: BoxDecoration(
                color: C.cyan.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.schedule_rounded, size: 18, color: C.cyan),
            ),
          ),
        ),
      );

  Widget _searchBox(double width) {
    return Container(
      width: width,
      height: _kTopCtrlH,
      decoration: BoxDecoration(
        color: C.controlFill,
        borderRadius: BorderRadius.circular(C.fieldRadius),
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) {
          _searchDebounce?.cancel();
          _searchDebounce = Timer(const Duration(milliseconds: 300), () {
            if (mounted) setState(() => _search = v);
          });
        },
        style: ts(13),
        decoration: InputDecoration(
          hintText: S.of(context).searchHint,
          hintStyle: ts(12, c: C.grey),
          prefixIcon: Icon(Icons.search_rounded, size: 17, color: C.grey),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 16, color: C.grey),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _search = '');
                  },
                )
              : null,
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 7),
        ),
      ),
    );
  }

  Widget _statGroup({bool moving = true, bool packets = true}) {
    final st = widget.state;
    final s = S.of(context);
    return Container(
      height: _kTopCtrlH,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: C.controlFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _statCell(C.green, '${st.online}', s.online),
          if (moving) ...[
            _statDivider(),
            _statCell(C.blue, '${st.moving}', s.moving),
          ],
          if (packets) ...[
            _statDivider(),
            _statCell(C.slate, '${st.packetsRx}', s.packetsReceived),
          ],
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: C.border,
    );
  }

  Widget _statCell(Color dot, String val, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(val, style: ts(11, w: FontWeight.w700)),
        const SizedBox(width: 4),
        Text(label, style: ts(10, c: C.slate)),
      ],
    );
  }

  Widget _quickPanelBtn() {
    return Tooltip(
      message: S.of(context).dataSourceTitle,
      child: ClickCursor(
        child: GestureDetector(
          onTap: () => showLinkSheet(context, widget.state),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: _kTopCtrlH,
            height: _kTopCtrlH,
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.devices_other_rounded, size: 18, color: C.blue),
          ),
        ),
      ),
    );
  }

  Widget _connBanner() {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final st = widget.state;
        final compact = _compact;
        if (st.connected && st.passcodeInvalid) {
          return _bannerCard(
            compact: compact,
            icon: Icons.warning_amber_rounded,
            tint: C.yellow,
            bg: C.yellowBg,
            title: S.of(context).passcodeUnverified,
            subtitle: S.of(context).passcodeWarning,
            actionLabel: S.of(context).goSettings,
            onAction: () {
              if (_tab != 4) setState(() => _tab = 4);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConnectionSettingsPage(state: widget.state),
                ),
              );
            },
            filled: false,
          );
        }
        if (st.connected) return const SizedBox.shrink();
        final connecting = st.connecting;
        final tncMode = st.usingTnc;
        final audioMode = st.usingAudio;
        final pkwdwplMode =
            (st.pkwdwplOn || st.pkwdwpl.connected) && !st.txSourceUp;
        final rxOnly = st.rxActive && !st.txSourceUp && !pkwdwplMode;
        final isIcom = st.isIcomLanTx || (st.icomLanOn && !st.audioDeviceOn);
        final tncName = audioMode
            ? (isIcom
                ? (st.audio.config.icomLan.host.isNotEmpty
                    ? '${st.audio.config.icomLan.host}:${st.audio.config.icomLan.controlPort}'
                    : S.of(context).icomLanTitle)
                : '${st.audio.config.afsk.sampleRate}Hz')
            : (st.tnc.device?.label ?? S.of(context).tncNotBound);
        final radioName = st.audio.config.icomLan.model.id;
        final title = connecting
            ? (audioMode
                ? (isIcom
                    ? '正在连接 $radioName'
                    : S.of(context).dataSourceAudio)
                : (tncMode
                    ? S.of(context).dataSourceTnc
                    : S.of(context).connectingServer))
            : (audioMode
                ? (isIcom
                    ? '连接 $radioName 电台'
                    : S.of(context).audioCaptureStart)
                : (tncMode
                    ? S.of(context).connectTncBar
                    : (pkwdwplMode
                        ? S.of(context).dataSourcePkwdwpl
                        : (rxOnly ? 'RX' : S.of(context).notConnectedAprsServer))));
        final subtitle = connecting
            ? (audioMode
                ? (isIcom
                    ? '正在连接 $radioName（$tncName）…'
                    : S.of(context).connConnectingAudio(tncName))
                : (tncMode
                    ? S.of(context).connectingToTnc(tncName)
                    : S
                        .of(context)
                        .connectingToServer(st.aprs.server, st.aprs.port)))
            : (audioMode
                ? (isIcom
                    ? (st.audio.config.icomLan.host.isNotEmpty
                        ? '${st.audio.config.icomLan.host}:${st.audio.config.icomLan.controlPort} · 局域网直连电台收发与 CI-V 控制'
                        : '通过局域网直连 $radioName 电台收发报文与控制')
                    : S.of(context).dataSourceAudioDesc)
                : (tncMode
                    ? S.of(context).dataSourceTncDesc
                    : (pkwdwplMode
                        ? S.of(context).dataSourcePkwdwplDesc
                        : (rxOnly
                            ? S.of(context).rxOnlyBanner(st.rxSourceLabel)
                            : S.of(context).connectNearbyDesc))));
        return _bannerCard(
          compact: compact,
          icon: isIcom
              ? Icons.wifi_tethering_rounded
              : (audioMode
                  ? Icons.graphic_eq_rounded
                  : (tncMode
                      ? Icons.settings_input_antenna_rounded
                      : Icons.cloud_off_rounded)),
          spinner: connecting,
          tint: C.blue,
          bg: C.blueBg,
          title: title,
          subtitle: subtitle,
          actionLabel:
              connecting ? S.of(context).connecting : S.of(context).connectAction,
          onAction: connecting ? null : st.toggleConnect,
        );
      },
    );
  }

  Widget _bannerCard({
    required bool compact,
    required IconData icon,
    required Color tint,
    required Color bg,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback? onAction,
    bool filled = true,
    bool spinner = false,
  }) {
    final h = compact ? 8.0 : 10.0;
    final radius = compact ? 10.0 : 12.0;
    final fill = C.hasBackdrop
        ? Color.alphaBlend(tint.withValues(alpha: 0.12), C.surfaceFill)
        : bg;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          compact ? 10 : 12, 0, compact ? 10 : 12, compact ? 6 : 10),
      child: MaterialSurface(
        overWallpaper: true,
        radius: radius,
        child: Container(
          padding: EdgeInsets.fromLTRB(compact ? 10 : 12, h, 8, h),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: tint.withValues(alpha: 0.40)),
          ),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: spinner
                ? CircularProgressIndicator(strokeWidth: 2.2, color: tint)
                : Icon(icon, size: 18, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: ts(compact ? 12 : 13, c: C.ink, w: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: ts(10, c: C.slate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: filled
                    ? (onAction == null
                        ? tint.withValues(alpha: 0.45)
                        : tint)
                    : tint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                actionLabel,
                style: ts(
                  11,
                  c: filled ? Colors.white : tint,
                  w: FontWeight.w700,
                ),
                maxLines: 1,
              ),
            ),
          ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _bottomNav() {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return MaterialSurface(
      overWallpaper: true,
      child: Container(
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          border: Border(top: BorderSide(color: C.border)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPad),
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_nav.length, (i) {
                final sel = _tab == i;
                final accent = ThemeController.instance.tabAccent(
                      _nav[i].$1,
                      isDark: C.dark,
                    ) ??
                    C.blue;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (i == 2) widget.state.clearUnread();
                      setState(() => _tab = i);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: sel
                                    ? accent.withValues(alpha: 0.12)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: ThemeController.instance.buildSlotIcon(
                                _nav[i].$1,
                                size: 20,
                                color: sel ? accent : C.grey,
                                fallbackIcon: themeIconByName(_nav[i].$2),
                                selected: sel,
                              ),
                            ),
                            if (i == 2 && widget.state.unreadMessages > 0)
                              Positioned(
                                right: -8,
                                top: -4,
                                child: _unreadBadge(
                                  widget.state.unreadMessages,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _nav[i].$3,
                          style: ts(
                            10,
                            c: sel ? accent : C.grey,
                            w: sel ? FontWeight.w600 : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
