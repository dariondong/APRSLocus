import 'package:flutter/foundation.dart';

import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_picker_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/strategy_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import '../../../model/chat_group.dart';
import '../../../model/station.dart';
import '../../../model/strategy_map.dart';
import '../../../utils/coord_format.dart';
import '../../view_models/view_model.dart';

String _teammateKey(List<Station> list) => list
    .map((s) =>
        '${s.call}|${s.lat.toStringAsFixed(5)}|${s.lng.toStringAsFixed(5)}|${s.course?.round()}')
    .join(',');

class StrategyMapState {
  final List<StrategyItem> items;
  final List<Station> teammates;
  final int ackPending;
  final String myCall;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final double? myCourse;
  final String mapType;
  final String coordDatum;
  final CoordFormat coordFmt;
  final bool tileCacheOn;
  final bool offlineOnly;

  const StrategyMapState({
    this.items = const <StrategyItem>[],
    this.teammates = const <Station>[],
    this.ackPending = 0,
    this.myCall = '',
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myCourse,
    this.mapType = 'gaode',
    this.coordDatum = 'wgs84',
    this.coordFmt = CoordFormat.dec,
    this.tileCacheOn = true,
    this.offlineOnly = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StrategyMapState &&
          listEquals(other.items, items) &&
          _teammateKey(other.teammates) == _teammateKey(teammates) &&
          other.ackPending == ackPending &&
          other.myCall == myCall &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myCourse == myCourse &&
          other.mapType == mapType &&
          other.coordDatum == coordDatum &&
          other.coordFmt == coordFmt &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        Object.hashAll(items),
        _teammateKey(teammates),
        ackPending,
        myCall,
        myHasFix,
        myLat,
        myLng,
        myCourse,
        mapType,
        coordDatum,
        coordFmt,
        tileCacheOn,
        offlineOnly,
      ]);
}

class StrategyMapViewModel extends ViewModel<StrategyMapState> {
  StrategyMapViewModel({
    required StrategyRepository strategy,
    required LocationPickerRepository map,
    required IdentityRepository identity,
    required LocationRepository location,
    required StationDetailRepository stationDetail,
    required TrackGroupRepository groups,
    required UiIntentRepository intent,
    required String groupCall,
  })  : _strategy = strategy,
        _map = map,
        _identity = identity,
        _location = location,
        _stationDetail = stationDetail,
        _groups = groups,
        _intent = intent,
        _gc = groupCall.toUpperCase(),
        super(const StrategyMapState()) {
    _sources = <Listenable>{strategy, map, location, groups, stationDetail};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final StrategyRepository _strategy;
  final LocationPickerRepository _map;
  final IdentityRepository _identity;
  final LocationRepository _location;
  final StationDetailRepository _stationDetail;
  final TrackGroupRepository _groups;
  final UiIntentRepository _intent;
  final String _gc;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  Station? get myStation => _stationDetail.myStation;

  void _sync() {
    if (_disposed) return;
    ChatGroup? group;
    for (final x in _groups.chatGroups) {
      if (x.groupCall.toUpperCase() == _gc) {
        group = x;
        break;
      }
    }
    final teammates = group == null
        ? const <Station>[]
        : _strategy.strategyTeammates(group);
    final next = StrategyMapState(
      items: List<StrategyItem>.unmodifiable(_strategy.strategyOf(_gc)),
      teammates: List<Station>.unmodifiable(teammates),
      ackPending: _strategy.strategyAckPending(_gc),
      myCall: _identity.myCall,
      myHasFix: _location.myHasFix,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myCourse: _location.myCourse,
      mapType: _map.mapType,
      coordDatum: _map.coordDatum,
      coordFmt: _map.coordFmt,
      tileCacheOn: _map.tileCacheOn,
      offlineOnly: _map.offlineOnly,
    );
    if (next == state) return;
    state = next;
  }

  void requestSnapshot() => _strategy.requestStrategySnapshot(_gc);

  bool putStrategy(
    StrategyKind kind, {
    required double lat,
    required double lng,
    String id = '',
    int radiusM = 0,
    List<(double, double)> path = const [],
    String label = '',
    int colorIndex = -1,
  }) =>
      _strategy.putStrategy(
        _gc,
        kind,
        lat: lat,
        lng: lng,
        id: id,
        radiusM: radiusM,
        path: path,
        label: label,
        colorIndex: colorIndex,
      );

  void deleteStrategy(String id) => _strategy.deleteStrategy(_gc, id);

  void clearStrategy() => _strategy.clearStrategy(_gc);

  int retryStrategy({bool all = false}) =>
      _strategy.retryStrategy(_gc, all: all);

  void focusOnMap(Station s) => _intent.focusOnMap(s);

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
