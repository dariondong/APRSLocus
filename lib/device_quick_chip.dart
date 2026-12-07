import 'package:flutter/material.dart';

import 'audio_page.dart';
import 'box_device_page.dart';
import 'ext_gps_device_page.dart';
import 'ic705_device_page.dart';
import 'k10_device_page.dart';
import 'map_rail.dart';
import 'pkwdwpl_device_page.dart';
import 'state.dart';
import 'theme.dart';
import 'tnc_device_page.dart';
import 'widgets.dart';

/// 主界面左上浮层列里的「已连接设备」快捷卡。
///
/// 只列真正连上的链路，点一下进对应设备页；没连的什么都不画，
/// 不摆一张常驻空卡占位置。
List<Widget> deviceQuickChips(BuildContext context, AppState st) {
  final s = S.of(context);
  final out = <Widget>[];

  void add({
    required IconData icon,
    required Color color,
    required String title,
    required String detail,
    required Widget page,
  }) {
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
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    );
  }

  if (st.icomLanOn && st.audio.connected) {
    add(
      icon: Icons.wifi_tethering_rounded,
      color: C.cyan,
      title: s.icomLanTitle,
      detail: st.audio.icomLanLink?.phaseLabel ?? s.connected,
      page: Ic705DevicePage(state: st),
    );
  } else if (st.audioOn && st.audio.connected) {
    add(
      icon: Icons.graphic_eq_rounded,
      color: C.cyan,
      title: s.audioSettings,
      detail: s.connected,
      page: AudioSettingsPage(state: st),
    );
  }
  if (st.tncOn && st.tnc.connected) {
    add(
      icon: Icons.bluetooth_rounded,
      color: C.indigo,
      title: s.tncDeviceTitle,
      detail: st.tnc.device?.label ?? s.connected,
      page: TncDevicePage(state: st),
    );
  }
  if (st.k10On && st.k10.connected) {
    add(
      icon: Icons.radio_rounded,
      color: C.orange,
      title: s.k10DeviceTitle,
      detail: st.k10.device?.label ?? s.connected,
      page: K10DevicePage(state: st),
    );
  }
  if (st.pkwdwplOn && st.pkwdwpl.connected) {
    add(
      icon: Icons.route_rounded,
      color: C.green,
      title: s.pkwdwplDeviceTitle,
      detail: st.pkwdwpl.device?.label ?? s.connected,
      page: PkwdwplDevicePage(state: st),
    );
  }
  if (st.nmeaGpsOn && st.nmeaGps.connected) {
    add(
      icon: Icons.gps_fixed_rounded,
      color: C.blue,
      title: s.extGpsDeviceTitle,
      detail: st.nmeaGps.device?.label ?? s.connected,
      page: ExtGpsDevicePage(state: st),
    );
  }
  if (st.box.config.enabled && st.box.connected) {
    add(
      icon: Icons.developer_board_rounded,
      color: C.indigo,
      title: s.boxDeviceTitle,
      detail: st.box.device?.name ?? s.connected,
      page: BoxDevicePage(state: st),
    );
  }
  return out;
}
