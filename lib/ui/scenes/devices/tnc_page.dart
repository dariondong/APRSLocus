import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/platform_caps.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/ic705_device_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/rig_repository.dart';
import '../../../model/ssid_remote.dart';
import '../../../model/station.dart';
import '../../theme/theme.dart';
import '../../widgets/aprs_is_cards.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../map/station_detail.dart';
import 'acn_link_page.dart';
import 'audio_page.dart';
import 'box_device_page.dart';
import 'data_source_view_model.dart';
import 'ext_gps_device_page.dart';
import 'garmin_page.dart';
import 'hr_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import 'pkwdwpl_device_page.dart';
import 'rig_link_page.dart';
import 'tnc_device_page.dart';

Future<void> showLinkSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: C.pageFill,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => const _LinkSheet(),
  );
}

class _LinkSheet extends StatelessWidget {
  const _LinkSheet();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: C.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              DataSourceCard(extra: s.dataSourceSwitchHint),
              const SizedBox(height: 10),
              Text(s.tapAnywhereClose, style: ts(11, c: C.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class DataSourceCard extends StatelessWidget {
  final String? extra;
  final DataSourceViewModel? viewModel;

  const DataSourceCard({super.key, this.extra, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final child = _DataSourceCardView(extra: extra);
    if (vm != null) {
      return ChangeNotifierProvider<DataSourceViewModel>.value(
        value: vm,
        child: child,
      );
    }
    return ChangeNotifierProvider<DataSourceViewModel>(
      create: (ctx) => DataSourceViewModel(
        linkSource: ctx.read<LinkSourceRepository>(),
        acn: ctx.read<AcnRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
        audioDevice: ctx.read<AudioDeviceRepository>(),
        ic705: ctx.read<Ic705DeviceRepository>(),
        k10Tx: ctx.read<K10TxRepository>(),
        health: ctx.read<HealthRepository>(),
        location: ctx.read<LocationRepository>(),
        rig: ctx.read<RigRepository>(),
      ),
      child: child,
    );
  }
}

class _DataSourceCardView extends StatelessWidget {
  final String? extra;

  const _DataSourceCardView({this.extra});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<DataSourceViewModel>();
    final st = vm.state;
    final msgOptions = st.msgOptions;
    final msgValue = st.msgValue;
    return SettingsSectionCard(
      title: s.dataSourceTitle,
      icon: Icons.swap_horiz_rounded,
      color: C.blue,
      children: [
        _ownLabel(context, s.sourceGroupInternet),
        _tile(
          context,
          vm,
          key: DeviceSources.aprsIs,
          title: s.dataSourceAprsIs,
          icon: Icons.cloud_rounded,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AprsIsServerPage()),
          ),
        ),
        if (tcpLinkPlatformSupported)
          _tile(
            context,
            vm,
            key: DeviceSources.acn,
            title: s.acnCardTitle,
            icon: Icons.hub_rounded,
            enabled: st.acnOn,
            up: st.acnConnected,
            onToggle: (on) => vm.setAcnOn(on),
            onConfigure: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AcnLinkPage()),
            ),
          ),
        _ownLabel(context, s.sourceGroupRadio),
        _tile(
          context,
          vm,
          key: DeviceSources.tnc,
          title: s.dataSourceTnc,
          icon: Icons.settings_input_antenna_rounded,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TncDevicePage()),
          ),
        ),
        _tile(
          context,
          vm,
          key: 'icomlan',
          title: 'WLAN 电台（${st.icomLanModelId}）',
          desc: st.icomLanHost.isNotEmpty
              ? '${st.icomLanModelName} · ${st.icomLanHost}:${st.icomLanControlPort}'
              : '',
          icon: Icons.wifi_tethering_rounded,
          enabled: st.icomLanOn,
          isTx: st.isIcomLanTx,
          isTxMsg: st.isIcomLanTxMsg,
          up: st.icomLanUp,
          onToggle: (on) => vm.toggleIcomLan(on),
          onSetTx: () => vm.setTxIcomLan(),
          onSetTxMsg: () => vm.setTxIcomLan(forMsg: true),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const Ic705DevicePage()),
          ),
        ),
        _tile(
          context,
          vm,
          key: DeviceSources.audio,
          title: s.dataSourceAudio,
          icon: Icons.graphic_eq_rounded,
          enabled: st.audioDeviceOn,
          isTx: st.isAudioDeviceTx,
          isTxMsg: st.isAudioDeviceTxMsg,
          up: st.audioDeviceUp,
          onToggle: (on) => vm.toggleAudioDevice(on),
          onSetTx: () => vm.setTxAudioDevice(),
          onSetTxMsg: () => vm.setTxAudioDevice(forMsg: true),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AudioSettingsPage()),
          ),
        ),
        _tile(
          context,
          vm,
          key: DeviceSources.pkwdwpl,
          title: s.dataSourcePkwdwpl,
          icon: Icons.route_rounded,
          canTx: false,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PkwdwplDevicePage()),
          ),
        ),
        if (tcpLinkPlatformSupported)
          _tile(
          context,
          vm,
          key: 'rig',
          title: s.rigLinkTitle,
          desc: st.rigConnected
              ? (st.rigFreqHz == null
                  ? st.rigAddr
                  : '${(st.rigFreqHz! / 1000000).toStringAsFixed(3)} MHz'
                      '${st.rigMode.isEmpty ? '' : ' · ${st.rigMode}'}')
              : (st.rigAddr.isEmpty ? s.oobeDoneUnset : st.rigAddr),
          icon: Icons.tune_rounded,
          enabled: st.rigOn,
          up: st.rigConnected,
          canTx: false,
          onToggle: (v) => vm.setRigOn(v),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RigLinkPage()),
          ),
        ),
        if (k10PlatformSupported) SettingsNavRow(
          title: s.k10DeviceTitle,
          subtitle: st.k10Connected
              ? '${s.connected} · ${s.k10Frames} ${st.k10RxFrames}'
                  '${st.enabledSources.contains(DeviceSources.k10) ? " · TNC TX" : ""}'
              : (st.k10On ? s.k10WaitingDesc : s.k10DeviceDesc),
          icon: Icons.radio_rounded,
          color: C.orange,
          trailing: st.k10Connected ? s.connected : s.disconnected,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const K10DevicePage()),
          ),
        ),
        SettingsNavRow(
          title: s.boxDeviceTitle,
          subtitle: st.boxEnabled
              ? (st.boxConnected
                  ? '${s.connected}${st.boxDeviceName == null ? '' : ' · ${st.boxDeviceName}'}'
                  : s.disconnected)
              : s.boxDeviceDesc,
          icon: Icons.developer_board_rounded,
          color: C.indigo,
          trailing: st.boxConnected ? s.connected : s.disconnected,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BoxDevicePage()),
          ),
        ),
        if (st.hasMsgChoice) ...[
          SettingsChoice<String>(
            s.msgTxPath,
            value: msgValue,
            options: msgOptions,
            labelOf: (v) => _msgSourceLabel(s, v),
            tip: s.msgTxPathTip,
            onChanged: vm.setTxMsgSource,
          ),
          SettingsHint(s.dataSourceTxHint),
        ],
        SettingsSwitch(
          s.advChannels,
          value: st.advChannels,
          color: C.blue,
          onChanged: vm.setAdvChannels,
        ),
        _ownLabel(context, s.posSourceLabel),
        _statusRow(
          context,
          icon: Icons.smartphone_rounded,
          title: s.ownSourcePhoneGps,
          desc: st.nmeaGpsSupplying
              ? s.ownSourceExtGpsLive
              : (!st.locRunning
                  ? s.posSourceIdle
                  : (st.garminOn
                      ? s.ownSourceGarminLive
                      : s.garminRunning)),
          live: st.locRunning,
        ),
        _ownTile(
          context,
          icon: Icons.gps_fixed_rounded,
          title: s.dataSourceNmeaGps,
          desc: st.nmeaGpsSupplying
              ? s.extGpsStats('${st.nmeaGpsFixes}')
              : (st.nmeaGpsOn
                  ? (st.nmeaGpsUp
                      ? s.extGpsWaitingFix
                      : s.dataSourceNmeaGpsDesc)
                  : s.extGpsDeviceDesc),
          active: st.nmeaGpsSupplying,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onTap: () {
            if (!st.nmeaGpsDeviceBound) {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ExtGpsDevicePage()));
              return;
            }
            if (st.nmeaGpsOn && st.enabledSources.length <= 1) return;
            vm.toggleSource(DeviceSources.nmeaGps, !st.nmeaGpsOn);
          },
        ),
        _ownTile(
          context,
          icon: Icons.watch_rounded,
          title: s.garminCardTitle,
          desc: !st.garminOn
              ? (st.garminUrl.isEmpty
                  ? s.garminCardSubtitle
                  : s.ownSourceGarminStale)
              : s.garminRunning,
          active: st.garminOn && st.garminFresh,
          onTap: () {
            if (!st.garminOn && st.garminUrl.isEmpty) {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const GarminTrackPage()));
            } else {
              vm.setGarminOn(!st.garminOn);
            }
          },
        ),
        _ownLabel(context, s.hrSourceLabel),
        _ownTile(
          context,
          icon: Icons.favorite_rounded,
          title: s.hrCardTitle,
          desc: st.bleHrConnected
              ? (st.bleHrBpm == null
                  ? s.hrConnected(st.bleHrDeviceName ?? '--')
                  : '${s.hrConnected(st.bleHrDeviceName ?? '--')} · '
                      '${s.hrLineHr('${st.bleHrBpm} bpm')}')
              : (st.garminOn && st.garminFresh
                  ? (st.myHr == null
                      ? s.hrFromGarmin
                      : '${s.hrFromGarmin} · ${s.hrLineHr('${st.myHr} bpm')}')
                  : s.ownSourceHrIdle),
          active: (st.bleHrConnected && st.bleHrBpm != null) ||
              (st.garminOn && st.garminFresh && st.myHr != null),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HrDevicePage())),
          disabled: !bleHrPlatformSupported,
          disabledReason: s.hrNotSupported,
        ),
        if (st.hasSsidStations) ...[
          _ownLabel(context, s.myOtherSsidLabel),
          for (final o in st.myOtherSsidStations) _ssidRow(context, vm, o),
        ] else ...[
          _ownLabel(context, s.myOtherSsidLabel),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 2, 14, 8),
            child: Text(s.myOtherSsidNone, style: ts(11, c: C.grey, h: 1.4)),
          ),
        ],
        SettingsHint(s.posSourcePrecedence, color: C.slate),
        if (st.multiSource) SettingsHint(s.dataSourceTxHint),
        if (st.multiSource) SettingsHint(s.dataSourceIgateHint),
        if (st.pkwdwplOn) SettingsHint(s.dataSourcePkwdwplHint),
        if (st.nmeaGpsOn) SettingsHint(s.dataSourceNmeaGpsHint),
        if (extra != null) SettingsHint(extra!),
      ],
    );
  }

  Widget _ssidRow(BuildContext context, DataSourceViewModel vm, Station o) {
    final s = S.of(context);
    final online = o.effectiveStatus != St.offline;
    final app = o.isAprslocusStation;
    final ago = localizedLastSeen(context, o);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClickCursor(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => StationDetail(station: o),
              ),
              child: Row(children: [
                SizedBox(
                  width: 26,
                  height: 26,
                  child: Center(
                    child: AprsSymbolImage(o.symbol, o.symbolTable,
                        size: 20,
                        grayscale: !online,
                        halo: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(o.call,
                            style: ts(12.5, w: FontWeight.w700, ls: 0.3)),
                        if (app) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: C.blue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text('APRSlocus',
                                style:
                                    ts(9, c: C.blue, w: FontWeight.w700)),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 1),
                      Text(
                        '${online ? s.online : s.offline} · $ago',
                        style: ts(10.5, c: C.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 16, color: C.greyLight),
              ]),
            ),
          ),
          if (app)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _ssidCmd(context, vm, s.ssidCmdActivate,
                      Icons.power_settings_new_rounded, SsidCmd.activate, o),
                  _ssidCmd(context, vm, s.ssidCmdBeacon, Icons.send_rounded,
                      SsidCmd.beacon, o),
                  _ssidCmd(context, vm, s.ssidCmdStop,
                      Icons.stop_circle_outlined, SsidCmd.stop, o),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _ssidCmd(BuildContext context, DataSourceViewModel vm,
      String label, IconData icon, SsidCmd cmd, Station o) {
    return GestureDetector(
      onTap: () {
        final ok = vm.sendSsidCommand(o.call, cmd);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok
              ? S.of(context).ssidCmdSent(o.call, label)
              : S.of(context).ssidCmdNoLink),
          behavior: SnackBarBehavior.floating,
        ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: C.blue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: C.blue.withValues(alpha: 0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: C.blue),
          const SizedBox(width: 4),
          Text(label, style: ts(10.5, c: C.blue, w: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _statusRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String desc,
    required bool live,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Row(children: [
        Icon(icon, size: 16, color: live ? C.green : C.grey),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: ts(12.5, c: live ? C.ink : C.slate, w: FontWeight.w600)),
              const SizedBox(height: 1),
              Text(desc,
                  style: ts(10.5, c: C.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: live ? C.green : C.greyLight,
          ),
        ),
      ]),
    );
  }

  Widget _ownLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Row(children: [
        Container(
          width: 3,
          height: 10,
          decoration: BoxDecoration(
            color: C.red,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: ts(11, c: C.red, w: FontWeight.w700)),
      ]),
    );
  }

  Widget _ownTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String desc,
    required bool active,
    required VoidCallback onTap,
    bool disabled = false,
    String? disabledReason,
  }) {
    final sub = disabled ? (disabledReason ?? desc) : desc;
    return ClickCursor(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
          ),
          child: Row(children: [
            Icon(icon,
                size: 16,
                color: disabled ? C.greyLight : (active ? C.red : C.grey)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: ts(12.5,
                          c: disabled
                              ? C.greyLight
                              : (active ? C.ink : C.slate),
                          w: FontWeight.w600)),
                  const SizedBox(height: 1),
                  Text(sub,
                      style: ts(10.5, c: disabled ? C.orange : C.grey),
                      maxLines: disabled ? 2 : 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Icon(
                disabled
                    ? Icons.lock_outline
                    : (active
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off),
                size: 16,
                color: disabled
                    ? C.greyLight
                    : (active ? C.red : C.greyLight)),
          ]),
        ),
      ),
    );
  }

  String _msgSourceLabel(S s, String src) {
    if (src == DeviceSources.acn) return s.acnCardTitle;
    if (src == DeviceSources.tnc) return s.dataSourceTnc;
    if (src == DeviceSources.audio) return s.dataSourceAudio;
    if (src == DeviceSources.k10) return s.k10DeviceTitle;
    return s.dataSourceAprsIs;
  }

  Widget _tile(
    BuildContext context,
    DataSourceViewModel vm, {
    required String key,
    required String title,
    String desc = '',
    required IconData icon,
    bool? enabled,
    bool? isTx,
    bool? isTxMsg,
    bool? up,
    ValueChanged<bool>? onToggle,
    VoidCallback? onSetTx,
    VoidCallback? onSetTxMsg,
    VoidCallback? onConfigure,
    bool canTx = true,
    bool disabled = false,
    String? disabledReason,
  }) {
    final s = S.of(context);
    final st = vm.state;
    final isEnabled = enabled ?? st.enabledSources.contains(key);
    final isUp = up ?? st.upSources.contains(key);
    final showPosDot = canTx && st.advChannels;
    final posTx = isTx ?? (showPosDot && st.posTxSources.contains(key));
    final msgTx = isTxMsg ?? (canTx && st.dataSourceMsg == key);
    return SettingsLinkEntry(
      title: title,
      subtitle: disabled ? (disabledReason ?? desc) : desc,
      status: disabled ? '' : (isUp ? s.connected : s.disconnected),
      up: isUp,
      on: isEnabled,
      enabled: !disabled,
      onToggle: onToggle ?? (v) => vm.toggleSource(key, v),
      icon: icon,
      color: C.blue,
      txPos: (!disabled && showPosDot) ? posTx : null,
      txMsg: (!disabled && canTx && st.advChannels) ? msgTx : null,
      onTxPos: () => vm.togglePosTx(
          key == 'icomlan' ? DeviceSources.audio : key),
      onTxMsg: msgTx ? null : (onSetTxMsg ?? () => vm.setTxMsgSource(key)),
      onTap: () {
        if (onConfigure != null) onConfigure();
      },
    );
  }
}
