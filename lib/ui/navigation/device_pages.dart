import 'package:flutter/widgets.dart';

import '../scenes/devices/audio_page.dart';
import '../scenes/devices/box_device_page.dart';
import '../scenes/devices/ext_gps_device_page.dart';
import '../scenes/devices/ic705_device_page.dart';
import '../scenes/devices/k10_aprs_settings_page.dart';
import '../scenes/devices/k10_device_page.dart';
import '../widgets/k10_tx_card.dart';
import '../scenes/messages/messages_page.dart';
import '../scenes/devices/pkwdwpl_device_page.dart';
import '../scenes/devices/tnc_device_page.dart';

enum DeviceQuickPageKind { icomLan, audio, tnc, k10, pkwdwpl, nmeaGps, box }

Widget buildDeviceQuickPage(BuildContext context, DeviceQuickPageKind kind) {
  switch (kind) {
    case DeviceQuickPageKind.icomLan:
      return const Ic705DevicePage();
    case DeviceQuickPageKind.audio:
      return const AudioSettingsPage();
    case DeviceQuickPageKind.tnc:
      return const TncDevicePage();
    case DeviceQuickPageKind.k10:
      return const K10DevicePage();
    case DeviceQuickPageKind.pkwdwpl:
      return const PkwdwplDevicePage();
    case DeviceQuickPageKind.nmeaGps:
      return const ExtGpsDevicePage();
    case DeviceQuickPageKind.box:
      return const BoxDevicePage();
  }
}

Widget buildK10AprsSettingsPage(BuildContext context) =>
    const K10AprsSettingsPage();

Widget buildK10TxCard(BuildContext context) => const K10TxCard();

Widget buildK10InteropCard(BuildContext context) => const K10InteropCard();

Widget buildMessagesPage(BuildContext context) => const MessagesPage();
