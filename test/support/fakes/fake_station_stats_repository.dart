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
  void dispose() {
    _stationsController.close();
    super.dispose();
  }
}
