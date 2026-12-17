import 'dart:async';

import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:flutter/foundation.dart';

class FakeStationStatsRepository extends ChangeNotifier
    implements StationStatsRepository {
  void publish() => notifyListeners();

  final StreamController<int> _stationsController =
      StreamController<int>.broadcast();

  @override
  int stationsVersion = 0;

  @override
  int packetsRx = 0;

  @override
  int packetsTx = 0;

  @override
  int rxPerMin = 0;

  @override
  int packetsPerMin = 0;

  @override
  bool receiveOthers = false;

  @override
  List<String> receiveCountries = [];

  final List<List<String>> setReceiveCountriesCalls = [];
  final List<bool> setReceiveOthersCalls = [];

  @override
  void setReceiveCountries(List<String> countries) {
    setReceiveCountriesCalls.add(List<String>.from(countries));
    receiveCountries = List<String>.from(countries);
  }

  @override
  void setReceiveOthers(bool v) {
    setReceiveOthersCalls.add(v);
    receiveOthers = v;
  }

  @override
  List<Station> stations = [];

  @override
  List<Packet> packets = [];

  bool Function(Station)? allowed;

  @override
  bool stationAllowedFor(Station s) => allowed?.call(s) ?? true;

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  bool connected = false;

  @override
  int maxStations = 100;

  @override
  int maxPackets = 2000;

  @override
  int online = 0;

  @override
  int moving = 0;

  @override
  int stoppedCount = 0;

  @override
  StationFilter stationFilter = const StationFilter();

  @override
  String stationSort = 'call';

  @override
  Stream<int> get stationsStream => _stationsController.stream;

  void emitVersion(int version) {
    stationsVersion = version;
    _stationsController.add(version);
  }

  @override
  void setStationFilter(StationFilter f) {
    if (f.key == stationFilter.key) return;
    stationFilter = f;
    stationsVersion++;
    _stationsController.add(stationsVersion);
  }

  @override
  void setStationSort(String v) {
    if (v == stationSort) return;
    stationSort = v;
    notifyListeners();
  }

  final List<String> manualStations = [];

  @override
  bool addManualStation(String call) {
    manualStations.add(call);
    return true;
  }

  @override
  int maxTrackPts = 1000;

  @override
  int onlineWindowMin = 5;

  @override
  int stationRetentionDays = 0;

  @override
  double filterLat = 39.9042;

  @override
  double filterLng = 116.4074;

  @override
  int filterRadius = 300;

  @override
  bool filterFollow = true;

  @override
  String get filterString =>
      'r/${filterLat.toStringAsFixed(2)}/${filterLng.toStringAsFixed(2)}/$filterRadius';

  final List<String> calls = <String>[];
  int clearStationsCalls = 0;

  @override
  void setMaxStations(int n) {
    maxStations = n;
    calls.add('setMaxStations:$n');
    notifyListeners();
  }

  @override
  void setMaxPackets(int n) {
    maxPackets = n;
    calls.add('setMaxPackets:$n');
    notifyListeners();
  }

  @override
  void setMaxTrackPts(int n) {
    maxTrackPts = n;
    calls.add('setMaxTrackPts:$n');
    notifyListeners();
  }

  @override
  void setOnlineWindowMin(int v) {
    onlineWindowMin = v;
    calls.add('setOnlineWindowMin:$v');
    notifyListeners();
  }

  @override
  void setStationRetentionDays(int n) {
    stationRetentionDays = n;
    calls.add('setStationRetentionDays:$n');
    notifyListeners();
  }

  int pruneResult = 0;

  @override
  int prunableStationCountFor(int days) => pruneResult;

  @override
  int pruneOldStations([int? days]) {
    calls.add('pruneOldStations:${days ?? stationRetentionDays}');
    notifyListeners();
    return pruneResult;
  }

  @override
  void clearStations() {
    clearStationsCalls++;
    stations = [];
    notifyListeners();
  }

  @override
  void setFilter(double lat, double lng, int radiusKm) {
    filterLat = lat;
    filterLng = lng;
    filterRadius = radiusKm;
    calls.add('setFilter');
    notifyListeners();
  }

  @override
  void setFilterFollow(bool v) {
    filterFollow = v;
    calls.add('setFilterFollow:$v');
    notifyListeners();
  }

  @override
  void addReceiveCountry(String code) {
    receiveCountries = <String>[...receiveCountries, code];
    calls.add('addReceiveCountry:$code');
    notifyListeners();
  }

  @override
  void removeReceiveCountry(String code) {
    receiveCountries =
        receiveCountries.where((c) => c != code).toList();
    calls.add('removeReceiveCountry:$code');
    notifyListeners();
  }

  @override
  void dispose() {
    _stationsController.close();
    super.dispose();
  }
}
