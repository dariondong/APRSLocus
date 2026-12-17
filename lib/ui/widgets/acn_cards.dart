import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import 'settings_widgets.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/repositories/acn_repository.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import '../../model/acn.dart';

class AcnCards extends StatefulWidget {
  final bool full;

  const AcnCards({super.key, this.full = false});

  @override
  State<AcnCards> createState() => _AcnCardsState();
}

class _AcnCardsState extends State<AcnCards> {
  late final TextEditingController _server;
  late final TextEditingController _port;
  late final TextEditingController _httpPort;
  late final TextEditingController _passcode;
  late final TextEditingController _account;
  late final TextEditingController _password;
  bool _passwordHidden = true;

  late final String _origServer;
  late final int _origPort;
  late final int _origHttpPort;
  late final String _origPasscode;
  late final String _origAccount;
  late final String _origPassword;
  bool _dirty = false;

  late final AcnRepository st;

  @override
  void initState() {
    super.initState();
    st = context.read<AcnRepository>();
    _server = TextEditingController(text: st.acnServer);
    _port = TextEditingController(text: '${st.acnPort}');
    _httpPort = TextEditingController(text: '${st.acnHttpPort}');
    _passcode = TextEditingController(text: st.acnPasscode);
    _account = TextEditingController(text: st.acnAccount);
    _password = TextEditingController(text: st.acnPassword);
    _origServer = st.acnServer;
    _origPort = st.acnPort;
    _origHttpPort = st.acnHttpPort;
    _origPasscode = st.acnPasscode;
    _origAccount = st.acnAccount;
    _origPassword = st.acnPassword;
    if (widget.full) unawaited(st.fetchAcnInfo());
  }

  @override
  void dispose() {
    _server.dispose();
    _port.dispose();
    _httpPort.dispose();
    _passcode.dispose();
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  void _touched() {
    final dirty = st.acnServer != _origServer ||
        st.acnPort != _origPort ||
        st.acnPasscode != _origPasscode ||
        st.acnAccount != _origAccount ||
        st.acnPassword != _origPassword;
    if (dirty == _dirty) return;
    if (dirty) {
      st.persist();
      st.notifyChanged();
    }
    setState(() => _dirty = dirty);
  }

  Future<void> _reconnect() async {
    setState(() => _dirty = false);
    await st.reconnectAcn();
    unawaited(st.fetchAcnInfo());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => Column(children: [
        _linkCard(s),
        if (widget.full && st.acnInfo != null) ...[
          const SizedBox(height: 16),
          _serverCard(s, st.acnInfo!),
        ],
        if (widget.full) ...[
          const SizedBox(height: 16),
          _syncCard(s),
        ],
      ]),
    );
  }

  Widget _linkCard(S s) {
    return SettingsSectionCard(
      title: s.acnCardTitle,
      subtitle: s.acnCardSubtitle,
      icon: Icons.hub_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(s.acnLinkSwitch,
            value: st.acnOn,
            color: C.purple,
            onChanged: (v) => st.setAcnOn(v)),
        SettingsRow2(
          s.acnLinkStatus,
          st.acnConnected ? s.connected : s.disconnected,
          valueColor: st.acnConnected ? C.green : C.grey,
        ),
        if (st.acnLogin != null)
          SettingsRow2(
            s.acnLoginTitle,
            st.acnLogin == ''
                ? s.acnLoginOk
                : (st.acnLogin == 'unverified'
                    ? s.unverified
                    : s.acnLoginRejected),
            valueColor: st.acnLogin == '' ? C.slate : C.orange,
          ),
        _serverInput(s),
        SettingsInput(s.port, _port,
            onChanged: (v) {
          final n = int.tryParse(v.trim());
          if (n != null && n > 0 && n <= 65535) st.acnPort = n;
          _touched();
        }),
        SettingsInput(s.acnHttpPort, _httpPort,
            onChanged: (v) {
          final n = int.tryParse(v.trim());
          if (n == null || n <= 0 || n > 65535) return;
          st.acnHttpPort = n;
          st.dropSyncSessionIfMoved(st.acnServer, _origHttpPort);
          st.persist();
          st.notifyChanged();
        }),
        SettingsInput(s.passcode, _passcode,
            hint: s.acnPasscodeHint,
            onChanged: (v) {
          st.acnPasscode = v.trim();
          _touched();
        }),
        _accountInputs(s),
        if (st.advChannels)
          SettingsTxPick(
            S.of(context).txKindPosition,
            icon: Icons.my_location_rounded,
            multi: true,
            checked: st.posTxHas(DeviceSources.acn),
            onTap: () => st.togglePosTx(DeviceSources.acn),
          ),
        SettingsTxPick(
          S.of(context).messages,
          icon: Icons.forum_rounded,
          checked: st.dataSourceMsg == DeviceSources.acn,
          onTap: () => st.setTxMsgSource(DeviceSources.acn),
        ),
        if (_dirty) _reconnectRow(s),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Text(s.acnLinkNote, style: ts(10, c: C.grey)),
        ),
      ],
    );
  }

  Widget _serverInput(S s) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _server,
      builder: (_, v, _) {
        final missing = v.text.trim().isEmpty;
        return SettingsInput(
          s.server,
          _server,
          badge: missing ? s.serverMissing : null,
          onChanged: (x) {
            st.dropSyncSessionIfMoved(_origServer);
            st.acnServer = x.trim();
            _touched();
          },
        );
      },
    );
  }

  Widget _accountInputs(S s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.serverAccountTitle, style: ts(12, c: C.slate)),
        const SizedBox(height: 6),
        TextField(
          controller: _account,
          autocorrect: false,
          style: ts(13, w: FontWeight.w600),
          onChanged: (v) {
            st.acnAccount = v.trim();
            _touched();
          },
          decoration: InputDecoration(
            hintText: s.serverAccountHint,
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
        const SizedBox(height: 8),
        TextField(
          controller: _password,
          obscureText: _passwordHidden,
          autocorrect: false,
          enableSuggestions: false,
          style: ts(13, w: FontWeight.w600),
          onChanged: (v) {
            st.acnPassword = v;
            _touched();
          },
          decoration: InputDecoration(
            hintText: s.serverPasswordHint,
            hintStyle: ts(13, c: C.greyLight),
            isDense: true,
            filled: true,
            fillColor: C.bgSoft,
            suffixIcon: IconButton(
              icon: Icon(
                _passwordHidden
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                size: 18,
                color: C.grey,
              ),
              tooltip: s.serverPasswordTitle,
              onPressed: () => setState(() => _passwordHidden = !_passwordHidden),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(s.acnAccountNote, style: ts(10, c: C.grey)),
      ]),
    );
  }

  Widget _reconnectRow(S s) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Icon(Icons.info_outline_rounded, color: C.orange, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.configChanged,
                style: ts(13, c: C.orange, w: FontWeight.w700)),
            Text(s.reconnectToApply,
                style: ts(11, c: C.orange.withValues(alpha: 0.8))),
          ]),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.refresh_rounded, color: C.orange, size: 22),
          tooltip: s.reconnect,
          onPressed: _reconnect,
        ),
      ]),
    );
  }

  Widget _serverCard(S s, AcnInfo info) {
    return SettingsSectionCard(
      title: s.server,
      icon: Icons.dns_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(s.acnServerProto, info.proto),
        SettingsRow2(
          s.acnDefaultFilter,
          info.feedAll ? s.acnAllPackets : info.defaultFilter,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Text(
            s.acnServerRetention('${info.retentionHours}'),
            style: ts(10, c: C.grey),
          ),
        ),
      ],
    );
  }

  Widget _syncCard(S s) {
    final last = st.acnLast;
    final busy = st.acnSyncing;
    return SettingsSectionCard(
      title: s.acnSyncTitle,
      icon: Icons.sync_rounded,
      color: C.purple,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
          child: Row(children: [
            Expanded(
              child: Text(s.acnSyncHint, style: ts(11, c: C.slate, h: 1.4)),
            ),
            TextButton.icon(
              onPressed: busy ? null : () => unawaited(st.syncAcnStations()),
              icon: Icon(Icons.cloud_download_rounded,
                  size: 15, color: busy ? C.greyLight : C.purple),
              label: Text(busy ? s.acnSyncing : s.acnSyncNow,
                  style: ts(11,
                      w: FontWeight.w700, c: busy ? C.greyLight : C.purple)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ]),
        ),
        if (last != null)
          SettingsRow2(
            s.acnSyncLast,
            last.ok
                ? s.acnSyncDone('${last.total}', '${last.added}')
                : (last.error == 'no-account'
                    ? s.acnSyncNoAccount
                    : last.error!),
            valueColor: last.ok ? C.slate : C.orange,
          ),
      ],
    );
  }
}
