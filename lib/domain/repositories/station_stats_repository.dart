import 'package:flutter/foundation.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/station_filter.dart';

abstract class StationStatsRepository implements Listenable {
  int get stationsVersion;
  Stream<int> get stationsStream;
  int get packetsRx;
  int get packetsTx;
  int get rxPerMin;
  int get packetsPerMin;
  bool get receiveOthers;
  List<String> get receiveCountries;
  void setReceiveCountries(List<String> countries);
  void setReceiveOthers(bool v);
  List<Station> get stations;
  List<Packet> get packets;
  bool stationAllowedFor(Station s);
  bool get myHasFix;
  double? get myLat;
  double? get myLng;
  bool get connected;
  int get maxStations;
  int get maxPackets;
  int get online;
  int get moving;
  int get stoppedCount;
  StationFilter get stationFilter;
  void setStationFilter(StationFilter f);
  String get stationSort;
  void setStationSort(String v);
  bool addManualStation(String call);
}
