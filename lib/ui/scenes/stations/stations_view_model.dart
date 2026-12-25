import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/station/station_filter_matcher.dart';
import '../../../model/station.dart';
import '../../../model/station_filter.dart';
import '../../view_models/view_model.dart';

class StationsState {
  final int stationsVersion;
  final List<Station> stations;
  final StationFilter stationFilter;
  final String stationSort;
  final int online;
  final int moving;
  final int stoppedCount;
  final List<String> receiveCountries;
  final bool receiveOthers;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;

  const StationsState({
    this.stationsVersion = 0,
    this.stations = const [],
    this.stationFilter = const StationFilter(),
    this.stationSort = 'call',
    this.online = 0,
    this.moving = 0,
    this.stoppedCount = 0,
    this.receiveCountries = const [],
    this.receiveOthers = false,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
  });

  int get stationCount => stations.length;

  bool get hasMyStation => myHasFix;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationsState &&
          other.stationsVersion == stationsVersion &&
          other.stationFilter.key == stationFilter.key &&
          other.stationSort == stationSort &&
          other.online == online &&
          other.moving == moving &&
          other.stoppedCount == stoppedCount &&
          other.receiveOthers == receiveOthers &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          listEquals(other.receiveCountries, receiveCountries) &&
          listEquals(other.stations, stations);

  @override
  int get hashCode => Object.hash(
        stationsVersion,
        stationFilter.key,
        stationSort,
        online,
        moving,
        stoppedCount,
        receiveOthers,
        myHasFix,
        myLat,
        myLng,
        Object.hashAll(receiveCountries),
        Object.hashAll(stations),
      );
}

class StationsViewModel extends ViewModel<StationsState> {
  StationsViewModel({
    required StationStatsRepository stats,
    required StationDetailRepository detail,
    required TickerRepository ticker,
  })  : _stats = stats,
        _detail = detail,
        _ticker = ticker,
        super(const StationsState()) {
    _sources = <Listenable>{stats, detail};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _versionSub = _stats.stationsStream.listen(_onVersion);
    _sync();
  }

  final StationStatsRepository _stats;
  final StationDetailRepository _detail;
  final TickerRepository _ticker;
  late final Set<Listenable> _sources;
  late final StreamSubscription<int> _versionSub;
  bool _disposed = false;
  bool _active = true;
  bool _dirty = false;

  int _cacheVersion = -1;
  String _cacheKey = '';
  List<Station> _cacheList = const [];

  ValueListenable<int> get tick => _ticker.tick;

  void setActive(bool active, {bool notify = true}) {
    if (_active == active) return;
    _active = active;
    if (_active && _dirty) {
      _sync(notify: notify);
    }
  }

  void _onVersion(int _) {
    if (_disposed) return;
    _sync();
  }

  void _sync({bool notify = true}) {
    if (_disposed) return;
    if (!_active) {
      _dirty = true;
      return;
    }
    _dirty = false;
    final next = StationsState(
      stationsVersion: _stats.stationsVersion,
      stations: List<Station>.unmodifiable(_stats.stations),
      stationFilter: _stats.stationFilter,
      stationSort: _stats.stationSort,
      online: _stats.online,
      moving: _stats.moving,
      stoppedCount: _stats.stoppedCount,
      receiveCountries: List<String>.unmodifiable(_stats.receiveCountries),
      receiveOthers: _stats.receiveOthers,
      myHasFix: _stats.myHasFix,
      myLat: _stats.myLat,
      myLng: _stats.myLng,
    );
    if (next == state) return;
    if (notify) {
      state = next;
    } else {
      setStateSilent(next);
    }
  }

  void setFilter(StationFilter f) {
    _stats.setStationFilter(f);
    _sync();
  }

  void setSort(String value) {
    _stats.setStationSort(value);
    _sync();
  }

  void toggleFavorite(String call) => _detail.toggleFavorite(call);

  void focusOnMap(Station s) => _detail.focusOnMap(s);

  bool stationAllowedFor(Station s) => _stats.stationAllowedFor(s);

  List<Station> stationsFor(
    String query, {
    required bool Function(Station s, String q) matchesQuery,
    Station? huangyan,
  }) {
    final st = state;
    final q = query.trim().toLowerCase();
    final timeFiltered = st.stationFilter.range != 'all';
    final distanceKey = st.stationSort == 'distance' && st.hasMyStation
        ? '${st.myLat},${st.myLng}'
        : '';
    final key =
        '${st.stationsVersion}|${st.stationFilter.key}|${st.stationSort}|$q|${st.receiveCountries.join(',')}|${st.receiveOthers}|${huangyan?.call ?? ''}|${huangyan?.comment ?? ''}|$distanceKey';
    if (!timeFiltered &&
        key == _cacheKey &&
        st.stationsVersion == _cacheVersion) {
      return _cacheList;
    }
    final f = st.stationFilter;
    final hasFilter = !f.isEmpty;
    final hasQuery = q.isNotEmpty;
    var s = <Station>[];
    for (final station in st.stations) {
      if (!_stats.stationAllowedFor(station)) continue;
      if (hasFilter && !f.matches(station)) continue;
      if (hasQuery && !matchesQuery(station, q)) continue;
      s.add(station);
    }
    if (huangyan != null) s.add(huangyan);
    switch (st.stationSort) {
      case 'recent':
        s.sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
        break;
      case 'distance':
        if (st.hasMyStation) {
          final lat = st.myLat!;
          final lng = st.myLng!;
          final keyed = <(Station, double)>[
            for (final station in s) (station, station.distKm(lat, lng)),
          ]..sort((a, b) => a.$2.compareTo(b.$2));
          s = [for (final entry in keyed) entry.$1];
        }
        break;
      case 'status':
        s.sort((a, b) => b.status.index.compareTo(a.status.index));
        break;
      default:
        s.sort((a, b) => a.call.compareTo(b.call));
    }
    if (!timeFiltered) {
      _cacheKey = key;
      _cacheVersion = st.stationsVersion;
      _cacheList = List.unmodifiable(s);
    }
    return s;
  }

  @override
  void dispose() {
    _disposed = true;
    _versionSub.cancel();
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
