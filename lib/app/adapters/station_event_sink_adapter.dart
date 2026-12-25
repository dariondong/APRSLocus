import 'dart:async';

import 'package:flutter/foundation.dart' show compute;

import '../../domain/contracts/key_value_store.dart';
import '../../data/sources/achievements_store.dart';
import '../../data/sources/preferences_dao.dart';
import '../../domain/services/station_event_sink.dart';
import '../../domain/station/station_coordinator.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/track_point.dart';
import 'app_callbacks.dart';

class StationEventSinkAdapter implements StationEventSink {
  StationEventSinkAdapter({
    required this.callbacks,
    required this.onStationsChanged,
    required this.onSubscriptionsNoted,
    required this.refreshFilter,
    required this.myTrack,
    required this.preferencesDao,
    required this.openCoordinatorStore,
    required this.disposed,
    required this.recordHeard,
    required this.activeHeardSet,
    this.onIgnoredStationsChanged,
  });

  final AppCallbacks callbacks;
  final void Function() onStationsChanged;
  final void Function(Packet packet) onSubscriptionsNoted;
  final void Function() refreshFilter;
  final List<TrackPt> Function() myTrack;
  final PreferencesDao preferencesDao;
  final Future<KeyValueStore?> Function() openCoordinatorStore;
  final bool Function() disposed;
  final void Function(String line, String call, String? source) recordHeard;
  final Set<String> Function() activeHeardSet;
  final void Function(List<String> stations)? onIgnoredStationsChanged;

  @override
  void onChanged() => onStationsChanged();

  @override
  void onPersist() => callbacks.persist();

  @override
  void onLog(LogLevel level, String source, String message) =>
      callbacks.log(level, source, message);

  @override
  void onNotifyRx() => callbacks.notifyRx();

  @override
  void noteSubscriptions(Packet packet) => onSubscriptionsNoted(packet);

  @override
  void bumpAchievement(String key, {int by = 1}) {
    AchievementCenter.instance.bump(key, by: by);
  }

  @override
  void onStationAchievement(int count) {
    AchievementCenter.instance.reach('flowerWorld', count);
  }

  @override
  void onRefreshFilter() => refreshFilter();

  @override
  void trimMyTrack(int max) {
    final track = myTrack();
    if (track.length > max) {
      track.removeRange(0, track.length - max);
    }
  }

  @override
  void saveIgnoredStations(List<String> stations) {
    onIgnoredStationsChanged?.call(stations);
    unawaited(
      preferencesDao
          .setStringList('ignoredStations', stations)
          .catchError((_) {}),
    );
  }

  @override
  Future<KeyValueStore?> openStore() => openCoordinatorStore();

  @override
  Future<List<Station>> decodeStations(String json) =>
      compute(StationCoordinator.parseSavedStations, json);

  @override
  Future<String> encodeStations(List<Map<String, Object?>> rows) =>
      compute(StationCoordinator.encodeSavedStations, rows);

  @override
  bool get isDisposed => disposed();

  @override
  void onHeardObserved(String line, String call, String? source) =>
      recordHeard(line, call, source);

  @override
  Set<String> activeHeard() => activeHeardSet();
}
