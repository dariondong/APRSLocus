import 'package:flutter/material.dart';
import '../../../domain/beacon/beacon_phase.dart';

import '../map/map_links.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class MyPanel extends StatelessWidget {
  final AppState state;
  const MyPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: state.tick,
      builder: (context, _, _) => _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final fix = state.myPositionReportable;
    final locColor = fix
        ? C.green
        : state.loc.running
        ? C.blue
        : C.yellow;
    final connColor = state.connected
        ? C.green
        : state.connecting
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
                      state.myCall,
                      style: ts(13, w: FontWeight.w700),
                    ),
                    Text(state.myPosStr, style: ts(9, c: C.grey)),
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
                  S.of(context).gridValue(state.myGrid),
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
                  S.of(context).packetsPerMinute(state.packetsPerMin),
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
                localizedLocationStatus(context, state.locStatus),
                style: ts(11, c: locColor, w: FontWeight.w600),
              ),
              Spacer(),
              _dot(connColor),
              SizedBox(width: 6),
              Text(
                state.connected
                    ? S.of(context).connected
                    : S.of(context).demo,
                style: ts(
                  11,
                  c: state.connected ? C.green : C.slate,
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
                switch (state.beaconPhase) {
                  BeaconPhase.rfDisabled => S.of(context).beaconRfBeaconOff,
                  BeaconPhase.needConfirm => S.of(context).beaconNeedConfirm,
                  BeaconPhase.coarseFix => S.of(context).beaconCoarseFix,
                  BeaconPhase.coarseForced =>
                    S.of(context).beaconCoarseForcedNote,
                  _ => S.of(context).nextBeaconIn(state.nextBeaconIn),
                },
                style: ts(10,
                    c: (state.beaconNeedsRfEnable ||
                            state.beaconPhase == BeaconPhase.needConfirm ||
                            state.beaconPhase == BeaconPhase.coarseFix ||
                            state.beaconPhase == BeaconPhase.coarseForced)
                        ? C.orange
                        : C.slate),
              ),
              Spacer(),
              Icon(Icons.sync_rounded, size: 12, color: C.grey),
              SizedBox(width: 4),
              Text(
                S.of(context).beaconCount(state.beaconsSent),
                style: ts(10, c: C.slate),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (state.txSourceUp || state.pkwdwplOn) ...[
            if (!state.txSourceUp)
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
                      S.of(context)
                          .beaconCount(state.pkwdwpl.rxFrames),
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
                  color: state.beaconEnabled ? C.greenBg : C.greyBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      state.beaconEnabled
                          ? Icons.send_rounded
                          : Icons.notifications_off_rounded,
                      size: 13,
                      color: state.beaconEnabled ? C.green : C.grey,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        state.beaconEnabled
                            ? (state.smartBeaconEnabled
                                ? '自动上报中 · 智能分档(每 ${state.beaconIntervalNow}s)'
                                : '自动上报中 · 每 ${state.beaconIntervalNow}s')
                            : '位置未上报 · 仅接收',
                        style: ts(
                          10.5,
                          c: state.beaconEnabled ? C.green : C.slate,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 10),
          ],
          if (state.readOnlyMode)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(S.of(context).pkwdwplRxOnly),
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
            ReportActions(state: state),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (state.myLat != null &&
                          state.myLng != null &&
                          state.myFullCall.isNotEmpty)
                      ? () => openOnAprsTv(context, state.myFullCall)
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
                  onPressed: (state.myLat != null && state.myLng != null)
                      ? () => openOnOtherMaps(
                            context,
                            label: state.myFullCall,
                            lat: state.myLat!,
                            lng: state.myLng!,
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state.toggleConnect,
                  icon: Icon(
                    state.connected
                        ? Icons.stop_circle_outlined
                        : (state.isIcomLanTx
                            ? Icons.wifi_tethering_rounded
                            : Icons.wifi_rounded),
                    size: 15,
                  ),
                  label: Text(
                    state.connected
                        ? S.of(context).disconnect
                        : state.connecting
                        ? S.of(context).connecting
                        : state.isIcomLanTx
                        ? '连接 ${state.audio.config.icomLan.model.id}'
                        : state.usingAudio
                        ? S.of(context).audioCaptureStart
                        : state.usingTnc
                        ? S.of(context).tncConnectAction
                        : S.of(context).connectAprsIs,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: state.connected ? C.red : C.blue,
                    side: BorderSide(
                      color: (state.connected ? C.red : C.blue)
                          .withValues(alpha: 0.5),
                    ),
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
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
