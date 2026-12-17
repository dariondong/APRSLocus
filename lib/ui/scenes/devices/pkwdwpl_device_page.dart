import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/radio/tnc/tnc_link.dart';
import '../../../data/devices/pkwdwpl_link.dart';
import '../../../model/device/pkwdwpl_config.dart';
import '../../widgets/settings_widgets.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class PkwdwplDevicePage extends StatefulWidget {
  const PkwdwplDevicePage({super.key});

  @override
  State<PkwdwplDevicePage> createState() => _PkwdwplDevicePageState();
}

class _PkwdwplDevicePageState extends State<PkwdwplDevicePage> {
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;

  late final DeviceControlRepository st;
  late final DeviceLinksRepository _links;
  PkwdwplLink get link => _links.pkwdwpl;

  @override
  void initState() {
    super.initState();
    st = context.read<DeviceControlRepository>();
    _links = context.read<DeviceLinksRepository>();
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

  Future<void> _scan() async {
    final S s = S.of(context);
    setState(() => _scanning = true);
    if (!await link.requestPermissions()) {
      if (mounted) {
        setState(() => _scanning = false);
        _toast(s.tncNeedPermission, color: C.red);
      }
      return;
    }
    await link.scan();
    if (mounted) setState(() => _scanning = false);
  }

  Future<void> _toggleLink() async {
    final S s = S.of(context);
    setState(() => _busy = true);
    if (link.connected) {
      await link.disconnect();
      st.adoptDeviceLink(DeviceSources.pkwdwpl, false);
      st.setConnStatus(ConnPhase.manual);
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
      final conflict = await st.guardDeviceConnect(DeviceSources.pkwdwpl);
      if (conflict != null) {
        setState(() => _busy = false);
        _toast(s.deviceConflictTitle, color: C.red);
        return;
      }
      final ok = await link.connect();
      st.adoptDeviceLink(DeviceSources.pkwdwpl, ok);
      if (ok) {
        st.setConnStatus(ConnPhase.pkwdwplConnected,
            arg: link.device?.label ?? '');
      } else if (link.status == PkwdwplStatus.openFailed) {
        _toast(s.tncOpenFailedHint, color: C.red);
      } else {
        _toast('${s.connectFailedCheckConfig} ${link.lastDetail}',
            color: C.red);
      }
    }
    st.reloadUi();
    if (mounted) setState(() => _busy = false);
  }

  String _statusText(S s) {
    switch (link.status) {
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
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => SettingsPageShell(
        guideId: 'pkwdwpl',
        title: s.pkwdwplDeviceTitle,
        subtitle: s.pkwdwplDeviceDesc,
        icon: Icons.route_rounded,
        color: C.green,
        body: Column(children: [
          _bindCard(s),
          const SizedBox(height: 16),
          _statCard(s),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _bindCard(S s) {
    final statusValue = link.connected
        ? '${_statusText(s)} · ${s.pkwdwplStats('${link.rxFrames}')}'
        : _statusText(s);
    return SettingsSectionCard(
      title: s.pkwdwplBindTitle,
      subtitle: s.pkwdwplBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.green,
      children: [
        if (st.tncPkwdwplConflict)
          SettingsHint('${s.deviceConflictTitle}：${s.deviceConflictDesc}',
              color: C.red),
        SettingsHint(s.pkwdwplTip, color: C.green),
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
        SettingsRow2(
          s.dataSourcePkwdwpl,
          s.pkwdwplRxOnly,
          valueColor: C.orange,
        ),
        if (!_supported) SettingsHint(s.tncSupportedNo, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _scanning || !_supported ? null : _scan,
                icon: _scanning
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
                onPressed: _busy || !_supported ? null : _toggleLink,
                icon: Icon(
                  link.connected
                      ? Icons.link_off_rounded
                      : Icons.link_rounded,
                  size: 16,
                ),
                label: Text(link.connected ? s.disconnect : s.linkConnectAction),
                style: FilledButton.styleFrom(
                  backgroundColor: link.connected ? C.red : C.green,
                  textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ),
          ]),
        ),
        if (link.device != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(children: [
              TextButton.icon(
                onPressed: () async {
                  link.bind(null);
                  setState(() {});
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 15),
                label: Text(s.tncUnbind, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  setState(() => _busy = true);
                  await link.restart();
                  st.adoptDeviceLink(DeviceSources.pkwdwpl, link.connected);
                  st.reloadUi();
                  if (mounted) setState(() => _busy = false);
                },
                icon: const Icon(Icons.restart_alt_rounded, size: 15),
                label: Text(s.tncRestart, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.orange),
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
    final usedByTnc = owner == DeviceSources.tnc;
    final tncBusy = usedByTnc && _links.tnc.connected;
    return InkWell(
      onTap: tncBusy
          ? null
          : () async {
              st.takeOverDeviceBinding(DeviceSources.pkwdwpl, d);
              link.bind(d);
              if (mounted) setState(() {});
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? C.green.withValues(alpha: 0.10) : Colors.transparent,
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
                Text(d.label,
                    style: ts(12,
                        w: selected ? FontWeight.w700 : FontWeight.w500,
                        c: tncBusy ? C.grey : null),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (tncBusy)
                  Text(s.deviceInUseByTnc, style: ts(10, c: C.orange)),
              ],
            ),
          ),
          if (selected) Icon(Icons.check_circle_rounded, size: 16, color: C.green),
        ]),
      ),
    );
  }

  Widget _statCard(S s) {
    return SettingsSectionCard(
      title: s.pkwdwplStatTitle,
      subtitle: s.pkwdwplDeviceDesc,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(
          s.pkwdwplStats('${link.rxFrames}'),
          '${link.rxBytes} B',
        ),
        SettingsRow2(
          s.pkwdwplStatRejected,
          '${link.rejected}',
          valueColor: link.rejected > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.pkwdwplStatMismatch,
          '${link.checksumMismatches}',
          valueColor: link.checksumMismatches > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.pkwdwplStatIgnored,
          '${link.ignoredLines}',
          valueColor: C.slate,
        ),
        if (link.frameOverflows > 0)
          SettingsHint('帧缓冲溢出 ${link.frameOverflows} 字节', color: C.red),
        SettingsSwitch(
          s.pkwdwplStrictChecksum,
          value: link.config.strictChecksum,
          color: C.cyan,
          onChanged: (v) async {
            link.config.strictChecksum = v;
            await link.persistConfig();
            if (mounted) setState(() {});
          },
        ),
        SettingsHint(s.pkwdwplStrictChecksumTip),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: link.config.autoReconnect,
          color: C.green,
          onChanged: (v) async {
            link.config.autoReconnect = v;
            await link.persistConfig();
            if (mounted) setState(() {});
          },
        ),
        if (link.logs.isEmpty)
          SettingsHint(s.pkwdwplLogEmpty)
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
