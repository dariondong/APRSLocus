import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/domain/repositories/device_links_repository.dart';
import 'package:flutter/foundation.dart';

class FakeDeviceLinksRepository extends ChangeNotifier
    implements DeviceLinksRepository {
  @override
  bool icomLanOn = false;

  @override
  bool audioOn = false;

  @override
  bool tncOn = false;

  @override
  bool k10On = false;

  @override
  bool pkwdwplOn = false;

  @override
  bool nmeaGpsOn = false;

  @override
  final AudioLink audio = AudioLink();

  @override
  final TncLink tnc = TncLink();

  @override
  final K10Link k10 = K10Link();

  @override
  final PkwdwplLink pkwdwpl = PkwdwplLink();

  @override
  final NmeaGpsLink nmeaGps = NmeaGpsLink();

  @override
  final BoxLink box = BoxLink();
}
