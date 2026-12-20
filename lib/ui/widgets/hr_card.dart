import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/repositories/health_repository.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import 'hr_card_view_model.dart';

class HrSettingsCard extends StatelessWidget {
  const HrSettingsCard({super.key, this.viewModel});

  final HrSettingsViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<HrSettingsViewModel>.value(
        value: vm,
        child: const _HrSettingsView(),
      );
    }
    return ChangeNotifierProvider<HrSettingsViewModel>(
      create: (ctx) => HrSettingsViewModel(
        health: ctx.read<HealthRepository>(),
      ),
      child: const _HrSettingsView(),
    );
  }
}

class _HrSettingsView extends StatelessWidget {
  const _HrSettingsView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<HrSettingsViewModel>();
    final st = context.watch<HrSettingsViewModel>().state;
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
                child: Text(
                  s.hrIncludeInBeacon,
                  style: ts(12, c: C.red, w: FontWeight.w700),
                ),
              ),
              Switch(
                value: st.beaconIncludeHr,
                onChanged: vm.setBeaconIncludeHr,
              ),
            ],
          ),
          if (st.beaconIncludeHr)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(s.hrIncludeHint, style: ts(10.5, c: C.grey, h: 1.5)),
            ),
          if (st.garminOn && st.garminFresh)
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
          if (!st.platformSupported || !st.supported)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(s.hrNotSupported, style: ts(11, c: C.orange, h: 1.5)),
            )
          else if (st.connected) ...[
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
                          s.hrConnected(st.deviceName ?? '--'),
                          style: ts(11.5, w: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          st.bpm == null
                              ? s.hrWaitReading
                              : '${st.bpm} bpm'
                                  '${st.batteryPct != null ? ' · 🔋${st.batteryPct}%' : ''}',
                          style: ts(
                            st.bpm == null ? 10.5 : 16,
                            w: FontWeight.w800,
                            c: st.bpm == null ? C.grey : C.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: vm.disconnect,
                    child: Text(s.hrDisconnect, style: ts(11, c: C.grey)),
                  ),
                  IconButton(
                    tooltip: s.hrForget,
                    icon: Icon(Icons.link_off_rounded, size: 16, color: C.grey),
                    onPressed: vm.clearDevice,
                  ),
                ],
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        st.scanning ? vm.stopScan : () => unawaited(vm.startScan()),
                    icon: Icon(
                      st.scanning
                          ? Icons.stop_circle_outlined
                          : Icons.bluetooth_searching_rounded,
                      size: 15,
                    ),
                    label: Text(
                      st.scanning ? s.hrScanning : s.hrSearch,
                      style: ts(11.5, w: FontWeight.w600),
                    ),
                  ),
                ),
                if (st.bleHrId.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => unawaited(vm.connectSaved()),
                    child: Text(s.hrConnect, style: ts(11.5, c: C.blue)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            for (final d in st.devices)
              InkWell(
                onTap: () => unawaited(vm.connectDevice(d)),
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
            if (st.scanning && st.devices.isEmpty)
              Text(s.hrScanning, style: ts(11, c: C.grey)),
            if (!st.scanning && st.devices.isEmpty && st.lastError.isEmpty)
              Text(s.hrNoDevice, style: ts(10.5, c: C.grey, h: 1.5)),
          ],
          if (st.lastError.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                st.lastError.startsWith('conflict:')
                    ? s.hrConflictWithTnc
                    : st.lastError,
                style: ts(10.5, c: C.orange, h: 1.5),
              ),
            ),
          if (st.platformSupported && st.supported)
            Text(s.hrStrapHint, style: ts(10, c: C.greyLight, h: 1.5)),
        ],
      ),
    );
  }
}
