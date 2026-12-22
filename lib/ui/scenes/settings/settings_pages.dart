import 'dart:async';
import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/beacon/smart_beacon_tier.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/health/steps_status.dart';
import '../../../domain/messaging/messaging_coordinator.dart';
import '../../../domain/position/position_source_now.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/app_theme_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/repositories/guide_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/repositories/maintenance_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/notice_repository.dart';
import '../../../domain/repositories/packet_tx_repository.dart';
import '../../../domain/repositories/power_save_repository.dart';
import '../../../domain/repositories/sport_rank_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/settings/settings_options.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../../model/device/icom_lan_config.dart';
import '../../../ui/scenes/settings/advanced_settings_view_model.dart';
import '../../../ui/scenes/settings/beacon_settings_view_model.dart';
import '../../../ui/scenes/settings/connection_settings_view_model.dart';
import '../../../ui/scenes/settings/data_settings_view_model.dart';
import '../../../ui/scenes/settings/display_settings_view_model.dart';
import '../../../ui/scenes/settings/station_identity_view_model.dart';
import '../../../ui/scenes/settings/station_settings_view_model.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/theme.dart';

import '../../../data/platform/desktop_metrics.dart';
import '../../../model/aprs_symbol_meta.dart';
import '../../../utils/coord_format.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../devices/garmin_page.dart';
import '../../widgets/hr_card.dart';
import '../system/log_page.dart';
import '../system/gps_debug_page.dart';
import '../map/tile_map.dart';
import '../../../model/device/audio_config.dart';
import '../devices/audio_page.dart';
import '../devices/device_page.dart';
import '../devices/acn_link_page.dart';
import '../../widgets/aprs_is_cards.dart';
import '../devices/ic705_device_page.dart';
import '../../../data/platform/platform_caps.dart';
import '../../../data/platform/desktop_tray.dart';
import '../devices/pkwdwpl_device_page.dart';
import '../devices/tnc_page.dart';
import '../home/honor_widgets.dart';
import '../tracker/offline_map_page.dart';
import '../../../data/network/weather_service.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../widgets/markdown_view.dart';
import '../../widgets/app_surface.dart';

import '../agent/agent_ui.dart';
import '../../presentation/symbol_presentation.dart';
import '../../../data/sources/agent_service.dart';
import '../../../model/consent.dart';
import '../../../model/notice.dart';
import '../../../data/sources/notice_store.dart';
import 'custom_map_source_editor.dart';

StationSettingsViewModel _createStationSettingsViewModel(BuildContext ctx) =>
    StationSettingsViewModel(
      identity: ctx.read<IdentityRepository>(),
      location: ctx.read<LocationRepository>(),
    );

StationIdentityViewModel _createStationIdentityViewModel(BuildContext ctx) =>
    StationIdentityViewModel(
      identity: ctx.read<IdentityRepository>(),
      aprs: ctx.read<AprsIsRepository>(),
      beacon: ctx.read<BeaconRepository>(),
    );

BeaconSettingsViewModel _createBeaconSettingsPageViewModel(BuildContext ctx) =>
    BeaconSettingsViewModel(
      beacon: ctx.read<BeaconRepository>(),
      location: ctx.read<LocationRepository>(),
      sport: ctx.read<SportRankRepository>(),
      power: ctx.read<PowerSaveRepository>(),
      gate: ctx.read<GateRepository>(),
      ui: ctx.read<UiSettingsRepository>(),
      uiIntent: ctx.read<UiIntentRepository>(),
      identity: ctx.read<IdentityRepository>(),
    );

ConnectionSettingsViewModel _createConnectionSettingsPageViewModel(
  BuildContext ctx,
) => ConnectionSettingsViewModel(
  aprs: ctx.read<AprsIsRepository>(),
  acn: ctx.read<AcnRepository>(),
  links: ctx.read<DeviceLinksRepository>(),
  audioDevice: ctx.read<AudioDeviceRepository>(),
  linkSource: ctx.read<LinkSourceRepository>(),
  stats: ctx.read<StationStatsRepository>(),
  messages: ctx.read<MessageRepository>(),
);

DisplaySettingsViewModel _createDisplaySettingsPageViewModel(
  BuildContext ctx,
) => DisplaySettingsViewModel(
  theme: ctx.read<AppThemeRepository>(),
  ui: ctx.read<UiSettingsRepository>(),
  systemUi: ctx.read<SystemUiRepository>(),
  mapSettings: ctx.read<MapSettingsRepository>(),
  feature: ctx.read<FeatureSettingsRepository>(),
  notice: ctx.read<NoticeRepository>(),
  lifecycle: ctx.read<AppLifecycleRepository>(),
  location: ctx.read<LocationRepository>(),
);

DataSettingsViewModel _createDataSettingsPageViewModel(BuildContext ctx) =>
    DataSettingsViewModel(
      stats: ctx.read<StationStatsRepository>(),
      messages: ctx.read<MessageRepository>(),
      groups: ctx.read<TrackGroupRepository>(),
      logs: ctx.read<LogRepository>(),
      maintenance: ctx.read<MaintenanceRepository>(),
    );

AdvancedSettingsViewModel _createAdvancedSettingsPageViewModel(
  BuildContext ctx,
) => AdvancedSettingsViewModel(
  ui: ctx.read<UiSettingsRepository>(),
  gate: ctx.read<GateRepository>(),
  logs: ctx.read<LogRepository>(),
  guides: ctx.read<GuideRepository>(),
  lifecycle: ctx.read<AppLifecycleRepository>(),
  stats: ctx.read<StationStatsRepository>(),
  packetTx: ctx.read<PacketTxRepository>(),
  aprs: ctx.read<AprsIsRepository>(),
);

class StationSettingsPage extends StatelessWidget {
  final StationSettingsViewModel? viewModel;
  final String? initialSection;
  const StationSettingsPage({super.key, this.viewModel, this.initialSection});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StationSettingsViewModel>.value(
        value: vm,
        child: _StationSettingsView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<StationSettingsViewModel>(
      create: _createStationSettingsViewModel,
      child: _StationSettingsView(initialSection: initialSection),
    );
  }
}

class _StationSettingsView extends StatefulWidget {
  final String? initialSection;
  const _StationSettingsView({this.initialSection});
  @override
  State<_StationSettingsView> createState() => _StationSettingsPageState();
}

class StationIdentityCard extends StatelessWidget {
  final StationIdentityViewModel? viewModel;
  final bool full;
  const StationIdentityCard({super.key, this.viewModel, this.full = true});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StationIdentityViewModel>.value(
        value: vm,
        child: _StationIdentityCardView(full: full),
      );
    }
    return ChangeNotifierProvider<StationIdentityViewModel>(
      create: _createStationIdentityViewModel,
      child: _StationIdentityCardView(full: full),
    );
  }
}

class _StationIdentityCardView extends StatefulWidget {
  final bool full;
  const _StationIdentityCardView({required this.full});
  @override
  State<_StationIdentityCardView> createState() => _StationIdentityCardState();
}

class _StationIdentityCardState extends State<_StationIdentityCardView> {
  late final TextEditingController _call;
  late final TextEditingController _comment;
  late final TextEditingController _status;
  late final TextEditingController _alt;
  late final TextEditingController _power;
  late final TextEditingController _height;
  late final TextEditingController _gain;

  bool _advOpen = false;

  StationIdentityViewModel get _vm => context.read<StationIdentityViewModel>();
  StationIdentityState get st => _vm.state;

  @override
  void initState() {
    super.initState();
    _call = TextEditingController(text: st.myCall);
    _comment = TextEditingController(text: st.myComment);
    _status = TextEditingController(text: st.aprsStatusText);
    _alt = TextEditingController(text: _fmtNum(st.beaconAltOverrideM));
    _power = TextEditingController(text: _fmtNum(st.beaconPowerW));
    _height = TextEditingController(text: _fmtNum(st.beaconAntennaHeightFt));
    _gain = TextEditingController(text: _fmtNum(st.beaconGainDb));
  }

  @override
  void dispose() {
    _call.dispose();
    _comment.dispose();
    _status.dispose();
    _alt.dispose();
    _power.dispose();
    _height.dispose();
    _gain.dispose();
    super.dispose();
  }

  static String _fmtNum(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  void _num(String raw, void Function(double?) apply) {
    final t = raw.trim();
    if (t.isEmpty) {
      apply(null);
      return;
    }
    apply(double.tryParse(t));
  }

  void _transmit(BuildContext context) {
    final s = S.of(context);
    if (!st.connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.testTxNeedsConnect),
          behavior: SnackBarBehavior.floating,
          backgroundColor: C.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }
    _num(_power.text, _vm.setBeaconPower);
    _num(_height.text, _vm.setBeaconAntennaHeight);
    _num(_gain.text, _vm.setBeaconGain);
    _num(_alt.text, _vm.setBeaconAltOverride);
    _vm.setComment(_comment.text);
    _vm.setAprsStatusText(_status.text);

    final res = _vm.transmit();
    final sent = <String>[];
    if (res.sentPosition) {
      sent.add(s.txPartPosition);
    }
    sent.add(s.txPartStatus);
    final parts = sent.join(' + ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.noFix ? s.txNoFixKeptStatus(parts) : s.txSent(parts)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: res.noFix ? C.orange : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _advancedMenu(BuildContext context) {
    final s = S.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
          child: GestureDetector(
            onTap: () => setState(() => _advOpen = !_advOpen),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: C.bgSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _advOpen
                      ? C.purple.withValues(alpha: 0.28)
                      : C.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: C.purple.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 15,
                      color: C.purple,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      s.advancedMenu,
                      style: ts(12.5, c: C.ink, w: FontWeight.w700),
                    ),
                  ),
                  Icon(
                    _advOpen
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 19,
                    color: C.purple,
                  ),
                ],
              ),
            ),
          ),
        ),
        SettingsExpandable(
          open: _advOpen,
          children: [
            SettingsInput(
              s.beaconAltLabel,
              _alt,
              tip: s.beaconAltTip,
              onChanged: (v) => _num(v, _vm.setBeaconAltOverride),
            ),
            SettingsHint(
              st.autoAltExtension.isEmpty
                  ? s.beaconAltNone
                  : '${s.beaconAltWillSend}  ${st.autoAltExtension}',
              color: st.autoAltExtension.isEmpty ? C.grey : C.purple,
            ),
            SettingsInput(
              s.beaconPowerLabel,
              _power,
              tip: s.beaconPhgTip,
              onChanged: (v) => _num(v, _vm.setBeaconPower),
            ),
            SettingsInput(
              s.beaconAntHeightLabel,
              _height,
              tip: s.beaconPhgTip,
              onChanged: (v) => _num(v, _vm.setBeaconAntennaHeight),
            ),
            SettingsInput(
              s.beaconGainLabel,
              _gain,
              tip: s.beaconPhgTip,
              onChanged: (v) => _num(v, _vm.setBeaconGain),
            ),
            if (st.phgPreview.isNotEmpty)
              SettingsHint(s.beaconPhgPreview(st.phgPreview), color: C.purple),
            SettingsHint(
              s.beaconPhgOverrideHint,
              color: st.phgPreview.isEmpty ? C.grey : C.orange,
            ),
            SettingsInput(
              s.aprsStatus,
              _status,
              tip: s.aprsStatusHint,
              onChanged: (v) => _vm.setAprsStatusText(v),
            ),
            SettingsChoice<int>(
              s.aprsStatusInterval,
              value: st.statusIntervalSec,
              options: const [0, 30, 60, 300, 600],
              labelOf: (v) => v == 0 ? s.close : s.secondsValue(v),
              tip: s.aprsStatusIntervalHint,
              onChanged: _vm.setStatusIntervalSec,
            ),
            SettingsHint(s.aprsStatusIntervalHint),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) {
        final card = SettingsSectionCard(
          title: S.of(context).stationIdentity,
          subtitle: S.of(context).settingsStationIdentitySubtitle,
          icon: Icons.badge_rounded,
          color: C.blue,
          children: [
            SettingsInput(
              S.of(context).callsign,
              _call,
              tip: S.of(context).aprsCallsignHint,
              onChanged: _vm.setCall,
            ),
            _ssidRow(),
            _defaultBadgeRow(),
            SettingsInput(
              S.of(context).callComment,
              _comment,
              tip: S.of(context).callCommentHint,
              hint: S.of(context).callCommentEmpty,
              onChanged: _vm.setComment,
            ),
            if (widget.full) ...[
              _advancedMenu(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                child: SettingsActionButton(
                  label: S.of(context).txButton,
                  icon: Icons.campaign_rounded,
                  color: C.purple,
                  onPressed: () => _transmit(context),
                ),
              ),
            ],
          ],
        );
        if (!widget.full) return card;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _identityHero(context),
            const SizedBox(height: 12),
            card,
          ],
        );
      },
    );
  }

  Widget _identityHero(BuildContext context) {
    final s = S.of(context);
    final call = st.myFullCall.trim().isEmpty ? '--' : st.myFullCall.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(C.blue.withValues(alpha: 0.16), C.surfaceFill),
            C.surfaceFill,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.blue.withValues(alpha: 0.20)),
        boxShadow: softShadow(blur: 16, y: 3, alpha: 0.06),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: C.blue.withValues(alpha: 0.22)),
            ),
            child: Center(
              child: AprsSymbolImage(st.mySymbol, '/', size: 34, halo: true),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  call,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(22, w: FontWeight.w800, ls: -0.5),
                ),
                const SizedBox(height: 3),
                Text(
                  symName(s, st.mySymbol),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11.5, c: C.slate, w: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _heroChip(
                      st.connected
                          ? Icons.wifi_tethering_rounded
                          : Icons.wifi_tethering_off_rounded,
                      st.connected ? s.connected : s.disconnected,
                      st.connected ? C.green : C.slate,
                    ),
                    _heroChip(
                      Icons.my_location_rounded,
                      st.myPositionReportable
                          ? s.myLocation
                          : s.beaconWaitingFix,
                      st.myPositionReportable ? C.blue : C.orange,
                    ),
                    if (st.hasPhg)
                      _heroChip(
                        Icons.cell_tower_rounded,
                        s.phgTitle,
                        C.purple,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroChip(IconData icon, String label, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: c),
          const SizedBox(width: 3),
          Text(
            label,
            style: ts(9.5, c: c, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _ssidRow() {
    return GestureDetector(
      onTap: () => _pickSsid(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.tag_rounded, size: 16, color: C.blue),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                S.of(context).ssidSuffix,
                style: ts(12, c: C.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      st.mySsid.isEmpty ? S.of(context).none : '-${st.mySsid}',
                      style: ts(13, c: C.blue, w: FontWeight.w700),
                    ),
                    SizedBox(width: 4),
                    Text('· ${st.myFullCall}', style: ts(10, c: C.grey)),
                    SizedBox(width: 6),
                    HonorBadge(st.myFullCall, symbol: st.mySymbol),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right_rounded, size: 18, color: C.grey),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultBadgeRow() {
    return ListenableBuilder(
      listenable: memberListVersion,
      builder: (context, _) {
        final owns = ownedHonorsOf(st.myFullCall);
        if (owns.isEmpty) return const SizedBox.shrink();
        final cur = primaryHonorOf(st.myFullCall);
        return GestureDetector(
          onTap: () => _pickDefaultBadge(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
            ),
            child: LayoutBuilder(
              builder: (ctx, c) => Row(
                children: [
                  Icon(Icons.star_rounded, size: 16, color: C.yellow),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.of(context).homeBadgeLabel,
                      style: ts(12, c: C.slate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (cur != null) ...[
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: c.maxWidth * 0.45),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(cur.icon, size: 15, color: cur.color),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              cur.label,
                              style: ts(12, c: cur.color, w: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 18, color: C.grey),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _pickDefaultBadge(BuildContext context) {
    final owns = ownedHonorsOf(st.myFullCall);
    if (owns.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final cur = primaryHonorOf(st.myFullCall)?.key;
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.star_rounded, size: 20, color: C.yellow),
              const SizedBox(width: 8),
              Text(
                S.of(context).homeBadgePickTitle,
                style: ts(16, w: FontWeight.w700),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.of(context).homeBadgePickDesc, style: ts(12, c: C.slate)),
              const SizedBox(height: 14),
              for (final h in owns)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        setUserPrimary(st.myFullCall, h.key);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: C.bgSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: cur == h.key ? h.color : C.border,
                            width: cur == h.key ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(h.icon, size: 20, color: h.color),
                            const SizedBox(width: 12),
                            Text(
                              h.labelOf(honorLangOf(context)),
                              style: ts(13, w: FontWeight.w700),
                            ),
                            const Spacer(),
                            if (cur == h.key)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 20,
                                color: h.color,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(context).cancel, style: ts(13, c: C.slate)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickSsid(BuildContext context) async {
    final v = await showSsidPicker(context, current: st.mySsid);
    if (v == null || !mounted) return;
    _vm.setSsid(v);
    setState(() {});
  }
}

class _StationSettingsPageState extends State<_StationSettingsView> {
  StationSettingsViewModel get _vm => context.read<StationSettingsViewModel>();
  StationSettingsState get st => _vm.state;

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) => SettingsPageShell(
        title: S.of(context).stationSettings2,
        subtitle: S.of(context).stationSettingsDetail,
        icon: Icons.person_rounded,
        color: C.blue,
        initialSection: widget.initialSection,
        sections: [S.of(context).stationIdentity, S.of(context).displayInfo],
        body: Column(
          children: [
            const StationIdentityCard(),
            SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).displayInfo,
              subtitle: S.of(context).settingsDisplayInfoSubtitle,
              icon: Icons.info_outline_rounded,
              color: C.purple,
              children: [
                _symbolPicker(),
                SettingsRow2(S.of(context).grid, st.myGrid),
                SettingsRow2(S.of(context).myLocation, st.myPosStr),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _symbolPicker() {
    final cats = _symCategories(S.of(context));
    (String, IconData)? cur;
    for (final cat in cats) {
      for (final s in cat.$2) {
        if (s.$1 == st.mySymbol) {
          cur = s;
          break;
        }
      }
      if (cur != null) break;
    }
    cur ??= cats.first.$2.first;
    return GestureDetector(
      onTap: () => _showSymbolPicker(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Text(S.of(context).mySymbol, style: ts(12, c: C.slate)),
            Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _symIcon(cur.$1, cur.$2, active: true),
                SizedBox(width: 6),
                Text(
                  symName(S.of(context), cur.$1),
                  style: ts(12, w: FontWeight.w600),
                ),
                SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 18, color: C.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSymbolPicker() {
    const syms = [
      ('>', Icons.directions_car_rounded),
      ('-', Icons.home_rounded),
      ('[', Icons.man_rounded),
      ('k', Icons.local_shipping_rounded),
      ('b', Icons.directions_bike_rounded),
      ('R', Icons.airport_shuttle_rounded),
      ('W', Icons.cloud_rounded),
      ('!', Icons.local_police_rounded),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.48,
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: C.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Text(
                      S.of(context).chooseSymbol,
                      style: ts(16, w: FontWeight.w700),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 20, color: C.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  S.of(context).callSymbolDesc,
                  style: ts(11, c: C.slate),
                ),
              ),
              SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  childAspectRatio: 0.85,
                  children: [for (final s in syms) _symTile(ctx, s)],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: C.border, width: 0.4)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    _showAllSymbols();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: C.bgSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: C.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.grid_view_rounded, size: 15, color: C.blue),
                        SizedBox(width: 6),
                        Text(
                          S.of(context).moreSymbols,
                          style: ts(12, c: C.blue, w: FontWeight.w600),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: C.blue,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _symTile(BuildContext ctx, (String, IconData) s) {
    final sel = st.mySymbol == s.$1;
    return GestureDetector(
      onTap: () {
        _vm.applySymbol(s.$1);
        Navigator.pop(ctx);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: sel ? C.blueBg : C.bgSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sel ? C.blue : C.border,
            width: sel ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _symIcon(s.$1, s.$2, active: sel),
            SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                symName(S.of(ctx), s.$1),
                style: ts(
                  10,
                  c: sel ? C.blue : C.ink,
                  w: sel ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _symIcon(String sym, IconData fallback, {required bool active}) {
    final png = AprsSym.iconAsset('/', sym);
    final color = active ? C.blue : C.slate;
    if (png != null) {
      return Image.asset(
        png,
        width: 28,
        height: 28,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(fallback, color: color, size: 24),
      );
    }
    return Icon(fallback, color: color, size: 24);
  }

  void _showAllSymbols() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: C.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Text(
                      S.of(context).allAprsSymbols,
                      style: ts(16, w: FontWeight.w700),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 20, color: C.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final cat in _symCategories(S.of(context))) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                        child: Row(
                          children: [
                            Container(
                              width: 3,
                              height: 14,
                              decoration: BoxDecoration(
                                color: C.blue,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              cat.$1,
                              style: ts(13, c: C.blue, w: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      GridView.count(
                        crossAxisCount: 4,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.85,
                        children: [for (final s in cat.$2) _symTile(ctx, s)],
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String symName(S s, String code) {
  switch (code) {
    case '>':
      return s.symCar;
    case '-':
      return s.symHouse;
    case '[':
      return s.symPerson;
    case 'k':
      return s.symTruck;
    case 'b':
      return s.symBicycle;
    case 'R':
      return s.symRv;
    case 'W':
      return s.symWxStation;
    case '!':
      return s.symPolice;
    case '<':
      return s.symMotorcycle;
    case 'u':
      return s.symSemi;
    case 'v':
      return s.symVan;
    case 'j':
      return s.symJeep;
    case 'U':
      return s.symBus;
    case 't':
      return s.symTruckStop;
    case '=':
      return s.symTrain;
    case 'f':
      return s.symFireTruck;
    case 'P':
      return s.symPoliceCar;
    case '*':
      return s.symSnowmobile;
    case 'y':
      return s.symYagi;
    case 'h':
      return s.symHospital;
    case 'a':
      return s.symAmbulance;
    case 'd':
      return s.symFireStation;
    case 'K':
      return s.symSchool;
    case 'H':
      return s.symMotel;
    case 'J':
      return s.symHotel;
    case 'l':
      return s.symLaptop;
    case ']':
      return s.symPostOffice;
    case '_':
      return s.symWeather;
    case 'w':
      return s.symWater;
    case '@':
      return s.symHurricane;
    case 'e':
      return s.symHorse;
    case 'p':
      return s.symDog;
    case ';':
      return s.symCamping;
    case 'z':
      return s.symShelter;
    case '+':
      return s.symRedCross;
    case ':':
      return s.symFireAlarm;
    case 'o':
      return s.symEmergCenter;
    case 'c':
      return s.symCmdCenter;
    case ')':
      return s.symHandicap;
    case '^':
      return s.symBigAircraft;
    case 'g':
      return s.symGlider;
    case 'O':
      return s.symBalloon;
    case 's':
      return s.symShip;
    case 'Y':
      return s.symSailboat;
    case '(':
      return s.symMobileSat;
    case '`':
      return s.symSatAntenna;
    case '#':
      return s.symDigi;
    case 'r':
      return s.symDigiTower;
    case 'm':
      return s.symMicE;
    case 'n':
      return s.symNode;
    case '%':
      return s.symDxCluster;
    case '&':
      return s.symHfGateway;
    case '?':
      return s.symFileServer;
    case r'$':
      return s.symTelephone;
    case 'q':
      return s.symGrid;
    case 'x':
      return s.symXUnix;
    case 'i':
      return s.symFmoStation;
    default:
      return code;
  }
}

List<(String, List<(String, IconData)>)> _symCategories(S s) => [
  (
    s.symCatVehicles,
    [
      ('>', Icons.directions_car_rounded),
      ('<', Icons.two_wheeler_rounded),
      ('k', Icons.local_shipping_rounded),
      ('u', Icons.local_shipping_rounded),
      ('v', Icons.airport_shuttle_rounded),
      ('j', Icons.directions_car_rounded),
      ('b', Icons.directions_bike_rounded),
      ('R', Icons.airport_shuttle_rounded),
      ('U', Icons.directions_bus_rounded),
      ('t', Icons.local_shipping_rounded),
      ('=', Icons.train_rounded),
      ('f', Icons.fire_truck_rounded),
      ('P', Icons.local_police_rounded),
      ('*', Icons.snowshoeing_rounded),
    ],
  ),
  (
    s.symCatBuildings,
    [
      ('-', Icons.home_rounded),
      ('!', Icons.local_police_rounded),
      ('y', Icons.cell_tower_rounded),
      ('h', Icons.local_hospital_rounded),
      ('a', Icons.local_hospital_rounded),
      ('d', Icons.local_fire_department_rounded),
      ('K', Icons.school_rounded),
      ('H', Icons.hotel_rounded),
      ('J', Icons.local_hotel_rounded),
      ('[', Icons.man_rounded),
      ('l', Icons.laptop_rounded),
      (']', Icons.local_post_office_rounded),
    ],
  ),
  (
    s.symCatNature,
    [
      ('W', Icons.cloud_rounded),
      ('_', Icons.cloud_rounded),
      ('w', Icons.water_drop_rounded),
      ('@', Icons.cyclone_rounded),
      ('=', Icons.train_rounded),
      ('e', Icons.pets_rounded),
      ('p', Icons.pets_rounded),
      (';', Icons.park_rounded),
      ('z', Icons.emergency_rounded),
    ],
  ),
  (
    s.symCatEmergency,
    [
      ('!', Icons.local_police_rounded),
      ('+', Icons.medical_services_rounded),
      ('a', Icons.local_hospital_rounded),
      ('d', Icons.local_fire_department_rounded),
      (':', Icons.local_fire_department_rounded),
      ('o', Icons.apartment_rounded),
      ('c', Icons.sports_esports_rounded),
      (')', Icons.accessible_rounded),
    ],
  ),
  (
    s.symCatAirWater,
    [
      ('\'', Icons.airplanemode_active_rounded),
      ('^', Icons.flight_rounded),
      ('g', Icons.flight_rounded),
      ('O', Icons.radio_rounded),
      ('s', Icons.directions_boat_rounded),
      ('Y', Icons.sailing_rounded),
      ('(', Icons.satellite_alt_rounded),
      ('`', Icons.satellite_alt_rounded),
    ],
  ),
  (
    s.symCatComms,
    [
      ('#', Icons.cast_connected_rounded),
      ('r', Icons.cell_tower_rounded),
      ('m', Icons.cell_tower_rounded),
      ('n', Icons.track_changes_rounded),
      ('%', Icons.router_rounded),
      ('&', Icons.satellite_alt_rounded),
      ('?', Icons.dns_rounded),
      ('\$', Icons.call_rounded),
      ('q', Icons.grid_4x4_rounded),
      ('x', Icons.terminal_rounded),
      ('i', Icons.radio_rounded),
    ],
  ),
];
List<(String, IconData)> _smartQuickSymbols(S s) => [
  ('>', Icons.directions_car_rounded),
  ('<', Icons.two_wheeler_rounded),
  ('k', Icons.local_shipping_rounded),
  ('v', Icons.airport_shuttle_rounded),
  ('j', Icons.directions_car_rounded),
  ('b', Icons.directions_bike_rounded),
  ('[', Icons.man_rounded),
  ('R', Icons.airport_shuttle_rounded),
  ('U', Icons.directions_bus_rounded),
  ('f', Icons.fire_truck_rounded),
  ('P', Icons.local_police_rounded),
  ('-', Icons.home_rounded),
];

class BeaconSettingsPage extends StatelessWidget {
  final BeaconSettingsViewModel? viewModel;
  final String? initialSection;
  const BeaconSettingsPage({super.key, this.viewModel, this.initialSection});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<BeaconSettingsViewModel>.value(
        value: vm,
        child: _BeaconSettingsPageView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<BeaconSettingsViewModel>(
      create: _createBeaconSettingsPageViewModel,
      child: _BeaconSettingsPageView(initialSection: initialSection),
    );
  }
}

class _BeaconSettingsPageView extends StatefulWidget {
  final String? initialSection;
  const _BeaconSettingsPageView({this.initialSection});
  @override
  State<_BeaconSettingsPageView> createState() => _BeaconSettingsPageState();
}

class _BeaconSettingsPageState extends State<_BeaconSettingsPageView> {
  late final TextEditingController _interval;
  late final TextEditingController _netInterval;
  late final TextEditingController _myLat;
  late final TextEditingController _myLng;
  final _intervalFocus = FocusNode();
  final _netIntervalFocus = FocusNode();
  bool _manualOpen = false;
  int? _fastApproved;

  BeaconSettingsViewModel get _vm => context.read<BeaconSettingsViewModel>();
  BeaconSettingsState get st => _vm.state;

  Future<void> _pickAutoStart(int v) async {
    if (v == st.autoStartMode) return;
    if (v == 0) {
      _vm.setAutoStartMode(0);
      return;
    }
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.power_settings_new_rounded, color: C.green, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.autoStartAskTitle,
                style: ts(16, w: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(
          v == 2 ? s.autoStartAskReport : s.autoStartAskConnect,
          style: ts(13, h: 1.7),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.autoStartAskCancel, style: ts(13, c: C.blue)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.autoStartAskOk, style: ts(13)),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    _vm.setAutoStartMode(v);
  }

  Future<void> _pickNetSymbol() async {
    final cats = _symCategories(S.of(context));
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(ctx).netSymbol, style: ts(16, w: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(S.of(ctx).netSymbolHint, style: ts(11, c: C.grey, h: 1.4)),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx, ''),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Icon(
                          st.networkSymbol.isEmpty
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 17,
                          color: st.networkSymbol.isEmpty
                              ? C.orange
                              : C.greyLight,
                        ),
                        const SizedBox(width: 10),
                        Text(S.of(ctx).netSymbolFollow, style: ts(12)),
                      ],
                    ),
                  ),
                ),
                for (final cat in cats) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 2),
                    child: Text(
                      cat.$1,
                      style: ts(11, c: C.grey, w: FontWeight.w700),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final sym in cat.$2)
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx, sym.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: st.networkSymbol == sym.$1
                                  ? C.orange.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: st.networkSymbol == sym.$1
                                    ? C.orange
                                    : C.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  sym.$2,
                                  size: 15,
                                  color: st.networkSymbol == sym.$1
                                      ? C.orange
                                      : C.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(symName(S.of(ctx), sym.$1), style: ts(11)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _vm.setNetworkSymbol(picked);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _interval = TextEditingController(text: '${st.beaconInterval}');
    _netInterval = TextEditingController(text: '${st.beaconNetInterval}');
    _myLat = TextEditingController(text: st.myLat?.toString() ?? '');
    _myLng = TextEditingController(text: st.myLng?.toString() ?? '');
    _intervalFocus.addListener(() {
      if (!_intervalFocus.hasFocus) _applyIntervalInput();
    });
    _netIntervalFocus.addListener(() {
      if (!_netIntervalFocus.hasFocus) _applyNetIntervalInput();
    });
  }

  @override
  void dispose() {
    _intervalFocus.dispose();
    _netIntervalFocus.dispose();
    _interval.dispose();
    _netInterval.dispose();
    _myLat.dispose();
    _myLng.dispose();
    super.dispose();
  }

  void _applyIntervalInput() {
    final n = int.tryParse(_interval.text.trim());
    if (n == null || n < 5) {
      _interval.text = '${st.beaconInterval}';
      return;
    }
    if (n < 60) {
      _confirmFastInterval(n);
    } else {
      _vm.setBeaconInterval(n);
    }
  }

  void _applyNetIntervalInput() {
    final n = int.tryParse(_netInterval.text.trim());
    if (n == null || n < 30) {
      _netInterval.text = '${st.beaconNetInterval}';
      return;
    }
    _vm.setBeaconNetInterval(n);
  }

  Future<void> _confirmFastInterval(int n) async {
    if (_fastApproved == n) {
      _vm.setBeaconInterval(n);
      return;
    }
    final keep = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: C.orange, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                S.of(context).beaconWarnTitle,
                style: ts(16, w: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(S.of(context).beaconWarnBody, style: ts(13, h: 1.7)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.of(context).beaconWarnFix, style: ts(13, c: C.blue)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.of(context).beaconWarnKeep, style: ts(13)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (keep == true) {
      _fastApproved = n;
      _vm.setBeaconInterval(n);
    } else if (keep == false) {
      _vm.setBeaconInterval(60);
      setState(() => _interval.text = '60');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) => SettingsPageShell(
        title: S.of(context).beaconSettings,
        subtitle: S.of(context).beaconSettingsDetail,
        icon: Icons.my_location_rounded,
        color: C.green,
        initialSection: widget.initialSection,
        sections: [
          S.of(context).locationSource,
          if (!st.useSimLocation) S.of(context).locationMode,
          S.of(context).beaconingSection,
          S.of(context).beaconRateSection,
          S.of(context).beaconContentSection,
          S.of(context).beaconStatusSection,
          S.of(context).powerSave,
          S.of(context).consentSection,
        ],
        body: Column(
          children: [
            SettingsSectionCard(
              title: S.of(context).locationSource,
              subtitle: S.of(context).settingsLocSourceSubtitle,
              icon: Icons.gps_fixed_rounded,
              color: C.green,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _locSourceCard(
                          title: S.of(context).posSrcPhone,
                          icon: Icons.gps_fixed_rounded,
                          desc: S.of(context).useDeviceLocation,
                          selected: !st.useSimLocation,
                          onTap: () => _vm.setUseSimLocation(false),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _locSourceCard(
                          title: S.of(context).simulatedLocation,
                          icon: Icons.gps_off_rounded,
                          desc: S.of(context).manualCoordinates,
                          selected: st.useSimLocation,
                          onTap: () => _vm.setUseSimLocation(true),
                        ),
                      ),
                    ],
                  ),
                ),
                SettingsSwitch(
                  S.of(context).sensorAssist,
                  value: st.sensorAssist,
                  color: C.green,
                  enabled: motionPlatformSupported,
                  onChanged: _vm.setSensorAssist,
                ),
                SettingsHint(
                  S.of(context).sensorAssistDesc,
                  color: motionPlatformSupported ? null : C.orange,
                ),
                SettingsHint(S.of(context).posSourcePrecedence, color: C.slate),
                SettingsRow2(
                  S.of(context).locationSource,
                  S.of(context).posSourceUsing(_posSourceLabel(S.of(context))),
                ),
                Divider(height: 1, color: C.border),
                if (st.useSimLocation)
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.gps_off_rounded, color: C.orange, size: 16),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).simLocationHint,
                          style: ts(12, c: C.orange, w: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                else if (!st.locRunning)
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: SettingsActionButton(
                      label: st.myHasFix
                          ? S.of(context).relocate
                          : S.of(context).startGps,
                      icon: Icons.gps_fixed_rounded,
                      color: C.blue,
                      onPressed: () => _vm.startTrackingCommand.execute(),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.gps_fixed_rounded, color: C.green, size: 16),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).trackingBeaconing,
                          style: ts(12, c: C.green, w: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: 10),
              ],
            ),
            if (st.useSimLocation) ...[
              SizedBox(height: 16),
              SettingsFold(
                title: S.of(context).manualLocation,
                subtitle: S.of(context).settingsManualLocSubtitle,
                icon: Icons.gps_off_rounded,
                color: C.orange,
                open: _manualOpen || st.useSimLocation,
                onToggle: () => setState(() => _manualOpen = !_manualOpen),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _myLat,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: ts(12),
                            decoration: InputDecoration(
                              hintText: S.of(context).latitudeHint,
                              hintStyle: ts(12, c: C.grey),
                              isDense: true,
                              filled: true,
                              fillColor: C.bgSoft,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _myLng,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: ts(12),
                            decoration: InputDecoration(
                              hintText: S.of(context).longitudeHint,
                              hintStyle: ts(12, c: C.grey),
                              isDense: true,
                              filled: true,
                              fillColor: C.bgSoft,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: SettingsActionButton(
                            label: S.of(context).applyCoordinates,
                            icon: Icons.my_location_rounded,
                            color: C.blue,
                            onPressed: () {
                              final lat = double.tryParse(_myLat.text.trim());
                              final lng = double.tryParse(_myLng.text.trim());
                              if (lat == null || lng == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(S.of(context).invalidLatLng),
                                  ),
                                );
                                return;
                              }
                              _vm.setMyPosition(lat, lng);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    S.of(context).myPositionSet(st.myGrid),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: SettingsActionButton(
                            label: S.of(context).pickOnMap,
                            icon: Icons.edit_location_alt_rounded,
                            kind: SettingsActionKind.secondary,
                            color: C.orange,
                            onPressed: () {
                              Navigator.of(context).pop();
                              _vm.startPick();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (!st.useSimLocation) ...[
              SizedBox(height: 16),
              SettingsSectionCard(
                title: S.of(context).locationMode,
                subtitle: S.of(context).settingsLocModeSubtitle,
                icon: Icons.satellite_alt_rounded,
                color: C.cyan,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Column(
                      children: [
                        _locSourceCard(
                          title: S.of(context).locModeGps,
                          icon: Icons.gps_fixed_rounded,
                          desc: S.of(context).locModeGpsDesc,
                          selected: st.locationMode == 'gps',
                          onTap: () => _vm.setLocationMode('gps'),
                          color: C.cyan,
                        ),
                        SizedBox(height: 8),
                        _locSourceCard(
                          title: S.of(context).locModeGpsNetwork,
                          icon: Icons.wifi_tethering_rounded,
                          desc: S.of(context).locModeGpsNetworkDesc,
                          selected: st.locationMode == 'gps_network',
                          onTap: () => _vm.setLocationMode('gps_network'),
                          color: C.cyan,
                        ),
                        SizedBox(height: 8),
                        _locSourceCard(
                          title: S.of(context).locModeNetwork,
                          icon: Icons.network_cell_rounded,
                          desc: S.of(context).locModeNetworkDesc,
                          selected: st.locationMode == 'network',
                          onTap: () => _vm.setLocationMode('network'),
                          color: C.cyan,
                        ),
                      ],
                    ),
                  ),
                  if (st.locationMode != 'network' &&
                      gpsSamplingPlatformSupported) ...[
                    SettingsChoice<int>(
                      S.of(context).gpsSampleTitle,
                      value: st.gpsIntervalSec,
                      options: gpsSampleChoices,
                      labelOf: (v) => S.of(context).gpsSampleSec('$v'),
                      onChanged: _vm.setGpsIntervalSec,
                    ),
                    SettingsSwitch(
                      S.of(context).gpsAdaptive,
                      value: st.gpsAdaptive,
                      onChanged: _vm.setGpsAdaptive,
                    ),
                    SettingsHint(S.of(context).gpsAdaptiveHint),
                  ],
                  if (st.locationMode == 'network')
                    SettingsHint(S.of(context).locModeNetworkHint)
                  else
                    SettingsHint(S.of(context).locModeNetHint),
                  if (st.locationMode == 'network')
                    SettingsNavRow(
                      title: S.of(context).netSymbol,
                      subtitle: S.of(context).netSymbolHint,
                      icon: Icons.emoji_emotions_rounded,
                      color: C.orange,
                      trailing: st.networkSymbol.isEmpty
                          ? S.of(context).netSymbolFollow
                          : st.networkSymbol,
                      onTap: () => unawaited(_pickNetSymbol()),
                    ),
                  SettingsSwitch(
                    S.of(context).extGpsStandby,
                    value: st.extGpsStandby,
                    onChanged: _vm.setExtGpsStandby,
                  ),
                  SettingsHint(S.of(context).extGpsStandbyTip),
                  SizedBox(height: 10),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).beaconingSection,
              icon: Icons.radio_rounded,
              color: C.blue,
              children: [
                SettingsSwitch(
                  S.of(context).beaconEnabled,
                  value: st.beaconEnabled,
                  onChanged: _vm.setBeaconEnabled,
                ),
                SettingsChoice<int>(
                  S.of(context).beaconFuzz,
                  value: st.beaconAmbiguity,
                  options: const [0, 1, 2, 3],
                  labelOf: (v) => switch (v) {
                    1 => S.of(context).beaconFuzz200m,
                    2 => S.of(context).beaconFuzz2km,
                    3 => S.of(context).beaconFuzz20km,
                    _ => S.of(context).beaconFuzzOff,
                  },
                  onChanged: _vm.setBeaconAmbiguity,
                ),
                SettingsChoice<int>(
                  S.of(context).autoStartTitle,
                  value: st.autoStartMode,
                  options: const [0, 1, 2],
                  labelOf: (v) => switch (v) {
                    1 => S.of(context).autoStartConnect,
                    2 => S.of(context).autoStartReport,
                    _ => S.of(context).autoStartNone,
                  },
                  onChanged: (v) => unawaited(_pickAutoStart(v)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          S.of(context).beaconBarStyle,
                          style: ts(12, c: C.slate, w: FontWeight.w600),
                        ),
                      ),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          textStyle: WidgetStatePropertyAll(ts(11)),
                        ),
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(S.of(context).beaconBarClassic),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(S.of(context).beaconBarDetailedOption),
                          ),
                        ],
                        selected: {st.beaconBarDetailed},
                        onSelectionChanged: (v) =>
                            _vm.setBeaconBarDetailed(v.first),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).beaconRateSection,
              icon: Icons.schedule_rounded,
              color: C.blue,
              children: [
                if (st.locationMode == 'network')
                  SettingsInput(
                    S.of(context).beaconNetInterval,
                    _netInterval,
                    tip: S.of(context).beaconNetIntervalTip,
                    focusNode: _netIntervalFocus,
                    onEditingComplete: () {
                      _netIntervalFocus.unfocus();
                      _applyNetIntervalInput();
                    },
                  )
                else ...[
                  if (!st.smartBeaconEnabled)
                    SettingsInput(
                      S.of(context).beaconInterval,
                      _interval,
                      tip: S.of(context).beaconIntervalTip,
                      focusNode: _intervalFocus,
                      onEditingComplete: () {
                        _intervalFocus.unfocus();
                        _applyIntervalInput();
                      },
                    ),
                  SettingsSwitch(
                    S.of(context).smartBeacon,
                    value: st.smartBeaconEnabled,
                    onChanged: _vm.setSmartBeaconOn,
                  ),
                  if (st.smartBeaconEnabled) _smartTierArea(),
                ],
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).beaconContentSection,
              subtitle: S.of(context).beaconContentDesc,
              icon: Icons.notes_rounded,
              color: C.green,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsMiniSwitch(
                        S.of(context).speed,
                        value: st.beaconIncludeSpeed,
                        onChanged: _vm.setBeaconIncludeSpeed,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).bearing,
                        value: st.beaconIncludeCourse,
                        onChanged: _vm.setBeaconIncludeCourse,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).phoneBattery,
                        value: st.beaconIncludeBattery,
                        onChanged: _vm.setBeaconIncludeBattery,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).beaconTripMileage,
                        value: st.beaconIncludeTripMileage,
                        onChanged: _vm.setBeaconIncludeTripMileage,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).beaconTotalMileage,
                        value: st.beaconIncludeTotalMileage,
                        onChanged: _vm.setBeaconIncludeTotalMileage,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).beaconIncludeSteps,
                        value: st.beaconIncludeSteps,
                        onChanged: _vm.setBeaconIncludeSteps,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).beaconIncludeSats,
                        value: st.beaconIncludeSats,
                        onChanged: _vm.setBeaconIncludeSats,
                      ),
                      SettingsMiniSwitch(
                        S.of(context).beaconIncludePressure,
                        value: st.beaconIncludePressure,
                        onChanged: _vm.setBeaconIncludePressure,
                      ),
                      if (DesktopMetrics.supported)
                        SettingsMiniSwitch(
                          S.of(context).beaconIncludeLoad,
                          value: st.beaconIncludeDeskLoad,
                          onChanged: _vm.setBeaconIncludeDeskLoad,
                        ),
                    ],
                  ),
                ),
                SettingsHint(S.of(context).beaconPressureHint, color: C.grey),
                SettingsRow2(
                  S.of(context).stepsTodayLabel,
                  switch (st.stepsStatus) {
                    StepsStatus.ok =>
                      S.of(context).stepsCount('${st.stepsToday}'),
                    StepsStatus.waiting => S.of(context).stepsWaiting,
                    StepsStatus.needPermission =>
                      S.of(context).stepsNeedPermission,
                    StepsStatus.unsupported => S.of(context).stepsUnsupported,
                  },
                  valueColor: switch (st.stepsStatus) {
                    StepsStatus.ok => C.green,
                    StepsStatus.waiting => C.slate,
                    StepsStatus.needPermission => C.orange,
                    StepsStatus.unsupported => C.grey,
                  },
                ),
                if (st.stepsStatus == StepsStatus.needPermission)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                    child: SettingsActionButton(
                      label: S.of(context).stepsGrant,
                      icon: Icons.directions_walk_rounded,
                      kind: SettingsActionKind.secondary,
                      color: C.orange,
                      onPressed: () async {
                        await _vm.requestStepsPermissionCommand.execute();
                        if (!context.mounted) return;
                        final result = _vm.requestStepsPermissionCommand.result;
                        final ok = result is Ok<bool> && result.value;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? S.of(context).stepsGranted
                                  : S.of(context).stepsDenied,
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                SettingsRow2(
                  S.of(context).beaconSatsNow,
                  st.mySats == null ? '—' : '${st.mySats}',
                  valueColor: (st.mySats ?? 0) > 0 ? C.green : C.grey,
                ),
                if (st.mySats == null)
                  SettingsHint(S.of(context).beaconSatsUnknown, color: C.grey),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).beaconStatusSection,
              icon: Icons.monitor_heart_rounded,
              color: C.blue,
              children: [
                SettingsRow2(
                  S.of(context).locationStatus,
                  localizedLocationStatus(context, st.locationStatus),
                ),
                SettingsRow2(
                  S.of(context).beaconsSent,
                  S.of(context).beaconsSentCount('${st.beaconsSent}'),
                ),
                SettingsRow2(S.of(context).nextBeacon, st.nextBeaconIn),
                if (st.beaconNeedsRfEnable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SettingsHint(
                          S.of(context).beaconRfEnableHint,
                          color: C.orange,
                          icon: Icons.warning_amber_rounded,
                        ),
                        SettingsActionButton(
                          label: S.of(context).beaconRfEnableAction,
                          icon: Icons.wifi_tethering_rounded,
                          color: C.orange,
                          onPressed: () async {
                            await _vm.enableRfBeaconCommand.execute();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${S.of(context).beaconRfEnabled}'
                                  ' · ${S.of(context).beaconRfEnableWarn}',
                                ),
                                backgroundColor: C.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                if (st.beaconPhase == BeaconPhase.coarseFix)
                  SettingsHint(
                    S.of(context).beaconCoarseHint,
                    color: C.orange,
                    icon: Icons.gps_off_rounded,
                  ),
                SettingsSwitch(
                  S.of(context).beaconForceCoarse,
                  value: st.beaconForceCoarse,
                  color: C.orange,
                  onChanged: _vm.setBeaconForceCoarse,
                ),
                SettingsHint(
                  S.of(context).beaconForceCoarseHint,
                  color: st.beaconForceCoarse ? C.orange : C.slate,
                  icon: Icons.warning_amber_rounded,
                ),
                if (st.beaconPhase == BeaconPhase.coarseForced)
                  SettingsHint(
                    S.of(context).beaconCoarseForcedNote,
                    color: C.orange,
                    icon: Icons.gps_off_rounded,
                  ),
              ],
            ),
            SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).powerSave,
              icon: Icons.battery_saver_rounded,
              color: C.green,
              children: [
                SettingsSwitch(
                  S.of(context).powerSave,
                  value: st.powerSave,
                  color: C.green,
                  onChanged: _vm.setPowerSave,
                ),
                SettingsHint(S.of(context).powerSaveTip),
                SettingsSwitch(
                  S.of(context).powerSaveNotice,
                  value: st.powerSaveNotice,
                  color: C.green,
                  onChanged: _vm.setPowerSaveNotice,
                ),
                SettingsSwitch(
                  S.of(context).lowBatteryAsk,
                  value: st.lowBatteryAsk,
                  color: C.green,
                  onChanged: _vm.setLowBatteryAsk,
                ),
                SizedBox(height: 10),
              ],
            ),
            SizedBox(height: 16),
            _consentCard(),
          ],
        ),
      ),
    );
  }

  Widget _consentCard() {
    final s = S.of(context);
    final log = st.consentEvents;
    return SettingsSectionCard(
      title: s.consentSection,
      subtitle: s.consentSectionHint,
      icon: Icons.gavel_rounded,
      color: C.orange,
      children: [
        for (final scope in ConsentScope.values)
          SettingsSwitch(
            _consentScopeName(s, scope),
            value: st.grantedScopes.contains(scope),
            onChanged: (v) {
              if (v) {
                _vm.ensureConsent(scope);
              } else {
                unawaited(_vm.revokeConsentCommand.execute(scope));
              }
            },
          ),
        Divider(height: 1, color: C.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 2),
          child: Text(
            s.consentLogTitle,
            style: ts(12, c: C.slate, w: FontWeight.w700),
          ),
        ),
        if (log.isEmpty)
          SettingsHint(s.consentLogEmpty)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in log.take(8))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${e.stamp} · ${e.version} · '
                      '${e.granted ? s.consentActGrant : s.consentActRevoke}'
                      ' · ${_consentScopeName(s, e.scope)}',
                      style: ts(11, c: C.grey),
                    ),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 14, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: log.isEmpty
                  ? null
                  : () async {
                      await _vm.clearConsentLogCommand.execute();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.consentLogCleared)),
                      );
                    },
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text(s.consentLogClear, style: ts(12)),
            ),
          ),
        ),
        SettingsHint(s.consentLogClearHint),
      ],
    );
  }

  String _consentScopeName(S s, ConsentScope scope) {
    switch (scope) {
      case ConsentScope.internet:
        return s.consentScopeInternet;
      case ConsentScope.rf:
        return s.consentScopeRf;
      case ConsentScope.igate:
        return s.consentScopeIgate;
    }
  }

  String _tierRange(int index) {
    final tiers = st.smartTiers;
    if (index >= tiers.length) return '';
    final t = tiers[index];
    if (t.minSpeed <= 0) {
      final next = _nextMin(index);
      final seg = next == null ? '' : ' · < $next km/h';
      return '${S.of(context).tierIdleShort}$seg';
    }
    final next = _nextMin(index);
    return next == null
        ? '≥ ${t.minSpeed} km/h'
        : '${t.minSpeed}–${next - 1} km/h';
  }

  int? _nextMin(int index) {
    final tiers = st.smartTiers;
    if (index + 1 >= tiers.length) return null;
    return tiers[index + 1].minSpeed;
  }

  Widget _symCharIcon(String symbol, {double size = 30}) {
    final sym = symbol.isNotEmpty ? symbol : st.mySymbol;
    final png = AprsSym.iconAsset('/', sym);
    final Widget icon = Icon(
      aprsSymIcon(sym),
      size: size - 6,
      color: symbol.isEmpty ? C.slate : C.blue,
    );
    if (png == null) return icon;
    return Image.asset(
      png,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => icon,
    );
  }

  Widget _smartTierArea() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.speed_rounded, size: 15, color: C.blue),
              SizedBox(width: 6),
              Text(
                S.of(context).speedTierRules,
                style: ts(11, c: C.blue, w: FontWeight.w700),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => _vm.resetSmartTiers(),
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 13, color: C.slate),
                    SizedBox(width: 3),
                    Text(
                      S.of(context).restoreDefaults,
                      style: ts(10, c: C.slate),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2),
          Text(
            '${S.of(context).speedTierDesc}'
            '${S.of(context).speedTierShortIntervalWarn}',
            style: ts(9, c: C.slate),
          ),
          SizedBox(height: 6),
          for (int i = 0; i < st.smartTiers.length; i++) _tierRow(i),
          SizedBox(height: 2),
          if (st.smartTiers.length < 5)
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: _vm.addSmartTier,
                icon: Icon(Icons.add_rounded, size: 15, color: C.blue),
                label: Text(
                  S.of(context).addSpeedTier,
                  style: ts(11, c: C.blue),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: C.blue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Center(
                child: Text(
                  S.of(context).maxSpeedTiers,
                  style: ts(9, c: C.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tierRow(int index) {
    final t = st.smartTiers[index];
    final every = S.of(context).everyNSeconds('${t.intervalSec}');
    final parts = <String>[
      every,
      if (t.minDistM > 0) S.of(context).orMoveM('${t.minDistM}'),
      if (t.minTurnDeg > 0) S.of(context).orTurnDeg('${t.minTurnDeg}'),
    ];
    final whenReport = parts.join(' · ');
    return GestureDetector(
      onTap: () => _editTierSheet(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.3)),
        ),
        child: Row(
          children: [
            _symCharIcon(t.symbol, size: 26),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _tierRange(index),
                    style: ts(
                      11,
                      w: FontWeight.w700,
                      c: index == 0 ? C.slate : C.ink,
                    ),
                  ),
                  SizedBox(height: 1),
                  Text(
                    t.symbol.isEmpty
                        ? S.of(context).iconDefaultMySymbol
                        : S
                              .of(context)
                              .iconNamed(symName(S.of(context), t.symbol)),
                    style: ts(9, c: C.slate),
                  ),
                ],
              ),
            ),
            Text(
              whenReport,
              style: ts(11, c: C.blue, w: FontWeight.w700),
            ),
            SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );
  }

  InputDecoration _tierFieldDeco(String label) => InputDecoration(
    labelText: label,
    labelStyle: ts(11, c: C.slate),
    isDense: true,
    border: UnderlineInputBorder(borderSide: BorderSide(color: C.border)),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: C.blue, width: 1.5),
    ),
  );

  Future<void> _editTierSheet(int index) async {
    final tiers = st.smartTiers;
    if (index < 0 || index >= tiers.length) return;
    final isIdle = index == 0;
    final thCtrl = TextEditingController(text: '${tiers[index].minSpeed}');
    final ivCtrl = TextEditingController(text: '${tiers[index].intervalSec}');
    final dsCtrl = TextEditingController(text: '${tiers[index].minDistM}');
    final tnCtrl = TextEditingController(text: '${tiers[index].minTurnDeg}');
    final symNotifier = ValueNotifier<String>(tiers[index].symbol);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        void close() => Navigator.pop(ctx);
        return MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + sysBottomInset(ctx) + 10,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: C.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.speed_rounded, size: 18, color: C.blue),
                      SizedBox(width: 8),
                      Text(
                        isIdle
                            ? S.of(context).tierIdleTitle
                            : S.of(context).tierSpeedTitle,
                        style: ts(16, w: FontWeight.w700),
                      ),
                      Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: C.grey,
                        ),
                        onPressed: close,
                      ),
                    ],
                  ),
                  if (!isIdle)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: thCtrl,
                            keyboardType: TextInputType.number,
                            style: ts(13, w: FontWeight.w600),
                            decoration: _tierFieldDeco(
                              S.of(context).minSpeedKmh,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: ivCtrl,
                            keyboardType: TextInputType.number,
                            style: ts(13, w: FontWeight.w600),
                            decoration: _tierFieldDeco(
                              S.of(context).intervalSeconds,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Text(
                          S.of(context).idleTierDesc,
                          style: ts(11, c: C.slate),
                        ),
                        Spacer(),
                        Text(
                          S.of(context).intervalLabel,
                          style: ts(11, c: C.slate),
                        ),
                        SizedBox(width: 8),
                        SizedBox(
                          width: 84,
                          child: TextField(
                            controller: ivCtrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.right,
                            style: ts(13, w: FontWeight.w700),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Text(
                          S.of(context).unitSeconds,
                          style: ts(11, c: C.slate),
                        ),
                      ],
                    ),
                  SizedBox(height: 10),
                  TextField(
                    controller: dsCtrl,
                    keyboardType: TextInputType.number,
                    style: ts(13, w: FontWeight.w600),
                    decoration: _tierFieldDeco(S.of(context).tierMinDist),
                  ),
                  SizedBox(height: 4),
                  Text(
                    S.of(context).tierMinDistHint,
                    style: ts(10, c: C.grey, h: 1.3),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: tnCtrl,
                    keyboardType: TextInputType.number,
                    style: ts(13, w: FontWeight.w600),
                    decoration: _tierFieldDeco(S.of(context).tierMinTurn),
                  ),
                  SizedBox(height: 4),
                  Text(
                    S.of(context).tierMinTurnHint,
                    style: ts(10, c: C.grey, h: 1.3),
                  ),
                  SizedBox(height: 14),
                  Text(
                    S.of(context).pickBeaconIconDesc,
                    style: ts(10, c: C.slate),
                  ),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _symbolOpt(
                        ctx,
                        symNotifier,
                        '',
                        S.of(context).defaultLabel,
                      ),
                      for (final q in _smartQuickSymbols(S.of(context)))
                        _symbolOpt(
                          ctx,
                          symNotifier,
                          q.$1,
                          symName(S.of(context), q.$1),
                        ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      if (!isIdle)
                        TextButton.icon(
                          onPressed: () {
                            _vm.removeSmartTier(index);
                            close();
                          },
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: C.red,
                          ),
                          label: Text(
                            S.of(context).deleteThisTier,
                            style: ts(11, c: C.red),
                          ),
                        )
                      else
                        Text(
                          S.of(context).idleTierNotDeletable,
                          style: ts(10, c: C.grey),
                        ),
                      Spacer(),
                      OutlinedButton(
                        onPressed: close,
                        child: Text(S.of(context).cancel, style: ts(12)),
                      ),
                      SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          int? th = isIdle
                              ? 0
                              : int.tryParse(thCtrl.text.trim());
                          int? iv = int.tryParse(ivCtrl.text.trim());
                          String? err;
                          if (!isIdle && (th == null || th < 1)) {
                            err = S.of(context).errMinSpeedInt;
                          } else if (iv == null || iv < 5) {
                            err = S.of(context).errIntervalInt;
                          } else if (!isIdle && th != null) {
                            for (var i = 0; i < tiers.length; i++) {
                              if (i != index && tiers[i].minSpeed == th) {
                                err = S.of(context).errTierDuplicate;
                                break;
                              }
                            }
                          }
                          if (err != null) {
                            ScaffoldMessenger.of(ctx)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    err,
                                    style: ts(12, c: Colors.white),
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            return;
                          }
                          _vm.updateSmartTier(
                            index,
                            SmartBeaconTier(
                              minSpeed: th!,
                              intervalSec: iv!,
                              symbol: symNotifier.value,
                              minDistM: int.tryParse(dsCtrl.text.trim()) ?? 0,
                              minTurnDeg: int.tryParse(tnCtrl.text.trim()) ?? 0,
                            ),
                          );
                          close();
                        },
                        child: Text(S.of(context).save, style: ts(12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    thCtrl.dispose();
    ivCtrl.dispose();
    symNotifier.dispose();
  }

  Widget _symbolOpt(
    BuildContext ctx,
    ValueNotifier<String> sym,
    String symbol,
    String label,
  ) {
    return ValueListenableBuilder<String>(
      valueListenable: sym,
      builder: (ctx, cur, _) {
        final sel = cur == symbol;
        return GestureDetector(
          onTap: () => sym.value = symbol,
          child: Container(
            width: 76,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: sel ? C.blueBg : C.bgSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: sel ? C.blue : C.border,
                width: sel ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _symCharIcon(symbol, size: 26),
                SizedBox(height: 2),
                Text(
                  label,
                  style: ts(
                    9,
                    c: sel ? C.blue : C.slate,
                    w: sel ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _posSourceLabel(S s) {
    switch (st.positionSourceNow) {
      case PositionSourceNow.sim:
        return s.posSrcSim;
      case PositionSourceNow.spp:
        return s.posSrcSpp;
      case PositionSourceNow.garmin:
        return s.posSrcGarmin;
      case PositionSourceNow.phone:
        return s.posSrcPhone;
      case PositionSourceNow.none:
        return s.posSrcNone;
    }
  }

  Widget _locSourceCard({
    required String title,
    required IconData icon,
    required String desc,
    required bool selected,
    required VoidCallback onTap,
    Color? color,
    Color? bg,
  }) {
    final accent = color ?? C.green;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? (bg ?? accent.withValues(alpha: 0.10)) : C.bgSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : C.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: selected ? accent : C.slate),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ts(
                      12,
                      c: selected ? accent : C.ink,
                      w: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 1),
                  Text(desc, style: ts(9, c: C.slate)),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 16, color: accent),
          ],
        ),
      ),
    );
  }
}

class ConnectionSettingsPage extends StatelessWidget {
  final ConnectionSettingsViewModel? viewModel;
  final String? initialSection;
  const ConnectionSettingsPage({
    super.key,
    this.viewModel,
    this.initialSection,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<ConnectionSettingsViewModel>.value(
        value: vm,
        child: _ConnectionSettingsPageView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<ConnectionSettingsViewModel>(
      create: _createConnectionSettingsPageViewModel,
      child: _ConnectionSettingsPageView(initialSection: initialSection),
    );
  }
}

class _ConnectionSettingsPageView extends StatefulWidget {
  final String? initialSection;
  const _ConnectionSettingsPageView({this.initialSection});
  @override
  State<_ConnectionSettingsPageView> createState() =>
      _ConnectionSettingsPageState();
}

class _ConnectionSettingsPageState extends State<_ConnectionSettingsPageView> {
  late final TextEditingController _filterLat;
  late final TextEditingController _filterLng;
  late final TextEditingController _filterRadius;

  int _origFilterRadius = 300;
  bool _origFilterFollow = false;
  double _origFilterLat = 39.90;
  double _origFilterLng = 116.40;

  ConnectionSettingsViewModel get _vm =>
      context.read<ConnectionSettingsViewModel>();
  ConnectionSettingsState get st => _vm.state;

  @override
  void initState() {
    super.initState();
    _filterLat = TextEditingController(text: st.filterLat.toStringAsFixed(2));
    _filterLng = TextEditingController(text: st.filterLng.toStringAsFixed(2));
    _filterRadius = TextEditingController(text: '${st.filterRadius}');
    _origFilterRadius = st.filterRadius;
    _origFilterFollow = st.filterFollow;
    _origFilterLat = st.filterLat;
    _origFilterLng = st.filterLng;
  }

  @override
  void dispose() {
    _filterLat.dispose();
    _filterLng.dispose();
    _filterRadius.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) {
        _syncFilterControllers();
        return SettingsPageShell(
          title: S.of(context).connectionSettings2,
          subtitle: S.of(context).connectionSettingsSubtitle,
          icon: Icons.wifi_rounded,
          color: C.purple,
          initialSection: widget.initialSection,
          sections: [
            S.of(context).sourceGroupInternet,
            S.of(context).filter,
            if (st.tncOn) S.of(context).dataSourceTncDesc,
            if (st.audioOn)
              st.audioIsIcom
                  ? S.of(context).icomSwitchTitle(st.audioIcomModelId)
                  : S.of(context).dataSourceAudioDesc,
            if (st.pkwdwplOn) S.of(context).dataSourcePkwdwplDesc,
            S.of(context).msgRecvTitle,
            S.of(context).msgResend,
            S.of(context).receiveFilter,
          ],
          body: Column(
            children: [
              _linkEntries(),
              const SizedBox(height: 16),
              _filterCard(),
              const SizedBox(height: 16),
              SettingsHint(S.of(context).sourceMovedHint),
              const SizedBox(height: 6),
              if (st.tncOn) ...[_tncCard(), const SizedBox(height: 16)],
              if (st.audioOn) ...[_audioCard(), const SizedBox(height: 16)],
              if (st.pkwdwplOn) ...[_pkwdwplCard(), const SizedBox(height: 16)],
              const SizedBox(height: 16),
              SettingsSectionCard(
                title: S.of(context).msgRecvTitle,
                icon: Icons.forum_rounded,
                color: C.purple,
                children: [
                  SettingsSwitch(
                    S.of(context).msgRecvSsid,
                    value: st.acceptOtherSsidMsgs,
                    color: C.purple,
                    onChanged: _vm.setAcceptOtherSsidMsgs,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SettingsSectionCard(
                title: S.of(context).msgResend,
                icon: Icons.sync_rounded,
                color: C.blue,
                children: [
                  SettingsSwitch(
                    S.of(context).msgResend,
                    value: st.msgResend,
                    color: C.blue,
                    onChanged: _vm.setMsgResend,
                  ),
                  SettingsHint(S.of(context).msgResendTip),
                  if (st.msgResend) ...[
                    SettingsChoice<int>(
                      S.of(context).msgResendGap,
                      value: st.msgResendGapSec,
                      options: MessagingCoordinator.msgResendGapChoices,
                      labelOf: (v) => S.of(context).msgResendSeconds('$v'),
                      onChanged: _vm.setMsgResendGap,
                    ),
                    SettingsChoice<int>(
                      S.of(context).msgResendTimes,
                      value: st.msgResendTimes,
                      options: MessagingCoordinator.msgResendTimesChoices,
                      labelOf: (v) => S.of(context).msgResendCount('$v'),
                      onChanged: _vm.setMsgResendTimes,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _receivePrefCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _linkEntries() {
    final s = S.of(context);
    return SettingsSectionCard(
      title: s.sourceGroupInternet,
      subtitle: s.channelsSubtitle,
      icon: Icons.dns_rounded,
      color: C.purple,
      children: [
        SettingsLinkEntry(
          title: s.dataSourceAprsIs,
          subtitle: s.aprsIsEntryDesc,
          status: st.aprsServer.trim().isEmpty
              ? s.serverMissing
              : '${st.aprsServer.trim()}:${st.aprsPort}',
          up: st.aprsIsUp,
          on: st.aprsIsOn,
          onToggle: (v) => _vm.toggleSource(DeviceSources.aprsIs, v),
          icon: Icons.cloud_rounded,
          color: C.purple,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AprsIsServerPage())),
        ),
        if (tcpLinkPlatformSupported)
          SettingsLinkEntry(
            title: s.acnCardTitle,
            subtitle: s.acnOpenSettings,
            status: st.acnServer.trim().isEmpty
                ? s.serverMissing
                : '${st.acnServer.trim()}:${st.acnPort}',
            up: st.acnConnected,
            on: st.acnOn,
            onToggle: _vm.setAcnOn,
            icon: Icons.hub_rounded,
            color: C.purple,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AcnLinkPage())),
          ),
      ],
    );
  }

  Widget _connBanner() {
    final names = <String>[
      if (st.aprsIsOn) 'APRS-IS',
      if (st.acnOn) S.of(context).acnCardTitle,
      if (st.tncOn) S.of(context).dataSourceTnc,
      if (st.icomLanOn) S.of(context).icomLanTitle,
      if (st.audioDeviceOn) S.of(context).dataSourceAudio,
      if (st.pkwdwplOn) S.of(context).dataSourcePkwdwpl,
      if (st.nmeaGpsOn) S.of(context).dataSourceNmeaGps,
    ];
    final srcs = [
      if (st.aprsIsOn) DeviceSources.aprsIs,
      if (st.acnOn) DeviceSources.acn,
      if (st.tncOn) DeviceSources.tnc,
      if (st.icomLanOn) DeviceSources.audio,
      if (st.audioDeviceOn) DeviceSources.audio,
      if (st.pkwdwplOn) DeviceSources.pkwdwpl,
      if (st.nmeaGpsOn) DeviceSources.nmeaGps,
    ];
    bool posTxHas(String src) => src == DeviceSources.aprsIs
        ? st.posTxAprsIs
        : src == DeviceSources.acn
        ? st.posTxAcn
        : src == DeviceSources.tnc
        ? st.posTxTnc
        : src == DeviceSources.audio
        ? st.posTxAudio
        : src == DeviceSources.pkwdwpl
        ? st.posTxPkwdwpl
        : src == DeviceSources.nmeaGps && st.posTxNmeaGps;
    String mark(int i) {
      final tags = <String>[
        if (posTxHas(srcs[i])) S.of(context).dataSourceTxBadge,
        if (srcs[i] == st.dataSourceMsg && !posTxHas(srcs[i]))
          S.of(context).messages,
      ];
      return tags.isEmpty ? '' : '(${tags.join('·')})';
    }

    final srcLabel = names.isEmpty
        ? 'APRS-IS'
        : (names.length == 1
              ? names.first
              : names
                    .asMap()
                    .entries
                    .map((e) => '${e.value}${mark(e.key)}')
                    .join(' + '));
    final col = st.connected
        ? C.green
        : st.connecting
        ? C.blue
        : C.red;
    final bg = st.connected
        ? C.greenBg
        : st.connecting
        ? C.blueBg
        : C.redBg;
    final icon = st.connected
        ? Icons.check_circle_rounded
        : st.connecting
        ? Icons.sync_rounded
        : Icons.cloud_off_rounded;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: col, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  st.connected
                      ? '${S.of(context).connected} $srcLabel'
                      : st.connecting
                      ? S.of(context).connecting
                      : S.of(context).disconnected,
                  style: ts(13, c: col, w: FontWeight.w700),
                ),
                Text(
                  localizedConnectionInfo(context, st.connInfo),
                  style: ts(11, c: col.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          IconButton(
            icon: Icon(
              st.connected
                  ? Icons.stop_circle_outlined
                  : Icons.play_circle_outline,
              color: st.connected ? C.red : C.green,
            ),
            onPressed: _vm.toggleConnect,
          ),
        ],
      ),
    );
  }

  Widget _tncCard() {
    final name = st.tncDeviceLabel;
    return SettingsSectionCard(
      title: S.of(context).connectionCard2,
      subtitle: S.of(context).dataSourceTncDesc,
      icon: Icons.settings_input_antenna_rounded,
      color: C.purple,
      children: [
        _connBanner(),
        Divider(height: 1, color: C.border),
        SettingsRow2(
          S.of(context).tncBoundDevice,
          name ?? S.of(context).tncNotBound,
          valueColor: name == null ? C.grey : C.ink,
        ),
        if (st.tncConnected)
          SettingsRow2(
            S.of(context).connection,
            S.of(context).tncStats('${st.tncRxFrames}', '${st.tncTxFrames}'),
          ),
        SettingsRow2(
          S.of(context).kissRfBeacon,
          st.tncRfBeacon
              ? S.of(context).tncSwitchOn
              : S.of(context).tncSwitchOff,
          valueColor: st.tncRfBeacon ? C.green : C.grey,
        ),
        SettingsHint(S.of(context).connTncSourceHint),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: SettingsActionButton(
            label: S.of(context).kissParamsTitle,
            icon: Icons.tune_rounded,
            kind: SettingsActionKind.secondary,
            color: C.indigo,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DeviceSettingsPage()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _audioCard() {
    final isIcom = st.audioIsIcom;
    return SettingsSectionCard(
      title: isIcom
          ? S.of(context).icomSwitchTitle(st.audioIcomModelId)
          : S.of(context).connectionCard2,
      subtitle: isIcom
          ? S.of(context).icomLanHint
          : S.of(context).dataSourceAudioDesc,
      icon: isIcom ? Icons.wifi_tethering_rounded : Icons.graphic_eq_rounded,
      color: C.cyan,
      children: [
        _connBanner(),
        Divider(height: 1, color: C.border),
        SettingsRow2(
          isIcom ? S.of(context).icomLanAddr : S.of(context).audioBackend,
          isIcom
              ? '${st.audioIcomHost}:${st.audioIcomControlPort}'
              : st.audioBackendName,
        ),
        SettingsRow2(
          isIcom ? S.of(context).icomLinkPhase : S.of(context).audioSampleRate,
          isIcom
              ? icomPhaseLabel(
                  S.of(context),
                  st.hasAudioIcomPhaseLabel
                      ? st.audioIcomPhaseLabel
                      : (st.audioConnected
                            ? S.of(context).connected
                            : S.of(context).disconnected),
                )
              : '${st.audioSampleRate} Hz',
        ),
        if (st.connected)
          SettingsRow2(
            S.of(context).connection,
            S
                .of(context)
                .tncStats('${st.audioRxFrames}', '${st.audioTxFrames}'),
          ),
        SettingsRow2(
          S.of(context).kissRfBeacon,
          st.audioRfBeacon
              ? S.of(context).tncSwitchOn
              : S.of(context).tncSwitchOff,
          valueColor: st.audioRfBeacon ? C.green : C.grey,
        ),
        SettingsHint(
          isIcom
              ? S
                    .of(context)
                    .icomCardActive(
                      icomModelName(
                        S.of(context),
                        WlanRadioModel.fromId(st.audioIcomModelId),
                      ),
                    )
              : S.of(context).connAudioSourceHint,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: SettingsActionButton(
                  label: isIcom
                      ? S.of(context).icomLanTitle
                      : S.of(context).audioSettings,
                  icon: isIcom
                      ? Icons.wifi_tethering_rounded
                      : Icons.tune_rounded,
                  kind: SettingsActionKind.primary,
                  color: C.cyan,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => isIcom
                          ? const Ic705DevicePage()
                          : const AudioSettingsPage(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SettingsActionButton(
                  label: isIcom
                      ? S.of(context).audioSettings
                      : S.of(context).icomLanTitle,
                  icon: isIcom
                      ? Icons.tune_rounded
                      : Icons.wifi_tethering_rounded,
                  kind: SettingsActionKind.secondary,
                  color: C.cyan,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => isIcom
                          ? const AudioSettingsPage()
                          : const Ic705DevicePage(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pkwdwplCard() {
    return SettingsSectionCard(
      title: S.of(context).connectionCard2,
      subtitle: S.of(context).dataSourcePkwdwplDesc,
      icon: Icons.route_rounded,
      color: C.green,
      children: [
        _connBanner(),
        Divider(height: 1, color: C.border),
        SettingsRow2(
          S.of(context).tncBoundDevice,
          st.pkwdwplDeviceLabel ?? S.of(context).tncNotBound,
          valueColor: st.pkwdwplDeviceLabel == null ? C.grey : C.ink,
        ),
        SettingsRow2(
          S.of(context).connection,
          st.pkwdwplConnected
              ? S.of(context).pkwdwplStats('${st.pkwdwplRxFrames}')
              : S.of(context).disconnected,
          valueColor: st.pkwdwplConnected ? C.green : C.slate,
        ),
        SettingsRow2(
          S.of(context).dataSourcePkwdwpl,
          S.of(context).pkwdwplRxOnly,
          valueColor: C.orange,
        ),
        SettingsHint(S.of(context).dataSourcePkwdwplHint, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: SettingsActionButton(
            label: S.of(context).pkwdwplDeviceTitle,
            icon: Icons.tune_rounded,
            kind: SettingsActionKind.secondary,
            color: C.green,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PkwdwplDevicePage()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterCard() {
    return SettingsSectionCard(
      title: S.of(context).filter,
      subtitle: S.of(context).settingsFilterSubtitle,
      icon: Icons.filter_alt_rounded,
      color: C.cyan,
      children: [
        SettingsSwitch(
          S.of(context).filterCenterFollows,
          value: st.filterFollow,
          color: C.cyan,
          onChanged: _vm.setFilterFollow,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _filterLat,
                  enabled: !st.filterFollow,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: ts(12),
                  onChanged: (v) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: S.of(context).latitude,
                    hintStyle: ts(12, c: C.grey),
                    isDense: true,
                    filled: true,
                    fillColor: C.bgSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _filterLng,
                  enabled: !st.filterFollow,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: ts(12),
                  onChanged: (v) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: S.of(context).longitude,
                    hintStyle: ts(12, c: C.grey),
                    isDense: true,
                    filled: true,
                    fillColor: C.bgSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _centerButton(),
        SettingsInput(
          S.of(context).filterRadius,
          _filterRadius,
          tip: S.of(context).radiusTip,
          onChanged: (v) {
            setState(() {});
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in [50, 100, 200, 500, 1000, 2000])
                GestureDetector(
                  onTap: () {
                    _filterRadius.text = '$r';
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _filterRadius.text == '$r' ? C.cyanBg : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _filterRadius.text == '$r' ? C.cyan : C.border,
                        width: _filterRadius.text == '$r' ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '$r km',
                      style: ts(
                        11,
                        c: _filterRadius.text == '$r' ? C.cyan : C.slate,
                        w: _filterRadius.text == '$r'
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: C.cyan,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                final r = int.tryParse(_filterRadius.text);
                if (r == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.of(context).invalidCoords)),
                  );
                  return;
                }
                if (st.filterFollow) {
                  _vm.setFilter(st.filterLat, st.filterLng, r);
                } else {
                  final lat = double.tryParse(_filterLat.text);
                  final lng = double.tryParse(_filterLng.text);
                  if (lat == null || lng == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(S.of(context).invalidCoords)),
                    );
                    return;
                  }
                  _vm.setFilter(lat, lng, r);
                  _filterLat.text = st.filterLat.toStringAsFixed(4);
                  _filterLng.text = st.filterLng.toStringAsFixed(4);
                }
                _filterRadius.text = '${st.filterRadius}';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      S
                          .of(context)
                          .filterSavedRadius(
                            S.of(context).filterSaved,
                            st.filterRadius,
                          ),
                    ),
                    backgroundColor: C.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.save_rounded, size: 16),
              label: Text(
                S.of(context).saveAndApply,
                style: ts(13, c: Colors.white, w: FontWeight.w700),
              ),
            ),
          ),
        ),
        SettingsHint('${S.of(context).filterRule}: ${st.filterString}'),
      ],
    );
  }

  Widget _centerButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      child: SizedBox(
        width: double.infinity,
        height: 38,
        child: OutlinedButton.icon(
          onPressed: _useMyLocationAsCenter,
          icon: const Icon(Icons.my_location_rounded, size: 15),
          label: Text(
            S.of(context).useMyLocation,
            style: ts(12, w: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: C.blue,
            side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: ts(12, w: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  void _useMyLocationAsCenter() {
    final lat = st.myLat;
    final lng = st.myLng;
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).noFixYet)));
      return;
    }
    final r = int.tryParse(_filterRadius.text) ?? st.filterRadius;
    _filterLat.text = lat.toStringAsFixed(4);
    _filterLng.text = lng.toStringAsFixed(4);
    _filterRadius.text = '$r';
    _vm.setFilter(lat, lng, r);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          S
              .of(context)
              .filterSavedRadius(S.of(context).filterSaved, st.filterRadius),
        ),
        backgroundColor: C.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _receivePrefCard() {
    return SettingsSectionCard(
      title: S.of(context).receiveFilter,
      subtitle: S.of(context).settingsReceivePrefSubtitle,
      icon: Icons.public_rounded,
      color: C.cyan,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: C.purpleBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.blur_circular_rounded,
                      size: 16,
                      color: C.purple,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).receiveOthers,
                          style: ts(13, w: FontWeight.w700),
                        ),
                        SizedBox(height: 2),
                        Text(
                          S.of(context).receiveOthersDesc,
                          style: ts(11, c: C.grey),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: st.receiveOthers,
                    activeColor: C.purple,
                    onChanged: (v) => _vm.setReceiveOthers(v),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 16, color: C.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Row(
            children: [
              Icon(Icons.public_rounded, size: 15, color: C.cyan),
              SizedBox(width: 6),
              Text(
                '${S.of(context).receiveCountries} (${st.receiveCountries.length})',
                style: ts(12, c: C.cyan, w: FontWeight.w700),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => _showCountryDialog(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: C.cyanBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 13, color: C.cyan),
                      SizedBox(width: 3),
                      Text(
                        S.of(context).add,
                        style: ts(11, c: C.cyan, w: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.of(context).receiveCountryDesc, style: ts(10, c: C.grey)),
              SizedBox(height: 8),
              if (st.receiveCountries.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: C.bgSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: C.border, width: 0.6),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.public_off_rounded,
                        size: 20,
                        color: C.greyLight,
                      ),
                      SizedBox(height: 6),
                      Text(
                        S.of(context).countryUnrestricted,
                        style: ts(11, c: C.grey),
                      ),
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final code in List.of(st.receiveCountries))
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.cyanBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: C.cyan.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              StationCoordinator.countryNames[code] ?? code,
                              style: ts(11, c: C.cyan, w: FontWeight.w700),
                            ),
                            SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => _vm.removeReceiveCountry(code),
                              child: Icon(
                                Icons.close_rounded,
                                size: 12,
                                color: C.cyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showCountryDialog() {
    final entries = StationCoordinator.countryNames.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    showDialog(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            S.of(context).addCountry,
            style: ts(16, w: FontWeight.w700),
          ),
          content: SizedBox(
            width: 340,
            height: MediaQuery.of(context).size.height * 0.55,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final e in entries)
                  GestureDetector(
                    onTap: () {
                      _vm.addReceiveCountry(e.key);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: st.receiveCountries.contains(e.key)
                            ? C.cyanBg
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      margin: EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Icons.public_rounded, size: 16, color: C.cyan),
                          SizedBox(width: 10),
                          Text(e.value, style: ts(13, w: FontWeight.w600)),
                          Spacer(),
                          if (st.receiveCountries.contains(e.key))
                            Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: C.cyan,
                            ),
                          Text(' ${e.key}', style: ts(10, c: C.grey)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
            ),
          ],
        ),
      ),
    );
  }

  void _syncFilterControllers() {
    if (!st.filterFollow) return;
    final latText = st.filterLat.toStringAsFixed(4);
    final lngText = st.filterLng.toStringAsFixed(4);
    if (_filterLat.text != latText) _filterLat.text = latText;
    if (_filterLng.text != lngText) _filterLng.text = lngText;
  }
}

class DisplaySettingsPage extends StatelessWidget {
  final DisplaySettingsViewModel? viewModel;
  final String? initialSection;
  const DisplaySettingsPage({super.key, this.viewModel, this.initialSection});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<DisplaySettingsViewModel>.value(
        value: vm,
        child: _DisplaySettingsPageView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<DisplaySettingsViewModel>(
      create: _createDisplaySettingsPageViewModel,
      child: _DisplaySettingsPageView(initialSection: initialSection),
    );
  }
}

class _DisplaySettingsPageView extends StatefulWidget {
  final String? initialSection;
  const _DisplaySettingsPageView({this.initialSection});
  @override
  State<_DisplaySettingsPageView> createState() => _DisplaySettingsPageState();
}

class _DisplaySettingsPageState extends State<_DisplaySettingsPageView> {
  DisplaySettingsViewModel get _vm => context.read<DisplaySettingsViewModel>();
  DisplaySettingsState get st => _vm.state;

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) => SettingsPageShell(
        title: S.of(context).displaySettings2,
        subtitle: S.of(context).settingsSubtitle,
        icon: Icons.palette_rounded,
        color: C.cyan,
        initialSection: widget.initialSection,
        sections: [S.of(context).all, S.of(context).map],
        body: Column(
          children: [
            SettingsSectionCard(
              title: S.of(context).all,
              subtitle: S.of(context).settingsGeneralSubtitle,
              icon: Icons.display_settings_rounded,
              color: C.cyan,
              children: [
                SettingsSwitch(
                  S.of(context).darkMode,
                  value: st.darkMode,
                  color: C.slate,
                  onChanged: (v) => _vm.setDarkMode(v),
                ),
                SettingsSwitch(
                  S.of(context).weatherWidget,
                  value: st.weatherEnabled,
                  color: C.cyan,
                  onChanged: (v) => _vm.setWeatherEnabled(v),
                ),
                SettingsSwitch(
                  S.of(context).noticeTitle,
                  value: st.noticeBanner,
                  color: C.cyan,
                  onChanged: (v) => _vm.setNoticeBanner(v),
                ),
                _themeColorSelector(),
                if (ThemeController.instance.active.overridesColor('primary'))
                  SettingsHint(
                    S.of(context).themeFixedPrimary,
                    color: C.orange,
                  ),
                _uiMaterialSelector(),
                SettingsSwitch(
                  S.of(context).autoPerf,
                  value: st.autoPerfMode,
                  onChanged: _vm.setAutoPerfMode,
                ),
                SettingsHint(S.of(context).autoPerfHint),
                if (desktopTraySupported)
                  SettingsSwitch(
                    S.of(context).trayCloseToTray,
                    value: st.closeToTray,
                    color: C.slate,
                    onChanged: (v) => _vm.setCloseToTray(v),
                  ),
                _notifStyleSelector(),
                if (st.notifLiveUpdates) _notifLiveTextSelector(),
                _notifDiagRow(),
                _languageSelector(),
                _uiScaleSelector(),
                SettingsRow2(S.of(context).unit, S.of(context).metricUnits),
                SettingsRow2(S.of(context).grid, 'Maidenhead'),
                SettingsChoice<String>(
                  S.of(context).coordFormat,
                  value: st.coordFormat,
                  options: const ['dec', 'dm', 'dms'],
                  labelOf: (v) => switch (coordFormatOf(v)) {
                    CoordFormat.dec => S.of(context).coordFormatDec,
                    CoordFormat.dm => S.of(context).coordFormatDm,
                    CoordFormat.dms => S.of(context).coordFormatDms,
                  },
                  onChanged: _vm.setCoordFormat,
                ),
                _datumSelector(),
              ],
            ),
            SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).map,
              subtitle: S.of(context).settingsMapSubtitle,
              icon: Icons.map_rounded,
              color: C.blue,
              children: [
                _mapTypeSelector(),
                SettingsSwitch(
                  S.of(context).mapCenterCoord,
                  value: st.mapCenterCoord,
                  color: C.blue,
                  onChanged: (v) => _vm.setMapCenterCoord(v),
                ),
                SettingsSwitch(
                  S.of(context).onAirShowFriends,
                  value: st.onAirShowCard,
                  color: C.blue,
                  onChanged: _vm.setOnAirShowCard,
                ),
                if (!st.onAirShowCard)
                  SettingsHint(S.of(context).onAirShowFriendsHint),
                _heatLevelSelector(),
                SettingsSwitch(
                  S.of(context).mapLabelsAlways,
                  value: st.mapLabelsAlways,
                  color: C.blue,
                  onChanged: (v) => _vm.setMapLabelsAlways(v),
                ),
                SettingsChoice<int>(
                  S.of(context).mapRecent,
                  value: st.mapRecentHours,
                  options: const [1, 3, 6, 12, 24, 0],
                  labelOf: (v) => v == 0 ? S.of(context).all : '$v h',
                  onChanged: _vm.setMapRecentHours,
                ),
                SettingsNavRow(
                  title: S.of(context).offlineMap,
                  subtitle: S.of(context).offlineMapDesc,
                  icon: Icons.download_for_offline_rounded,
                  color: C.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OfflineMapPage()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeColorSelector() {
    const presetColors = [
      '2563EB',
      '16A34A',
      'E11D48',
      'EA580C',
      '7C3AED',
      '0E7490',
      '0EA5A4',
      'DB2777',
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).themeColor, style: ts(12, c: C.slate)),
          SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final hex in presetColors)
                GestureDetector(
                  onTap: () => _vm.setThemeColor(hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Color(0xFF000000 | int.parse(hex, radix: 16)),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: st.themeColor == hex ? C.ink : C.border,
                        width: st.themeColor == hex ? 2.5 : 1,
                      ),
                    ),
                    child: st.themeColor == hex
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                ),
              GestureDetector(
                onTap: () => _vm.setThemeColor(''),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: C.bgSoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: st.themeColor.isEmpty ? C.ink : C.border,
                      width: st.themeColor.isEmpty ? 2.5 : 1,
                    ),
                  ),
                  child: Icon(
                    Icons.restart_alt_rounded,
                    size: 16,
                    color: st.themeColor.isEmpty ? C.ink : C.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _notifStyleSelector() {
    final options = <(String, String, String)>[
      (
        'plain',
        S.of(context).notifStylePlain,
        S.of(context).notifStylePlainDesc,
      ),
      ('live', S.of(context).notifStyleLive, S.of(context).notifLiveHint),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).notifStyleTitle, style: ts(12, c: C.slate)),
          const SizedBox(height: 8),
          for (final (value, name, desc) in options)
            GestureDetector(
              onTap: () => _vm.setNotifStyle(value),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: st.notifStyle == value ? C.cyanBg : C.bgSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: st.notifStyle == value ? C.cyan : C.border,
                    width: st.notifStyle == value ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        st.notifStyle == value
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: st.notifStyle == value ? C.cyan : C.greyLight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: ts(
                              12,
                              c: st.notifStyle == value ? C.cyan : C.slate,
                              w: st.notifStyle == value
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(desc, style: ts(10, c: C.grey, h: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _notifLiveTextSelector() {
    final l = S.of(context);
    return SettingsChoice<String>(
      l.notifLiveTextTitle,
      value: st.notifLiveText,
      options: const [
        'default',
        'counts',
        'msgs',
        'near',
        'grid',
        'course',
        'speed',
        'alt',
        'hr',
        'batt',
        'trip',
        'beacon',
      ],
      labelOf: (v) {
        switch (v) {
          case 'counts':
            return l.notifLiveTextCounts;
          case 'msgs':
            return l.notifLiveTextMsgs;
          case 'near':
            return l.notifLiveTextNear;
          case 'grid':
            return l.notifLiveTextGrid;
          case 'course':
            return l.notifLiveTextCourse;
          case 'speed':
            return l.notifLiveTextSpeed;
          case 'alt':
            return l.notifLiveTextAlt;
          case 'hr':
            return l.notifLiveTextHr;
          case 'batt':
            return l.notifLiveTextBatt;
          case 'trip':
            return l.notifLiveTextTrip;
          case 'beacon':
            return l.notifLiveTextBeacon;
          default:
            return l.notifLiveTextDefault;
        }
      },
      onChanged: _vm.setNotifLiveText,
    );
  }

  Widget _notifDiagRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              S.of(context).notifDiagDesc,
              style: ts(10, c: C.grey, h: 1.3),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => _showNotifDiag(),
            icon: Icon(Icons.bug_report_rounded, size: 15, color: C.blue),
            label: Text(
              S.of(context).notifDiag,
              style: ts(11, w: FontWeight.w700, c: C.blue),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showNotifDiag() async {
    await _vm.notifDiagCommand.execute();
    if (!mounted) return;
    final result = _vm.notifDiagCommand.result;
    final text = result is Ok<String> ? result.value : '';
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.of(ctx).notifDiag),
        content: SelectableText(
          text.isEmpty ? S.of(ctx).iosFeatureUnsupported : text,
          style: mono(11),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.of(ctx).pop();
            },
            child: Text(S.of(ctx).copy),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(S.of(ctx).close),
          ),
        ],
      ),
    );
  }

  Widget _uiMaterialSelector() {
    final cur = uiMaterialOf(st.uiMaterial);
    final options = <(UiMaterial, String, String)>[
      (
        UiMaterial.none,
        S.of(context).uiMaterialOff,
        S.of(context).uiMaterialOffDesc,
      ),
      (
        UiMaterial.glass,
        S.of(context).uiMaterialGlass,
        S.of(context).uiMaterialGlassDesc,
      ),
      (
        UiMaterial.mica,
        S.of(context).uiMaterialMica,
        S.of(context).uiMaterialMicaDesc,
      ),
      (
        UiMaterial.glassFull,
        S.of(context).uiMaterialGlassFull,
        S.of(context).uiMaterialGlassFullDesc,
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).uiMaterial, style: ts(12, c: C.slate)),
          const SizedBox(height: 2),
          Text(S.of(context).uiMaterialDesc, style: ts(10, c: C.grey, h: 1.35)),
          const SizedBox(height: 8),
          for (final (m, name, desc) in options)
            GestureDetector(
              onTap: () => _vm.setUiMaterial(uiMaterialName(m)),
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cur == m ? C.cyanBg : C.bgSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: cur == m ? C.cyan : C.border,
                    width: cur == m ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      cur == m
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                      color: cur == m ? C.cyan : C.greyLight,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: ts(
                              12,
                              c: cur == m ? C.cyan : C.slate,
                              w: cur == m ? FontWeight.w700 : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(desc, style: ts(10, c: C.grey, h: 1.3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _materialSwatch(m),
                  ],
                ),
              ),
            ),
          if (ThemeController.instance.active.hasBackground)
            SettingsHint(S.of(context).uiMaterialBgHint, color: C.orange),
        ],
      ),
    );
  }

  Widget _materialSwatch(UiMaterial m) {
    final sigma = uiMaterialBlurOf(m);
    final alpha = uiMaterialAlphaOf(m);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 68,
        height: 40,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [C.materialAccent, C.materialBase],
                  ),
                ),
              ),
            ),
            Positioned(left: 6, top: 8, child: _swatchBar(C.blue, 34)),
            Positioned(left: 6, top: 18, child: _swatchBar(C.green, 22)),
            Positioned(left: 6, top: 28, child: _swatchBar(C.orange, 44)),
            if (m != UiMaterial.none)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: ColoredBox(color: C.white.withValues(alpha: alpha)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _swatchBar(Color c, double w) => Container(
    width: w,
    height: 6,
    decoration: BoxDecoration(
      color: c.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(2),
    ),
  );

  Widget _languageSelector() {
    final options = <(String, String)>[
      ('', S.of(context).languageSystem),
      ('zh', S.of(context).languageZh),
      ('zh_TW', S.of(context).languageZhTw),
      ('en', S.of(context).languageEn),
      ('ja', S.of(context).languageJa),
      ('id', S.of(context).languageId),
      ('es', S.of(context).languageEs),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).language, style: ts(12, c: C.slate)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (code, name) in options)
                GestureDetector(
                  onTap: () => _vm.setLocale(code),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: st.locale == code ? C.cyanBg : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: st.locale == code ? C.cyan : C.border,
                        width: st.locale == code ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (st.locale == code) ...[
                          Icon(Icons.check_rounded, size: 13, color: C.cyan),
                          SizedBox(width: 4),
                        ],
                        Text(
                          name,
                          style: ts(
                            12,
                            c: st.locale == code ? C.cyan : C.slate,
                            w: st.locale == code
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heatLevelSelector() {
    final labels = [
      S.of(context).heatLevelLow,
      S.of(context).heatLevelMid,
      S.of(context).heatLevelHigh,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).heatLevel, style: ts(12, c: C.slate)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < labels.length; i++)
                GestureDetector(
                  onTap: () => _vm.setHeatLevel(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: st.heatLevel == i
                          ? C.orange.withValues(alpha: 0.12)
                          : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: st.heatLevel == i ? C.orange : C.border,
                        width: st.heatLevel == i ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      labels[i],
                      style: ts(
                        12,
                        c: st.heatLevel == i ? C.orange : C.slate,
                        w: st.heatLevel == i
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _uiScaleSelector() {
    const presets = <double>[0.9, 1.0, 1.15, 1.3];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(S.of(context).uiScale, style: ts(12, c: C.slate)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: C.cyanBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${(st.uiScale * 100).round()}%',
                  style: ts(12, c: C.cyan, w: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: C.cyan,
              thumbColor: C.cyan,
              inactiveTrackColor: C.border,
              overlayColor: C.cyan.withValues(alpha: 0.12),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: st.uiScale,
              min: 0.85,
              max: 1.3,
              divisions: 18,
              label: '${(st.uiScale * 100).round()}%',
              onChanged: (v) => _vm.setUiScale(v),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in presets)
                GestureDetector(
                  onTap: () => _vm.setUiScale(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: st.uiScale == s ? C.cyanBg : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: st.uiScale == s ? C.cyan : C.border,
                        width: st.uiScale == s ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${(s * 100).round()}%',
                      style: ts(
                        12,
                        c: st.uiScale == s ? C.cyan : C.slate,
                        w: st.uiScale == s ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: C.border),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: C.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                S.of(context).reloadUi,
                style: ts(13, w: FontWeight.w600),
              ),
              onPressed: () {
                _vm.reloadUi();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(S.of(context).reloadDone),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapTypeSelector() {
    final groups = <String>[];
    for (final t in MapType.builtIn) {
      if (!groups.contains(t.group)) groups.add(t.group);
    }
    final custom = st.customMap;
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).mapType, style: ts(12, c: C.slate)),
          SizedBox(height: 8),
          for (final group in groups) ...[
            if (MapType.builtIn.any((t) => t.group == group)) ...[
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Text(
                  group == '高德'
                      ? S.of(context).domesticMaps
                      : group == '地形'
                      ? S.of(context).terrainGroup
                      : group == '天地图'
                      ? S.of(context).tiandituGroup
                      : S.of(context).internationalMaps,
                  style: ts(10, c: C.grey, w: FontWeight.w700),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in MapType.builtIn.where((t) => t.group == group))
                    GestureDetector(
                      onTap: () => _vm.setMapType(t.name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: st.mapType == t.name ? C.blue : C.bgSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: st.mapType == t.name ? C.blue : C.border,
                          ),
                        ),
                        child: Text(
                          t.label,
                          style: ts(
                            11,
                            c: st.mapType == t.name ? Colors.white : C.slate,
                            w: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
            ],
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (custom != null)
                ChoiceChip(
                  label: Text(custom.name, overflow: TextOverflow.ellipsis),
                  selected: st.mapType == custom.mapType.name,
                  onSelected: (_) => _vm.setMapType(custom.mapType.name),
                ),
              OutlinedButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => CustomMapSourceEditor(
                    source: custom,
                    onSave: (source) {
                      if (mounted) _vm.setCustomMap(source);
                    },
                  ),
                ),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(s.customMapEdit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datumSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Row(
        children: [
          Text(S.of(context).coordDisplay, style: ts(12, c: C.slate)),
          SizedBox(width: 12),
          Expanded(
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'wgs84', label: Text(S.of(context).wgs84)),
                ButtonSegment(value: 'gcj', label: Text(S.of(context).gcj02)),
              ],
              selected: {st.coordDatum},
              onSelectionChanged: (s) => _vm.setCoordDatum(s.first),
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(ts(11, w: FontWeight.w600)),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (s) =>
                      s.contains(WidgetState.selected) ? Colors.white : C.blue,
                ),
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected)
                      ? C.blue
                      : Colors.transparent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DeviceSettingsPage extends StatelessWidget {
  final String? initialSection;
  const DeviceSettingsPage({super.key, this.initialSection});

  @override
  Widget build(BuildContext context) =>
      DeviceOverviewPage(initialSection: initialSection);
}

class DataSettingsPage extends StatelessWidget {
  final DataSettingsViewModel? viewModel;
  final String? initialSection;
  const DataSettingsPage({super.key, this.viewModel, this.initialSection});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<DataSettingsViewModel>.value(
        value: vm,
        child: _DataSettingsPageView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<DataSettingsViewModel>(
      create: _createDataSettingsPageViewModel,
      child: _DataSettingsPageView(initialSection: initialSection),
    );
  }
}

class _DataSettingsPageView extends StatefulWidget {
  final String? initialSection;
  const _DataSettingsPageView({this.initialSection});
  @override
  State<_DataSettingsPageView> createState() => _DataSettingsPageState();
}

class _DataSettingsPageState extends State<_DataSettingsPageView> {
  DataSettingsViewModel get _vm => context.read<DataSettingsViewModel>();
  DataSettingsState get st => _vm.state;

  static const List<int> _dayOptions = [0, 3, 7, 14, 30, 60, 90, 180, 365];

  int _pruneDays = 0;

  late final TextEditingController _maxStations;
  late final TextEditingController _maxPackets;
  late final TextEditingController _maxTrackPts;
  late final TextEditingController _onlineWindow;

  @override
  void initState() {
    super.initState();
    _maxStations = TextEditingController(text: '${st.maxStations}');
    _maxPackets = TextEditingController(text: '${st.maxPackets}');
    _maxTrackPts = TextEditingController(text: '${st.maxTrackPts}');
    _onlineWindow = TextEditingController(text: '${st.onlineWindowMin}');
  }

  @override
  void dispose() {
    _maxStations.dispose();
    _maxPackets.dispose();
    _maxTrackPts.dispose();
    _onlineWindow.dispose();
    super.dispose();
  }

  Widget _storageCard() {
    return SettingsSectionCard(
      title: S.of(context).storageLimit,
      subtitle: S.of(context).storageLimitSubtitle,
      icon: Icons.sd_storage_rounded,
      color: C.slate,
      children: [
        SettingsInput(
          S.of(context).maxStations,
          _maxStations,
          tip: S.of(context).maxStationsTip,
          onChanged: (v) {
            final n = int.tryParse(v);
            if (n != null) _vm.setMaxStations(n);
          },
        ),
        SettingsInput(
          S.of(context).maxPackets,
          _maxPackets,
          tip: S.of(context).maxPacketsTip,
          onChanged: (v) {
            final n = int.tryParse(v);
            if (n != null) _vm.setMaxPackets(n);
          },
        ),
        SettingsInput(
          S.of(context).maxTrackPts,
          _maxTrackPts,
          tip: S.of(context).maxTrackPtsTip,
          onChanged: (v) {
            final n = int.tryParse(v);
            if (n != null) _vm.setMaxTrackPts(n);
          },
        ),
        SettingsInput(
          S.of(context).onlineWindow,
          _onlineWindow,
          tip: S.of(context).onlineWindowTip,
          onChanged: (v) {
            final n = int.tryParse(v);
            if (n != null) _vm.setOnlineWindowMin(n);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) => SettingsPageShell(
        title: S.of(context).dataMaintenance,
        subtitle: S.of(context).dataCatDesc,
        icon: Icons.storage_rounded,
        color: C.red,
        initialSection: widget.initialSection,
        sections: [
          S.of(context).storageLimit,
          S.of(context).chatRecords,
          S.of(context).stationList,
          S.of(context).pruneOldData,
          S.of(context).clearAllData,
          S.of(context).factoryReset,
          S.of(context).offlineMap,
        ],
        body: Column(
          children: [
            _storageCard(),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).chatRecords,
              subtitle: S.of(context).settingsChatManageSubtitle,
              icon: Icons.forum_rounded,
              color: C.purple,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _clearDataItem(
                        S.of(context).chatHistory,
                        S.of(context).nMessages('${st.messageCount}'),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SettingsInlineAction(
                          label: S.of(context).clearMessages,
                          icon: Icons.delete_sweep_rounded,
                          color: C.red,
                          onPressed: _confirmClearMessages,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).stationList,
              subtitle: S.of(context).stationListDesc,
              icon: Icons.sensors_rounded,
              color: C.green,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _clearDataItem(
                        S.of(context).stationList,
                        S.of(context).nItems('${st.stationCount}'),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SettingsInlineAction(
                          label: S.of(context).clearStations,
                          icon: Icons.delete_sweep_rounded,
                          color: C.red,
                          onPressed: st.stationCount == 0
                              ? null
                              : _confirmClearStations,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).pruneOldData,
              subtitle: S.of(context).pruneOldDataDesc,
              icon: Icons.delete_sweep_rounded,
              color: C.orange,
              children: [
                SettingsChoice<int>(
                  S.of(context).stationRetention,
                  value: _dayValue(st.stationRetentionDays),
                  options: _dayOptions,
                  labelOf: (v) => v <= 0
                      ? S.of(context).retentionDaysOff
                      : S.of(context).nDays('$v'),
                  tip: S.of(context).stationRetentionTip,
                  onChanged: (v) => _vm.setStationRetentionDays(v),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).pruneHint,
                        style: ts(11, c: C.grey, h: 1.4),
                      ),
                      const SizedBox(height: 12),
                      SettingsChoice<int>(
                        S.of(context).pruneWithin,
                        value: _pruneDays,
                        options: _dayOptions,
                        labelOf: (v) => v <= 0
                            ? S.of(context).prunePickDays
                            : S.of(context).nDays('$v'),
                        tip: S.of(context).pruneWithinTip,
                        onChanged: (v) => setState(() => _pruneDays = v),
                      ),
                      const SizedBox(height: 10),
                      SettingsActionButton(
                        label: _pruneDays <= 0
                            ? S.of(context).prunePickDays
                            : _vm.prunableStationCountFor(_pruneDays) == 0
                            ? S.of(context).pruneNone
                            : S
                                  .of(context)
                                  .prunePreview(
                                    '${_vm.prunableStationCountFor(_pruneDays)}',
                                  ),
                        icon: Icons.delete_sweep_rounded,
                        kind: SettingsActionKind.secondary,
                        color: C.orange,
                        onPressed: _pruneDays <= 0 ? null : _confirmPrune,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).clearAllData,
              subtitle: S.of(context).settingsClearDataSubtitle,
              icon: Icons.delete_forever_rounded,
              color: C.red,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.of(context).clearAllDataIntro, style: ts(13)),
                      SizedBox(height: 8),
                      _clearDataItem(
                        S.of(context).stationList,
                        S.of(context).nItems('${st.stationCount}'),
                      ),
                      _clearDataItem(
                        S.of(context).chatHistory,
                        S.of(context).nMessages('${st.messageCount}'),
                      ),
                      _clearDataItem(
                        S.of(context).groupChatLabel,
                        S.of(context).nItems('${st.chatGroupCount}'),
                      ),
                      _clearDataItem(
                        S.of(context).logs,
                        S.of(context).nMessages('${st.logCount}'),
                      ),
                      _clearDataItem(
                        S.of(context).packets,
                        S.of(context).nItems('${st.packetCount}'),
                      ),
                      SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: C.yellowBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: C.yellow,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                S.of(context).irreversibleKeepSettings,
                                style: ts(11, c: C.yellow, w: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14),
                      SettingsActionButton(
                        label: S.of(context).confirmClearAllData,
                        icon: Icons.delete_forever_rounded,
                        kind: SettingsActionKind.danger,
                        onPressed: () => _confirmClearAll(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).factoryReset,
              subtitle: S.of(context).factoryResetDesc,
              icon: Icons.settings_backup_restore_rounded,
              color: C.red,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.of(context).factoryResetIntro, style: ts(13)),
                      SizedBox(height: 8),
                      _clearDataItem(
                        S.of(context).factoryResetCallsign,
                        '${st.myFullCall}',
                      ),
                      _clearDataItem(S.of(context).factoryResetSettings, ''),
                      SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: C.redBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 14,
                              color: C.red,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                S.of(context).factoryResetWarn,
                                style: ts(11, c: C.red, w: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14),
                      SettingsActionButton(
                        label: S.of(context).factoryResetButton,
                        icon: Icons.settings_backup_restore_rounded,
                        kind: SettingsActionKind.danger,
                        onPressed: _confirmFactoryReset,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionCard(
              title: S.of(context).offlineMap,
              subtitle: S.of(context).offlineCacheUsageDesc,
              icon: Icons.download_for_offline_rounded,
              color: C.blue,
              children: [
                SettingsNavRow(
                  title: S.of(context).offlineRegions,
                  subtitle: S.of(context).offlineRegionsDesc,
                  icon: Icons.map_rounded,
                  color: C.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OfflineMapPage()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _clearDataItem(String label, String count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: C.grey),
          SizedBox(width: 8),
          Text(label, style: ts(12, c: C.slate)),
          Spacer(),
          Text(
            count,
            style: ts(11, c: C.grey, w: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _confirmClearMessages() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          S.of(context).clearMessages,
          style: ts(16, w: FontWeight.w700),
        ),
        content: Text(
          S.of(context).confirmDeleteMessages('${st.messageCount}'),
          style: ts(13, c: C.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            onPressed: () {
              _vm.clearMessages();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).chatRecordsCleared)),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: C.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              S.of(context).clear,
              style: ts(13, c: Colors.white, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClearStations() {
    final n = st.stationCount;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          S.of(context).clearStations,
          style: ts(16, w: FontWeight.w700),
        ),
        content: Text(
          S.of(context).clearStationsConfirm('$n'),
          style: ts(13, c: C.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            onPressed: () {
              _vm.clearStations();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(S.of(context).stationsCleared)),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: C.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              S.of(context).clear,
              style: ts(13, c: Colors.white, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  int _dayValue(int days) {
    if (days <= 0) return 0;
    var best = _dayOptions.first;
    var bestDiff = 1 << 30;
    for (final o in _dayOptions) {
      final d = (o - days).abs();
      if (d < bestDiff) {
        bestDiff = d;
        best = o;
      }
    }
    return best;
  }

  void _confirmPrune() {
    final days = _pruneDays;
    final n = _vm.prunableStationCountFor(days);
    if (n == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).pruneNone)));
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          S.of(context).pruneOldData,
          style: ts(16, w: FontWeight.w700),
        ),
        content: Text(
          S.of(context).pruneConfirm('$days', '$n'),
          style: ts(13, c: C.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            onPressed: () {
              final removed = _vm.pruneOldStations(days);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).pruneDone('$removed')),
                  backgroundColor: C.green,
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: C.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              S.of(context).clear,
              style: ts(13, c: Colors.white, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: C.red, size: 22),
            SizedBox(width: 8),
            Text(S.of(context).clearAllData, style: ts(16, w: FontWeight.w700)),
          ],
        ),
        content: Text(S.of(context).clearAllDataConfirm, style: ts(13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            onPressed: () {
              _vm.clearAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).allDataCleared),
                  backgroundColor: C.green,
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: C.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              S.of(context).confirmClear,
              style: ts(13, c: Colors.white, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmFactoryReset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: C.red, size: 22),
            SizedBox(width: 8),
            Text(S.of(context).factoryReset, style: ts(16, w: FontWeight.w700)),
          ],
        ),
        content: Text(
          S.of(context).factoryResetConfirm,
          style: ts(13, c: C.slate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _vm.factoryResetCommand.execute();
              if (!mounted) return;
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            style: FilledButton.styleFrom(
              backgroundColor: C.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              S.of(context).factoryResetButton,
              style: ts(13, c: Colors.white, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class AdvancedSettingsPage extends StatelessWidget {
  final AdvancedSettingsViewModel? viewModel;
  final String? initialSection;
  const AdvancedSettingsPage({super.key, this.viewModel, this.initialSection});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AdvancedSettingsViewModel>.value(
        value: vm,
        child: _AdvancedSettingsPageView(initialSection: initialSection),
      );
    }
    return ChangeNotifierProvider<AdvancedSettingsViewModel>(
      create: _createAdvancedSettingsPageViewModel,
      child: _AdvancedSettingsPageView(initialSection: initialSection),
    );
  }
}

class _AdvancedSettingsPageView extends StatefulWidget {
  final String? initialSection;
  const _AdvancedSettingsPageView({this.initialSection});
  @override
  State<_AdvancedSettingsPageView> createState() =>
      _AdvancedSettingsPageState();
}

class _AdvancedSettingsPageState extends State<_AdvancedSettingsPageView> {
  static const String _devCode = '134679';

  bool _labOpen = false;
  bool _gpsOpen = false;
  bool _devOpen = false;

  bool _devUnlocked = false;

  final _devCodeEntry = TextEditingController();
  final _devInput = TextEditingController();
  String? _devResult;

  AdvancedSettingsViewModel get _vm =>
      context.read<AdvancedSettingsViewModel>();
  AdvancedSettingsState get st => _vm.state;

  @override
  void dispose() {
    _devCodeEntry.dispose();
    _devInput.dispose();
    super.dispose();
  }

  void _toggleDev() {
    if (!_devUnlocked) {
      _devToast(S.of(context).devLockTip);
      return;
    }
    setState(() => _devOpen = !_devOpen);
  }

  Future<void> _unlockDev() async {
    if (_devUnlocked) {
      setState(() => _devOpen = !_devOpen);
      return;
    }
    final s = S.of(context);
    final input = _devCodeEntry..clear();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 20, color: C.purple),
            const SizedBox(width: 8),
            Text(s.devLockTitle, style: ts(15, w: FontWeight.w700)),
          ],
        ),
        content: TextField(
          controller: input,
          autofocus: true,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: InputDecoration(
            counterText: '',
            hintText: s.devLockTitle,
            hintStyle: ts(13, c: C.grey),
          ),
          style: ts(15, w: FontWeight.w700),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel, style: ts(13, c: C.slate)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, input.text),
            child: Text(
              s.confirm,
              style: ts(13, c: C.purple, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (!mounted || code == null) return;
    if (code.trim() != _devCode) {
      _devToast(s.devLockWrong);
      return;
    }
    setState(() {
      _devUnlocked = true;
      _devOpen = true;
    });
  }

  void _devToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildWeatherSim() {
    final wc = WeatherCenter.instance;
    final s = S.of(context);
    final options = <(String?, String, String, String)>[
      (null, s.weatherSimFollowLive, '--', '--'),
      ('100', s.wxClear, '26', '0'),
      ('101', s.wxCloudy, '24', '0'),
      ('104', s.wxOvercast, '22', '0'),
      ('305', s.wxLightRain, '20', '1.2'),
      ('306', s.wxModerateRain, '19', '6.5'),
      ('307', s.wxHeavyRain, '18', '14'),
      ('310', s.wxStormRain, '17', '32'),
      ('302', s.wxThunder, '22', '8'),
      ('400', s.wxSnow, '-2', '2'),
      ('501', s.wxFog, '16', '0'),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.ac_unit_rounded, size: 16, color: C.cyan),
              const SizedBox(width: 8),
              Text(
                S.of(context).weatherSimTitle,
                style: ts(11, c: C.slate, w: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (code, label, temp, precip) in options)
                GestureDetector(
                  onTap: () {
                    wc.setSimulation(
                      code,
                      text: label,
                      temp: temp,
                      precip: precip,
                    );
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: (wc.simIcon == code) ? C.cyanBg : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (wc.simIcon == code) ? C.cyan : C.border,
                      ),
                    ),
                    child: Text(
                      label,
                      style: ts(
                        11,
                        c: (wc.simIcon == code) ? C.cyan : C.slate,
                        w: (wc.simIcon == code)
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(S.of(context).weatherSimDesc, style: ts(9, c: C.grey)),
        ],
      ),
    );
  }

  void _confirmResetGuides() {
    showDialog(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            S.of(context).guideResetTitle,
            style: ts(16, w: FontWeight.w700),
          ),
          content: Text(
            S.of(context).guideResetConfirm,
            style: ts(13, c: C.slate, h: 1.6),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _vm.resetGuides();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(S.of(context).guideResetDone),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: C.ink,
                  ),
                );
              },
              child: Text(
                S.of(context).guideResetButton,
                style: ts(13, c: Colors.white, w: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmResetHonorSeen() {
    showDialog(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            S.of(context).honorResetTitle,
            style: ts(16, w: FontWeight.w700),
          ),
          content: Text(
            S.of(context).honorResetConfirm,
            style: ts(13, c: C.slate, h: 1.6),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                unawaited(resetHonorsAndRecheck());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      S.of(context).honorResetDone,
                      style: ts(12, c: Colors.white),
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: C.ink,
                  ),
                );
              },
              child: Text(
                S.of(context).honorResetButton,
                style: ts(13, c: Colors.white, w: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRestartOobe() {
    showDialog(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            S.of(context).restartWizardTitle,
            style: ts(16, w: FontWeight.w700),
          ),
          content: Text(
            S.of(context).restartWizardConfirm,
            style: ts(13, c: C.slate, h: 1.6),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.orange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _vm.restartOobe();
                Navigator.of(ctx).popUntil((r) => r.isFirst);
              },
              child: Text(
                S.of(context).restartWizardButton,
                style: ts(13, c: Colors.white, w: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsStateBuilder(
      state: _vm,
      builder: (context) => SettingsPageShell(
        title: S.of(context).advancedSettings2,
        subtitle: S.of(context).advancedDesc,
        icon: Icons.tune_rounded,
        color: C.slate,
        initialSection: widget.initialSection,
        sections: [
          S.of(context).advancedCat,
          S.of(context).gpsDebug,
          S.of(context).devDesc,
        ],
        body: Column(
          children: [
            SettingsFold(
              title: S.of(context).advancedCat,
              subtitle: S.of(context).settingsLabSubtitle,
              icon: Icons.science_rounded,
              color: C.cyan,
              open: _labOpen,
              onToggle: () => setState(() => _labOpen = !_labOpen),
              children: [
                SettingsSwitch(
                  S.of(context).allowLandscape,
                  value: st.labLandscape,
                  color: C.cyan,
                  onChanged: _vm.setLabLandscape,
                ),
                SettingsHint(S.of(context).labDesc),
                Divider(height: 1, color: C.border),
                SettingsSwitch(
                  S.of(context).agentMode,
                  value: AgentService.instance.config.enabled,
                  color: C.purple,
                  onChanged: (v) async {
                    _vm.setAgentEnabled(v);
                    if (mounted) setState(() {});
                  },
                ),
                if (!st.agentAllowed) SettingsHint(S.of(context).agentAuthHint),
                SettingsNavRow(
                  title: S.of(context).agentSettings,
                  subtitle: S.of(context).agentSettingsDesc,
                  icon: Icons.smart_toy_rounded,
                  color: C.purple,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AgentSettingsPage(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SettingsFold(
              title: S.of(context).gpsDebug,
              subtitle: S.of(context).gpsDebugDesc,
              icon: Icons.gps_fixed_rounded,
              color: C.green,
              open: _gpsOpen,
              onToggle: () => setState(() => _gpsOpen = !_gpsOpen),
              children: [
                SettingsSwitch(
                  S.of(context).gpsDebugRecord,
                  value: st.gpsDebugOn,
                  color: C.green,
                  onChanged: _vm.setGpsDebugOn,
                ),
                SettingsHint(S.of(context).gpsDebugHint),
                SettingsHint(S.of(context).gpsDebugPrivacy),
                SettingsNavRow(
                  title: S.of(context).gpsDebugOpen,
                  subtitle: S.of(context).gpsDebugDesc,
                  icon: Icons.article_rounded,
                  color: C.green,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GpsDebugPage()),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SettingsFold(
              title: S.of(context).devDesc,
              subtitle: _devUnlocked
                  ? S.of(context).settingsDevSubtitle
                  : S.of(context).devLockTip,
              icon: _devUnlocked
                  ? Icons.bug_report_rounded
                  : Icons.lock_outline_rounded,
              color: C.purple,
              open: _devOpen,
              onToggle: _toggleDev,
              onLongPress: _unlockDev,
              children: [
                SettingsSwitch(
                  S.of(context).simData,
                  value: st.devMode,
                  onChanged: _vm.setDevMode,
                ),
                Divider(height: 1, color: C.border),
                _buildWeatherSim(),
                SettingsRow2(
                  S.of(context).rxTx,
                  '${st.packetsRx} / ${st.packetsTx}',
                ),
                SettingsRow2(S.of(context).stationCount2, '${st.stationCount}'),
                SettingsRow2(
                  S.of(context).connection,
                  localizedConnectionInfo(context, st.connInfo),
                ),
                Divider(height: 1, color: C.border),
                InkWell(
                  onTap: () {
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => const LogPage()));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 16,
                          color: C.purple,
                        ),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).systemLog,
                          style: ts(12, c: C.slate, w: FontWeight.w600),
                        ),
                        Spacer(),
                        Text(
                          S.of(context).nMessages('${st.logCount}'),
                          style: ts(11, c: C.grey),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: C.border),
                InkWell(
                  onTap: () => _confirmRestartOobe(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 16,
                          color: C.orange,
                        ),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).restartWizard,
                          style: ts(12, c: C.slate, w: FontWeight.w600),
                        ),
                        Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: C.border),
                InkWell(
                  onTap: () => _confirmResetGuides(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 16,
                          color: C.purple,
                        ),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).guideResetRow,
                          style: ts(12, c: C.slate, w: FontWeight.w600),
                        ),
                        Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: C.border),
                InkWell(
                  onTap: () => _confirmResetHonorSeen(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          size: 16,
                          color: C.purple,
                        ),
                        SizedBox(width: 8),
                        Text(
                          S.of(context).honorResetRow,
                          style: ts(12, c: C.slate, w: FontWeight.w600),
                        ),
                        Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: C.border),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).packetParseTest,
                        style: ts(11, c: C.slate, w: FontWeight.w700),
                      ),
                      SizedBox(height: 6),
                      TextField(
                        controller: _devInput,
                        style: mono(11, c: C.ink),
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: S.of(context).pasteAprsPacketHint,
                          hintStyle: ts(11, c: C.grey),
                          filled: true,
                          fillColor: C.bgSoft,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final r = _vm.injectRawPacket(
                                  _devInput.text.trim(),
                                );
                                setState(() => _devResult = r);
                              },
                              icon: Icon(Icons.play_arrow_rounded, size: 16),
                              label: Text(S.of(context).parseAndApply),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.purple,
                                side: BorderSide(
                                  color: C.purple.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                textStyle: ts(11, w: FontWeight.w600),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _vm.clearPackets();
                                setState(
                                  () =>
                                      _devResult = S.of(context).clearedPackets,
                                );
                              },
                              icon: Icon(Icons.delete_sweep_rounded, size: 16),
                              label: Text(S.of(context).clearPackets),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.slate,
                                side: BorderSide(color: C.borderStrong),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                textStyle: ts(11, w: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_devResult != null) ...[
                        SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: C.greenBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _devResult!,
                            style: ts(11, c: C.green, w: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showStationIdentitySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.82,
        ),
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          12 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                const StationIdentityCard(full: false),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
