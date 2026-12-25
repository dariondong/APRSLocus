import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/back_router.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/group_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_intent_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/notice_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../theme/theme.dart';
import '../../theme/theme_backdrop.dart';
import '../../theme/theme_icons.dart';
import '../../theme/theme_text.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../../widgets/notice_banner.dart';
import '../../widgets/weather_widget.dart';
import '../devices/garmin_page.dart';
import '../devices/tnc_page.dart';
import '../map/map_page.dart';
import '../messages/messages_page.dart';
import '../settings/clock_mode_page.dart';
import '../settings/settings_page.dart';
import '../settings/settings_pages.dart';
import '../stations/packets_page.dart';
import '../stations/stations_page.dart';
import 'home_shell_view_model.dart';
import 'my_panel.dart';

class HomeShell2 extends StatelessWidget {
  const HomeShell2({super.key, this.viewModel});

  final HomeShellViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<HomeShellViewModel>.value(
        value: vm,
        child: const _HomeShell2View(),
      );
    }
    return ChangeNotifierProvider<HomeShellViewModel>(
      create: (ctx) => HomeShellViewModel(
        mapIntent: ctx.read<MapIntentRepository>(),
        messages: ctx.read<MessageRepository>(),
        groups: ctx.read<GroupRepository>(),
        health: ctx.read<HealthRepository>(),
        notice: ctx.read<NoticeRepository>(),
        features: ctx.read<FeatureSettingsRepository>(),
        stats: ctx.read<StationStatsRepository>(),
        location: ctx.read<LocationRepository>(),
        aprsIs: ctx.read<AprsIsRepository>(),
        linkSource: ctx.read<LinkSourceRepository>(),
        deviceLinks: ctx.read<DeviceLinksRepository>(),
      ),
      child: const _HomeShell2View(),
    );
  }
}

class _HomeShell2View extends StatefulWidget {
  const _HomeShell2View();

  @override
  State<_HomeShell2View> createState() => _HomeShell2ViewState();
}

class _HomeShell2ViewState extends State<_HomeShell2View>
    with SingleTickerProviderStateMixin {
  int _tab = 0;

  String _stateKey = '';

  int _lastFocusSeq = 0;
  int _lastPickSeq = 0;
  int _lastStrategyJumpSeq = 0;

  int _lastExpandSeq = 0;

  int _lastTabSeq = 0;

  bool _movedByScroll = false;

  bool _dragging = false;

  bool get _paneAnimating => _anim.isAnimating || _dragging || _movedByScroll;

  bool get _paneOpen => _extent > 0.02 || _paneAnimating;


  double _extent = 0;

  Tween<double> _snap = Tween(begin: 0, end: 0);
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  )
    ..addListener(() => setState(() => _extent = _snap.evaluate(_anim)))
    ..addStatusListener((st) {
      if (st == AnimationStatus.completed || st == AnimationStatus.dismissed) {
        if (mounted) setState(() {});
      }
    });

  final GlobalKey _barKey = GlobalKey();
  double _barH = 34;

  static const double _kNav = 56;

  static const double _kLinkBannerH = 36;

  static const double _kHandle = 44;

  static const double _kRailW = 108;

  static const double _kRailWide = 232;

  static const double _kColGap = 8;

  static const double _kRailTallEnough = 660;

  static const double _kGutter = 10;

  static const double _kHalf = 0.46;


  static const double _kDismiss = 0.30;

  double _maxSheetH(Size size, double navSpace, double topInset) =>
      (size.height - navSpace - _kGutter - topInset).clamp(160.0, size.height);

  double _fullRatio(Size size, double navSpace, double topInset) =>
      _maxSheetH(size, navSpace, topInset) / size.height;

  bool _showBubble = false;
  String _bubbleCall = '';
  String _bubbleText = '';
  Timer? _bubbleTimer;
  HomeShellViewModel? _vm;
  StreamSubscription<HomeShellEvent>? _eventSub;
  final _railPanelScroll = SmoothScrollController();
  final _railNavScroll = SmoothScrollController();

  static const List<(String, String)> _slots = [
    ('navMap', 'map_rounded'),
    ('navStations', 'cell_tower_rounded'),
    ('navMessages', 'chat_bubble_rounded'),
    ('navPackets', 'cable_rounded'),
    ('navSettings', 'settings_rounded'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final n = _vm?.consumeShareNotice();
      if (n == null) return;
      _showGarminShareSnackBar(noLink: n.noLink);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final vm = context.read<HomeShellViewModel>();
    if (!identical(_vm, vm)) {
      _eventSub?.cancel();
      _vm?.removeListener(_onState);
      _vm = vm;
      _lastFocusSeq = vm.state.mapFocusSeq;
      _lastPickSeq = vm.state.pickSeq;
      _lastStrategyJumpSeq = vm.state.strategyJumpSeq;
      _lastExpandSeq = vm.state.sheetExpandSeq;
      _lastTabSeq = vm.state.tabJumpSeq;
      vm.addListener(_onState);
      _eventSub = vm.events.listen(_onEvent);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _railPanelScroll.dispose();
    _railNavScroll.dispose();
    _bubbleTimer?.cancel();
    _eventSub?.cancel();
    _vm?.removeListener(_onState);
    super.dispose();
  }

  void _showGarminShareSnackBar({
    required bool noLink,
    Duration? duration,
  }) {
    if (!mounted) return;
    final s = S.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(noLink ? s.garminShareNoLink : s.garminSharedToast),
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 4),
        action: noLink
            ? null
            : SnackBarAction(
                label: s.garminOpen,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GarminTrackPage(),
                  ),
                ),
              ),
      ),
    );
  }

  void _onEvent(HomeShellEvent event) {
    if (!mounted) return;
    switch (event) {
      case HomeShellIncomingMessageEvent():
        _onIncomingMessage(event.src, event.text, event.groupName);
      case HomeShellGarminSharedEvent():
        _showGarminShareSnackBar(
          noLink: false,
          duration: const Duration(seconds: 8),
        );
      case HomeShellGarminShareNoLinkEvent():
        _showGarminShareSnackBar(noLink: true);
    }
  }

  void _onIncomingMessage(String src, String text, String? groupName) {
    if (!mounted) return;
    setState(() {
      _bubbleCall =
          groupName != null ? S.of(context).groupBubble(groupName) : src;
      _bubbleText = text;
      _showBubble = true;
    });
    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showBubble = false);
    });
  }

  void _onState() {
    if (!mounted) return;
    final vm = _vm;
    if (vm == null) return;
    final st = vm.state;
    if (st.mapFocusSeq != _lastFocusSeq ||
        st.pickSeq != _lastPickSeq ||
        st.strategyJumpSeq != _lastStrategyJumpSeq) {
      _lastFocusSeq = st.mapFocusSeq;
      _lastPickSeq = st.pickSeq;
      _lastStrategyJumpSeq = st.strategyJumpSeq;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tab != 0) _select(0);
      });
    }
    if (st.sheetExpandSeq != _lastExpandSeq) {
      _lastExpandSeq = st.sheetExpandSeq;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _tab == 0) return;
        final full = _fullRatioOf();
        if (_extent < full - 0.01) _snapTo(full);
      });
    }
    if (st.tabJumpSeq != _lastTabSeq) {
      _lastTabSeq = st.tabJumpSeq;
      final target = st.tabJumpIndex.clamp(0, 4);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _select(target);
      });
    }
    final key = '${st.connected}|${st.connecting}|${st.online}|'
        '${st.unreadMessages}|${st.weatherEnabled}|${st.myHasFix}|'
        '${st.readOnlyMode}|${st.dataSource}|${st.isIcomLanTx}|'
        '${st.aprsServer}|${st.aprsPort}|${st.aprsPasscode}|'
        '${st.tncDeviceLabel}|${st.pkwdwplDeviceLabel}|'
        '${st.icomLanHost}|${st.icomLanControlPort}|${st.icomLanModelId}|'
        '${st.afskSampleRate}|'
        '${st.noticeBanner}';
    if (key == _stateKey) return;
    _stateKey = key;
    setState(() {});
  }

  double _sysBottom(BuildContext context) {
    final mq = MediaQuery.of(context);
    final pad = mq.padding.bottom;
    if (mq.viewInsets.bottom > 0) return pad;
    final vp = mq.viewPadding.bottom;
    return vp > pad ? vp : pad;
  }
  double _navSpace(BuildContext context) =>
      _kNav + _sysBottom(context) + _kGutter;

  double _topInset() => MediaQuery.of(context).padding.top + 6 + _barH + 8;

  double _screenH() => MediaQuery.of(context).size.height;

  double _fullRatioOf() =>
      _fullRatio(MediaQuery.of(context).size, _navSpace(context), _topInset());

  void _snapTo(double target) {
    _snap = Tween(begin: _extent, end: target);
    _anim
      ..reset()
      ..forward();
  }

  void _select(int i) {
    if (i == 2) _vm?.clearUnread();
    setState(() => _tab = i);
    _snapTo(i == 0 ? 0 : (_extent > 0.05 ? _extent : _kHalf));
  }

  void _onDrag(double dy) {
    _anim.stop();
    setState(() {
      _dragging = true;
      _extent = (_extent - dy / _screenH()).clamp(0.0, _fullRatioOf());
    });
  }

  void _onDragEnd() {
    if (_dragging) setState(() => _dragging = false);
    final full = _fullRatioOf();
    if (_extent < _kDismiss) {
      setState(() => _tab = 0);
      _snapTo(0);
      return;
    }
    _snapTo(_extent >= (_kHalf + full) / 2 ? full : _kHalf);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final h = _barKey.currentContext?.size?.height;
      if (h != null && h > 1 && (h - _barH).abs() > 0.5) {
        setState(() => _barH = h);
      }
    });

    final st = _vm!.state;
    final size = MediaQuery.of(context).size;
    final pad = MediaQuery.of(context).padding;
    final isWide = size.width > size.height;
    final navSpace = _navSpace(context);
    final barTop = pad.top + 6;
    final showLink = _showLinkBanner(st);
    final linkBannerH = showLink ? _kLinkBannerH + 6 : 0.0;
    final noticeH = st.noticeBanner
        ? NoticeBanner.stripHeight + 6
        : 0.0;
    final topInset = _topInset() + linkBannerH + noticeH;
    final maxSheetH = _maxSheetH(size, navSpace, topInset);
    final sheetH = (size.height * _extent).clamp(0.0, maxSheetH);
    final showSheet = _extent > 0.02;
    final pageH = (maxSheetH - _kHandle).clamp(0.0, size.height);

    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (BackRouter.instance.consume()) return;
        _select(0);
      },
      child: Scaffold(
      backgroundColor: C.pageFill,
      body: isWide ? _landscapeBody(pad, barTop, topInset) : Stack(
        children: [
          Positioned.fill(
            child: MapPage(
              isActive: true,
              frozen: _paneOpen,
              topInset: topInset,
              bottomInset: navSpace - pad.bottom,
            ),
          ),

                  if (showSheet)
                    Positioned(
                      left: _kGutter,
                      right: _kGutter,
                      bottom: navSpace + _kGutter,
                      child: SizedBox(
                        height: sheetH,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(24),
                          ),
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minHeight: maxSheetH,
                            maxHeight: maxSheetH,
                            child: SizedBox(
                              height: maxSheetH,
                              child: MaterialSurface(
                                radius: 24,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: C.sheetFill,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: elev3(),
                                  ),
                                  child: Column(
                                    children: [
                                      _handle(),
                                      Expanded(
                                        child: ClipRect(
                                          child: OverflowBox(
                                            alignment: Alignment.topCenter,
                                            minHeight: pageH,
                                            maxHeight: pageH,
                                            child: SizedBox(
                                              height: pageH,
                                              child: _draggableContent(),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

          Positioned(
            top: barTop,
            left: _kGutter,
            right: _kGutter,
            child: KeyedSubtree(key: _barKey, child: _topBarCluster()),
          ),

          if (st.noticeBanner)
            Positioned(
              top: barTop + _barH + 6,
              left: _kGutter,
              right: _kGutter,
              child: const NoticeBanner(),
            ),

          if (showLink)
            Positioned(
              top: barTop +
                  _barH +
                  6 +
                  (st.noticeBanner
                      ? NoticeBanner.stripHeight + 6
                      : 0),
              left: _kGutter,
              right: _kGutter,
              child: _linkBanner(st),
            ),

          Positioned(
            left: _kGutter,
            right: _kGutter,
            bottom: _sysBottom(context) + _kGutter,
            child: _navBar(),
          ),

          if (_showBubble)
            Positioned(
              top: barTop + _barH + 10,
              left: 0,
              right: 0,
              child: Center(child: _bubble()),
            ),
        ],
      ),
      ),
    );
  }


  Widget _handle() {
    return GestureDetector(
      onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
      onVerticalDragEnd: (_) => _onDragEnd(),
      onTap: () {
        final full = _fullRatioOf();
        _snapTo(_extent >= (_kHalf + full) / 2 ? _kHalf : full);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: _kHandle,
        width: double.infinity,
        child: Center(
          child: Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: C.grey,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _draggableContent() {
    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
      onVerticalDragEnd: (_) => _onDragEnd(),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: _content(),
      ),
    );
  }

  bool _onScrollNotification(ScrollNotification n) {
    final ongoing = _movedByScroll;
    if (n is! ScrollEndNotification && n.metrics.axisDirection != AxisDirection.down) {
      return false;
    }
    if (n is OverscrollNotification &&
        n.overscroll != 0 &&
        n.dragDetails != null) {
      _anim.stop();
      _movedByScroll = true;
      setState(() => _extent =
          (_extent + n.overscroll / _screenH()).clamp(0.0, _fullRatioOf()));
      return false;
    }
    if (n is ScrollEndNotification && ongoing) {
      _movedByScroll = false;
      _onDragEnd();
    }
    return false;
  }

  Widget? _contentCache;
  int _contentCacheTab = -1;

  Widget _content() {
    if (_contentCache != null && _contentCacheTab == _tab) {
      return _contentCache!;
    }
    _contentCacheTab = _tab;
    final raw = _tab - 1;
    final index = raw < 0 ? 0 : (raw > 3 ? 3 : raw);
    _contentCache = IndexedStack(
      index: index,
      children: [
        StationsPage(isActive: _tab <= 1),
        MessagesPage(isActive: _tab == 2),
        PacketsPage(isActive: _tab == 3),
        SettingsPage(isActive: _tab == 4),
      ],
    );
    return _contentCache!;
  }


  Widget _navBar() {
    return GestureDetector(
      onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
      onVerticalDragEnd: (_) => _onDragEnd(),
      child: MaterialSurface(
      radius: 999,
      child: Container(
        height: _kNav,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          borderRadius: BorderRadius.circular(999),
          boxShadow: elev2(),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final itemW = c.maxWidth / _slots.length;
            final accent = _accentOf(_slots[_tab].$1);
            return Stack(
              fit: StackFit.expand,
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: itemW * _tab,
                  top: 8,
                  bottom: 8,
                  width: itemW,
                  child: Center(
                    child: Container(
                      width: itemW * 0.78,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < _slots.length; i++)
                      Expanded(child: _navItem(i)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Color _accentOf(String slot) =>
      ThemeController.instance.tabAccent(slot, isDark: C.dark) ?? C.blue;

  Widget _navItem(int i, {bool rail = false}) {
    final sel = _tab == i;
    final slot = _slots[i].$1;
    final unread = _vm!.state.unreadMessages;
    final accent = sel ? _accentOf(slot) : C.grey;
    final icon = ThemeController.instance.buildSlotIcon(
      slot,
      size: rail ? 20 : 21,
      color: accent,
      fallbackIcon: themeIconByName(_slots[i].$2),
      selected: sel,
    );
    final label = Text(
      _labelOf(Tx.of(context), slot),
      style: ts(
        rail ? 12 : 10,
        c: accent,
        w: sel ? FontWeight.w700 : FontWeight.w400,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final badge = (i == 2 && unread > 0) ? _unreadBadge(unread) : null;
    return ClickCursor(
      child: GestureDetector(
        onTap: () => _select(i),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: rail
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 11)
              : EdgeInsets.zero,
          decoration: rail && sel
              ? BoxDecoration(
                  color: _accentOf(slot).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: rail
              ? Row(
                  children: [
                    icon,
                    const SizedBox(width: 10),
                    Expanded(child: label),
                    ?badge,
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        icon,
                        if (badge != null)
                          Positioned(right: -8, top: -4, child: badge),
                      ],
                    ),
                    const SizedBox(height: 2),
                    label,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _unreadBadge(int unread) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
      decoration: BoxDecoration(
        color: C.red,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          unread > 99 ? '99+' : '$unread',
          style: ts(9, c: Colors.white, w: FontWeight.w700),
        ),
      ),
    );
  }


  Widget _landscapeBody(EdgeInsets pad, double barTop, double topInset) {
    final st = _vm!.state;
    final size = MediaQuery.of(context).size;
    final safeL = pad.left + _kGutter;
    final safeR = pad.right + _kGutter;
    final bool wideRail = size.height >= _kRailTallEnough;
    final double railW = wideRail ? _kRailWide : _kRailW;
    final double railRight = safeL + railW;
    final double colLeft = railRight + _kColGap;
    const double minMapW = 260;
    final double mapCap = size.width - colLeft - minMapW;
    final double contentW = (size.width * 0.34 < mapCap
            ? size.width * 0.34
            : mapCap)
        .clamp(240.0, 560.0);
    final double paneBottom = _kGutter + _sysBottom(context);
    final bool showPane = _tab != 0;
    final double mapLeftInset =
        safeL + railW + _kColGap + (showPane ? contentW + _kColGap : 0.0);

    return Stack(
      children: [
        Positioned.fill(
          child: MapPage(
            isActive: true,
            frozen: showPane && _paneOpen,
            topInset: topInset,
            bottomInset: _kGutter,
            leftInset: mapLeftInset,
          ),
        ),
        if (st.noticeBanner)
          Positioned(
            top: barTop + _barH + 6,
            left: mapLeftInset + _kGutter,
            right: safeR,
            child: const NoticeBanner(),
          ),
        if (_showLinkBanner(st))
          Positioned(
            top: barTop +
                _barH +
                6 +
                (st.noticeBanner
                    ? NoticeBanner.stripHeight + 6
                    : 0),
            left: mapLeftInset + _kGutter,
            right: safeR,
            child: _linkBanner(st),
          ),
        Positioned(
          left: safeL,
          top: barTop,
          bottom: paneBottom,
          child: _rail(railW, wideRail),
        ),
        Positioned(
          left: colLeft,
          top: barTop,
          right: safeR,
          bottom: paneBottom,
          child: Column(
            children: [
              _topBarStrip(),
              const SizedBox(height: _kColGap),
              if (showPane) Expanded(child: _pane()),
            ],
          ),
        ),
        if (_showBubble)
          Positioned(
            top: barTop + _barH + 10,
            left: showPane ? mapLeftInset : railRight,
            right: 0,
            child: Center(child: _bubble()),
          ),
      ],
    );
  }

  Widget _rail(double railW, bool tall) {
    final nav = <Widget>[
      for (var i = 0; i < _slots.length; i++) ...[
        if (i > 0) const SizedBox(height: 4),
        _navItem(i, rail: true),
      ],
    ];
    final Widget inner = tall
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _railBrand(tall),
              const SizedBox(height: 8),
              ...nav,
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  controller: _railPanelScroll,
                  child: MyPanel(),
                ),
              ),
            ],
          )
        : SingleChildScrollView(
            controller: _railNavScroll,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _railBrand(tall),
                const SizedBox(height: 8),
                ...nav,
              ],
            ),
          );
    return MaterialSurface(
      radius: 18,
      child: Container(
        width: railW,
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          borderRadius: BorderRadius.circular(18),
          boxShadow: elev3(),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        clipBehavior: Clip.antiAlias,
        child: inner,
      ),
    );
  }

  Widget _railBrand(bool roomy) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
      child: Row(
        children: [
          AppLogo(size: roomy ? 34 : 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'APRSlocus',
                  style: ts(roomy ? 16 : 14, w: FontWeight.w800, ls: -0.3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (roomy) ...[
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
    );
  }

  static const double _kBarStripH = 44;

  Widget _topBarStrip() {
    return KeyedSubtree(
      key: _barKey,
      child: MaterialSurface(
        radius: 16,
        child: Container(
          height: _kBarStripH,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: C.surfaceFillStrong,
            borderRadius: BorderRadius.circular(16),
            boxShadow: elev2(),
            border: Border(bottom: BorderSide(color: C.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _labelOf(Tx.of(context), _slots[_tab].$1),
                  style: T.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _topBarCluster(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pane() {
    return MaterialSurface(
      radius: 18,
      child: Container(
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          borderRadius: BorderRadius.circular(18),
          boxShadow: elev3(),
        ),
        clipBehavior: Clip.antiAlias,
        child: ClipRect(child: _content()),
      ),
    );
  }

  String _labelOf(Tx tx, String slot) {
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


  Widget _topBarCluster() {
    final st = _vm!.state;
    return Align(
      alignment: Alignment.centerRight,
      child: MaterialSurface(
        radius: 999,
        blurSigma: C.chipBlur,
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(999),
          boxShadow: elev2(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
          if (st.weatherEnabled) ...[
            const WeatherBadge(),
            const SizedBox(width: 6),
          ],
          const PowerSaveHint(dense: true),
          _statusPill(st),
          const SizedBox(width: 6),
          if (st.hasSources) _connBtn(st),
          const SizedBox(width: 6),
          _quickPanelBtn(st),
          const SizedBox(width: 6),
          _clockModeBtn(st),
        ],
        ),
        ),
      ),
    );
  }

  bool _showLinkBanner(HomeShellState st) =>
      st.hasInternet && !st.connected && !st.connecting && !st.readOnlyMode;

  String _linkReason(HomeShellState st) {
    final s = S.of(context);
    if (st.aprsServer.trim().isEmpty) return s.linkNoServer;
    if (st.aprsPasscode.trim().isEmpty) return s.linkNoPasscode;
    return s.connectNearbyDesc;
  }

  Widget _linkBanner(HomeShellState st) {
    final s = S.of(context);
    return ClickCursor(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _vm!.toggleConnect,
        child: MaterialSurface(
          radius: 12,
          blurSigma: C.chipBlur,
          child: Container(
            height: _kLinkBannerH,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: C.chipFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.orange.withValues(alpha: 0.45)),
              boxShadow: elev2(),
            ),
            child: Row(
              children: [
                Icon(Icons.link_off_rounded, size: 16, color: C.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.notConnectedAprsServer,
                          style: ts(11, w: FontWeight.w700, h: 1.1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text(_linkReason(st),
                          style: ts(9, c: C.grey, h: 1.1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: C.orange.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(s.connectAction,
                      style: ts(10, c: C.orange, w: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _connBtn(HomeShellState st) {
    final s = S.of(context);
    if (st.connecting) {
      return Tooltip(
        message: s.connecting,
        child: Container(
          width: kChipControlHeight,
          height: kChipControlHeight,
          decoration: BoxDecoration(
            color: C.blue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: CircularProgressIndicator(strokeWidth: 2, color: C.blue),
          ),
        ),
      );
    }
    final up = st.connected;
    return Tooltip(
      message: up ? s.disconnect : s.connectAction,
      child: ClickCursor(
        child: GestureDetector(
          onTap: _vm!.toggleConnect,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: kChipControlHeight,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: (up ? C.red : C.blue).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  up ? Icons.link_off_rounded : Icons.wifi_rounded,
                  size: 15,
                  color: up ? C.red : C.blue,
                ),
                const SizedBox(width: 4),
                Text(
                  up ? s.disconnect : s.connectAction,
                  style: ts(11, c: up ? C.red : C.blue, w: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _clockModeBtn(HomeShellState st) => _iconBtn(
        Icons.schedule_rounded,
        C.cyan,
        () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ClockModePage()),
        ),
      );

  Widget _quickPanelBtn(HomeShellState st) {
    return _iconBtn(
      Icons.devices_other_rounded,
      C.blue,
      () => showLinkSheet(context),
    );
  }

  Widget _statusPill(HomeShellState st) {
    final s = S.of(context);
    final source = _sourceLabel(st);
    final (state, color) = _linkState(st);
    final label = st.hasSources ? '$source · $state' : state;
    return Tooltip(
      message: '${st.hasSources ? _linkDetail(st) : s.offline}\n${s.linkTapForSettings}',
      child: ClickCursor(
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ConnectionSettingsPage()),
          ),
          child: Container(
            height: kChipControlHeight,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    style: ts(11, c: color, w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _sourceLabel(HomeShellState st) {
    if (st.dataSource == DeviceSources.tnc) return 'TNC';
    if (st.dataSource == DeviceSources.audio) {
      return st.isIcomLanTx
          ? st.icomLanModelId
          : S.of(context).dataSourceAudioShort;
    }
    if (st.dataSource == DeviceSources.pkwdwpl) return 'WPL';
    return 'APRS-IS';
  }

  (String, Color) _linkState(HomeShellState st) {
    final s = S.of(context);
    if (!st.hasSources) return (s.offline, C.slate);
    if (st.readOnlyMode) return (s.pkwdwplRxOnly, C.cyan);
    if (st.connecting) return (s.connecting, C.blue);
    if (st.connected) return (s.connected, C.green);
    return (s.linkNotConnected, C.slate);
  }

  String _linkDetail(HomeShellState st) {
    if (st.dataSource == DeviceSources.tnc) {
      return st.tncDeviceLabel ?? S.of(context).tncNotBound;
    }
    if (st.dataSource == DeviceSources.pkwdwpl) {
      return st.pkwdwplDeviceLabel ?? S.of(context).tncNotBound;
    }
    if (st.dataSource == DeviceSources.audio) {
      if (st.isIcomLanTx) {
        return st.icomLanHost.isNotEmpty
            ? '${st.icomLanHost}:${st.icomLanControlPort}'
            : st.icomLanModelId;
      }
      return '${st.afskSampleRate} Hz';
    }
    final s = S.of(context);
    return st.readOnlyMode
        ? s.pkwdwplRxOnly
        : '${st.aprsServer}:${st.aprsPort}';
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return ClickCursor(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: kChipControlHeight,
          height: kChipControlHeight,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    );
  }


  Widget _bubble() {
    return ClickCursor(
      child: GestureDetector(
        onTap: () {
          setState(() => _showBubble = false);
          _bubbleTimer?.cancel();
          _vm?.clearUnread();
          _select(2);
        },
        child: MaterialSurface(
          radius: 999,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: C.surfaceFillStrong,
              borderRadius: BorderRadius.circular(999),
              boxShadow: elev2(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_rounded, size: 16, color: C.blue),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '$_bubbleCall · $_bubbleText',
                    style: ts(12, c: C.ink, w: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
