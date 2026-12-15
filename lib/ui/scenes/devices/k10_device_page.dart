import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';

import '../../widgets/k10_tx_card.dart';

import '../../../data/devices/k10/k10_link.dart';
import '../../../model/device/k10_config.dart';
import 'k10_aprs_settings_page.dart';
import 'k10_history_page.dart';
import 'k10_usage_page.dart';
import '../messages/messages_page.dart';
import '../../../data/radio/tnc/tnc_link.dart';
import '../../widgets/settings_widgets.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class K10DevicePage extends StatefulWidget {
  final AppState state;
  const K10DevicePage({super.key, required this.state});

  @override
  State<K10DevicePage> createState() => _K10DevicePageState();
}

class _K10DevicePageState extends State<K10DevicePage> {
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;

  AppState get st => widget.state;
  K10Link get link => widget.state.k10;

  @override
  void initState() {
    super.initState();
    unawaited(_probe());
  }

  Future<void> _probe() async {
    final ok = await link.supported();
    if (mounted) setState(() => _supported = ok);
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

  Future<void> _scan({bool usbOnly = false}) async {
    final S s = S.of(context);
    setState(() => _scanning = true);
    final permitted = usbOnly || await link.requestPermissions(forScan: true);
    await link.scan(usbOnly: usbOnly || !permitted);
    if (mounted) {
      setState(() => _scanning = false);
      if (!permitted) _toast(s.tncNeedPermission, color: C.orange);
    }
  }

  Future<void> _toggleLink() async {
    final S s = S.of(context);
    setState(() => _busy = true);
    if (link.connected) {
      await link.disconnect();
      link.config.enabled = false;
      await link.persistConfig();
      st.adoptK10Link(false);
    } else {
      if (link.device == null) {
        setState(() => _busy = false);
        _toast(s.linkNotBound, color: C.orange);
        return;
      }
      if (!await link.requestPermissions()) {
        setState(() => _busy = false);
        _toast(s.tncNeedPermission, color: C.red);
        return;
      }
      final conflict = await st.guardDeviceConnect(AppState.srcK10);
      if (conflict != null) {
        setState(() => _busy = false);
        _toast(s.deviceConflictTitle, color: C.red);
        return;
      }
      final ok = await link.connect();
      if (ok) {
        link.config.enabled = true;
        await link.persistConfig();
      }
      st.adoptK10Link(ok);
      if (!ok) {
        if (link.lastError == k10UsbLineCodingError) {
          _toast(s.k10UsbLineCodingFailed, color: C.red);
        } else if (link.status == K10Status.openFailed) {
          _toast(s.tncOpenFailedHint, color: C.red);
        } else if (link.status == K10Status.unsupported) {
          _toast(s.tncSupportedNo, color: C.orange);
        } else {
          _toast('${s.connectFailedCheckConfig} ${link.lastDetail}',
              color: C.red);
        }
      }
    }
    st.reloadUi();
    if (mounted) setState(() => _busy = false);
  }

  String _statusText(S s) {
    switch (link.status) {
      case K10Status.connected:
        return s.connected;
      case K10Status.connecting:
        return s.connecting;
      case K10Status.noDevice:
        return s.linkNotBound;
      case K10Status.unsupported:
        return s.tncSupportedNo;
      case K10Status.openFailed:
        return s.tncOpenFailedHint;
      case K10Status.closed:
        return s.disconnected;
      case K10Status.error:
        return s.connectFailedCheckConfig;
      default:
        return s.disconnected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => SettingsPageShell(
        state: widget.state,
        title: s.k10DeviceTitle,
        subtitle: s.k10DeviceDesc,
        icon: Icons.radio_rounded,
        color: C.orange,
        body: Column(children: [
          SettingsEntryTile(
            icon: Icons.help_outline_rounded,
            title: s.k10GuideTitle,
            fallback: [C.blue, C.cyan],
            onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
              builder: (_) => K10GuidePage(
                state: st,
                messagesBuilder: (_) => Scaffold(
                  appBar: AppBar(title: Text(s.message)),
                  body: MessagesPage(state: st),
                ),
              ),
            )),
          ),
          const SizedBox(height: 16),
          if (_supported) ...[
            SettingsEntryTile(
              icon: Icons.tune_rounded,
              title: s.k10AprsSettings,
              fallback: [C.orange, C.red],
              onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
                builder: (_) => K10AprsSettingsPage(state: st),
              )),
            ),
            const SizedBox(height: 16),
          ],
          SettingsEntryTile(
            icon: Icons.history_rounded,
            title: s.k10HistoryTitle,
            fallback: [C.blue, C.orange],
            onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
              builder: (_) => K10HistoryPage(state: st),
            )),
          ),
          const SizedBox(height: 16),
          _bindCard(s),
          const SizedBox(height: 16),
          SettingsEntryTile(
            icon: Icons.account_tree_outlined,
            title: s.k10TopoTitle,
            fallback: [C.blue, C.cyan],
            onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
              builder: (_) => K10TopologyPage(state: st),
            )),
          ),
          const SizedBox(height: 16),
          _statCard(s),
          if (link.connected && !link.usingUsb) ...[
            const SizedBox(height: 16),
            ExpansionTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(s.k10AdvancedTitle),
              children: [
                K10InteropCard(state: st),
                if (st.k10Mode == 'app') ...[
                  const SizedBox(height: 16),
                  K10TxCard(state: st),
                ],
              ],
            ),
          ],
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _bindCard(S s) {
    final statusValue = link.connected
        ? '${_statusText(s)} · ${s.k10Frames} ${link.rxFrames}'
        : _statusText(s);
    return SettingsSectionCard(
      title: s.k10BindTitle,
      icon: Icons.link_rounded,
      color: C.orange,
      children: [
        SettingsRow2(
          s.linkBoundDevice,
          link.device?.label ?? s.linkNotBound,
          valueColor: link.device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          statusValue,
          valueColor: link.connected
              ? C.green
              : (link.connecting ? C.blue : C.slate),
        ),
        if (!_supported) SettingsHint(s.k10Unsupported, color: C.orange),
        SettingsHint(s.k10UsbHint),
        if (!link.usingUsb && link.device?.needsBaud != true) SettingsHint(s.k10Hint),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _scanning || !_supported ? null : () => _scan(),
                icon: _scanning
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search_rounded, size: 16),
                label: Text(s.linkScanAction),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.orange,
                  side: BorderSide(color: C.orange.withValues(alpha: 0.5)),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy || !_supported ? null : _toggleLink,
                icon: Icon(
                  link.connected
                      ? Icons.link_off_rounded
                      : Icons.link_rounded,
                  size: 16,
                ),
                label: Text(link.connected ? s.disconnect : s.linkConnectAction),
                style: FilledButton.styleFrom(
                  backgroundColor: link.connected ? C.red : C.orange,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (!_scanning && _supported && defaultTargetPlatform == TargetPlatform.android)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _scan(usbOnly: true),
              icon: const Icon(Icons.usb_rounded, size: 16),
              label: Text('USB · ${s.linkScanAction}'),
            ),
          ),
        if (link.device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: () async {
                  if (link.connected) {
                    await link.disconnect();
                    link.config.enabled = false;
                    await link.persistConfig();
                    st.adoptK10Link(false);
                  }
                  link.bind(null);
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(s.tncUnbind, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
            ]),
          ),
        if (link.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in link.devices) _deviceTile(d),
        ] else if (!_scanning)
          SettingsHint(s.linkNoPaired, icon: Icons.bluetooth_disabled_rounded),
      ],
    );
  }

  Widget _deviceTile(TncDevice d) {
    final s = S.of(context);
    final selected = link.device?.id == d.id;
    final owner = selected ? null : st.deviceBoundBy(d.id);
    final usedByOther = owner != null && owner != AppState.srcK10;
    return InkWell(
      onTap: usedByOther || link.connecting || (link.connected && !selected)
          ? null
          : () async {
              link.bind(d);
              if (mounted) setState(() {});
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected ? C.orange.withValues(alpha: 0.10) : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Icon(
            d.needsBaud ? Icons.usb_rounded : Icons.bluetooth_rounded,
            size: 16,
            color: usedByOther ? C.greyLight : (selected ? C.orange : C.grey),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.label,
                    style: ts(12,
                        w: selected ? FontWeight.w700 : FontWeight.w500,
                        c: usedByOther ? C.grey : null),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (usedByOther)
                  Text(s.deviceInUseByOther, style: ts(10, c: C.orange)),
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_circle_rounded, size: 16, color: C.orange),
        ]),
      ),
    );
  }

  Widget _statCard(S s) {
    final last = link.lastRxAt;
    final lastText = last == null
        ? s.k10NoFrame
        : '${last.toIso8601String().substring(11, 19)} · '
            '${link.rxFrames} ${s.k10Frames}';
    return SettingsSectionCard(
      title: s.k10StatTitle,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(
          s.k10Frames,
          '${link.rxFrames}',
          valueColor: link.rxFrames > 0 ? C.green : C.grey,
        ),
        SettingsRow2(s.k10RxBytes, '${link.rxBytes} B'),
        SettingsRow2(
          s.k10LastRx,
          lastText,
          valueColor: last == null ? C.grey : C.ink,
        ),
        if (link.lastLine != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.k10LastFrame, style: ts(11, c: C.slate)),
                const SizedBox(height: 4),
                Text(
                  link.lastLine!,
                  style:
                      ts(10, c: C.slate, h: 1.35).copyWith(fontFamily: 'monospace'),
                ),
              ],
            ),
          )
        else if (link.connected && !link.usingUsb)
          SettingsHint(s.k10NoFrame),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: link.config.autoReconnect,
          color: C.orange,
          onChanged: (v) async {
            link.config.autoReconnect = v;
            await link.persistConfig();
            if (mounted) setState(() {});
          },
        ),
        if (link.logs.isEmpty)
          SettingsHint(s.k10LogEmpty)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in link.logs.take(12))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      l,
                      style: ts(10, c: C.slate, h: 1.35)
                          .copyWith(fontFamily: 'monospace'),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
