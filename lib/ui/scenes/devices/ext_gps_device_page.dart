import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../model/device/nmea_gps_config.dart';
import '../../../model/nmea_fix.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'ext_gps_device_view_model.dart';

class ExtGpsDevicePage extends StatelessWidget {
  const ExtGpsDevicePage({super.key, this.viewModel});

  final ExtGpsDeviceViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<ExtGpsDeviceViewModel>.value(
        value: vm,
        child: const _ExtGpsDeviceView(),
      );
    }
    return ChangeNotifierProvider<ExtGpsDeviceViewModel>(
      create: (ctx) => ExtGpsDeviceViewModel(
        control: ctx.read<DeviceControlRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
      ),
      child: const _ExtGpsDeviceView(),
    );
  }
}

class _ExtGpsDeviceView extends StatefulWidget {
  const _ExtGpsDeviceView();

  @override
  State<_ExtGpsDeviceView> createState() => _ExtGpsDeviceViewState();
}

class _ExtGpsDeviceViewState extends State<_ExtGpsDeviceView> {
  Timer? _ageTimer;
  late final ExtGpsDeviceViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<ExtGpsDeviceViewModel>();
    _ageTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final st = _vm.state;
      if (!mounted || !st.connected || st.lastFix == null) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ageTimer?.cancel();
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
    if (res == ExtGpsScanResult.permissionDenied) {
      _toast(s.tncNeedPermission, color: C.red);
    }
  }

  Future<void> _toggleLink() async {
    final s = S.of(context);
    final res = await _vm.toggleLink();
    if (!mounted) return;
    switch (res.outcome) {
      case ExtGpsToggleOutcome.notBound:
        _toast(s.linkNotBound, color: C.orange);
      case ExtGpsToggleOutcome.permissionDenied:
        _toast(s.tncNeedPermission, color: C.red);
      case ExtGpsToggleOutcome.conflict:
        _toast(s.deviceConflictTitle, color: C.red);
      case ExtGpsToggleOutcome.openFailed:
        _toast(s.tncOpenFailedHint, color: C.red);
      case ExtGpsToggleOutcome.unsupported:
        _toast(s.tncSupportedNo, color: C.orange);
      case ExtGpsToggleOutcome.failed:
        _toast('${s.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case ExtGpsToggleOutcome.disconnected:
      case ExtGpsToggleOutcome.connected:
      case ExtGpsToggleOutcome.ignored:
        break;
    }
  }

  String _statusText(S s, ExtGpsDeviceState st) {
    switch (st.status) {
      case NmeaGpsStatus.connected:
        return s.connected;
      case NmeaGpsStatus.connecting:
        return s.connecting;
      case NmeaGpsStatus.silent:
        return s.connected;
      case NmeaGpsStatus.noDevice:
        return s.linkNotBound;
      case NmeaGpsStatus.unsupported:
        return s.tncSupportedNo;
      case NmeaGpsStatus.openFailed:
        return s.tncOpenFailedHint;
      case NmeaGpsStatus.closed:
        return s.disconnected;
      case NmeaGpsStatus.error:
        return s.connectFailedCheckConfig;
      default:
        return s.disconnected;
    }
  }

  Widget? _liveHint(S s, ExtGpsDeviceState st) {
    if (!st.connected) return null;
    if (st.silent) return SettingsHint(s.extGpsSilent, color: C.orange);
    if (st.waitingFix) return SettingsHint(s.extGpsWaitingFix, color: C.blue);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<ExtGpsDeviceViewModel>().state;
    return SettingsPageShell(
      title: s.extGpsDeviceTitle,
      subtitle: s.extGpsDeviceDesc,
      icon: Icons.gps_fixed_rounded,
      color: C.blue,
      body: Column(children: [
        _bindCard(s, st),
        const SizedBox(height: 16),
        if (st.connected) ...[
          _fixCard(s, st),
          const SizedBox(height: 16),
        ],
        _statCard(s, st),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _bindCard(S s, ExtGpsDeviceState st) {
    final device = st.device;
    final statusValue = st.connected
        ? '${_statusText(s, st)} · ${s.extGpsStats('${st.fixes}')}'
        : _statusText(s, st);
    return SettingsSectionCard(
      title: s.extGpsBindTitle,
      subtitle: s.extGpsBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.linkBoundDevice,
          device?.isBle == true
              ? '[BLE] ${device!.label}'
              : device?.label ?? s.linkNotBound,
          valueColor: device == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          s.connection,
          statusValue,
          valueColor:
              st.connected ? C.green : (st.connecting ? C.blue : C.slate),
        ),
        SettingsRow2(
          s.dataSourceNmeaGps,
          s.extGpsReadOnly,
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
                  foregroundColor: C.blue,
                  side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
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
                  backgroundColor: st.connected ? C.red : C.blue,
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

  Widget _deviceTile(S s, ExtGpsDeviceState st, TncDevice d) {
    final selected = st.device?.id == d.id;
    final owner = selected ? null : st.boundOwnerOf(d.id);
    final usedByOther = owner != null && owner != DeviceSources.nmeaGps;
    return InkWell(
      onTap: usedByOther ? null : () => _vm.bindDevice(d),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? C.blue.withValues(alpha: 0.10) : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Icon(
            (d.isBluetooth || d.isBle)
                ? Icons.bluetooth_rounded
                : Icons.usb_rounded,
            size: 16,
            color: usedByOther ? C.greyLight : (selected ? C.blue : C.grey),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.isBle ? '[BLE] ${d.label}' : d.label,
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
          if (selected) Icon(Icons.check_circle_rounded, size: 16, color: C.blue),
        ]),
      ),
    );
  }

  Widget _fixCard(S s, ExtGpsDeviceState st) {
    final fix = st.lastFix;
    final hint = _liveHint(s, st);
    return SettingsSectionCard(
      title: s.extGpsFixTitle,
      subtitle: s.extGpsFixSubtitle,
      icon: Icons.my_location_rounded,
      color: C.green,
      children: fix == null
          ? [hint ?? SettingsHint(s.extGpsWaitingFix, color: C.blue)]
          : [
              SettingsRow2(
                s.extGpsFixAge,
                _ageText(s, fix),
                valueColor: st.fresh ? C.green : C.orange,
              ),
              SettingsRow2(s.latitude, fix.lat.toStringAsFixed(6)),
              SettingsRow2(s.longitude, fix.lng.toStringAsFixed(6)),
              SettingsRow2(
                s.altitude,
                fix.altM == null ? '—' : '${fix.altM!.toStringAsFixed(1)} m',
                valueColor: fix.altM == null ? C.grey : C.ink,
              ),
              SettingsRow2(
                s.speed,
                fix.speedKmh == null
                    ? '—'
                    : '${fix.speedKmh!.toStringAsFixed(1)} km/h',
                valueColor: fix.speedKmh == null ? C.grey : C.ink,
              ),
              SettingsRow2(
                s.course,
                fix.courseDeg == null
                    ? '—'
                    : '${fix.courseDeg!.toStringAsFixed(0)}°',
                valueColor: fix.courseDeg == null ? C.grey : C.ink,
              ),
              SettingsRow2(
                s.extGpsSatellites,
                fix.satellites == null ? '—' : '${fix.satellites}',
                valueColor: (fix.satellites ?? 0) > 0 ? C.green : C.grey,
              ),
              SettingsRow2(
                s.extGpsAccuracy,
                _accuracyText(fix),
                valueColor: fix.accuracyM == null ? C.grey : C.ink,
              ),
              SettingsRow2(
                s.extGpsFixType,
                _fixTypeText(s, st),
                valueColor: st.fixType.isEmpty ? C.grey : C.ink,
              ),
              SettingsRow2(
                s.extGpsFixUtc,
                _utcText(fix),
                valueColor: fix.utc == null ? C.grey : C.ink,
              ),
              SettingsRow2(s.extGpsFixSource, fix.source),
              _rawSentence(s, fix.raw),
            ],
    );
  }

  String _ageText(S s, NmeaFix fix) {
    final sec = DateTime.now().difference(fix.at).inSeconds;
    if (sec < 60) return s.secondsAgo(sec < 0 ? 0 : sec);
    final min = sec ~/ 60;
    if (min < 60) return s.minutesAgo(min);
    return s.hoursAgo(min ~/ 60);
  }

  String _accuracyText(NmeaFix fix) {
    final parts = <String>[];
    if (fix.accuracyM != null) {
      parts.add('±${fix.accuracyM!.toStringAsFixed(0)} m');
    }
    if (fix.hdop != null) parts.add('HDOP ${fix.hdop!.toStringAsFixed(1)}');
    return parts.isEmpty ? '—' : parts.join(' · ');
  }

  String _fixTypeText(S s, ExtGpsDeviceState st) {
    switch (st.fixType) {
      case '3':
        return s.extGpsFixType3d;
      case '2':
        return s.extGpsFixType2d;
      case '1':
        return s.extGpsFixTypeNoFix;
      default:
        return s.extGpsFixTypeNone;
    }
  }

  String _utcText(NmeaFix fix) {
    final t = fix.utc;
    if (t == null) return '—';
    return '${t.toIso8601String().substring(0, 19).replaceFirst('T', ' ')} UTC';
  }

  Widget _rawSentence(S s, String raw) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.extGpsFixRaw, style: ts(11, c: C.slate)),
          const SizedBox(height: 4),
          Text(
            raw,
            style: ts(10, c: C.slate, h: 1.35)
                .copyWith(fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(S s, ExtGpsDeviceState st) {
    return SettingsSectionCard(
      title: s.extGpsStatTitle,
      subtitle: s.extGpsDeviceDesc,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(s.extGpsStats('${st.fixes}'), '${st.rxBytes} B'),
        SettingsRow2(
          s.extGpsStatNoFix,
          '${st.noFixYet}',
          valueColor: st.noFixYet > 0 ? C.slate : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatMismatch,
          '${st.checksumMismatches}',
          valueColor: st.checksumMismatches > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatRejected,
          '${st.rejected}',
          valueColor: st.rejected > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatIgnored,
          '${st.ignored}',
          valueColor: C.slate,
        ),
        SettingsSwitch(
          s.extGpsStrictChecksum,
          value: st.strictChecksum,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setStrictChecksum(v)),
        ),
        SettingsHint(s.extGpsStrictChecksumTip),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: st.autoReconnect,
          color: C.blue,
          onChanged: (v) => unawaited(_vm.setAutoReconnect(v)),
        ),
        if (st.logs.isEmpty)
          SettingsHint(s.extGpsLogEmpty)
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
