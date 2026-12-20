import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/box_device_repository.dart';
import '../../../model/device/box_config.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'box_device_view_model.dart';

class BoxDevicePage extends StatelessWidget {
  const BoxDevicePage({super.key, this.viewModel});

  final BoxDeviceViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<BoxDeviceViewModel>.value(
        value: vm,
        child: const _BoxDeviceView(),
      );
    }
    return ChangeNotifierProvider<BoxDeviceViewModel>(
      create: (ctx) =>
          BoxDeviceViewModel(repo: ctx.read<BoxDeviceRepository>()),
      child: const _BoxDeviceView(),
    );
  }
}

class _BoxDeviceView extends StatefulWidget {
  const _BoxDeviceView();

  @override
  State<_BoxDeviceView> createState() => _BoxDeviceViewState();
}

class _BoxDeviceViewState extends State<_BoxDeviceView> {
  late final TextEditingController _baud;
  late final BoxDeviceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<BoxDeviceViewModel>();
    _baud = TextEditingController(text: '${_vm.state.baud}');
  }

  @override
  void dispose() {
    _baud.dispose();
    super.dispose();
  }

  void _toast(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _scan() async {
    final s = S.of(context);
    final res = await _vm.scan();
    if (!mounted) return;
    if (res == BoxScanResult.permissionDenied) {
      _toast(s.tncNeedPermission, color: C.red);
    }
  }

  Future<void> _toggleLink() async {
    final s = S.of(context);
    final res = await _vm.toggleLink();
    if (!mounted) return;
    switch (res.outcome) {
      case BoxToggleOutcome.notBound:
        _toast(s.tncNotBound, color: C.orange);
      case BoxToggleOutcome.permissionDenied:
        _toast(s.tncNeedPermission, color: C.red);
      case BoxToggleOutcome.conflict:
        _toast(s.deviceConflictTitle, color: C.red);
      case BoxToggleOutcome.openFailed:
        _toast(s.tncOpenFailedHint, color: C.red);
      case BoxToggleOutcome.failed:
        _toast('${s.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case BoxToggleOutcome.disconnected:
      case BoxToggleOutcome.connected:
      case BoxToggleOutcome.ignored:
        break;
    }
  }

  String _statusText(S s, BoxDeviceState st) {
    switch (st.status) {
      case BoxStatus.connected:
        return s.connected;
      case BoxStatus.connecting:
        return s.connecting;
      case BoxStatus.noDevice:
        return s.tncNotBound;
      case BoxStatus.unsupported:
        return s.boxLinkUnsupported;
      case BoxStatus.openFailed:
        return s.tncOpenFailedHint;
      case BoxStatus.closed:
        return s.disconnected;
      case BoxStatus.error:
        return s.connectFailedCheckConfig;
      default:
        return s.disconnected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<BoxDeviceViewModel>().state;
    return SettingsPageShell(
      guideId: 'device',
      title: s.boxDeviceTitle,
      subtitle: st.cardMode ? s.boxAiDesc : s.boxDeviceDesc,
      icon: Icons.developer_board_rounded,
      color: C.indigo,
      body: Column(
        children: [
          _modeCard(s, st),
          const SizedBox(height: 16),
          _bindCard(s, st),
          const SizedBox(height: 16),
          _statCard(s, st),
          const SizedBox(height: 16),
          if (st.cardMode) _aiSettingsCard(s, st) else _cfgCard(s, st),
          const SizedBox(height: 16),
          _pushCard(s, st),
          const SizedBox(height: 16),
          _feedCard(s, st),
          const SizedBox(height: 16),
          _actCard(s, st),
          const SizedBox(height: 16),
          _evtCard(s, st),
          const SizedBox(height: 16),
          _protocolCard(s),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _protocolCard(S s) {
    return SettingsSectionCard(
      title: s.boxProtocolTitle,
      subtitle: s.boxProtocolHint,
      icon: Icons.description_rounded,
      color: C.indigo,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
          child: SettingsActionButton(
            label: s.boxProtocolOpen,
            icon: Icons.open_in_new_rounded,
            kind: SettingsActionKind.secondary,
            onPressed: () => launchUrl(
              Uri.parse(
                'https://github.com/dariondong/APRSLocus/blob/main/docs/box-protocol.md',
              ),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ),
      ],
    );
  }

  Widget _modeCard(S s, BoxDeviceState st) {
    final auto = st.mode == 'auto';
    final current = auto && st.cfg.isEmpty
        ? s.boxModeAuto
        : (st.cardMode ? s.boxModeCard : s.boxModeGeneric);
    return SettingsSectionCard(
      title: s.boxModeTitle,
      subtitle: s.boxModeHint,
      icon: Icons.style_rounded,
      color: C.indigo,
      children: [
        SettingsChoice<String>(
          s.boxModeLabel,
          value: st.mode,
          options: const ['auto', 'card', 'generic'],
          labelOf: (m) => m == 'card'
              ? s.boxModeCard
              : (m == 'generic' ? s.boxModeGeneric : s.boxModeAuto),
          onChanged: (m) => unawaited(_vm.setMode(m)),
        ),
        if (auto) SettingsRow2(s.boxModeCurrent, current, valueColor: C.ink),
      ],
    );
  }

  Widget _bindCard(S s, BoxDeviceState st) {
    final device = st.device;
    return SettingsSectionCard(
      title: s.boxBindTitle,
      subtitle: st.cardMode ? s.boxAiDesc : s.boxDeviceDesc,
      icon: Icons.bluetooth_rounded,
      color: C.indigo,
      children: [
        if (!st.cardMode) ...[
          SettingsHint(s.boxModeTip, color: C.indigo),
          if (st.btWontWork) SettingsHint(s.boxBtLinkWarn, color: C.orange),
        ],
        SettingsRow2(
          s.tncBoundDevice,
          device?.label ?? s.tncNotBound,
          valueColor: device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          st.connected
              ? '${_statusText(s, st)} · ${st.txCount}/${st.rxLines}'
              : _statusText(s, st),
          valueColor: st.connected
              ? C.green
              : (st.connecting ? C.blue : C.slate),
        ),
        if (!st.supported) SettingsHint(s.boxLinkUnsupported, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: st.scanning || !st.supported ? null : _scan,
                  icon: st.scanning
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search_rounded, size: 16),
                  label: Text(s.tncScanPaired),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.indigo,
                    side: BorderSide(color: C.indigo.withValues(alpha: 0.5)),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: st.busy || !st.supported ? null : _toggleLink,
                  icon: Icon(
                    st.connected ? Icons.link_off_rounded : Icons.link_rounded,
                    size: 16,
                  ),
                  label: Text(st.connected ? s.disconnect : s.boxConnectAction),
                  style: FilledButton.styleFrom(
                    backgroundColor: st.connected ? C.red : C.indigo,
                    textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (device?.needsBaud == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(s.boxBaud, style: ts(12, c: C.slate)),
                ),
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _baud,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    style: ts(13, w: FontWeight.w600),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onSubmitted: (v) {
                      final n = int.tryParse(v.trim());
                      if (n == null || n <= 0) return;
                      unawaited(_vm.setBaud(n));
                    },
                  ),
                ),
              ],
            ),
          ),
        if (device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => _vm.bindDevice(null),
                  icon: const Icon(Icons.delete_outline_rounded, size: 15),
                  label: Text(s.tncUnbind, style: ts(12)),
                  style: TextButton.styleFrom(foregroundColor: C.grey),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => unawaited(_vm.restart()),
                  icon: const Icon(Icons.restart_alt_rounded, size: 15),
                  label: Text(s.tncRestart, style: ts(12)),
                  style: TextButton.styleFrom(foregroundColor: C.orange),
                ),
              ],
            ),
          ),
        if (st.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in st.devices) _deviceTile(s, st, d),
        ] else if (!st.scanning)
          SettingsHint(
            s.boxNoDevicePaired,
            icon: Icons.bluetooth_disabled_rounded,
          ),
      ],
    );
  }

  Widget _deviceTile(S s, BoxDeviceState st, TncDevice d) {
    final selected = st.device?.id == d.id;
    final owner = st.boundOwnerOf(d.id);
    final usedByOther =
        !selected && owner != null && owner != DeviceSources.box;
    final ownerName = switch (owner) {
      DeviceSources.tnc => 'TNC',
      DeviceSources.pkwdwpl => 'WPL',
      DeviceSources.nmeaGps => s.dataSourceNmeaGps,
      _ => '',
    };
    return InkWell(
      onTap: usedByOther ? null : () => _vm.bindDevice(d),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? C.indigo.withValues(alpha: 0.10)
              : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Icon(
              (d.isBluetooth || d.isBle)
                  ? Icons.bluetooth_rounded
                  : Icons.usb_rounded,
              size: 16,
              color: usedByOther ? C.greyLight : (selected ? C.indigo : C.grey),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.label,
                    style: ts(
                      12,
                      w: selected ? FontWeight.w700 : FontWeight.w500,
                      c: usedByOther ? C.grey : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (usedByOther)
                    Text(
                      '${s.deviceInUseByTnc} · $ownerName',
                      style: ts(10, c: C.orange),
                    ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 16, color: C.indigo),
          ],
        ),
      ),
    );
  }

  Widget _statCard(S s, BoxDeviceState st) {
    final cfg = st.cfg;
    final call = (cfg['call'] ?? '').trim();
    final ssid = (cfg['ssid'] ?? '').trim();
    final full = call.isEmpty
        ? '—'
        : (ssid.isEmpty || ssid == '0' ? call : '$call-$ssid');
    final mode = st.linkModeName;
    final host = cfg['host'] ?? '';
    final port = cfg['port'] ?? '';
    final bsec = cfg['bsec'] ?? '';
    return SettingsSectionCard(
      title: s.boxStatTitle,
      subtitle: st.cfgAt == null ? s.boxCfgEmpty : s.boxCfgRead,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(
          s.callsign,
          full,
          valueColor: call.isEmpty ? C.grey : C.ink,
        ),
        if (!st.cardMode) ...[
          SettingsRow2(
            s.boxStatLinkMode,
            mode == null ? '—' : (mode == 'wifi' ? 'wifi + APRS-IS' : mode),
            valueColor: mode == null ? C.grey : C.green,
          ),
          SettingsRow2(
            s.boxStatBeacon,
            bsec.isEmpty || bsec == '0' ? '—' : '$bsec s',
            valueColor: C.ink,
          ),
          SettingsRow2(
            s.boxStatHost,
            (host.isEmpty && port.isEmpty) ? '—' : '$host:$port',
            valueColor: C.ink,
          ),
          SettingsRow2(
            s.boxStatGps,
            (cfg['gps'] ?? '').isEmpty || cfg['gps'] == '0'
                ? 'off'
                : '${cfg['gps']} bd',
            valueColor: C.ink,
          ),
        ],
        SettingsRow2(
          s.boxStatEvents,
          'TX ${st.txCount} · BEACON ${st.beaconCount} · '
          'RXMSG ${st.rxMsgCount} · ACK ${st.ackCount}'
          '${st.errCount > 0 ? ' · ERR ${st.errCount}' : ''}',
          valueColor: st.errCount > 0 ? C.orange : C.slate,
        ),
        SettingsRow2(
          s.boxLastEvent,
          st.lastEvent.isEmpty ? s.boxNoEventYet : st.lastEvent,
          valueColor: st.lastEvent.isEmpty ? C.grey : C.ink,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: st.connected ? _vm.readCfg : null,
                icon: const Icon(Icons.download_rounded, size: 15),
                label: Text(s.boxCfgRead, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.cyan),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _aiValueRow(
    S s,
    BoxDeviceState st,
    String label,
    String key, {
    VoidCallback? onTap,
  }) {
    final value = st.cfg[key] ?? '';
    return InkWell(
      onTap: st.connected
          ? (onTap ?? () => unawaited(_editValue(st, key)))
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: ts(12, w: FontWeight.w600, c: C.slate),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(12, w: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.edit_rounded,
              size: 13,
              color: st.connected ? C.indigo : C.greyLight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiSwitchRow(S s, BoxDeviceState st, String label, String key) {
    final on = (st.cfg[key] ?? '0') != '0';
    return SettingsSwitch(
      label,
      value: on,
      color: C.indigo,
      enabled: st.connected,
      onChanged: (v) => unawaited(_setAiCfg(s, key, v ? '1' : '0')),
    );
  }

  Future<void> _setAiCfg(S s, String key, String value) async {
    if (!_vm.setCfg(key, value)) {
      _toast(s.disconnected, color: C.orange);
      return;
    }
    await _vm.refreshCfgDelayed();
  }

  Future<void> _editRadar(S s) async {
    final cur = _vm.state.cfg['radar'] ?? '0';
    final ctl = TextEditingController(text: cur);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.boxAiRadar, style: ts(15, w: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctl,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: ts(14).copyWith(fontFamily: 'monospace'),
              decoration: const InputDecoration(
                hintText: '0',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(s.boxAiRadarTip, style: ts(11, c: C.slate)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctl.text),
            style: FilledButton.styleFrom(backgroundColor: C.indigo),
            child: Text(s.ok),
          ),
        ],
      ),
    );
    ctl.dispose();
    if (v == null || !mounted) return;
    final n = int.tryParse(v.trim());
    if (n == null || n < 0 || n > 500) {
      _toast(s.boxAiRadarInvalid, color: C.orange);
      return;
    }
    if (_vm.setCfg('radar', '$n')) {
      _toast('${s.boxCfgSent} · radar=$n', color: C.green);
      await _vm.refreshCfgDelayed();
    } else {
      _toast(s.disconnected, color: C.orange);
    }
  }

  Widget _aiSettingsCard(S s, BoxDeviceState st) {
    return SettingsSectionCard(
      title: s.boxAiSettingsTitle,
      subtitle: s.boxAiSettingsHint,
      icon: Icons.tune_rounded,
      color: C.indigo,
      children: [
        _aiValueRow(s, st, s.callsign, 'call'),
        _aiValueRow(s, st, s.boxAiSsid, 'ssid'),
        _aiValueRow(s, st, s.boxAiName, 'name'),
        _aiValueRow(
          s,
          st,
          s.boxAiRadar,
          'radar',
          onTap: () => unawaited(_editRadar(s)),
        ),
        _aiValueRow(s, st, s.boxAiBright, 'bright'),
        _aiValueRow(s, st, s.boxAiDim, 'dim'),
        _aiValueRow(s, st, s.boxAiDimPct, 'dim_pct'),
        _aiValueRow(s, st, s.boxAiSleep, 'sleep'),
        _aiSwitchRow(s, st, s.boxAiBeep, 'beep'),
        _aiValueRow(s, st, s.boxAiBeepVol, 'beep_vol'),
        _aiSwitchRow(s, st, s.boxAiPageNear, 'page_near'),
        _aiSwitchRow(s, st, s.boxAiPageEvt, 'page_evt'),
        _aiSwitchRow(s, st, s.boxAiBle, 'ble'),
      ],
    );
  }

  Widget _cfgCard(S s, BoxDeviceState st) {
    final keys = st.cfg.keys.toList();
    return SettingsSectionCard(
      title: s.boxCfgTitle,
      subtitle: s.boxCfgSubtitle,
      icon: Icons.tune_rounded,
      color: C.indigo,
      children: [
        SettingsHint(s.boxCfgRebootHint, color: C.orange),
        if (st.cfg.isNotEmpty && st.passIsRxOnly)
          SettingsHint(s.boxPassHint, color: C.orange),
        if (keys.isEmpty)
          SettingsHint(s.boxCfgEmpty)
        else
          for (final k in keys)
            InkWell(
              onTap: st.connected ? () => unawaited(_editValue(st, k)) : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: C.border, width: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      k,
                      style: ts(
                        12,
                        w: FontWeight.w600,
                        c: C.slate,
                      ).copyWith(fontFamily: 'monospace'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        st.cfg[k] ?? '',
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(12, w: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.edit_rounded,
                      size: 13,
                      color: st.connected ? C.indigo : C.greyLight,
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Future<void> _editValue(BoxDeviceState st, String key) async {
    final s = S.of(context);
    final cur = st.cfg[key] ?? '';
    final masked = cur == kBoxMaskedValue;
    final ctl = TextEditingController(text: masked ? '' : cur);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${s.boxCfgEditTitle} · $key',
          style: ts(15, w: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctl,
              autofocus: true,
              style: ts(14).copyWith(fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: masked ? s.boxCfgMasked : cur,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(s.boxCfgEditHint, style: ts(11, c: C.slate)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctl.text),
            style: FilledButton.styleFrom(backgroundColor: C.indigo),
            child: Text(s.ok),
          ),
        ],
      ),
    );
    ctl.dispose();
    if (!mounted || v == null) return;
    if (masked && v.isEmpty) {
      _toast(s.boxCfgNoChange, color: C.grey);
      return;
    }
    if (_vm.setCfg(key, v)) {
      _toast('${s.boxCfgSent} · $key=$v', color: C.green);
      await _vm.refreshCfgDelayed();
    } else {
      _toast(s.disconnected, color: C.orange);
    }
  }

  Widget _pushCard(S s, BoxDeviceState st) {
    return SettingsSectionCard(
      title: s.boxPushTitle,
      subtitle: s.boxPushHint,
      icon: Icons.upload_rounded,
      color: C.cyan,
      children: [
        SettingsSwitch(
          s.boxPushStatus,
          value: st.pushStatus,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setPushStatus(v)),
        ),
      ],
    );
  }

  Widget _feedCard(S s, BoxDeviceState st) {
    return SettingsSectionCard(
      title: s.boxFeedTitle,
      subtitle: s.boxFeedSubtitle,
      icon: Icons.my_location_rounded,
      color: C.green,
      children: [
        SettingsSwitch(
          s.boxFeedAuto,
          value: st.feedPosEnabled,
          color: C.green,
          onChanged: (v) => unawaited(_vm.setFeedPos(v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: st.connected && st.myPositionReportable
                      ? () {
                          final ok = _vm.feedNow();
                          _toast(
                            ok ? s.boxCfgSent : s.disconnected,
                            color: ok ? C.green : C.orange,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.send_rounded, size: 15),
                  label: Text(s.boxFeedSend),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.green,
                    side: BorderSide(color: C.green.withValues(alpha: 0.5)),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: st.connected
                      ? () {
                          _vm.clearPos();
                          _toast(s.boxFeedStop, color: C.orange);
                        }
                      : null,
                  icon: const Icon(Icons.location_off_rounded, size: 15),
                  label: Text(s.boxFeedStop),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.orange,
                    side: BorderSide(color: C.orange.withValues(alpha: 0.5)),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!st.myPositionReportable)
          SettingsHint(s.boxFeedNoFix, color: C.orange),
      ],
    );
  }

  Widget _actCard(S s, BoxDeviceState st) {
    final on = st.connected;
    Widget btn(IconData icon, String label, VoidCallback fn, Color color) {
      return OutlinedButton.icon(
        onPressed: on ? fn : null,
        icon: Icon(icon, size: 15),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.5)),
          textStyle: ts(12, w: FontWeight.w600),
        ),
      );
    }

    return SettingsSectionCard(
      title: s.boxActTitle,
      icon: Icons.sports_esports_rounded,
      color: C.orange,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!st.cardMode) ...[
                btn(
                  Icons.cell_tower_rounded,
                  s.boxActBeacon,
                  _vm.beacon,
                  C.orange,
                ),
                btn(
                  Icons.info_outline_rounded,
                  s.boxActStatus,
                  _vm.sendStatusPacket,
                  C.orange,
                ),
                btn(Icons.wifi_rounded, s.boxActNet, _vm.reconnectNet, C.cyan),
              ],
              btn(
                Icons.cleaning_services_rounded,
                s.boxActClear,
                _vm.clearStations,
                C.grey,
              ),
              btn(Icons.rule_rounded, s.boxActTest, _vm.selfTest, C.green),
              btn(
                Icons.restart_alt_rounded,
                s.boxActReboot,
                _vm.rebootBox,
                C.red,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _evtCard(S s, BoxDeviceState st) {
    final logs = st.logs;
    return SettingsSectionCard(
      title: s.boxEvtTitle,
      subtitle: st.cardMode ? s.boxAiDesc : s.boxDeviceDesc,
      icon: Icons.receipt_long_rounded,
      color: C.slate,
      children: [
        if (logs.isEmpty)
          SettingsHint(s.tncLogEmpty)
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Row(
              children: [
                const Spacer(),
                TextButton.icon(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: logs.join('\n'))),
                  icon: const Icon(Icons.copy_rounded, size: 14),
                  label: Text(s.copyAllLogs, style: ts(11)),
                  style: TextButton.styleFrom(
                    foregroundColor: C.slate,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 30),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in logs.take(30))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      l,
                      style: ts(
                        10,
                        c: C.slate,
                        h: 1.35,
                      ).copyWith(fontFamily: 'monospace'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
