import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_relay_controller.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/igate_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/repositories/rf_relay_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../../data/platform/platform_caps.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/link_test_card.dart';
import '../../widgets/settings_widgets.dart';
import 'audio_page.dart';
import 'box_device_page.dart';
import 'device_overview_view_model.dart';
import 'ext_gps_device_page.dart';
import 'garmin_page.dart';
import 'hr_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import 'pkwdwpl_device_page.dart';
import 'rf_status_text.dart';
import 'tnc_device_page.dart';
import 'tnc_page.dart';

class DeviceOverviewPage extends StatelessWidget {
  final String? initialSection;
  final DeviceOverviewViewModel? viewModel;

  const DeviceOverviewPage({super.key, this.initialSection, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<DeviceOverviewViewModel>.value(
        value: vm,
        child: _DeviceOverviewView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<DeviceOverviewViewModel>(
      create: (ctx) => DeviceOverviewViewModel(
        rfRelay: ctx.read<RfRelayRepository>(),
        igate: ctx.read<IgateRepository>(),
        linkSource: ctx.read<LinkSourceRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
        aprsIs: ctx.read<AprsIsRepository>(),
        acn: ctx.read<AcnRepository>(),
        k10Tx: ctx.read<K10TxRepository>(),
        log: ctx.read<LogRepository>(),
        stats: ctx.read<StationStatsRepository>(),
      ),
      child: _DeviceOverviewView(initialSection: initialSection),
    );
  }
}

class _DeviceOverviewView extends StatefulWidget {
  final String? initialSection;
  const _DeviceOverviewView({this.initialSection});

  @override
  State<_DeviceOverviewView> createState() => _DeviceOverviewViewState();
}

class _DeviceOverviewViewState extends State<_DeviceOverviewView> {
  bool _testOpen = false;
  bool _logOpen = false;
  bool _relayOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.initialSection == S.of(context).rfRelayTitle) _relayOpen = true;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DeviceOverviewViewModel>();
    return SettingsStateBuilder(
      state: vm,
      builder: (context) {
        final s = S.of(context);
        return SettingsPageShell(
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
              extra: s.dataSourceSwitchHint,
            ),
            const SizedBox(height: 16),
            _igateCard(context, s, vm),
            const SizedBox(height: 16),
            _rfCard(context, s, vm),
            const SizedBox(height: 16),
            _linksCard(context, s, vm.state),
            const SizedBox(height: 16),
            _entriesCard(context, s, vm.state),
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
                  source: vm.state.audioOn && !vm.state.tncOn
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
              children: [_logBody(context, s, vm.state)],
            ),
            const SizedBox(height: 24),
          ]),
        );
      },
    );
  }

  String _igateIdleText(S s, DeviceOverviewState st) {
    switch (st.igateIdleReason) {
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

  Widget _igateCard(BuildContext context, S s, DeviceOverviewViewModel vm) {
    final st = vm.state;
    return SettingsSectionCard(
      title: s.igateTitle,
      subtitle: s.igateSubtitle,
      icon: Icons.hub_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          s.igateEnable,
          value: st.igateEnabled,
          color: C.purple,
          onChanged: vm.setIgateEnabled,
        ),
        if (_igateIdleText(s, st).isNotEmpty)
          SettingsHint(_igateIdleText(s, st), color: C.orange),
        if (st.igateEnabled && st.igateLastRfReject.isNotEmpty)
          SettingsHint('RF → IS: ${st.igateLastRfReject}', color: C.orange),
        if (st.igateTwoWay && st.igateLastReject.isNotEmpty)
          SettingsHint('IS → RF: ${st.igateLastReject}', color: C.orange),
        if (st.igateEnabled) ...[
          SettingsSwitch(
            s.igateTwoWay,
            value: st.igateTwoWay,
            color: C.orange,
            onChanged: vm.setIgateTwoWay,
          ),
          SettingsHint(s.igateTwoWayHint, color: C.orange),
          SettingsSwitch(
            s.igateAllowOwn,
            value: st.igateAllowOwn,
            color: C.purple,
            onChanged: vm.setIgateAllowOwn,
          ),
          SettingsHint(s.igateAllowOwnHint),
          if (st.igateActive && st.igateRfSeen == 0)
            SettingsHint(s.igateNoRfTraffic, color: C.orange),
          SettingsRow2(
            s.igateStatRfSeen,
            '${st.igateRfSeen}',
            valueColor: st.igateRfSeen > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatToIs, '${st.igateGated}',
              valueColor: st.igateGated > 0 ? C.green : C.grey),
          SettingsRow2(
            s.igateStatToRf,
            '${st.igateToRf}',
            valueColor: st.igateToRf > 0 ? C.green : C.grey,
          ),
          SettingsRow2(s.igateStatDup, '${st.igateDupDropped}'),
          SettingsRow2(s.igateStatBlocked, '${st.igateBlocked}'),
          SettingsRow2(
            s.igateStatOwn,
            '${st.igateOwnDropped}',
            valueColor: st.igateOwnDropped > 0 ? C.orange : C.grey,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(children: [
              TextButton.icon(
                onPressed: vm.resetIgateStats,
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

  Widget _linksCard(BuildContext context, S s, DeviceOverviewState st) {
    final rows = <Widget>[];
    for (final src in [
      DeviceSources.aprsIs,
      DeviceSources.acn,
      DeviceSources.tnc,
      DeviceSources.k10,
      DeviceSources.audio,
      DeviceSources.pkwdwpl,
      DeviceSources.nmeaGps,
    ]) {
      if (src == DeviceSources.k10) {
        if (!st.k10On && !st.k10Connected) continue;
      } else if (!st.enabledSources.contains(src)) {
        continue;
      }
      final up = st.upSources.contains(src);
      final isTx = st.txSources.contains(src);
      final isIcom = src == DeviceSources.audio &&
          st.audioConfigSource == AudioSource.icomLan;
      final radioModel = st.icomLanModelId;
      final name = switch (src) {
        DeviceSources.aprsIs => s.dataSourceAprsIs,
        DeviceSources.acn => s.acnCardTitle,
        DeviceSources.tnc => s.dataSourceTnc,
        DeviceSources.k10 => s.k10DeviceTitle,
        DeviceSources.audio =>
          isIcom ? 'WLAN 电台（$radioModel）' : s.dataSourceAudio,
        DeviceSources.pkwdwpl => s.dataSourcePkwdwpl,
        _ => s.dataSourceNmeaGps,
      };
      final detail = switch (src) {
        DeviceSources.aprsIs => '${st.aprsServer}:${st.aprsPort}',
        DeviceSources.acn => '${st.acnServer}:${st.acnPort}',
        DeviceSources.tnc => st.tncDeviceLabel ?? s.tncNotBound,
        DeviceSources.k10 => st.k10DeviceLabel ?? s.tncNotBound,
        DeviceSources.pkwdwpl =>
          st.pkwdwplDeviceLabel ?? s.tncNotBound,
        DeviceSources.nmeaGps =>
          st.nmeaGpsDeviceLabel ?? s.tncNotBound,
        _ => isIcom
            ? (st.icomLanHost.isNotEmpty
                ? '${st.icomLanModelName} · ${st.icomLanHost}:${st.icomLanControlPort}'
                : 'WLAN 电台（$radioModel）')
            : '${st.audioSampleRate} Hz · ${st.audioBackendName}',
      };
      final stats = switch (src) {
        DeviceSources.aprsIs => s.notifRx('${st.aprsPacketsRx}'),
        DeviceSources.acn => s.notifRx('${st.acnRx}'),
        DeviceSources.tnc => s.tncStats(
            '${st.tncRxFrames}', '${st.tncTxFrames}'),
        DeviceSources.k10 => '${s.k10Frames} ${st.k10RxFrames}',
        DeviceSources.pkwdwpl => s.pkwdwplStats('${st.pkwdwplRxFrames}'),
        DeviceSources.nmeaGps => s.extGpsStats('${st.nmeaGpsFixes}'),
        _ => s.tncStats(
            '${st.audioRxFrames}', '${st.audioTxFrames}'),
      };
      final badge = (src == DeviceSources.pkwdwpl ||
              src == DeviceSources.nmeaGps ||
              (src == DeviceSources.k10 &&
                  !st.k10GlobalTxReady &&
                  !st.k10ForwardArmed))
          ? ' · ${s.pkwdwplRxOnly}'
          : (isTx ? ' · ${s.dataSourceTxBadge}' : '');
      rows.add(SettingsRow2(
        '$name$badge',
        '$detail  ${up ? '· $stats' : ''}',
        valueColor: up ? C.green : C.slate,
      ));
    }
    if (st.usingRf) {
      rows.add(SettingsRow2(
        s.kissRfBeacon,
        st.rfBeaconEnabled ? s.tncSwitchOn : s.tncSwitchOff,
        valueColor: st.rfBeaconEnabled ? C.green : C.grey,
      ));
    }
    return SettingsSectionCard(
      title: s.deviceCurrentLink,
      icon: Icons.sensors_rounded,
      color: C.green,
      children: rows,
    );
  }

  Widget _rfCard(BuildContext context, S s, DeviceOverviewViewModel vm) {
    final st = vm.state;
    return SettingsFold(
      title: s.rfRelayTitle,
      icon: Icons.cell_tower_rounded,
      color: C.cyan,
      open: _relayOpen,
      onToggle: () => setState(() => _relayOpen = !_relayOpen),
      children: [
        SettingsHint(s.rfRelayHint),
        if (!st.rfRelayReady) SettingsHint(s.igateRfDown, color: C.orange),
        if (st.rfRelaySource == DeviceSources.k10) SettingsHint(s.rfK10Hint),
        SettingsChoice<String>(
          s.txChannel,
          value: st.rfRelaySource,
          options: const [
            DeviceSources.tnc,
            DeviceSources.audio,
            DeviceSources.k10
          ],
          labelOf: (source) => switch (source) {
            DeviceSources.tnc => s.dataSourceTnc,
            DeviceSources.audio => s.dataSourceAudio,
            _ => s.k10DeviceTitle,
          },
          onChanged: vm.setRfRelaySource,
        ),
        SettingsSwitch(s.k10RfDigi, value: st.rfDigipeater,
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
          vm.setRfOptions(digi: enabled);
        }),
        if (st.rfDigipeater) ...[
          SettingsChoice<int>(s.k10RfWideLimit,
            value: st.rfWideLimit,
            options: const [1, 2, 3, 4, 5, 6, 7],
            labelOf: (limit) => limit == 1 ? 'WIDE1-1' : 'WIDE1–WIDE$limit',
            onChanged: (limit) => vm.setRfOptions(wideLimit: limit)),
          SettingsHint(s.k10RfWideHint),
        ],
        SettingsHint(s.igateTwoWayHint),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: TextFormField(
            key: ValueKey(st.rfRelaySource),
            initialValue: st.rfForwardCalls.join(', '),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: s.k10RfAllowlist,
              hintText: s.rfForwardCallsHint,
            ),
            onFieldSubmitted: (value) => vm.setRfOptions(calls: value
                .toUpperCase()
                .split(',')
                .map((call) => call.trim())
                .where(RfRelay.validCall)
                .toSet()),
          ),
        ),
        if (st.rfForwardCalls.isNotEmpty)
          SettingsHint(st.rfForwardCalls.join(', ')),
        SettingsSwitch(s.kissAutoAck, value: st.rfAutoAck,
            onChanged: (enabled) => vm.setRfOptions(ack: enabled)),
        SettingsSwitch(s.k10RfBeaconFeedback, value: st.rfFeedbackEnabled,
            onChanged: (enabled) => vm.setRfOptions(feedback: enabled)),
        if (st.rfFeedback != RfStatus.idle)
          SettingsHint(rfStatusText(s, st.rfFeedback, st.rfFeedbackPeer)),
        if (st.rfMessageFeedback != RfStatus.idle)
          SettingsHint(
              rfStatusText(s, st.rfMessageFeedback, st.rfAckPeer)),
        if (st.rfRelayStatus != RfStatus.idle)
          SettingsHint(rfStatusText(s, st.rfRelayStatus)),
        if (st.rfRelaySource == DeviceSources.k10)
          SettingsHint('AX.25: ${st.k10RxNativeFrames} · TNC2: ${st.k10RxTextFrames} · 128B drop: ${st.k10RxTruncatedFrames} · ACK queue: ${st.pendingK10AckCount} / TX queue: ${st.pendingK10TxCount}'),
        if (st.rfRelayLastDecision.isNotEmpty)
          SettingsHint('RF: ${st.rfRelayLastDecision}'),
        if (st.rfRelayCounts.isNotEmpty)
          SettingsHint(st.rfRelayCounts.entries
              .map((e) => '${e.key}=${e.value}').join(' · ')),
      ],
    );
  }

  Widget _entriesCard(BuildContext context, S s, DeviceOverviewState st) {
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
          page: const TncDevicePage(),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.radio_rounded,
          color: C.orange,
          title: s.k10DeviceTitle,
          desc: st.k10Connected
              ? '${s.connected} · ${s.k10Frames} ${st.k10RxFrames}'
              : (st.k10On ? s.k10WaitingDesc : s.k10DeviceDesc),
          page: const K10DevicePage(),
          disabled: !k10PlatformSupported,
          disabledReason: s.k10Unsupported,
        ),
        _entry(
          context,
          icon: Icons.wifi_tethering_rounded,
          color: C.cyan,
          title: s.icomLanTitle,
          desc: st.audioConfigSource == AudioSource.icomLan
              ? icomPhaseLabel(
                  s,
                  st.audioIcomLanPhaseLabel ??
                      (st.audioConnected ? s.connected : s.disconnected))
              : s.icomTitleSubtitle,
          page: const Ic705DevicePage(),
        ),
        _entry(
          context,
          icon: Icons.graphic_eq_rounded,
          color: C.cyan,
          title: s.audioSettings,
          desc: s.audioSettingsSubtitle,
          page: const AudioSettingsPage(),
        ),
        _entry(
          context,
          icon: Icons.route_rounded,
          color: C.green,
          title: s.pkwdwplDeviceTitle,
          desc: s.pkwdwplDeviceDesc,
          page: const PkwdwplDevicePage(),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.gps_fixed_rounded,
          color: C.blue,
          title: s.extGpsDeviceTitle,
          desc: s.extGpsDeviceDesc,
          page: const ExtGpsDevicePage(),
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
        ),
        _entry(
          context,
          icon: Icons.developer_board_rounded,
          color: C.indigo,
          title: s.boxDeviceTitle,
          desc: st.boxEnabled
              ? '${st.boxConnected ? s.connected : s.disconnected}'
                  '${st.boxConnected ? ' · ${st.boxDeviceName ?? ''}' : ''}'
              : s.boxDeviceDesc,
          page: const BoxDevicePage(),
        ),
        _entry(
          context,
          icon: Icons.favorite_rounded,
          color: C.red,
          title: s.hrCardTitle,
          desc: s.hrCardSubtitle,
          page: const HrDevicePage(),
          disabled: !bleHrPlatformSupported,
          disabledReason: s.hrNotSupported,
        ),
        _entry(
          context,
          icon: Icons.watch_rounded,
          color: C.green,
          title: s.garminCardTitle,
          desc: s.garminCardSubtitle,
          page: const GarminTrackPage(),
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

  Widget _logBody(BuildContext context, S s, DeviceOverviewState st) {
    final sections = <(String, List<String>)>[];
    if (st.aprsIsOn) {
      sections.add((
        s.dataSourceAprsIs,
        st.appLogs,
      ));
    }
    if (st.tncOn) sections.add((s.dataSourceTnc, st.tncLogs));
    if (st.audioOn) sections.add((s.dataSourceAudio, st.audioLogs));
    if (st.pkwdwplOn) {
      sections.add((s.dataSourcePkwdwpl, st.pkwdwplLogs));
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
