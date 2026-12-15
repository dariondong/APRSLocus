import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../model/device/audio_config.dart';
import 'audio_page.dart';
import 'box_device_page.dart';
import 'ext_gps_device_page.dart';
import 'garmin_page.dart';
import 'hr_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import '../../widgets/link_test_card.dart';
import 'pkwdwpl_device_page.dart';
import '../../../data/platform/platform_caps.dart';

import '../../widgets/settings_widgets.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import 'tnc_device_page.dart';
import 'tnc_page.dart';
import '../../widgets/common_widgets.dart';
import '../../../domain/radio/rf_relay_controller.dart';

class DeviceOverviewPage extends StatefulWidget {
  final AppState state;
  final String? initialSection;
  const DeviceOverviewPage({super.key, required this.state, this.initialSection});

  @override
  State<DeviceOverviewPage> createState() => _DeviceOverviewPageState();
}

class _DeviceOverviewPageState extends State<DeviceOverviewPage> {
  bool _testOpen = false;
  bool _logOpen = false;
  bool _relayOpen = false;

  AppState get state => widget.state;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialSection == S.of(context).rfRelayTitle) _relayOpen = true;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsStateBuilder(
      state: state,
      builder: (context) => SettingsPageShell(
        guideId: 'device',
        title: s.deviceOverviewTitle,
        icon: Icons.devices_other_rounded,
        color: C.indigo,
        initialSection: widget.initialSection,
        sections: [
          s.igateTitle,
          s.rfRelayTitle,
          s.deviceCurrentLink,
          s.deviceEntries,
          s.diagTitle,
          s.deviceLogTitle,
        ],
        body: Column(children: [
          DataSourceCard(
            state: state,
            extra: s.dataSourceSwitchHint,
          ),
          const SizedBox(height: 16),
          _igateCard(context, s),
          const SizedBox(height: 16),
          _rfCard(s),
          const SizedBox(height: 16),
          _linksCard(context, s),
          const SizedBox(height: 16),
          _entriesCard(context, s),
          const SizedBox(height: 16),
          SettingsFold(
            title: s.diagTitle,
            subtitle: s.diagSubtitle,
            icon: Icons.health_and_safety_rounded,
            color: C.cyan,
            open: _testOpen,
            onToggle: () => setState(() => _testOpen = !_testOpen),
            children: [
              LinkTestCard(
                state: state,
                source: state.audioOn && !state.tncOn
                    ? LinkTestSource.audio
                    : LinkTestSource.tnc,
                showHeader: false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SettingsFold(
            title: s.deviceLogTitle,
            subtitle: s.deviceLogDesc,
            icon: Icons.receipt_long_rounded,
            color: C.slate,
            open: _logOpen,
            onToggle: () => setState(() => _logOpen = !_logOpen),
            children: [_logBody(context, s)],
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  String _igateIdleText(S s) {
    switch (state.igateIdleReason) {
      case 'no-rf-source':
        return s.igateNeedRf;
      case 'rf-down':
        return s.igateRfDown;
      case 'is-down':
        return s.igateIsDown;
      case 'is-unverified':
        return 'APRS-IS: unverified';
      case 'consent-required':
        return 'iGate: consent required';
      case 'all-rejected':
        return s.igateAllRejected;
      default:
        return '';
    }
  }

  Widget _igateCard(BuildContext context, S s) {
    return SettingsSectionCard(
      title: s.igateTitle,
      subtitle: s.igateSubtitle,
      icon: Icons.hub_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          s.igateEnable,
          value: state.igateEnabled,
          color: C.purple,
          onChanged: state.setIgateEnabled,
        ),
        if (_igateIdleText(s).isNotEmpty)
          SettingsHint(_igateIdleText(s), color: C.orange),
        if (state.igateEnabled && state.igateLastRfReject.isNotEmpty)
          SettingsHint('RF → IS: ${state.igateLastRfReject}', color: C.orange),
        if (state.igateTwoWay && state.igateLastReject.isNotEmpty)
          SettingsHint('IS → RF: ${state.igateLastReject}', color: C.orange),
        if (state.igateEnabled) ...[
          SettingsSwitch(
            s.igateTwoWay,
            value: state.igateTwoWay,
            color: C.orange,
            onChanged: state.setIgateTwoWay,
          ),
          SettingsHint(s.igateTwoWayHint, color: C.orange),
          SettingsSwitch(
            s.igateAllowOwn,
            value: state.igateAllowOwn,
            color: C.purple,
            onChanged: state.setIgateAllowOwn,
          ),
          SettingsHint(s.igateAllowOwnHint),
          if (state.igateActive && state.igateRfSeen == 0)
            SettingsHint(s.igateNoRfTraffic, color: C.orange),
          SettingsRow2(
            s.igateStatRfSeen,
            '${state.igateRfSeen}',
            valueColor: state.igateRfSeen > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatToIs, '${state.igateGated}',
              valueColor: state.igateGated > 0 ? C.green : C.grey),
          SettingsRow2(
            s.igateStatToRf,
            '${state.igateToRf}',
            valueColor: state.igateToRf > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatDup, '${state.igateDupDropped}'),
          SettingsRow2(s.igateStatBlocked, '${state.igateBlocked}'),
          SettingsRow2(
            s.igateStatOwn,
            '${state.igateOwnDropped}',
            valueColor: state.igateOwnDropped > 0 ? C.orange : C.grey,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(children: [
              TextButton.icon(
                onPressed: state.resetIgateStats,
                icon: const Icon(Icons.restart_alt_rounded, size: 15),
                label: Text(s.igateResetStats, style: ts(12)),
                style: TextButton.styleFrom(foregroundColor: C.grey),
              ),
            ]),
          ),
        ],
      ],
    );
  }

  Widget _linksCard(BuildContext context, S s) {
    final rows = <Widget>[];
    for (final src in [
      AppState.srcAprsIs,
      AppState.srcAcn,
      AppState.srcTnc,
      AppState.srcK10,
      AppState.srcAudio,
      AppState.srcPkwdwpl,
      AppState.srcNmeaGps,
    ]) {
      if (src == AppState.srcK10) {
        if (!state.k10On && !state.k10.connected) continue;
      } else if (!state.enabledSources.contains(src)) {
        continue;
      }
      final up = state.isUp(src);
      final isTx = state.posTxHas(src) || state.dataSourceMsg == src;
      final isIcom = src == AppState.srcAudio &&
          state.audio.config.source == AudioSource.icomLan;
      final radioModel = state.audio.config.icomLan.model;
      final name = switch (src) {
        AppState.srcAprsIs => s.dataSourceAprsIs,
        AppState.srcAcn => s.acnCardTitle,
        AppState.srcTnc => s.dataSourceTnc,
        AppState.srcK10 => s.k10DeviceTitle,
        AppState.srcAudio =>
          isIcom ? 'WLAN 电台（${radioModel.id}）' : s.dataSourceAudio,
        AppState.srcPkwdwpl => s.dataSourcePkwdwpl,
        _ => s.dataSourceNmeaGps,
      };
      final detail = switch (src) {
        AppState.srcAprsIs => '${state.aprs.server}:${state.aprs.port}',
        AppState.srcAcn => '${state.acnServer}:${state.acnPort}',
        AppState.srcTnc => state.tnc.device?.label ?? s.tncNotBound,
        AppState.srcK10 => state.k10.device?.label ?? s.tncNotBound,
        AppState.srcPkwdwpl =>
          state.pkwdwpl.device?.label ?? s.tncNotBound,
        AppState.srcNmeaGps =>
          state.nmeaGps.device?.label ?? s.tncNotBound,
        _ => isIcom
            ? (state.audio.config.icomLan.host.isNotEmpty
                ? '${radioModel.displayName} · ${state.audio.config.icomLan.host}:${state.audio.config.icomLan.controlPort}'
                : 'WLAN 电台（${radioModel.id}）')
            : '${state.audio.config.afsk.sampleRate} Hz · ${state.audio.backendName}',
      };
      final stats = switch (src) {
        AppState.srcAprsIs => s.notifRx('${state.packetsRx}'),
        AppState.srcAcn => s.notifRx('${state.acnRx}'),
        AppState.srcTnc => s.tncStats(
            '${state.tnc.rxFrames}', '${state.tnc.txFrames}'),
        AppState.srcK10 => '${s.k10Frames} ${state.k10.rxFrames}',
        AppState.srcPkwdwpl => s.pkwdwplStats('${state.pkwdwpl.rxFrames}'),
        AppState.srcNmeaGps => s.extGpsStats('${state.nmeaGps.fixes}'),
        _ => s.tncStats(
            '${state.audio.rxFrames}', '${state.audio.txFrames}'),
      };
      final badge = (src == AppState.srcPkwdwpl ||
              src == AppState.srcNmeaGps ||
              (src == AppState.srcK10 && !state.k10GlobalTxReady && !state.k10ForwardArmed))
          ? ' · ${s.pkwdwplRxOnly}'
          : (isTx ? ' · ${s.dataSourceTxBadge}' : '');
      rows.add(SettingsRow2(
        '$name$badge',
        '$detail  ${up ? '· $stats' : ''}',
        valueColor: up ? C.green : C.slate,
      ));
    }
    if (state.usingRf) {
      rows.add(SettingsRow2(
        s.kissRfBeacon,
        state.rfBeaconEnabled ? s.tncSwitchOn : s.tncSwitchOff,
        valueColor: state.rfBeaconEnabled ? C.green : C.grey,
      ));
    }
    return SettingsSectionCard(
      title: s.deviceCurrentLink,
      icon: Icons.sensors_rounded,
      color: C.green,
      children: rows,
    );
  }

  Widget _rfCard(S s) => SettingsFold(
    title: s.rfRelayTitle,
    icon: Icons.cell_tower_rounded,
    color: C.cyan,
    open: _relayOpen,
    onToggle: () => setState(() => _relayOpen = !_relayOpen),
    children: [
      SettingsHint(s.rfRelayHint),
      if (!state.rfRelayReady) SettingsHint(s.igateRfDown, color: C.orange),
      if (state.rfRelaySource == AppState.srcK10) SettingsHint(s.rfK10Hint),
      SettingsChoice<String>(
        s.txChannel,
        value: state.rfRelaySource,
        options: const [AppState.srcTnc, AppState.srcAudio, AppState.srcK10],
        labelOf: (source) => switch (source) {
          AppState.srcTnc => s.dataSourceTnc,
          AppState.srcAudio => s.dataSourceAudio,
          _ => s.k10DeviceTitle,
        },
        onChanged: state.setRfRelaySource,
      ),
      SettingsSwitch(s.k10RfDigi, value: state.rfDigipeater,
          onChanged: (enabled) async {
        if (enabled) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(s.rfDigiConfirmTitle),
              content: Text(s.rfDigiConfirmBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(s.confirm),
                ),
              ],
            ),
          );
          if (ok != true || !mounted) return;
        }
        state.setRfOptions(digi: enabled);
      }),
      if (state.rfDigipeater) ...[
        SettingsChoice<int>(s.k10RfWideLimit,
          value: state.rfWideLimit,
          options: const [1, 2, 3, 4, 5, 6, 7],
          labelOf: (limit) => limit == 1 ? 'WIDE1-1' : 'WIDE1–WIDE$limit',
          onChanged: (limit) => state.setRfOptions(wideLimit: limit)),
        SettingsHint(s.k10RfWideHint),
      ],
      SettingsHint(s.igateTwoWayHint),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: TextFormField(
          key: ValueKey(state.rfRelaySource),
          initialValue: state.rfForwardCalls.join(', '),
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: s.k10RfAllowlist,
            hintText: s.rfForwardCallsHint,
          ),
          onFieldSubmitted: (value) => state.setRfOptions(calls: value
              .toUpperCase()
              .split(',')
              .map((call) => call.trim())
              .where(RfRelay.validCall)
              .toSet()),
        ),
      ),
      if (state.rfForwardCalls.isNotEmpty)
        SettingsHint(state.rfForwardCalls.join(', ')),
      SettingsSwitch(s.kissAutoAck, value: state.rfAutoAck,
          onChanged: (enabled) => state.setRfOptions(ack: enabled)),
      SettingsSwitch(s.k10RfBeaconFeedback, value: state.rfFeedbackEnabled,
          onChanged: (enabled) => state.setRfOptions(feedback: enabled)),
      if (state.rfFeedback != RfStatus.idle)
        SettingsHint(state.rfFeedbackText(s)),
      if (state.rfMessageFeedback != RfStatus.idle)
        SettingsHint(state.rfMessageFeedbackText(s)),
      if (state.rfRelayStatus != RfStatus.idle)
        SettingsHint(state.rfRelayStatusText(s)),
      if (state.rfRelaySource == AppState.srcK10)
        SettingsHint('AX.25: ${state.k10.rxNativeFrames} · TNC2: ${state.k10.rxTextFrames} · 128B drop: ${state.k10.rxTruncatedFrames} · ACK queue: ${state.pendingK10AckCount} / TX queue: ${state.pendingK10TxCount}'),
      if (state.rfRelayLastDecision.isNotEmpty)
        SettingsHint('RF: ${state.rfRelayLastDecision}'),
      if (state.rfRelayCounts.isNotEmpty)
        SettingsHint(state.rfRelayCounts.entries
            .map((e) => '${e.key}=${e.value}').join(' · ')),
    ],
  );

  Widget _entriesCard(BuildContext context, S s) {
    return SettingsSectionCard(
      title: s.deviceEntries,
      icon: Icons.tune_rounded,
      color: C.cyan,
      children: [
        _entry(
          context,
          icon: Icons.bluetooth_rounded,
          color: C.indigo,
          title: s.tncDeviceTitle,
          desc: s.tncDeviceDesc,
          page: TncDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.radio_rounded,
          color: C.orange,
          title: s.k10DeviceTitle,
          desc: state.k10.connected
              ? '${s.connected} · ${s.k10Frames} ${state.k10.rxFrames}'
              : (state.k10On ? s.k10WaitingDesc : s.k10DeviceDesc),
          page: K10DevicePage(state: state),
          disabled: !k10PlatformSupported,
          disabledReason: s.k10Unsupported,
        ),
        _entry(
          context,
          icon: Icons.wifi_tethering_rounded,
          color: C.cyan,
          title: s.icomLanTitle,
          desc: state.audio.config.source == AudioSource.icomLan
              ? icomPhaseLabel(
                  s,
                  state.audio.icomLanLink?.phaseLabel ??
                      (state.audio.connected
                          ? s.connected
                          : s.disconnected))
              : s.icomTitleSubtitle,
          page: Ic705DevicePage(state: state),
        ),
        _entry(
          context,
          icon: Icons.graphic_eq_rounded,
          color: C.cyan,
          title: s.audioSettings,
          desc: s.audioSettingsSubtitle,
          page: AudioSettingsPage(state: state),
        ),
        _entry(
          context,
          icon: Icons.route_rounded,
          color: C.green,
          title: s.pkwdwplDeviceTitle,
          desc: s.pkwdwplDeviceDesc,
          page: PkwdwplDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.gps_fixed_rounded,
          color: C.blue,
          title: s.extGpsDeviceTitle,
          desc: s.extGpsDeviceDesc,
          page: ExtGpsDevicePage(state: state),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.developer_board_rounded,
          color: C.indigo,
          title: s.boxDeviceTitle,
          desc: state.box.config.enabled
              ? '${state.box.connected ? s.connected : s.disconnected}'
                  '${state.box.connected ? ' · ${state.box.device?.name ?? ''}' : ''}'
              : s.boxDeviceDesc,
          page: BoxDevicePage(state: state),
        ),
        _entry(
          context,
          icon: Icons.favorite_rounded,
          color: C.red,
          title: s.hrCardTitle,
          desc: s.hrCardSubtitle,
          page: HrDevicePage(state: state),
          disabled: !bleHrPlatformSupported,
          disabledReason: s.hrNotSupported,
        ),
        _entry(
          context,
          icon: Icons.watch_rounded,
          color: C.green,
          title: s.garminCardTitle,
          desc: s.garminCardSubtitle,
          page: GarminTrackPage(state: state),
        ),
      ],
    );
  }

  Widget _entry(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required Widget page,
    bool disabled = false,
    String? disabledReason,
  }) {
    final sub = disabled ? (disabledReason ?? desc) : desc;
    return InkWell(
      onTap: disabled
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => page)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: disabled
                  ? C.greyBg
                  : color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon,
                size: 17, color: disabled ? C.greyLight : color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ts(13,
                        w: FontWeight.w700,
                        c: disabled ? C.greyLight : C.ink)),
                const SizedBox(height: 2),
                Text(sub,
                    style: ts(11, c: disabled ? C.orange : C.grey),
                    maxLines: disabled ? 2 : 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Icon(
              disabled
                  ? Icons.lock_outline
                  : Icons.chevron_right_rounded,
              size: 18,
              color: C.greyLight),
        ]),
      ),
    );
  }

  Widget _logBody(BuildContext context, S s) {
    final sections = <(String, List<String>)>[];
    if (state.aprsIsOn) {
      sections.add((
        s.dataSourceAprsIs,
        state.logs.map((e) => '${e.source} ${e.message}').toList(),
      ));
    }
    if (state.tncOn) sections.add((s.dataSourceTnc, state.tnc.logs));
    if (state.audioOn) sections.add((s.dataSourceAudio, state.audio.logs));
    if (state.pkwdwplOn) {
      sections.add((s.dataSourcePkwdwpl, state.pkwdwpl.logs));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, logs) in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Row(children: [
              Text(name, style: ts(11, c: C.slate, w: FontWeight.w700)),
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
            ]),
          ),
          if (logs.isEmpty)
            SettingsHint(s.tncLogEmpty)
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in logs.take(20))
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
      ],
    );
  }
}
