import 'package:flutter/foundation.dart';

import '../../../domain/repositories/location_picker_repository.dart';
import '../../../model/station.dart';
import '../../../utils/coord_format.dart';
import '../../../utils/geo.dart';
import '../../view_models/view_model.dart';

class LocationPickerState {
  final String call;
  final String mapType;
  final String coordDatum;
  final CoordFormat coordFmt;
  final bool tileCacheOn;
  final bool offlineOnly;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final double? pickedLat;
  final double? pickedLng;
  final String? pickedStation;

  const LocationPickerState({
    this.call = '',
    this.mapType = 'gaode',
    this.coordDatum = 'wgs84',
    this.coordFmt = CoordFormat.dec,
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.pickedLat,
    this.pickedLng,
    this.pickedStation,
  });

  bool get hasPicked => pickedLat != null && pickedLng != null;

  (double, double)? get picked =>
      hasPicked ? (pickedLat!, pickedLng!) : null;

  bool get hasMyFix => myHasFix && myLat != null && myLng != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationPickerState &&
          other.call == call &&
          other.mapType == mapType &&
          other.coordDatum == coordDatum &&
          other.coordFmt == coordFmt &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.pickedLat == pickedLat &&
          other.pickedLng == pickedLng &&
          other.pickedStation == pickedStation;

  @override
  int get hashCode => Object.hash(
        call,
        mapType,
        coordDatum,
        coordFmt,
        tileCacheOn,
        offlineOnly,
        myHasFix,
        myLat,
        myLng,
        pickedLat,
        pickedLng,
        pickedStation,
      );
}

class LocationPickerViewModel extends ViewModel<LocationPickerState> {
  LocationPickerViewModel({
    required this._repo,
    required this._call,
  }) : super(LocationPickerState(call: _call)) {
    _repo.addListener(_sync);
    _sync();
  }

  final LocationPickerRepository _repo;
  final String _call;
  double? _pickedLat;
  double? _pickedLng;
  String? _pickedStation;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = LocationPickerState(
      call: _call,
      mapType: _repo.mapType,
      coordDatum: _repo.coordDatum,
      coordFmt: _repo.coordFmt,
      tileCacheOn: _repo.tileCacheOn,
      offlineOnly: _repo.offlineOnly,
      myHasFix: _repo.myHasFix,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
      pickedLat: _pickedLat,
      pickedLng: _pickedLng,
      pickedStation: _pickedStation,
    );
    if (next == state) return;
    state = next;
  }

  void pickCoords(double lat, double lng) {
    if (_disposed) return;
    _pickedLat = lat;
    _pickedLng = lng;
    _pickedStation = null;
    _sync();
  }

  bool pickMyPosition() {
    if (_disposed) return false;
    if (!_repo.myHasFix || _repo.myLat == null || _repo.myLng == null) {
      return false;
    }
    _pickedLat = _repo.myLat;
    _pickedLng = _repo.myLng;
    _pickedStation = null;
    _sync();
    return true;
  }

  void pickStation(Station station) {
    if (_disposed) return;
    _pickedLat = station.lat;
    _pickedLng = station.lng;
    _pickedStation = station.call;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}

class StationPickerState {
  final String query;
  final int page;
  final int totalPages;
  final List<Station> pageItems;

  const StationPickerState({
    this.query = '',
    this.page = 0,
    this.totalPages = 0,
    this.pageItems = const <Station>[],
  });

  bool get hasQuery => query.isNotEmpty;

  bool get isEmpty => pageItems.isEmpty;

  bool get hasPagination => totalPages > 1;

  bool get canPrev => page > 0;

  bool get canNext => page < totalPages - 1;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationPickerState &&
          other.query == query &&
          other.page == page &&
          other.totalPages == totalPages &&
          listEquals(other.pageItems, pageItems);

  @override
  int get hashCode =>
      Object.hash(query, page, totalPages, Object.hashAll(pageItems));
}

class StationPickerViewModel extends ViewModel<StationPickerState> {
  StationPickerViewModel({
    required this._repo,
    this._pageSize = 20,
  }) : super(const StationPickerState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final LocationPickerRepository _repo;
  final int _pageSize;
  String _query = '';
  int _page = 0;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final myLat = _repo.myLat;
    final myLng = _repo.myLng;
    final q = _query.trim().toUpperCase();
    final filtered = _repo.stations.where((s) {
      if (q.isEmpty) return true;
      return s.call.toUpperCase().contains(q) ||
          s.alias.toUpperCase().contains(q);
    }).toList();
    if (q.isNotEmpty) {
      filtered.sort((a, b) => a.call.compareTo(b.call));
    } else if (myLat != null && myLng != null) {
      filtered.sort((a, b) => haversine(myLat, myLng, a.lat, a.lng)
          .compareTo(haversine(myLat, myLng, b.lat, b.lng)));
    } else {
      filtered.sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
    }

    final pages =
        filtered.isEmpty ? 0 : (filtered.length + _pageSize - 1) ~/ _pageSize;
    if (pages > 0 && _page >= pages) _page = pages - 1;
    if (_page < 0) _page = 0;
    final start = _page * _pageSize;
    final end = (start + _pageSize).clamp(0, filtered.length).toInt();
    final pageItems = List<Station>.unmodifiable(
      filtered.isEmpty ? const <Station>[] : filtered.sublist(start, end),
    );

    final next = StationPickerState(
      query: _query,
      page: _page,
      totalPages: pages,
      pageItems: pageItems,
    );
    if (next == state) return;
    state = next;
  }

  void setQuery(String query) {
    if (_disposed) return;
    _query = query;
    _page = 0;
    _sync();
  }

  void clearQuery() {
    if (_disposed) return;
    _query = '';
    _page = 0;
    _sync();
  }

  void prevPage() {
    if (_disposed || _page <= 0) return;
    _page--;
    _sync();
  }

  void nextPage() {
    if (_disposed || _page >= state.totalPages - 1) return;
    _page++;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
