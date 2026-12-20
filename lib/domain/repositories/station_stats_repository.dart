import 'package:flutter/foundation.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/station_filter.dart';

class GeoRect {
  final double south, west, north, east;
  const GeoRect({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });
}

class StationPoint {
  final double lat, lng;
  const StationPoint(this.lat, this.lng);
}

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
  bool isRfHeard(Station s);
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
  int get maxTrackPts;
  void setMaxStations(int n);
  void setMaxPackets(int n);
  void setMaxTrackPts(int n);
  int get onlineWindowMin;
  void setOnlineWindowMin(int v);
  int get stationRetentionDays;
  void setStationRetentionDays(int n);
  int pruneOldStations([int? days]);
  int prunableStationCountFor(int days);
  void clearStations();
  double get filterLat;
  double get filterLng;
  int get filterRadius;
  bool get filterFollow;
  String get filterString;
  void setFilter(double lat, double lng, int radiusKm);
  void setFilterFollow(bool v);
  void addReceiveCountry(String code);
  void removeReceiveCountry(String code);
  bool get applyFilterToMap;
  void setApplyFilterToMap(bool v);
  Set<TypeGroup> get mapHiddenTypes;
  void toggleMapHiddenType(TypeGroup g);
  void clearMapHiddenTypes();
  bool get mapOnlyOnAir;
  void setMapOnlyOnAir(bool v);
  List<StationPoint> queryStationPoints({
    required GeoRect bounds,
    int recentHours = 0,
    bool Function(Station s)? where,
  });
}
