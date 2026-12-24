import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../devices/tnc_page.dart';
import '../map/map_page.dart';
import '../messages/messages_page.dart';
import '../settings/settings_page.dart';
import '../stations/packets_page.dart';
import '../stations/stations_page.dart';
import 'light_shell_view_model.dart';

class LightShell extends StatelessWidget {
  const LightShell({super.key, this.viewModel});

  final LightShellViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<LightShellViewModel>.value(
        value: vm,
        child: const _LightShellView(),
      );
    }
    return ChangeNotifierProvider<LightShellViewModel>(
      create: (ctx) => LightShellViewModel(
        identity: ctx.read<IdentityRepository>(),
        linkSource: ctx.read<LinkSourceRepository>(),
        beacon: ctx.read<BeaconRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
        messages: ctx.read<MessageRepository>(),
      ),
      child: const _LightShellView(),
    );
  }
}

class _LightShellView extends StatefulWidget {
  const _LightShellView();

  @override
  State<_LightShellView> createState() => _LightShellViewState();
}

class _LightShellViewState extends State<_LightShellView> {
  int _tab = 0;

  Widget? _cachedPage;
  int _cachedPageTab = -1;

  Widget _pages() {
    if (_cachedPageTab == _tab) return _cachedPage!;
    _cachedPageTab = _tab;
    _cachedPage = IndexedStack(
      index: _tab,
      children: [
        MapPage(
          isActive: _tab == 0,
          frozen: _tab != 0,
          topInset: 0,
          bottomInset: 0,
        ),
        StationsPage(isActive: _tab == 1),
        MessagesPage(isActive: _tab == 2),
        PacketsPage(isActive: _tab == 3),
        SettingsPage(isActive: _tab == 4),
      ],
    );
    return _cachedPage!;
  }

  void _select(LightShellViewModel vm, int i) {
    if (i == _tab) return;
    if (i == 2) vm.clearUnread();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LightShellViewModel>();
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
              _statusLine(vm),
              Expanded(child: _pages()),
              if (_tab != 0) _reportBar(vm),
              _tabs(vm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusLine(LightShellViewModel vm) {
    final s = S.of(context);
    final st = vm.state;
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
              onTap: () => showLinkSheet(context),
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
            const PowerSaveHint(dense: true),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _reportBar(LightShellViewModel vm) {
    final st = vm.state;
    final c = beaconBarColor(vm.beacon);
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
                  beaconBarText(context, vm.beacon),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11, c: C.ink, w: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 6),
              ReportActions(state: vm.beacon),
            ],
          ),
          if (showAudioLevel(vm.links))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AudioLevelStrip(level: vm.audioLevel),
            ),
        ],
      ),
    );
  }

  Widget _tabs(LightShellViewModel vm) {
    final s = S.of(context);
    final items = <(IconData, String)>[
      (Icons.map_rounded, s.map),
      (Icons.list_alt_rounded, s.stations),
      (Icons.chat_bubble_outline_rounded, s.messages),
      (Icons.receipt_long_rounded, s.packets),
      (Icons.settings_rounded, s.settings),
    ];
    final unread = vm.state.unreadMessages;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border, width: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => _select(vm, i),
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
