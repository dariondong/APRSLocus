import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../map/map_links.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'my_panel_view_model.dart';

class MyPanel extends StatelessWidget {
  const MyPanel({super.key, this.viewModel});

  final MyPanelViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<MyPanelViewModel>.value(
        value: vm,
        child: const _MyPanelView(),
      );
    }
    return ChangeNotifierProvider<MyPanelViewModel>(
      create: (ctx) => MyPanelViewModel(
        location: ctx.read<LocationRepository>(),
        identity: ctx.read<IdentityRepository>(),
        beacon: ctx.read<BeaconRepository>(),
        links: ctx.read<DeviceLinksRepository>(),
        linkSource: ctx.read<LinkSourceRepository>(),
        stats: ctx.read<StationStatsRepository>(),
        ticker: ctx.read<TickerRepository>(),
      ),
      child: const _MyPanelView(),
    );
  }
}

class _MyPanelView extends StatelessWidget {
  const _MyPanelView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyPanelViewModel>();
    return ValueListenableBuilder<int>(
      valueListenable: vm.tick,
      builder: (context, _, _) => _body(context, vm),
    );
  }

  Widget _body(BuildContext context, MyPanelViewModel vm) {
    final st = vm.state;
    final fix = st.myPositionReportable;
    final locColor = fix
        ? C.green
        : st.locRunning
        ? C.blue
        : C.yellow;
    final connColor = st.connected
        ? C.green
        : st.connecting
        ? C.blue
        : C.slate;
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: C.blueBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.my_location_rounded, color: C.blue, size: 20),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      st.myCall,
                      style: ts(13, w: FontWeight.w700),
                    ),
                    Text(st.myPosStr, style: ts(9, c: C.grey)),
                  ],
                ),
              ),
              if (fix) Icon(Icons.gps_fixed_rounded, color: C.green, size: 18),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.grid_4x4_rounded, size: 12, color: C.grey),
              SizedBox(width: 4),
              Flexible(
                child: Text(
                  S.of(context).gridValue(st.myGrid),
                  style: ts(10, c: C.slate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Spacer(),
              Icon(Icons.speed_rounded, size: 12, color: C.grey),
              SizedBox(width: 4),
              Flexible(
                child: Text(
                  S.of(context).packetsPerMinute(st.packetsPerMin),
                  style: ts(10, c: C.slate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Row(
            children: [
              _dot(locColor),
              SizedBox(width: 6),
              Text(
                localizedLocationStatus(context, st.locationStatus),
                style: ts(11, c: locColor, w: FontWeight.w600),
              ),
              Spacer(),
              _dot(connColor),
              SizedBox(width: 6),
              Text(
                st.connected
                    ? S.of(context).connected
                    : S.of(context).demo,
                style: ts(
                  11,
                  c: st.connected ? C.green : C.slate,
                  w: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.timer_rounded, size: 12, color: C.grey),
              SizedBox(width: 4),
              Text(
                switch (st.beaconPhase) {
                  BeaconPhase.rfDisabled => S.of(context).beaconRfBeaconOff,
                  BeaconPhase.needConfirm => S.of(context).beaconNeedConfirm,
                  BeaconPhase.coarseFix => S.of(context).beaconCoarseFix,
                  BeaconPhase.coarseForced =>
                    S.of(context).beaconCoarseForcedNote,
                  _ => S.of(context).nextBeaconIn(st.nextBeaconIn),
                },
                style: ts(10,
                    c: (st.beaconNeedsRfEnable ||
                            st.beaconPhase == BeaconPhase.needConfirm ||
                            st.beaconPhase == BeaconPhase.coarseFix ||
                            st.beaconPhase == BeaconPhase.coarseForced)
                        ? C.orange
                        : C.slate),
              ),
              Spacer(),
              Icon(Icons.sync_rounded, size: 12, color: C.grey),
              SizedBox(width: 4),
              Text(
                S.of(context).beaconCount(st.beaconsSent),
                style: ts(10, c: C.slate),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (st.txSourceUp || st.pkwdwplOn) ...[
            if (!st.txSourceUp)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: C.orangeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.download_rounded, size: 13, color: C.orange),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        S.of(context).pkwdwplReadOnly,
                        style: ts(10, c: C.orange, w: FontWeight.w600),
                      ),
                    ),
                    Text(
                      S.of(context).beaconCount(st.pkwdwplRxFrames),
                      style: ts(10, c: C.slate, w: FontWeight.w600),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: st.beaconEnabled ? C.greenBg : C.greyBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      st.beaconEnabled
                          ? Icons.send_rounded
                          : Icons.notifications_off_rounded,
                      size: 13,
                      color: st.beaconEnabled ? C.green : C.grey,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        st.beaconEnabled
                            ? (st.smartBeaconEnabled
                                ? '自动上报中 · 智能分档(每 ${st.beaconIntervalNow}s)'
                                : '自动上报中 · 每 ${st.beaconIntervalNow}s')
                            : '位置未上报 · 仅接收',
                        style: ts(
                          10.5,
                          c: st.beaconEnabled ? C.green : C.slate,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 10),
          ],
          if (st.readOnlyMode || !st.hasSources)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(
                      st.hasSources
                          ? S.of(context).pkwdwplRxOnly
                          : S.of(context).offline,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.grey,
                      side: BorderSide(color: C.greyLight.withValues(alpha: 0.5)),
                      minimumSize: const Size(0, 44),
                      textStyle: ts(13, w: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            )
          else
            ReportActions(state: vm.beacon),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (st.myLat != null &&
                          st.myLng != null &&
                          st.myFullCall.isNotEmpty)
                      ? () => openOnAprsTv(context, st.myFullCall)
                      : null,
                  icon: const Icon(Icons.travel_explore_rounded, size: 15),
                  label: Text(S.of(context).viewOnAprsTv),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    textStyle: ts(12, w: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (st.myLat != null && st.myLng != null)
                      ? () => openOnOtherMaps(
                            context,
                            label: st.myFullCall,
                            lat: st.myLat!,
                            lng: st.myLng!,
                          )
                      : null,
                  icon: const Icon(Icons.map_rounded, size: 15),
                  label: Text(S.of(context).viewOnOtherMaps),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    textStyle: ts(12, w: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (st.hasSources) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: vm.toggleConnect,
                    icon: Icon(
                      st.connected
                          ? Icons.stop_circle_outlined
                          : (st.isIcomLanTx
                                ? Icons.wifi_tethering_rounded
                                : Icons.wifi_rounded),
                      size: 15,
                    ),
                    label: Text(
                      st.connected
                          ? S.of(context).disconnect
                          : st.connecting
                          ? S.of(context).connecting
                          : st.isIcomLanTx
                          ? '连接 ${st.icomLanModelId}'
                          : st.usingAudio
                          ? S.of(context).audioCaptureStart
                          : st.usingTnc
                          ? S.of(context).tncConnectAction
                          : S.of(context).connectAprsIs,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: st.connected ? C.red : C.blue,
                      side: BorderSide(
                        color: (st.connected ? C.red : C.blue).withValues(
                          alpha: 0.5,
                        ),
                      ),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      textStyle: ts(13, w: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: c,
      boxShadow: [BoxShadow(color: c.withValues(alpha: 0.5), blurRadius: 4)],
    ),
  );
}
