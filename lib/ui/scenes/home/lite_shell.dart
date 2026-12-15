import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../messages/messages_page.dart';
import '../stations/packets_page.dart';
import '../settings/settings_page.dart';
import '../../../state.dart';
import '../stations/stations_page.dart';
import '../../theme/theme.dart';
import '../devices/tnc_page.dart';
import '../../widgets/common_widgets.dart';

class LiteShell extends StatefulWidget {
  final AppState state;
  const LiteShell({super.key, required this.state});

  @override
  State<LiteShell> createState() => _LiteShellState();
}

class _LiteShellState extends State<LiteShell> {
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
        StationsPage(state: st),
        MessagesPage(state: st, isActive: _tab == 1),
        PacketsPage(state: st),
        SettingsPage(state: st, isActive: _tab == 3),
      ],
    );
    return _cachedPage!;
  }

  void _select(int i) {
    if (i == _tab) return;
    if (i == 1) st.clearUnread();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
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
              _tabs(),
              _reportBar(),
              Expanded(child: _pages()),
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
        return Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Text(
                st.myFullCall,
                style: ts(15, w: FontWeight.w800, ls: -0.2),
              ),
              const SizedBox(width: 10),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => showLinkSheet(context, st),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 6),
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
        );
      },
    );
  }

  Widget _reportBar() {
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final c = beaconBarColor(st);
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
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
                    size: 14,
                    color: c,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      beaconBarText(context, st),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(11.5, c: C.ink, w: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ReportActions(state: st),
                ],
              ),
              if (showAudioLevel(st))
                Padding(
                  padding: const EdgeInsets.only(top: 5),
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
    final items = <String>[s.stations, s.messages, s.packets, s.settings];
    final unread = st.unreadMessages;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => _select(i),
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _tab == i ? C.blue : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    i == 1 && unread > 0 ? '${items[i]} $unread' : items[i],
                    style: ts(
                      13,
                      c: _tab == i ? C.ink : C.slate,
                      w: _tab == i ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
