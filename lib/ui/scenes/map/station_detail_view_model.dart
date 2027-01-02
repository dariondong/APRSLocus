import 'package:flutter/foundation.dart';

import '../../../domain/messaging/messaging_coordinator.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../model/aprs_telemetry.dart';
import '../../../model/packet.dart';
import '../../../model/satellite.dart';
import '../../../model/station.dart';
import '../../../utils/coord_format.dart';
import '../../view_models/view_model.dart';

class StationDetailState {
  final Station station;
  final List<Packet> recentPackets;
  final AprsTelemetry? telemetry;
  final List<Station> relatedStations;
  final bool subscribed;
  final bool favorite;
  final CoordFormat coordFmt;
  final bool connected;
  final bool hasMyStation;
  final double? myLat;
  final double? myLng;
  final int trendRangeSec;
  final int trackRev;
  final int telemetryRev;

  const StationDetailState({
    required this.station,
    this.recentPackets = const <Packet>[],
    this.telemetry,
    this.relatedStations = const <Station>[],
    this.subscribed = false,
    this.favorite = false,
    this.coordFmt = CoordFormat.dec,
    this.connected = false,
    this.hasMyStation = false,
    this.myLat,
    this.myLng,
    this.trendRangeSec = 1800,
    this.trackRev = 0,
    this.telemetryRev = 0,
  });

  SatQso? get satInfo => SatQso.decode(station.comment);

  double? get distanceKm =>
      hasMyStation && myLat != null && myLng != null
          ? station.distKm(myLat!, myLng!)
          : null;

  double? get bearingDeg =>
      hasMyStation && myLat != null && myLng != null
          ? station.bearingFrom(myLat!, myLng!)
          : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationDetailState &&
          identical(other.station, station) &&
          listEquals(other.recentPackets, recentPackets) &&
          identical(other.telemetry, telemetry) &&
          listEquals(other.relatedStations, relatedStations) &&
          other.subscribed == subscribed &&
          other.favorite == favorite &&
          other.coordFmt == coordFmt &&
          other.connected == connected &&
          other.hasMyStation == hasMyStation &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.trendRangeSec == trendRangeSec &&
          other.trackRev == trackRev &&
          other.telemetryRev == telemetryRev;

  @override
  int get hashCode => Object.hash(
        station,
        Object.hashAll(recentPackets),
        telemetry,
        Object.hashAll(relatedStations),
        subscribed,
        favorite,
        coordFmt,
        connected,
        hasMyStation,
        myLat,
        myLng,
        trendRangeSec,
        trackRev,
        telemetryRev,
      );
}

class StationDetailViewModel extends ViewModel<StationDetailState> {
  StationDetailViewModel({
    required this._repo,
    required Station station,
  }) : super(
          StationDetailState(
            station: station,
            favorite: station.favorite,
            trackRev: station.trackRev,
            telemetryRev: station.telemetryRev,
          ),
        ) {
    _repo.addListener(_sync);
    _sync();
  }

  final StationDetailRepository _repo;
  int _trendRangeSec = 1800;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final s = state.station;
    final pkt = List<Packet>.unmodifiable(
      _repo.packets.where((p) => p.src == s.call).take(5),
    );
    final telemetry = _repo.telemetryFor(s.call);
    final relatedList = _repo.stations
        .where((x) => x.baseCall == s.baseCall && x.call != s.call)
        .toList()
      ..sort((a, b) => a.call.compareTo(b.call));
    final related = List<Station>.unmodifiable(relatedList);
    final next = StationDetailState(
      station: s,
      recentPackets: pkt,
      telemetry: telemetry,
      relatedStations: related,
      subscribed: _repo.isSubscribedStation(s.call),
      favorite: s.favorite,
      coordFmt: _repo.coordFmt,
      connected: _repo.connected,
      hasMyStation: _repo.myStation != null,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
      trendRangeSec: _trendRangeSec,
      trackRev: s.trackRev,
      telemetryRev: s.telemetryRev,
    );
    if (next == state) return;
    state = next;
  }

  void setTrendRangeSec(int sec) {
    if (_disposed || _trendRangeSec == sec) return;
    _trendRangeSec = sec;
    _sync();
  }

  void sendMessage(String text) {
    final trimmed = text.trim();
    if (_disposed || trimmed.isEmpty) return;
    _repo.sendMessage(state.station.call, trimmed);
  }

  void focusOnMap() {
    if (_disposed) return;
    _repo.focusOnMap(state.station);
  }

  void toggleFavorite() {
    if (_disposed) return;
    _repo.toggleFavorite(state.station.call);
    _sync();
  }

  bool toggleSubscription() {
    if (_disposed) return false;
    final on = _repo.toggleStationSubscription(state.station.call);
    _sync();
    return on;
  }

  void removeStation() {
    if (_disposed) return;
    _repo.removeContact(state.station.call);
  }

  List<String> sharePartners() {
    final list = MessagingCoordinator.partnersOf(
      _repo.messages,
      _repo.chatGroups,
      _repo.stations,
    )..remove(state.station.call);
    return list;
  }

  bool shareLocationTo(String target) {
    if (_disposed) return false;
    final s = state.station;
    return _repo.sendLocation(target, s.lat, s.lng, asStation: s.call);
  }

  Station? findStationByCall(String call) {
    final upper = call.toUpperCase();
    for (final s in _repo.stations) {
      if (s.call.toUpperCase() == upper) return s;
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
