import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/device_pages.dart';
import '../../domain/repositories/device_links_repository.dart';
import '../scenes/map/map_rail.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import 'device_quick_chip_view_model.dart';

List<Widget> deviceQuickChips(
  BuildContext context, {
  DeviceQuickChipViewModel? viewModel,
}) {
  final s = S.of(context);
  final ownsVm = viewModel == null;
  final vm = viewModel ??
      DeviceQuickChipViewModel(links: context.read<DeviceLinksRepository>());
  final items = vm.state.items;
  if (ownsVm) vm.dispose();
  final out = <Widget>[];

  for (final item in items) {
    final (
      IconData icon,
      Color color,
      String title,
      DeviceQuickPageKind page,
    ) = switch (item.kind) {
      DeviceQuickChipKind.icomLan => (
          Icons.wifi_tethering_rounded,
          C.cyan,
          s.icomLanTitle,
          DeviceQuickPageKind.icomLan,
        ),
      DeviceQuickChipKind.audio => (
          Icons.graphic_eq_rounded,
          C.cyan,
          s.audioSettings,
          DeviceQuickPageKind.audio,
        ),
      DeviceQuickChipKind.tnc => (
          Icons.bluetooth_rounded,
          C.indigo,
          s.tncDeviceTitle,
          DeviceQuickPageKind.tnc,
        ),
      DeviceQuickChipKind.k10 => (
          Icons.radio_rounded,
          C.orange,
          s.k10DeviceTitle,
          DeviceQuickPageKind.k10,
        ),
      DeviceQuickChipKind.pkwdwpl => (
          Icons.route_rounded,
          C.green,
          s.pkwdwplDeviceTitle,
          DeviceQuickPageKind.pkwdwpl,
        ),
      DeviceQuickChipKind.nmeaGps => (
          Icons.gps_fixed_rounded,
          C.blue,
          s.extGpsDeviceTitle,
          DeviceQuickPageKind.nmeaGps,
        ),
      DeviceQuickChipKind.box => (
          Icons.developer_board_rounded,
          C.indigo,
          s.boxDeviceTitle,
          DeviceQuickPageKind.box,
        ),
    };
    final detail = item.detail ?? s.connected;
    out.add(
      MapRailItem(
        icon: icon,
        iconColor: color,
        borderColor: color.withValues(alpha: 0.28),
        label: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ts(10.5, c: color, w: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              detail,
              style: ts(12, c: C.ink, w: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right_rounded, size: 16, color: C.grey),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (routeContext) => buildDeviceQuickPage(routeContext, page),
          ),
        ),
      ),
    );
  }
  return out;
}
