import 'package:flutter/material.dart';

import '../../widgets/settings_widgets.dart';
import 'acn_link_page.dart';
import '../../widgets/aprs_is_cards.dart';
import 'audio_page.dart';
import 'box_device_page.dart';
import 'ext_gps_device_page.dart';
import 'garmin_page.dart';
import 'hr_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import 'pkwdwpl_device_page.dart';
import 'rig_link_page.dart';
import '../../../model/station.dart';
import '../../../data/platform/platform_caps.dart';
import '../map/station_detail.dart';
import '../../../model/ssid_remote.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import 'tnc_device_page.dart';
import '../../widgets/common_widgets.dart';

Future<void> showLinkSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: C.pageFill,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => _LinkSheet(state: state),
  );
}

class _LinkSheet extends StatelessWidget {
  final AppState state;
  const _LinkSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => SafeArea(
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
                DataSourceCard(state: state, extra: s.dataSourceSwitchHint),
                const SizedBox(height: 10),
                Text(s.tapAnywhereClose, style: ts(11, c: C.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DataSourceCard extends StatelessWidget {
  final AppState state;
  final String? extra;
  const DataSourceCard({super.key, required this.state, this.extra});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final msgOptions = <String>[
      for (final src in const [
        AppState.srcAprsIs,
        AppState.srcAcn,
        AppState.srcTnc,
        AppState.srcAudio,
        AppState.srcK10,
      ])
        if (state.enabledSources.contains(src) && AppState.canTransmit(src) &&
            (src != AppState.srcK10 || state.k10GlobalTxReady))
          src,
    ];
    final msgValue = msgOptions.contains(state.dataSourceMsg)
        ? state.dataSourceMsg
        : (msgOptions.isNotEmpty ? msgOptions.first : state.dataSourceMsg);
    return SettingsSectionCard(
      title: s.dataSourceTitle,
      icon: Icons.swap_horiz_rounded,
      color: C.blue,
      children: [
        _ownLabel(context, s.sourceGroupInternet),
        _tile(
          context,
          key: AppState.srcAprsIs,
          title: s.dataSourceAprsIs,
          icon: Icons.cloud_rounded,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AprsIsServerPage(state: state)),
          ),
        ),
        if (tcpLinkPlatformSupported)
          _tile(
            context,
            key: AppState.srcAcn,
            title: s.acnCardTitle,
            icon: Icons.hub_rounded,
            enabled: state.acnOn,
            up: state.acnConnected,
            onToggle: (on) => state.setAcnOn(on),
            onConfigure: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AcnLinkPage(state: state)),
            ),
          ),
        _ownLabel(context, s.sourceGroupRadio),
        _tile(
          context,
          key: AppState.srcTnc,
          title: s.dataSourceTnc,
          icon: Icons.settings_input_antenna_rounded,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TncDevicePage(state: state)),
          ),
        ),
        _tile(
          context,
          key: 'icomlan',
          title: 'WLAN 电台（${state.audio.config.icomLan.model.id}）',
          desc: state.audio.config.icomLan.host.isNotEmpty
              ? '${state.audio.config.icomLan.model.displayName} · ${state.audio.config.icomLan.host}:${state.audio.config.icomLan.controlPort}'
              : '',
          icon: Icons.wifi_tethering_rounded,
          enabled: state.icomLanOn,
          isTx: state.isIcomLanTx,
          isTxMsg: state.isIcomLanTxMsg,
          up: state.icomLanOn && state.isUp(AppState.srcAudio),
          onToggle: (on) => state.toggleIcomLan(on),
          onSetTx: () => state.setTxIcomLan(),
          onSetTxMsg: () => state.setTxIcomLan(forMsg: true),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => Ic705DevicePage(state: state)),
          ),
        ),
        _tile(
          context,
          key: AppState.srcAudio,
          title: s.dataSourceAudio,
          icon: Icons.graphic_eq_rounded,
          enabled: state.audioDeviceOn,
          isTx: state.isAudioDeviceTx,
          isTxMsg: state.isAudioDeviceTxMsg,
          up: state.audioDeviceOn && state.isUp(AppState.srcAudio),
          onToggle: (on) => state.toggleAudioDevice(on),
          onSetTx: () => state.setTxAudioDevice(),
          onSetTxMsg: () => state.setTxAudioDevice(forMsg: true),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AudioSettingsPage(state: state)),
          ),
        ),
        _tile(
          context,
          key: AppState.srcPkwdwpl,
          title: s.dataSourcePkwdwpl,
          icon: Icons.route_rounded,
          canTx: false,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PkwdwplDevicePage(state: state)),
          ),
        ),
        if (tcpLinkPlatformSupported)
          _tile(
          context,
          key: 'rig',
          title: s.rigLinkTitle,
          desc: state.rigConnected
              ? (state.rigFreqHz == null
                  ? state.rigAddr
                  : '${(state.rigFreqHz! / 1000000).toStringAsFixed(3)} MHz'
                      '${state.rigMode.isEmpty ? '' : ' · ${state.rigMode}'}')
              : (state.rigAddr.isEmpty ? s.oobeDoneUnset : state.rigAddr),
          icon: Icons.tune_rounded,
          enabled: state.rigOn,
          up: state.rigConnected,
          canTx: false,
          onToggle: (v) => state.setRigOn(v),
          onConfigure: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RigLinkPage(state: state)),
          ),
        ),
        if (k10PlatformSupported) SettingsNavRow(
          title: s.k10DeviceTitle,
          subtitle: state.k10.connected
              ? '${s.connected} · ${s.k10Frames} ${state.k10.rxFrames}'
                  '${state.enabledSources.contains(AppState.srcK10) ? " · TNC TX" : ""}'
              : (state.k10On ? s.k10WaitingDesc : s.k10DeviceDesc),
          icon: Icons.radio_rounded,
          color: C.orange,
          trailing: state.k10.connected ? s.connected : s.disconnected,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => K10DevicePage(state: state)),
          ),
        ),
        SettingsNavRow(
          title: s.boxDeviceTitle,
          subtitle: state.box.config.enabled
              ? (state.box.connected
                  ? '${s.connected}${state.box.device?.name == null ? '' : ' · ${state.box.device!.name}'}'
                  : s.disconnected)
              : s.boxDeviceDesc,
          icon: Icons.developer_board_rounded,
          color: C.indigo,
          trailing: state.box.connected ? s.connected : s.disconnected,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => BoxDevicePage(state: state)),
          ),
        ),
        if (msgOptions.length > 1) ...[
          SettingsChoice<String>(
            s.msgTxPath,
            value: msgValue,
            options: msgOptions,
            labelOf: (v) => _msgSourceLabel(s, v),
            tip: s.msgTxPathTip,
            onChanged: state.setTxMsgSource,
          ),
          SettingsHint(s.dataSourceTxHint),
        ],
        SettingsSwitch(
          s.advChannels,
          value: state.advChannels,
          color: C.blue,
          onChanged: state.setAdvChannels,
        ),
        _ownLabel(context, s.posSourceLabel),
        _statusRow(
          context,
          icon: Icons.smartphone_rounded,
          title: s.ownSourcePhoneGps,
          desc: state.nmeaGpsSupplying
              ? s.ownSourceExtGpsLive
              : (!state.loc.running
                  ? s.posSourceIdle
                  : (state.garminOn
                      ? s.ownSourceGarminLive
                      : s.garminRunning)),
          live: state.loc.running,
        ),
        _ownTile(
          context,
          icon: Icons.gps_fixed_rounded,
          title: s.dataSourceNmeaGps,
          desc: state.nmeaGpsSupplying
              ? s.extGpsStats('${state.nmeaGps.fixes}')
              : (state.nmeaGpsOn
                  ? (state.nmeaGps.up
                      ? s.extGpsWaitingFix
                      : s.dataSourceNmeaGpsDesc)
                  : s.extGpsDeviceDesc),
          active: state.nmeaGpsSupplying,
          disabled: !tncPlatformSupported,
          disabledReason: s.iosFeatureUnsupported,
          onTap: () {
            if (state.nmeaGps.device == null) {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ExtGpsDevicePage(state: state)));
              return;
            }
            if (state.nmeaGpsOn && state.enabledSources.length <= 1) return;
            state.toggleSource(AppState.srcNmeaGps, !state.nmeaGpsOn);
          },
        ),
        _ownTile(
          context,
          icon: Icons.watch_rounded,
          title: s.garminCardTitle,
          desc: !state.garminOn
              ? (state.garminUrl.isEmpty
                  ? s.garminCardSubtitle
                  : s.ownSourceGarminStale)
              : s.garminRunning,
          active: state.garminOn && state.garmin.fresh,
          onTap: () {
            if (!state.garminOn && state.garminUrl.isEmpty) {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => GarminTrackPage(state: state)));
            } else {
              state.setGarminOn(!state.garminOn);
            }
          },
        ),
        _ownLabel(context, s.hrSourceLabel),
        _ownTile(
          context,
          icon: Icons.favorite_rounded,
          title: s.hrCardTitle,
          desc: state.bleHr.connected
              ? (state.bleHr.bpm == null
                  ? s.hrConnected(state.bleHr.deviceName ?? '--')
                  : '${s.hrConnected(state.bleHr.deviceName ?? '--')} · '
                      '${s.hrLineHr('${state.bleHr.bpm} bpm')}')
              : (state.garminOn && state.garmin.fresh
                  ? (state.myHr == null
                      ? s.hrFromGarmin
                      : '${s.hrFromGarmin} · ${s.hrLineHr('${state.myHr} bpm')}')
                  : s.ownSourceHrIdle),
          active: (state.bleHr.connected && state.bleHr.bpm != null) ||
              (state.garminOn && state.garmin.fresh && state.myHr != null),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => HrDevicePage(state: state))),
          disabled: !bleHrPlatformSupported,
          disabledReason: s.hrNotSupported,
        ),
        if (state.myOtherSsidStations.isNotEmpty) ...[
          _ownLabel(context, s.myOtherSsidLabel),
          for (final o in state.myOtherSsidStations) _ssidRow(context, o),
        ] else ...[
          _ownLabel(context, s.myOtherSsidLabel),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 2, 14, 8),
            child: Text(s.myOtherSsidNone, style: ts(11, c: C.grey, h: 1.4)),
          ),
        ],
        SettingsHint(s.posSourcePrecedence, color: C.slate),
        if (state.multiSource) SettingsHint(s.dataSourceTxHint),
        if (state.multiSource) SettingsHint(s.dataSourceIgateHint),
        if (state.pkwdwplOn) SettingsHint(s.dataSourcePkwdwplHint),
        if (state.nmeaGpsOn) SettingsHint(s.dataSourceNmeaGpsHint),
        if (extra != null) SettingsHint(extra!),
      ],
    );
  }

  Widget _ssidRow(BuildContext context, Station o) {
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
                builder: (_) => StationDetail(state: state, station: o),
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
                  _ssidCmd(context, s.ssidCmdActivate, Icons.power_settings_new_rounded,
                      SsidCmd.activate, o),
                  _ssidCmd(context, s.ssidCmdBeacon, Icons.send_rounded,
                      SsidCmd.beacon, o),
                  _ssidCmd(context, s.ssidCmdStop,
                      Icons.stop_circle_outlined, SsidCmd.stop, o),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _ssidCmd(BuildContext context, String label, IconData icon,
      SsidCmd cmd, Station o) {
    return GestureDetector(
      onTap: () {
        final ok = state.sendSsidCommand(o.call, cmd);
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
    if (src == AppState.srcAcn) return s.acnCardTitle;
    if (src == AppState.srcTnc) return s.dataSourceTnc;
    if (src == AppState.srcAudio) return s.dataSourceAudio;
    if (src == AppState.srcK10) return s.k10DeviceTitle;
    return s.dataSourceAprsIs;
  }

  Widget _tile(
    BuildContext context, {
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
    final isEnabled = enabled ?? state.enabledSources.contains(key);
    final isUp = up ?? state.isUp(key);
    final showPosDot = canTx && state.advChannels;
    final posTx = isTx ?? (showPosDot && state.posTxHas(key));
    final msgTx = isTxMsg ?? (canTx && state.dataSourceMsg == key);
    return SettingsLinkEntry(
      title: title,
      subtitle: disabled ? (disabledReason ?? desc) : desc,
      status: disabled ? '' : (isUp ? s.connected : s.disconnected),
      up: isUp,
      on: isEnabled,
      enabled: !disabled,
      onToggle: onToggle ?? (v) => state.toggleSource(key, v),
      icon: icon,
      color: C.blue,
      txPos: (!disabled && showPosDot) ? posTx : null,
      txMsg: (!disabled && canTx && state.advChannels) ? msgTx : null,
      onTxPos: () => state.togglePosTx(
          key == 'icomlan' ? AppState.srcAudio : key),
      onTxMsg: msgTx ? null : (onSetTxMsg ?? () => state.setTxMsgSource(key)),
      onTap: () {
        if (onConfigure != null) onConfigure();
      },
    );
  }
}
