import 'package:flutter/material.dart';



import '../scenes/devices/garmin_page.dart';
import '../../state.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import '../../model/ble_hr_device.dart';
import '../../data/platform/ble_hr_service.dart';
import '../../model/garmin.dart';
import '../../data/network/garmin_track_service.dart';

class HrSettingsCard extends StatefulWidget {
  final AppState state;
  const HrSettingsCard({super.key, required this.state});

  @override
  State<HrSettingsCard> createState() => _HrSettingsCardState();
}

class _HrSettingsCardState extends State<HrSettingsCard> {
  BleHrService get _hr => widget.state.bleHr;

  @override
  void initState() {
    super.initState();
    _hr.ensureInit();
  }

  Future<void> _startScan() async {
    final ok = await _hr.requestPermissions();
    if (!ok) return;
    await _hr.startScan();
  }

  Future<void> _connect(BleHrDevice d) async {
    final ok = await _hr.connect(d);
    if (ok && mounted) {
      widget.state.setBleHrDevice(d.id, d.name.isEmpty ? d.id : d.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = widget.state;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final h = _hr;
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.favorite_rounded, size: 15, color: C.red),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(s.hrIncludeInBeacon,
                        style: ts(12, c: C.red, w: FontWeight.w700)),
                  ),
                  Switch(
                    value: st.beaconIncludeHr,
                    onChanged: st.setBeaconIncludeHr,
                  ),
                ],
              ),
              if (st.beaconIncludeHr)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(s.hrIncludeHint, style: ts(10.5, c: C.grey, h: 1.5)),
                ),
              if (st.garminOn && st.garmin.fresh)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: C.redBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      Icon(Icons.watch_rounded, size: 14, color: C.red),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          st.myHr == null
                              ? s.hrFromGarmin
                              : '${s.hrFromGarmin} · ${s.hrLineHr('${st.myHr} bpm')}',
                          style: ts(11, c: C.red, w: FontWeight.w600),
                        ),
                      ),
                    ]),
                  ),
                ),
              if (!h.platformSupported || !h.supported)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(s.hrNotSupported, style: ts(11, c: C.orange, h: 1.5)),
                )
              else if (h.connected) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: C.redBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.favorite_rounded, size: 18, color: C.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.hrConnected(h.deviceName ?? '--'),
                              style: ts(11.5, w: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              h.bpm == null
                                  ? s.hrWaitReading
                                  : '${h.bpm} bpm'
                                      '${h.batteryPct != null ? ' · 🔋${h.batteryPct}%' : ''}',
                              style: ts(
                                h.bpm == null ? 10.5 : 16,
                                w: FontWeight.w800,
                                c: h.bpm == null ? C.grey : C.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _hr.disconnect(),
                        child: Text(s.hrDisconnect, style: ts(11, c: C.grey)),
                      ),
                      IconButton(
                        tooltip: s.hrForget,
                        icon: Icon(Icons.link_off_rounded, size: 16, color: C.grey),
                        onPressed: () => st.clearBleHrDevice(),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: h.scanning ? () => _hr.stopScan() : _startScan,
                        icon: Icon(
                          h.scanning
                              ? Icons.stop_circle_outlined
                              : Icons.bluetooth_searching_rounded,
                          size: 15,
                        ),
                        label: Text(
                          h.scanning ? s.hrScanning : s.hrSearch,
                          style: ts(11.5, w: FontWeight.w600),
                        ),
                      ),
                    ),
                    if (st.bleHrId.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => _connect(
                          BleHrDevice(
                            id: st.bleHrId,
                            name: st.bleHrName,
                            rssi: 0,
                          ),
                        ),
                        child: Text(s.hrConnect, style: ts(11.5, c: C.blue)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                for (final d in h.devices)
                  InkWell(
                    onTap: () => _connect(d),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Icon(Icons.bluetooth_rounded, size: 15, color: C.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              d.name.isEmpty ? d.id : '${d.name}  (${d.id})',
                              style: ts(11.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text('${d.rssi} dBm', style: ts(10, c: C.grey)),
                        ],
                      ),
                    ),
                  ),
                if (h.scanning && h.devices.isEmpty)
                  Text(s.hrScanning, style: ts(11, c: C.grey)),
                if (!h.scanning && h.devices.isEmpty && h.lastError.isEmpty)
                  Text(s.hrNoDevice, style: ts(10.5, c: C.grey, h: 1.5)),
              ],
              if (h.lastError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    h.lastError.startsWith('conflict:')
                        ? s.hrConflictWithTnc
                        : h.lastError,
                    style: ts(10.5, c: C.orange, h: 1.5),
                  ),
                ),
              if (h.platformSupported && h.supported)
                Text(s.hrStrapHint, style: ts(10, c: C.greyLight, h: 1.5)),
            ],
          ),
        );
      },
    );
  }
}

class GarminTrackEntry extends StatelessWidget {
  final AppState state;
  const GarminTrackEntry({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final g = state.garmin;
        final sub = !state.garminOn
            ? (state.garminUrl.isEmpty ? s.garminUrlHint : state.garminUrl)
            : s.garminStats(
                '${g.forwarded}',
                g.lastFetchAt == null
                    ? '--'
                    : '${g.lastFetchAt!.hour.toString().padLeft(2, '0')}:'
                        '${g.lastFetchAt!.minute.toString().padLeft(2, '0')}',
              );
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => GarminTrackPage(state: state)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: state.garminOn ? C.greenBg : C.bgSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.watch_rounded,
                      size: 16, color: state.garminOn ? C.green : C.grey),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.garminCardTitle, style: ts(12, c: C.slate)),
                      const SizedBox(height: 1),
                      Text(
                        sub,
                        style: ts(10, c: state.garminOn ? C.green : C.greyLight),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
              ],
            ),
          ),
        );
      },
    );
  }
}
