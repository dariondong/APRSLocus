import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/radio/tnc/tnc_link.dart';

import '../../../data/devices/nmea_gps_link.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../model/device/nmea_gps_config.dart';
import '../../widgets/settings_widgets.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/nmea_fix.dart';

class ExtGpsDevicePage extends StatefulWidget {
  const ExtGpsDevicePage({super.key});

  @override
  State<ExtGpsDevicePage> createState() => _ExtGpsDevicePageState();
}

class _ExtGpsDevicePageState extends State<ExtGpsDevicePage> {
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;

  Timer? _ageTimer;

  late final DeviceControlRepository _control;
  late final DeviceLinksRepository _links;

  NmeaGpsLink get link => _links.nmeaGps;

  @override
  void initState() {
    _control = context.read<DeviceControlRepository>();
    _links = context.read<DeviceLinksRepository>();
    super.initState();
    unawaited(_probe());
    _ageTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !link.connected || link.lastFix == null) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ageTimer?.cancel();
    super.dispose();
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
      _control.adoptDeviceLink(DeviceSources.nmeaGps, false);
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
      final conflict = await _control.guardDeviceConnect(DeviceSources.nmeaGps);
      if (conflict != null) {
        setState(() => _busy = false);
        _toast(s.deviceConflictTitle, color: C.red);
        return;
      }
      final ok = await link.connect();
      _control.adoptDeviceLink(DeviceSources.nmeaGps, ok);
      if (!ok) {
        if (link.status == NmeaGpsStatus.openFailed) {
          _toast(s.tncOpenFailedHint, color: C.red);
        } else if (link.status == NmeaGpsStatus.unsupported) {
          _toast(s.tncSupportedNo, color: C.orange);
        } else {
          _toast('${s.connectFailedCheckConfig} ${link.lastDetail}',
              color: C.red);
        }
      }
    }
    _control.reloadUi();
    if (mounted) setState(() => _busy = false);
  }

  String _statusText(S s) {
    switch (link.status) {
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

  Widget? _liveHint(S s) {
    if (!link.connected) return null;
    if (link.silent) return SettingsHint(s.extGpsSilent, color: C.orange);
    if (link.waitingFix) return SettingsHint(s.extGpsWaitingFix, color: C.blue);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: _control,
      builder: (context, _) => SettingsPageShell(
        title: s.extGpsDeviceTitle,
        subtitle: s.extGpsDeviceDesc,
        icon: Icons.gps_fixed_rounded,
        color: C.blue,
        body: Column(children: [
          _bindCard(s),
          const SizedBox(height: 16),
          if (link.connected) ...[
            _fixCard(s),
            const SizedBox(height: 16),
          ],
          _statCard(s),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _bindCard(S s) {
    final statusValue = link.connected
        ? '${_statusText(s)} · ${s.extGpsStats('${link.fixes}')}'
        : _statusText(s);
    return SettingsSectionCard(
      title: s.extGpsBindTitle,
      subtitle: s.extGpsBindSubtitle,
      icon: Icons.bluetooth_rounded,
      color: C.blue,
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
        SettingsRow2(
          s.dataSourceNmeaGps,
          s.extGpsReadOnly,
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
                  foregroundColor: C.blue,
                  side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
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
                  backgroundColor: link.connected ? C.red : C.blue,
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
                  _control.adoptDeviceLink(DeviceSources.nmeaGps, link.connected);
                  _control.reloadUi();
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
    final owner = selected ? null : _control.deviceBoundBy(d.id);
    final usedByOther = owner != null && owner != DeviceSources.nmeaGps;
    return InkWell(
      onTap: usedByOther
          ? null
          : () async {
              link.bind(d);
              if (mounted) setState(() {});
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? C.blue.withValues(alpha: 0.10) : Colors.transparent,
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Icon(
            d.isBluetooth ? Icons.bluetooth_rounded : Icons.usb_rounded,
            size: 16,
            color: usedByOther ? C.greyLight : (selected ? C.blue : C.grey),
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
          if (selected) Icon(Icons.check_circle_rounded, size: 16, color: C.blue),
        ]),
      ),
    );
  }

  Widget _fixCard(S s) {
    final fix = link.lastFix;
    final hint = _liveHint(s);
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
                _ageText(s),
                valueColor: link.fresh ? C.green : C.orange,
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
                _fixTypeText(s),
                valueColor: link.fixType.isEmpty ? C.grey : C.ink,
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

  String _ageText(S s) {
    final at = link.lastFix?.at;
    if (at == null) return '—';
    final sec = DateTime.now().difference(at).inSeconds;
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

  String _fixTypeText(S s) {
    switch (link.fixType) {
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

  Widget _statCard(S s) {
    return SettingsSectionCard(
      title: s.extGpsStatTitle,
      subtitle: s.extGpsDeviceDesc,
      icon: Icons.insights_rounded,
      color: C.cyan,
      children: [
        SettingsRow2(s.extGpsStats('${link.fixes}'), '${link.rxBytes} B'),
        SettingsRow2(
          s.extGpsStatNoFix,
          '${link.noFixYet}',
          valueColor: link.noFixYet > 0 ? C.slate : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatMismatch,
          '${link.checksumMismatches}',
          valueColor: link.checksumMismatches > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatRejected,
          '${link.rejected}',
          valueColor: link.rejected > 0 ? C.orange : C.grey,
        ),
        SettingsRow2(
          s.extGpsStatIgnored,
          '${link.ignored}',
          valueColor: C.slate,
        ),
        SettingsSwitch(
          s.extGpsStrictChecksum,
          value: link.config.strictChecksum,
          color: C.cyan,
          onChanged: (v) async {
            link.config.strictChecksum = v;
            await link.persistConfig();
            if (mounted) setState(() {});
          },
        ),
        SettingsHint(s.extGpsStrictChecksumTip),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: link.config.autoReconnect,
          color: C.blue,
          onChanged: (v) async {
            link.config.autoReconnect = v;
            await link.persistConfig();
            if (mounted) setState(() {});
          },
        ),
        if (link.logs.isEmpty)
          SettingsHint(s.extGpsLogEmpty)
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
