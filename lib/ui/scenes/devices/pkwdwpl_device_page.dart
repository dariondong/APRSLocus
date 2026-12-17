import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../model/device/pkwdwpl_config.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'pkwdwpl_device_view_model.dart';

class PkwdwplDevicePage extends StatelessWidget {
  const PkwdwplDevicePage({super.key, this.viewModel});

  final PkwdwplDeviceViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<PkwdwplDeviceViewModel>.value(
        value: vm,
        child: const _PkwdwplDeviceView(),
      );
    }
    return ChangeNotifierProvider<PkwdwplDeviceViewModel>(
      create: (ctx) => PkwdwplDeviceViewModel(
        control: ctx.read<DeviceControlRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
      ),
      child: const _PkwdwplDeviceView(),
    );
  }
}

class _PkwdwplDeviceView extends StatefulWidget {
  const _PkwdwplDeviceView();

  @override
  State<_PkwdwplDeviceView> createState() => _PkwdwplDeviceViewState();
}

class _PkwdwplDeviceViewState extends State<_PkwdwplDeviceView> {
  late final PkwdwplDeviceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<PkwdwplDeviceViewModel>();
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
    if (res == PkwdwplScanResult.permissionDenied) {
      _toast(s.tncNeedPermission, color: C.red);
    }
  }

  Future<void> _toggleLink() async {
    final s = S.of(context);
    final res = await _vm.toggleLink();
    if (!mounted) return;
    switch (res.outcome) {
      case PkwdwplToggleOutcome.notBound:
        _toast(s.linkNotBound, color: C.orange);
      case PkwdwplToggleOutcome.permissionDenied:
        _toast(s.tncNeedPermission, color: C.red);
      case PkwdwplToggleOutcome.conflict:
        _toast(s.deviceConflictTitle, color: C.red);
      case PkwdwplToggleOutcome.openFailed:
        _toast(s.tncOpenFailedHint, color: C.red);
      case PkwdwplToggleOutcome.failed:
        _toast('${s.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case PkwdwplToggleOutcome.disconnected:
      case PkwdwplToggleOutcome.connected:
      case PkwdwplToggleOutcome.ignored:
        break;
    }
  }

  String _statusText(S s, PkwdwplDeviceState st) {
    switch (st.status) {
      case PkwdwplStatus.connected:
        return s.connected;
      case PkwdwplStatus.connecting:
        return s.connecting;
      case PkwdwplStatus.noDevice:
        return s.linkNotBound;
      case PkwdwplStatus.unsupported:
        return s.tncSupportedNo;
      case PkwdwplStatus.openFailed:
        return s.tncOpenFailedHint;
      case PkwdwplStatus.closed:
        return s.disconnected;
      case PkwdwplStatus.error:
        return s.connectFailedCheckConfig;
      default:
        return s.disconnected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<PkwdwplDeviceViewModel>().state;
    return SettingsPageShell(
      guideId: 'pkwdwpl',
      title: s.pkwdwplDeviceTitle,
      subtitle: s.pkwdwplDeviceDesc,
      icon: Icons.route_rounded,
      color: C.green,
      body: Column(children: [
        _bindCard(s, st),
        const SizedBox(height: 16),
        _statCard(s, st),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _bindCard(S s, PkwdwplDeviceState st) {
    final device = st.device;
    final statusValue = st.connected
        ? '${_statusText(s, st)} · ${s.pkwdwplStats('${st.rxFrames}')}'
        : _statusText(s, st);
    return SettingsSectionCard(
      title: s.pkwdwplBindTitle,
      subtitle: s.pkwdwplBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.green,
      children: [
        if (st.tncPkwdwplConflict)
          SettingsHint(
            '${s.deviceConflictTitle}：${s.deviceConflictDesc}',
            color: C.red,
          ),
        SettingsHint(s.pkwdwplTip, color: C.green),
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
        SettingsRow2(
          s.dataSourcePkwdwpl,
          s.pkwdwplRxOnly,
          valueColor: C.orange,
        ),
        if (!st.supported) SettingsHint(s.tncSupportedNo, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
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
                label: Text(s.linkScanAction),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.green,
                  side: BorderSide(color: C.green.withValues(alpha: 0.5)),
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
                  backgroundColor: st.connected ? C.red : C.green,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: _vm.unbindDevice,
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
            ]),
          ),
        if (st.devices.isNotEmpty) ...[
          Divider(height: 1, color: C.border),
          for (final d in st.devices) _deviceTile(s, st, d),
        ] else if (!st.scanning)
          SettingsHint(s.linkNoPaired, icon: Icons.bluetooth_disabled_rounded),
      ],
    );
  }

  Widget _deviceTile(S s, PkwdwplDeviceState st, TncDevice d) {
    final selected = st.device?.id == d.id;
    final owner = selected ? null : st.boundOwnerOf(d.id);
    final usedByTnc = owner == DeviceSources.tnc;
    final tncBusy = usedByTnc && st.tncConnected;
    return InkWell(
      onTap: tncBusy ? null : () => _vm.bindDevice(d),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color:
              selected ? C.green.withValues(alpha: 0.10) : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Icon(
            d.isBluetooth ? Icons.bluetooth_rounded : Icons.usb_rounded,
            size: 16,
            color: tncBusy ? C.greyLight : (selected ? C.green : C.grey),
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
                    c: tncBusy ? C.grey : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (tncBusy)
                  Text(s.deviceInUseByTnc, style: ts(10, c: C.orange)),
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_circle_rounded, size: 16, color: C.green),
        ]),
      ),
    );
  }

  Widget _statCard(S s, PkwdwplDeviceState st) {
    return SettingsSectionCard(
      title: s.pkwdwplStatTitle,
      subtitle: s.pkwdwplDeviceDesc,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(
          s.pkwdwplStats('${st.rxFrames}'),
          '${st.rxBytes} B',
        ),
        SettingsRow2(
          s.pkwdwplStatRejected,
          '${st.rejected}',
          valueColor: st.rejected > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.pkwdwplStatMismatch,
          '${st.checksumMismatches}',
          valueColor: st.checksumMismatches > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.pkwdwplStatIgnored,
          '${st.ignoredLines}',
          valueColor: C.slate,
        ),
        if (st.frameOverflows > 0)
          SettingsHint('帧缓冲溢出 ${st.frameOverflows} 字节', color: C.red),
        SettingsSwitch(
          s.pkwdwplStrictChecksum,
          value: st.strictChecksum,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setStrictChecksum(v)),
        ),
        SettingsHint(s.pkwdwplStrictChecksumTip),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: st.autoReconnect,
          color: C.green,
          onChanged: (v) => unawaited(_vm.setAutoReconnect(v)),
        ),
        if (st.logs.isEmpty)
          SettingsHint(s.pkwdwplLogEmpty)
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
