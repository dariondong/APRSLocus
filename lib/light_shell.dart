import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'map_page.dart';
import 'messages_page.dart';
import 'packets_page.dart';
import 'settings_page.dart';
import 'stations_page.dart';
import 'state.dart';
import 'theme.dart';
import 'tnc_page.dart';
import 'widgets.dart';

/// ─── 轻便模式的外壳 ───
///
/// 与精简模式（[LiteShell]）并列，但它**保留地图**：
///
/// 1. 一条顶部状态行：呼号、链路、省电提示；
/// 2. 地图铺满内容区（首页签），台站/消息/报文/设置是普通整页；
/// 3. 底部一条细页签，没有可拖拽面板、没有浮层顶栏。
///
/// 比标准模式（地图为基底 2.0）少掉的是「底部可拖拽卡片 + 悬浮导航 +
/// 浮层搜索栏」这一整套；比精简模式多出来的只有地图。所有页面复用既有
/// 实现，避免再养一份列表/消息逻辑。
class LightShell extends StatefulWidget {
  final AppState state;
  const LightShell({super.key, required this.state});

  @override
  State<LightShell> createState() => _LightShellState();
}

class _LightShellState extends State<LightShell> {
  /// 0 = 地图，1…4 与精简模式一致。
  int _tab = 0;

  AppState get st => widget.state;

  Widget? _cachedPage;
  int _cachedPageTab = -1;

  Widget _pages() {
    if (_cachedPageTab == _tab) return _cachedPage!;
    _cachedPageTab = _tab;
    _cachedPage = IndexedStack(
      index: _tab,
      children: [
        MapPage(
          state: st,
          isActive: _tab == 0,
          frozen: _tab != 0,
          topInset: 0,
          bottomInset: 0,
        ),
        StationsPage(state: st),
        MessagesPage(state: st, isActive: _tab == 2),
        PacketsPage(state: st),
        SettingsPage(state: st, isActive: _tab == 4),
      ],
    );
    return _cachedPage!;
  }

  void _select(int i) {
    if (i == _tab) return;
    if (i == 2) st.clearUnread();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // 先回地图页，再退出（与精简模式先回第一个页签同一个口径）。
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _tab = 0);
      },
      child: Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          child: Column(
            children: [
              _statusLine(),
              Expanded(child: _pages()),
              // 地图自己带上报横杠；其它页签在这条薄横杠里补上。
              if (_tab != 0) _reportBar(),
              _tabs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusLine() {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final up = st.anyLinkUp;
        return SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Text(st.myFullCall, style: ts(14.5, w: FontWeight.w800)),
                const SizedBox(width: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => showLinkSheet(context, st),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: up ? C.green : C.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          up ? s.connected : s.disconnected,
                          style: ts(11.5, c: up ? C.slate : C.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                PowerSaveHint(state: st, dense: true),
                const Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 非地图页签的极简上报条：与精简模式同一条，不再复制逻辑。
  Widget _reportBar() {
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final c = beaconBarColor(st);
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 5, 10, 5),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    st.beaconEnabled
                        ? Icons.send_rounded
                        : Icons.notifications_off_rounded,
                    size: 13,
                    color: c,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      beaconBarText(context, st),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(11, c: C.ink, w: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ReportActions(state: st),
                ],
              ),
              if (showAudioLevel(st))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AudioLevelStrip(level: st.audio.levelNotifier),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabs() {
    final s = S.of(context);
    final items = <(IconData, String)>[
      (Icons.map_rounded, s.map),
      (Icons.list_alt_rounded, s.stations),
      (Icons.chat_bubble_outline_rounded, s.messages),
      (Icons.receipt_long_rounded, s.packets),
      (Icons.settings_rounded, s.settings),
    ];
    final unread = st.unreadMessages;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border, width: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => _select(i),
                child: SizedBox(
                  height: 50,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[i].$1,
                        size: 18,
                        color: _tab == i ? C.blue : C.slate,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        i == 2 && unread > 0
                            ? '${items[i].$2} $unread'
                            : items[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(
                          10,
                          c: _tab == i ? C.blue : C.slate,
                          w: _tab == i ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
