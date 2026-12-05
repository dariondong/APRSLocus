import 'dart:async';

import 'package:flutter/material.dart';

import 'theme.dart';
import 'material.dart';
import 'garmin_page.dart';
import 'state.dart';
import 'widgets.dart';
import 'theme_store.dart';
import 'theme_text.dart';
import 'theme_icons.dart';
import 'tnc_page.dart';
import 'map_page.dart';
import 'notice_banner.dart';
import 'stations_page.dart';
import 'messages_page.dart';
import 'packets_page.dart';
import 'settings_page.dart';
import 'settings_pages.dart';
import 'my_panel.dart';
import 'weather.dart';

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
  Timer? _searchDebounce; // 搜索防抖：台站多时避免每敲一个字符重建地图/列表

  // 顶部消息气泡
  bool _showBubble = false;
  String _bubbleCall = '';
  String _bubbleText = '';
  Timer? _bubbleTimer;

  /// 地图首帧很重（瓦片/符号/几千个标记）：先让外壳出来，下一帧再建地图。
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _mapReady = true);
    });
    // 监听台站列表跳转地图 / 地图选点
    widget.state.addListener(_onStateChanged);
    // 「分享给 APRSlocus」：佳明 App 分享 LiveTrack 链接进来 → 提示 + 引导进设置页。
    //
    // ⚠ **1.0 和 2.0 两套外壳都要注册**。这里原先只在 2.0（shell2.dart）注册了 ——
    // 于是用 1.0 布局的用户分享完之后**界面上什么都不会发生**，看起来就是
    // 「分享的链接没被识别」（用户实测反馈）。
    // 分享过来的内容里**没有**佳明链接时也要说一句 —— 静默什么都不做的话，
    // 用户只能来问「为什么没识别」（**1.0 / 2.0 两套外壳都要注册**，
    // 这里原先只在 2.0 注册过）。
    widget.state.onGarminShareNoLink = () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).garminShareNoLink),
          behavior: SnackBarBehavior.floating,
        ),
      );
    };

      // 冷启动时**外壳还没注册回调**，那次分享被 state 存了下来（见 consumeShareNotice）——
      // 这里主动取一次并提示，否则「点分享 → 应用启动 → 什么反应都没有」
      // （用户实测报的「跳转之后还是没有反馈」）。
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
          // 8 秒（默认 4 秒）：这是一条「刚刚发生了什么 + 去哪儿看」的通知，
          // 4 秒常常还没读完就消失了（用户报的「跳转有问题」有一半是这个观感）。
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
    // 收到新消息时弹出顶部气泡（用多监听者注册，避免把智能体的消息任务回调顶掉）
    widget.state.addNewMessageListener(_onIncomingMessage);
    // 收到群聊邀请时弹窗
    widget.state.onInviteReceived = (from, groupCall, groupName) {
      _showInviteDialog(from, groupCall, groupName);
    };
    // 收到群聊事件时通知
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
    // 连上服务器后**不再**自动弹「是否自动上报」询问：改为主界面上一个正式的
    // 「开始上报」按钮，由用户手动确认后再上报（见 ReportActions）。
  }


  void _onStateChanged() {
    if (!mounted) return;
    // 每秒 tick _notify() 都会进来，需要重建以更新倒计时等秒级数据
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
    // 「群聊消息 → 打开策略地图」：与上面两条一样，先切回地图页签，
    // 由常驻的 MapPage 负责 push（见 AppState.openStrategyMap）。
    if (widget.state.strategyJumpSeq != _lastStrategyJumpSeq) {
      _lastStrategyJumpSeq = widget.state.strategyJumpSeq;
      if (_tab != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _tab = 0);
        });
      }
    }
    // 智能体「切到某页签」请求（见 AppState.requestTab）。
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

  /// 群聊邀请弹窗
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

  /// 顶部气泡：收到新消息时弹一条，4 秒后自动收起。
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

  /// 页签的图标与文案都来自主题：
  /// - 文案：[Tx] 先问主题有没有覆写，没有才回退 l10n；
  /// - 图标：交给 [ThemeController.buildSlotIcon]，它会在「用户导入了图片」
  ///   与「内置图标」之间选择，并在图片坏掉时回退。
  /// 元组第三项保留「默认图标名」，作为没装主题时的兜底，行为与旧版一致。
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

  // 页面子树记忆化：仅当 tab / 搜索词变化时重建整个 IndexedStack。
  // 否则 HomePage 因键盘动画/状态通知重建时，各页面不会被父级连带重建，
  // 由各自内部监听器（地图 ListenableBuilder、台站页 StreamBuilder 等）自我更新。
  Widget? _cachedPage;
  int _cachedPageTab = -1;
  String _cachedPageSearch = '';
  bool _cachedMapReady = false;
  bool _cachedNoticeOn = false;
  bool _cachedConnOn = false;

  /// 未连接横幅是否显示（与 [_connBanner] 的判据保持一致）。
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

    // 公告与连接横幅浮在页面之上，内容要给它们让位：
    // 地图把让位量交给 MapPage（它自己的工具列/坐标条会整体下移），
    // 其它页面在内容区留出同样的上下内边距。
    final topInset = noticeOn ? NoticeBanner.stripHeight + 10 : 0.0;
    final bottomInset = connOn ? (_compact ? 64.0 : 72.0) : 0.0;
    Widget padRest(Widget w) => Padding(
          padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
          child: w,
        );
    // IndexedStack：所有页面常驻不销毁。
    // 地图页（含矢量 style 缓存、相机位置）切换 tab 后保留，
    // 避免每次切回都重新加载瓦片/重建地图。
    // 外层淡入动画：切 tab 时页面淡入，过渡平滑。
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
          // 卡片逐条淡入上移跟着页签走：它是常驻子页，不传这一条就会在开
          // 机那一刻把动画跑完，用户点开设置时什么都看不到。
          padRest(SettingsPage(state: widget.state, isActive: _tab == 4)),
        ],
      ),
    );
    return _cachedPage!;
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    // 横屏（手机/平板）强制桌面布局：侧边栏 + 顶栏，出现平板/桌面效果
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
                            // 各页面内部自监听（地图/消息/数据包/设置用
                            // ListenableBuilder、台站页用 StreamBuilder），
                            // 无需外层再包全量 state 监听。
                            _page(),
                            // 公告与连接横幅浮在**页面之上**：不再占布局高度，
                            // 地图/各页面可以从顶栏一直延伸到底部导航下面。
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
            // 顶部新消息气泡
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

  // ─── 顶部新消息气泡 ───
  Widget _messageBubble() {
    return GestureDetector(
      onTap: () {
        setState(() => _showBubble = false);
        _bubbleTimer?.cancel();
        // 跳转到消息页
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

  // ─── 侧边栏（手机横屏时紧凑显示，避免溢出） ───
  bool get _compact {
    final sw = MediaQuery.of(context).size.width;
    final sh = MediaQuery.of(context).size.height;
    // 横屏较窄（含大屏手机横屏，如 926pt 宽）用紧凑侧栏，留更多空间给地图
    return sw > sh && sw < 1024;
  }

  Widget _sidebar() {
    final compact = _compact;
    final sw = MediaQuery.of(context).size.width;
    final width = compact ? (sw * 0.20).clamp(120.0, 155.0) : 232.0;
    // 侧边栏/底栏/顶栏这三块是「壳」，它们压在页面内容之上且**不随内容滚动**：
    // 材质开启时必须给它们真模糊，否则地图瓦片/列表会从半透明壳里直接透出来。
    return MaterialSurface(
      // 1.0 的壳（侧栏 / 顶栏 / 底栏）压在**壁纸**上，不在内容上：
      // 模糊一层渐变壁纸看不到差别，白付每帧一次 pass 收尾/重开（见 material.dart）。
      overWallpaper: true,
      child: Container(
        width: width,
        // 侧栏右沿一条 1px 分隔线。原来侧栏与内容同是白底，只有用户设了
        // 背景图 / 材质时才分得开；一条线把骨架立起来（2.0 的顶栏横条也这么做）。
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          border: Border(right: BorderSide(color: C.border)),
        ),
        child: Column(
          children: [
            // Logo
            //
            // 左内边距刻意与下面导航项**同一左基线**（列表 8/12 + 项内 10/14）：
            // 原来是 12/20，Logo 图标比那五个图标各自偏出去 6 ~ 8 px，
            // 整列看着就是歪的 —— 这不是配色问题，是对不齐。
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
            // 导航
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
                  // 圆角取主题令牌（与卡片/输入框同一套，默认 12）：
                  // 原来写死 12，用户把卡片圆角调大后侧栏不跟，壳和内容两种圆角。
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
            // 我的位置（紧凑模式隐藏，避免溢出）
            if (!compact) MyPanel(state: widget.state),
          ],
        ),
      ),
    );
  }

  /// 未读角标。侧栏与窄屏底栏**共用同一颗**：两处各画一遍的话，
  /// 尺寸/圆角/字号迟早会分头漂（一颗 18、一颗 14，并排就看出来了）。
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


  // ─── 顶栏 ───

  /// 顶栏右侧那排控件共用的高度。
  ///
  /// 原来是三个数：搜索框 38、统计胶囊 ~25、设备按钮 34 —— 并排站在一起
  /// 高低不齐，整条顶栏看着就是散的。现在统一到一条基线上。
  static const double _kTopCtrlH = 34;

  /// 顶栏控件的间距（原来 8 与 12 混用）。
  static const double _kTopGap = 8;

  Widget _topBar() {
    final compact = _compact;
    final st = widget.state;
    return MaterialSurface(
      // 同上：顶栏背后没有内容，只有壁纸
      overWallpaper: true,
      child: Container(
        height: compact ? 48 : 58,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 20),
        // 下沿一条分隔线，与侧栏那条同色同粗细：三条壳（侧栏 / 顶栏 / 底栏）
        // 都有边界，内容区才像「被框住的一块」，而不是浮在白色里。
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          border: Border(bottom: BorderSide(color: C.border)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 手机横屏紧凑模式下：右侧宽度够才放搜索框与三项统计。
            // 两个门槛是按「标题还留得下字」定的：640 以下只剩搜索以外的一格，
            // 860 以下先砍「收包」（它最长，而且是三项里最不常用的那个）。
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
                // 天气组件（在线左侧）：点击弹浮动面板。它的自然高度比这排控件
                // 矮一截，包一层等高的盒子让它与搜索框、统计胶囊居中对齐。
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
                // 省电模式开着时多一颗小胶囊（它自己判断显不显示）
                PowerSaveHint(state: st),
                // 设备快捷面板：APRS-IS / APRSNETCN / TNC / 音频一屏切换。
                // 与 2.0 顶栏那颗同一个入口、同一个面板（[showLinkSheet]）。
                _quickPanelBtn(),
              ],
            );
          },
        ),
      ),
    );
  }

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
          // 防抖：输入停止 300ms 才更新搜索，台站多时避免逐字重建卡顿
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

  /// 顶栏的三项统计：收成**一只中性胶囊**，段间一条细竖线。
  ///
  /// 原来三个各自上色的彩块（绿底 / 蓝底 / 灰底）并排在一条顶栏里，加上搜索框、
  /// 天气胶囊、设备按钮，一块地方四种底色，又碎又抢眼。现在底色只留一层，
  /// 颜色退到每个数值前的小圆点上，「在线 / 移动 / 收包」照样一眼分得开。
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

  /// 设备快捷面板入口：与 2.0 外壳顶栏那颗同一份实现（[showLinkSheet]）。
  ///
  /// 换链路是高频动作，而它原来藏在设置 → 设备 → 数据来源卡片里。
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

  // ─── 未连接 / Passcode 错误提示横幅 ───
  Widget _connBanner() {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final st = widget.state;
        final compact = _compact;
        // Passcode 未验证：显示黄色警告横幅（类似未连接提示）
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
              // 跳到设置 tab 并直接打开「连接设置」（passcode 输入所在页），
              // 而不是只停在设置首页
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
        // TNC 模式下标题/副标题都要改口径：不再有「服务器」，
        // 否则用户会以为填个地址就能连上。
        final tncMode = st.usingTnc;
        final audioMode = st.usingAudio;
        // PKWDWPL 永远不会成为发射来源（只读），所以它只可能出现在
        // 「未连接」横幅下 —— 此时提示用户它需要单独绑定端口。
        // 只读模式（只启用 PKWDWPL）：没有发射链路，但一直在收航点。
        // 横幅改成「PKWDWPL · 只读接收」，而不是「未连接」——后者会让
        // 用户以为需要去点连接。
        //
        // 条件里额外看 pkwdwpl.connected：设备页手动连上、但来源还未启用
        // （旧配置/异常路径）时也不能说「未连接 APRS-IS 服务器」，那与事实相反。
        final pkwdwplMode =
            (st.pkwdwplOn || st.pkwdwpl.connected) && !st.txSourceUp;
        // 更一般的情况：**有链路在收，但它不是发射来源**（例如设备页刚连上
        // TNC，而发射仍走未连接的 APRS-IS）。这时也不能说「未连接」——
        // 用户明明刚连上东西，界面却报未连接。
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

  /// 未连接 / 验证码这两条横幅的**同一个形状**。
  ///
  /// 原来两条各写一遍：一条蓝→紫渐变、一条写死的琥珀渐变（`0xFFF59E0B`），
  /// 与整页的令牌色、与上面那条公告横幅都不是一套；两条的形状也不一样
  /// （16 圆角 + 投影 vs 16 圆角 + 投影，但内边距与按钮各是一套）。
  /// 现在统一成：主题淡底 + 同色描边 + 一枚小图标，只有动作按钮是实色 ——
  /// 一屏里强调色只出现一次，也不再有不随主题走的写死颜色。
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
    // 有底（背景图/材质/地图压在下层）时不能再拍一块实色：横幅会像贴在
    // 地图上的补丁。改成「磨砂壳 + 一层淡色」；没底时保持原来的实色。
    final radius = compact ? 10.0 : 12.0;
    // 有底时用「主题表面色 + 一抹 tint」，而不是纯 tint：纯 tint 太透，
    // 文字压在背景图/地图上会花；surfaceFill 本身是半透的，既透底又保可读。
    final fill = C.hasBackdrop
        ? Color.alphaBlend(tint.withValues(alpha: 0.12), C.surfaceFill)
        : bg;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          compact ? 10 : 12, 0, compact ? 10 : 12, compact ? 6 : 10),
      child: MaterialSurface(
        // 横幅在 Column 里、背后只有底色/壁纸，不必为它多付一次模糊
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

  // ─── 底部导航（窄屏） ───
  Widget _bottomNav() {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return MaterialSurface(
      // 同上：底栏背后没有内容，只有壁纸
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
                // 与侧栏的导航项同一套选中态：同一个 tabAccent、同一档淡底
                // （侧栏 12% 的圆角块）。原来底栏只有图标变色，
                // 竖屏与横屏看同一件事却是两种样子。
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
