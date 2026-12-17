import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/repositories/aprs_is_repository.dart';
import '../../domain/result.dart';
import '../theme/theme.dart';
import 'aprs_is_cards_view_model.dart';
import 'common_widgets.dart';
import 'input_history.dart';
import 'settings_widgets.dart';

class AprsIsCards extends StatelessWidget {
  final AprsIsCardsViewModel? viewModel;

  const AprsIsCards({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AprsIsCardsViewModel>.value(
        value: vm,
        child: const _AprsIsCardsView(),
      );
    }
    return ChangeNotifierProvider<AprsIsCardsViewModel>(
      create: (ctx) =>
          AprsIsCardsViewModel(repo: ctx.read<AprsIsRepository>()),
      child: const _AprsIsCardsView(),
    );
  }
}

class _AprsIsCardsView extends StatefulWidget {
  const _AprsIsCardsView();

  @override
  State<_AprsIsCardsView> createState() => _AprsIsCardsViewState();
}

class _AprsIsCardsViewState extends State<_AprsIsCardsView> {
  late final TextEditingController _server;
  final _serverFocus = FocusNode();
  late final TextEditingController _port;
  late final TextEditingController _ws;
  late final TextEditingController _pass;

  late final String _origServer;
  late final int _origPort;
  late final String _origPass;
  late final String? _origWs;
  bool _configDirty = false;
  late final AprsIsCardsViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<AprsIsCardsViewModel>();
    final st = _vm.state;
    _server = TextEditingController(text: st.server);
    _serverFocus.addListener(_onServerFocus);
    _port = TextEditingController(text: '${st.port}');
    _ws = TextEditingController(text: st.wsUrl ?? '');
    _pass = TextEditingController(text: st.passcode);
    _origServer = st.server;
    _origPort = st.port;
    _origPass = st.passcode;
    _origWs = st.wsUrl;
  }

  @override
  void dispose() {
    _serverFocus.removeListener(_onServerFocus);
    _serverFocus.dispose();
    _server.dispose();
    _port.dispose();
    _ws.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _onServerFocus() {
    if (_serverFocus.hasFocus) return;
    _vm.rememberServer(_server.text);
  }

  void _pickServer(String v) {
    _server.text = v;
    _vm.updateServer(v);
    _checkConfigDirty();
    setState(() {});
  }

  void _checkConfigDirty() {
    final st = _vm.state;
    final dirty = st.server != _origServer ||
        st.port != _origPort ||
        st.passcode != _origPass ||
        st.wsUrl != _origWs;
    if (dirty != _configDirty) {
      setState(() => _configDirty = dirty);
    }
  }

  Future<void> _reconnect(BuildContext context) async {
    setState(() => _configDirty = false);
    await _vm.reconnectCommand.execute();
    if (!context.mounted) return;
    final res = _vm.reconnectCommand.result;
    final ok = res is Ok<bool> && res.value;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? S.of(context).reconnected
            : S.of(context).connectFailedCheckConfig),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AprsIsCardsViewModel>();
    return _linkCard(context, vm, vm.state);
  }

  Widget _linkCard(
    BuildContext context,
    AprsIsCardsViewModel vm,
    AprsIsCardsState st,
  ) {
    return SettingsSectionCard(
      title: S.of(context).connectionCard2,
      subtitle: S.of(context).aprsIsCardSubtitle,
      icon: Icons.dns_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          S.of(context).dataSourceAprsIs,
          value: st.aprsIsOn,
          color: C.purple,
          onChanged: vm.toggleEnabled,
        ),
        SettingsRow2(S.of(context).connection,
            localizedConnectionInfo(context, st.connInfo),
            valueColor: st.up ? C.green : C.grey),
        _serverInput(vm, st),
        SettingsInput(S.of(context).port, _port, onChanged: (v) {
          vm.updatePort(v);
          _checkConfigDirty();
        }),
        _passcodeInput(vm),
        if (st.advChannels)
          SettingsTxPick(
            S.of(context).txKindPosition,
            icon: Icons.my_location_rounded,
            multi: true,
            checked: st.posTxAprsIs,
            onTap: vm.togglePosTx,
          ),
        SettingsTxPick(
          S.of(context).messages,
          icon: Icons.forum_rounded,
          checked: st.dataSourceMsg == 'aprsis',
          onTap: vm.setTxMsgSource,
        ),
        SettingsInput(S.of(context).wsUrlOptional, _ws, onChanged: (v) {
          vm.updateWsUrl(v);
          _checkConfigDirty();
        }),
        if (_configDirty) ...[
          Divider(height: 1, color: C.border),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Icon(Icons.info_outline_rounded, color: C.orange, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.of(context).configChanged,
                          style: ts(13, c: C.orange, w: FontWeight.w700)),
                      Text(S.of(context).reconnectToApply,
                          style: ts(11, c: C.orange.withValues(alpha: 0.8))),
                    ]),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.refresh_rounded, color: C.orange, size: 22),
                tooltip: S.of(context).reconnect,
                onPressed: st.reconnecting ? null : () => _reconnect(context),
              ),
            ]),
          ),
        ],
      ],
    );
  }

  Widget _serverInput(AprsIsCardsViewModel vm, AprsIsCardsState st) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _server,
      builder: (_, v, _) {
        final missing = v.text.trim().isEmpty;
        return Column(children: [
          SettingsInput(
            S.of(context).server,
            _server,
            focusNode: _serverFocus,
            badge: missing ? S.of(context).serverMissing : null,
            onChanged: (x) {
              vm.updateServer(x);
              _checkConfigDirty();
            },
            trailing: st.serverHistory.isEmpty
                ? null
                : HistoryButton(
                    entries: st.serverHistory,
                    title: S.of(context).serverHistoryTitle,
                    onPick: _pickServer,
                    onDelete: vm.forgetServer,
                    onClear: vm.clearServerHistory,
                  ),
          ),
          if (missing)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
              child: Row(children: [
                Icon(Icons.warning_amber_rounded, size: 14, color: C.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    S.of(context).serverMissingWarning,
                    style: ts(10.5, c: C.red, h: 1.4),
                  ),
                ),
              ]),
            ),
        ]);
      },
    );
  }

  Widget _passcodeInput(AprsIsCardsViewModel vm) {
    final isDefault = _pass.text.trim().isEmpty || _pass.text.trim() == '-1';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(S.of(context).passcode, style: ts(12, c: C.slate)),
          if (isDefault) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(S.of(context).unverified,
                  style: ts(9, c: C.orange, w: FontWeight.w700)),
            ),
          ],
        ]),
        const SizedBox(height: 6),
        TextField(
          controller: _pass,
          style: ts(13, w: FontWeight.w600),
          onChanged: (v) {
            vm.updatePasscode(v);
            _checkConfigDirty();
          },
          decoration: InputDecoration(
            hintText: S.of(context).passcodeUnverifiedHint,
            hintStyle: ts(13, c: C.greyLight),
            isDense: true,
            filled: true,
            fillColor: C.bgSoft,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(S.of(context).passcodeMessageWarning, style: ts(10, c: C.grey)),
      ]),
    );
  }
}

class AprsIsServerPage extends StatelessWidget {
  final AprsIsCardsViewModel? viewModel;

  const AprsIsServerPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsPageShell(
      title: s.aprsIsServerTitle,
      subtitle: s.aprsIsServerLead,
      icon: Icons.cloud_rounded,
      color: C.purple,
      body: Column(children: [
        AprsIsCards(viewModel: viewModel),
        const SizedBox(height: 24),
      ]),
    );
  }
}
