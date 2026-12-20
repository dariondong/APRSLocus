import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/device_pages.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/k10_device_repository.dart';
import '../../../model/device/k10_config.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'k10_device_view_model.dart';
import 'k10_history_page.dart';
import 'k10_usage_page.dart';

class K10DevicePage extends StatelessWidget {
  const K10DevicePage({super.key, this.viewModel});

  final K10DeviceViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10DeviceViewModel>.value(
        value: vm,
        child: const _K10DeviceView(),
      );
    }
    return ChangeNotifierProvider<K10DeviceViewModel>(
      create: (ctx) => K10DeviceViewModel(
        repo: ctx.read<K10DeviceRepository>(),
      ),
      child: const _K10DeviceView(),
    );
  }
}

class _K10DeviceView extends StatefulWidget {
  const _K10DeviceView();

  @override
  State<_K10DeviceView> createState() => _K10DeviceViewState();
}

class _K10DeviceViewState extends State<_K10DeviceView> {
  late final K10DeviceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<K10DeviceViewModel>();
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
    final s = S.of(context);
    final res = await _vm.scan(usbOnly: usbOnly);
    if (!mounted) return;
    if (res == K10ScanResult.permissionMissingWarning) {
      _toast(s.tncNeedPermission, color: C.orange);
    }
  }

  Future<void> _toggleLink() async {
    final s = S.of(context);
    final res = await _vm.toggleLink();
    if (!mounted) return;
    switch (res.outcome) {
      case K10ToggleOutcome.notBound:
        _toast(s.linkNotBound, color: C.orange);
      case K10ToggleOutcome.permissionDenied:
        _toast(s.tncNeedPermission, color: C.red);
      case K10ToggleOutcome.conflict:
        _toast(s.deviceConflictTitle, color: C.red);
      case K10ToggleOutcome.usbLineCodingFailed:
        _toast(s.k10UsbLineCodingFailed, color: C.red);
      case K10ToggleOutcome.openFailed:
        _toast(s.tncOpenFailedHint, color: C.red);
      case K10ToggleOutcome.unsupported:
        _toast(s.tncSupportedNo, color: C.orange);
      case K10ToggleOutcome.failed:
        _toast('${s.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case K10ToggleOutcome.disconnected:
      case K10ToggleOutcome.connected:
      case K10ToggleOutcome.ignored:
        break;
    }
  }

  String _statusText(S s, K10DeviceState st) {
    switch (st.status) {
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
    final st = context.watch<K10DeviceViewModel>().state;
    return SettingsPageShell(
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
              messagesBuilder: (_) => Scaffold(
                appBar: AppBar(title: Text(s.message)),
                body: buildMessagesPage(context),
              ),
            ),
          )),
        ),
        const SizedBox(height: 16),
        if (st.supported) ...[
          SettingsEntryTile(
            icon: Icons.tune_rounded,
            title: s.k10AprsSettings,
            fallback: [C.orange, C.red],
            onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
              builder: buildK10AprsSettingsPage,
            )),
          ),
          const SizedBox(height: 16),
        ],
        SettingsEntryTile(
          icon: Icons.history_rounded,
          title: s.k10HistoryTitle,
          fallback: [C.blue, C.orange],
          onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => const K10HistoryPage(),
          )),
        ),
        const SizedBox(height: 16),
        _bindCard(s, st),
        const SizedBox(height: 16),
        SettingsEntryTile(
          icon: Icons.account_tree_outlined,
          title: s.k10TopoTitle,
          fallback: [C.blue, C.cyan],
          onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => const K10TopologyPage(),
          )),
        ),
        const SizedBox(height: 16),
        _statCard(s, st),
        if (st.connected && !st.usingUsb) ...[
          const SizedBox(height: 16),
          ExpansionTile(
            leading: const Icon(Icons.tune_rounded),
            title: Text(s.k10AdvancedTitle),
            children: [
              buildK10InteropCard(context),
              if (st.k10Mode == 'app') ...[
                const SizedBox(height: 16),
                buildK10TxCard(context),
              ],
            ],
          ),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _bindCard(S s, K10DeviceState st) {
    final device = st.device;
    final statusValue = st.connected
        ? '${_statusText(s, st)} · ${s.k10Frames} ${st.rxFrames}'
        : _statusText(s, st);
    return SettingsSectionCard(
      title: s.k10BindTitle,
      icon: Icons.link_rounded,
      color: C.orange,
      children: [
        SettingsRow2(
          s.linkBoundDevice,
          device?.label ?? s.linkNotBound,
          valueColor: device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          statusValue,
          valueColor:
              st.connected ? C.green : (st.connecting ? C.blue : C.slate),
        ),
        if (!st.supported) SettingsHint(s.k10Unsupported, color: C.orange),
        SettingsHint(s.k10UsbHint),
        if (!st.usingUsb && device?.needsBaud != true) SettingsHint(s.k10Hint),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: st.scanning || !st.supported ? null : () => _scan(),
                icon: st.scanning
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
                onPressed: st.busy || !st.supported ? null : _toggleLink,
                icon: Icon(
                  st.connected ? Icons.link_off_rounded : Icons.link_rounded,
                  size: 16,
                ),
                label: Text(st.connected ? s.disconnect : s.linkConnectAction),
                style: FilledButton.styleFrom(
                  backgroundColor: st.connected ? C.red : C.orange,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (!st.scanning &&
            st.supported &&
            defaultTargetPlatform == TargetPlatform.android)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _scan(usbOnly: true),
              icon: const Icon(Icons.usb_rounded, size: 16),
              label: Text('USB · ${s.linkScanAction}'),
            ),
          ),
        if (device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: () => unawaited(_vm.unbindDevice()),
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(s.tncUnbind, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
            ]),
          ),
        if (st.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in st.devices) _deviceTile(s, st, d),
        ] else if (!st.scanning && !st.receivingAprs)
          SettingsHint(s.linkNoPaired, icon: Icons.bluetooth_disabled_rounded),
      ],
    );
  }

  Widget _deviceTile(S s, K10DeviceState st, TncDevice d) {
    final selected = st.device?.id == d.id;
    final owner = selected ? null : st.boundOwnerOf(d.id);
    final usedByOther = owner != null && owner != DeviceSources.k10;
    return InkWell(
      onTap: usedByOther || st.connecting || (st.connected && !selected)
          ? null
          : () => _vm.bindDevice(d),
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

  Widget _statCard(S s, K10DeviceState st) {
    final last = st.lastRxAt;
    final lastText = last == null
        ? s.k10NoFrame
        : '${last.toIso8601String().substring(11, 19)} · '
            '${st.rxFrames} ${s.k10Frames}';
    return SettingsSectionCard(
      title: s.k10StatTitle,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(
          s.k10Frames,
          '${st.rxFrames}',
          valueColor: st.rxFrames > 0 ? C.green : C.grey,
        ),
        SettingsRow2(s.k10RxBytes, '${st.rxBytes} B'),
        SettingsRow2(
          s.k10LastRx,
          lastText,
          valueColor: last == null ? C.grey : C.ink,
        ),
        if (st.lastLine != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.k10LastFrame, style: ts(11, c: C.slate)),
                const SizedBox(height: 4),
                Text(
                  st.lastLine!,
                  style: ts(10, c: C.slate, h: 1.35)
                      .copyWith(fontFamily: 'monospace'),
                ),
              ],
            ),
          )
        else if (st.connected && !st.usingUsb)
          SettingsHint(s.k10NoFrame),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: st.autoReconnect,
          color: C.orange,
          onChanged: (v) => unawaited(_vm.setAutoReconnect(v)),
        ),
        if (st.logs.isEmpty)
          SettingsHint(s.k10LogEmpty)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in st.logs.take(12))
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
