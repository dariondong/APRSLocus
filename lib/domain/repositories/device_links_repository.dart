import 'package:flutter/foundation.dart';

import '../../data/devices/audio_link.dart';
import '../../data/devices/box_link.dart';
import '../../data/devices/k10/k10_link.dart';
import '../../data/devices/nmea_gps_link.dart';
import '../../data/devices/pkwdwpl_link.dart';
import '../../data/devices/tnc_link.dart';

abstract class DeviceLinksRepository implements Listenable {
  bool get icomLanOn;
  bool get audioOn;
  bool get tncOn;
  bool get k10On;
  bool get pkwdwplOn;
  bool get nmeaGpsOn;
  AudioLink get audio;
  TncLink get tnc;
  K10Link get k10;
  PkwdwplLink get pkwdwpl;
  NmeaGpsLink get nmeaGps;
  BoxLink get box;
}
