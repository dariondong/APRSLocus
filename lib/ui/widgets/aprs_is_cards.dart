import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'input_history.dart';
import 'settings_widgets.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/radio/input_history.dart';
import '../../domain/repositories/aprs_is_repository.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';

class AprsIsCards extends StatefulWidget {
  const AprsIsCards({super.key});

  @override
  State<AprsIsCards> createState() => _AprsIsCardsState();
}

class _AprsIsCardsState extends State<AprsIsCards> {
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

  Timer? _saveTimer;

  late final AprsIsRepository st;

  @override
  void initState() {
    super.initState();
    st = context.read<AprsIsRepository>();
    _server = TextEditingController(text: st.aprs.server);
    _serverFocus.addListener(_onServerFocus);
    _port = TextEditingController(text: '${st.aprs.port}');
    _ws = TextEditingController(text: st.aprs.wsUrl ?? '');
    _pass = TextEditingController(text: st.aprs.passcode);
    _origServer = st.aprs.server;
    _origPort = st.aprs.port;
    _origPass = st.aprs.passcode;
    _origWs = st.aprs.wsUrl;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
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
    st.rememberInput(InputHistory.server, _server.text);
  }

  void _pickServer(String v) {
    _server.text = v;
    st.aprs.server = v.trim();
    _checkConfigDirty();
    _save();
    setState(() {});
  }

  void _save() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), st.persist);
  }

  void _checkConfigDirty() {
    final dirty = st.aprs.server != _origServer ||
        st.aprs.port != _origPort ||
        st.aprs.passcode != _origPass ||
        st.aprs.wsUrl != _origWs;
    if (dirty != _configDirty) {
      setState(() => _configDirty = dirty);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => _linkCard(context),
    );
  }

  Widget _linkCard(BuildContext context) {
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
          onChanged: (v) => st.toggleSource(DeviceSources.aprsIs, v),
        ),
        SettingsRow2(S.of(context).connection,
            localizedConnectionInfo(context, st.connInfo),
            valueColor: st.isUp(DeviceSources.aprsIs) ? C.green : C.grey),
        _serverInput(),
        SettingsInput(S.of(context).port, _port,
            onChanged: (v) {
          final n = int.tryParse(v);
          if (n != null) st.aprs.port = n;
          _checkConfigDirty();
          _save();
        }),
        _passcodeInput(),
        if (st.advChannels)
          SettingsTxPick(
            S.of(context).txKindPosition,
            icon: Icons.my_location_rounded,
            multi: true,
            checked: st.posTxHas(DeviceSources.aprsIs),
            onTap: () => st.togglePosTx(DeviceSources.aprsIs),
          ),
        SettingsTxPick(
          S.of(context).messages,
          icon: Icons.forum_rounded,
          checked: st.dataSourceMsg == DeviceSources.aprsIs,
          onTap: () => st.setTxMsgSource(DeviceSources.aprsIs),
        ),
        SettingsInput(S.of(context).wsUrlOptional, _ws,
            onChanged: (v) {
          st.aprs.wsUrl = v.trim().isEmpty ? null : v.trim();
          _checkConfigDirty();
          _save();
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
                onPressed: () async {
                  setState(() => _configDirty = false);
                  await st.reconnect();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(st.connected
                          ? S.of(context).reconnected
                          : S.of(context).connectFailedCheckConfig),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ]),
          ),
        ],
      ],
    );
  }

  Widget _serverInput() {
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
              st.aprs.server = x.trim();
              _checkConfigDirty();
              _save();
            },
            trailing: st.serverHistory.isEmpty
                ? null
                : HistoryButton(
                    entries: st.serverHistory,
                    title: S.of(context).serverHistoryTitle,
                    onPick: _pickServer,
                    onDelete: (v) => st.forgetInput(InputHistory.server, v),
                    onClear: () => st.clearInputHistory(InputHistory.server),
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

  Widget _passcodeInput() {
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
            st.aprs.passcode = v.trim().isEmpty ? '-1' : v.trim();
            _checkConfigDirty();
            _save();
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
  const AprsIsServerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsPageShell(
      title: s.aprsIsServerTitle,
      subtitle: s.aprsIsServerLead,
      icon: Icons.cloud_rounded,
      color: C.purple,
      body: Column(children: [
        const AprsIsCards(),
        const SizedBox(height: 24),
      ]),
    );
  }
}
