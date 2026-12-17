import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../ui/scenes/devices/audio_page.dart';
import '../ui/scenes/devices/box_device_page.dart';
import '../ui/scenes/devices/ext_gps_device_page.dart';
import '../ui/scenes/devices/ic705_device_page.dart';
import '../ui/scenes/devices/k10_aprs_settings_page.dart';
import '../ui/scenes/devices/k10_device_page.dart';
import '../ui/scenes/devices/pkwdwpl_device_page.dart';
import '../ui/scenes/devices/tnc_device_page.dart';

enum DeviceQuickPageKind { icomLan, audio, tnc, k10, pkwdwpl, nmeaGps, box }

Widget buildDeviceQuickPage(BuildContext context, DeviceQuickPageKind kind) {
  final state = context.read<AppState>();
  switch (kind) {
    case DeviceQuickPageKind.icomLan:
      return Ic705DevicePage(state: state);
    case DeviceQuickPageKind.audio:
      return AudioSettingsPage(state: state);
    case DeviceQuickPageKind.tnc:
      return TncDevicePage(state: state);
    case DeviceQuickPageKind.k10:
      return K10DevicePage(state: state);
    case DeviceQuickPageKind.pkwdwpl:
      return PkwdwplDevicePage(state: state);
    case DeviceQuickPageKind.nmeaGps:
      return const ExtGpsDevicePage();
    case DeviceQuickPageKind.box:
      return BoxDevicePage(state: state);
  }
}

Widget buildK10AprsSettingsPage(BuildContext context) =>
    K10AprsSettingsPage(state: context.read<AppState>());
