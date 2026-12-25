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
import '../messages/messages_page.dart';
import '../settings/settings_page.dart';
import '../stations/packets_page.dart';
import '../stations/stations_page.dart';
import 'lite_shell_view_model.dart';

class LiteShell extends StatelessWidget {
  const LiteShell({super.key, this.viewModel});

  final LiteShellViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<LiteShellViewModel>.value(
        value: vm,
        child: const _LiteShellView(),
      );
    }
    return ChangeNotifierProvider<LiteShellViewModel>(
      create: (ctx) => LiteShellViewModel(
        identity: ctx.read<IdentityRepository>(),
        linkSource: ctx.read<LinkSourceRepository>(),
        beacon: ctx.read<BeaconRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
        messages: ctx.read<MessageRepository>(),
      ),
      child: const _LiteShellView(),
    );
  }
}

class _LiteShellView extends StatefulWidget {
  const _LiteShellView();

  @override
  State<_LiteShellView> createState() => _LiteShellViewState();
}

class _LiteShellViewState extends State<_LiteShellView> {
  int _tab = 0;

  Widget? _cachedPage;
  int _cachedPageTab = -1;

  Widget _pages() {
    if (_cachedPageTab == _tab) return _cachedPage!;
    _cachedPageTab = _tab;
    _cachedPage = IndexedStack(
      index: _tab,
      children: [
        StationsPage(isActive: _tab == 0),
        MessagesPage(isActive: _tab == 1),
        PacketsPage(isActive: _tab == 2),
        SettingsPage(isActive: _tab == 3),
      ],
    );
    return _cachedPage!;
  }

  void _select(LiteShellViewModel vm, int i) {
    if (i == _tab) return;
    if (i == 1) vm.clearUnread();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LiteShellViewModel>();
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
              _tabs(vm),
              _reportBar(vm),
              Expanded(child: _pages()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusLine(LiteShellViewModel vm) {
    final s = S.of(context);
    final st = vm.state;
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
            onTap: () => showLinkSheet(context),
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
          const PowerSaveHint(dense: true),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _reportBar(LiteShellViewModel vm) {
    final st = vm.state;
    final c = beaconBarColor(vm.beacon);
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
                  beaconBarText(context, vm.beacon),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11.5, c: C.ink, w: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 6),
              ReportActions(state: vm.beacon),
            ],
          ),
          if (showAudioLevel(vm.links))
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: AudioLevelStrip(level: vm.audioLevel),
            ),
        ],
      ),
    );
  }

  Widget _tabs(LiteShellViewModel vm) {
    final s = S.of(context);
    final items = <String>[s.stations, s.messages, s.packets, s.settings];
    final unread = vm.state.unreadMessages;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => _select(vm, i),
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
