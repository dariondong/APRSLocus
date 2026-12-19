import 'package:flutter/foundation.dart';

import '../radio/link/contracts/audio_link_contract.dart';
import '../radio/link/contracts/box_link_contract.dart';
import '../radio/link/contracts/k10_link_contract.dart';
import '../radio/link/contracts/nmea_gps_link_contract.dart';
import '../radio/link/contracts/pkwdwpl_link_contract.dart';
import '../radio/link/contracts/tnc_link_contract.dart';

abstract class DeviceLinksRepository implements Listenable {
  bool get icomLanOn;
  bool get audioOn;
  bool get tncOn;
  bool get k10On;
  bool get pkwdwplOn;
  bool get nmeaGpsOn;
  AudioLinkContract get audio;
  TncLinkContract get tnc;
  K10LinkContract get k10;
  PkwdwplLinkContract get pkwdwpl;
  NmeaGpsLinkContract get nmeaGps;
  BoxLinkContract get box;
}
