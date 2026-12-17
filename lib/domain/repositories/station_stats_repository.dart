import 'package:flutter/foundation.dart';
import '../../model/packet.dart';
import '../../model/station.dart';

abstract class StationStatsRepository implements Listenable {
  int get stationsVersion;
  int get packetsRx;
  int get packetsTx;
  int get rxPerMin;
  bool get receiveOthers;
  List<String> get receiveCountries;
  List<Station> get stations;
  List<Packet> get packets;
  bool stationAllowedFor(Station s);
  bool get myHasFix;
  double? get myLat;
  double? get myLng;
  bool get connected;
  int get maxStations;
}
