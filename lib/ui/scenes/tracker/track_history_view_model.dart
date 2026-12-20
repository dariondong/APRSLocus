import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../model/track_log.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class TrackHistoryState {
  final List<DayTrack> days;
  final bool loading;
  final bool trackLogOn;

  const TrackHistoryState({
    this.days = const <DayTrack>[],
    this.loading = true,
    this.trackLogOn = false,
  });

  bool get isEmpty => days.isEmpty;

  double get totalDistanceKm {
    var total = 0.0;
    for (final d in days) {
      total += d.distanceKm;
    }
    return total;
  }

  int get totalPoints {
    var points = 0;
    for (final d in days) {
      points += d.count;
    }
    return points;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackHistoryState &&
          listEquals(other.days, days) &&
          other.loading == loading &&
          other.trackLogOn == trackLogOn;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(days), loading, trackLogOn);
}

class TrackHistoryViewModel extends ViewModel<TrackHistoryState> {
  TrackHistoryViewModel({
    required this._settings,
    this._loadDays,
    this._deleteDay,
    this._clearAll,
  }) : super(const TrackHistoryState()) {
    reloadCommand = Command0<void>(_reload);
    deleteDayCommand = Command1<void, String>(_deleteOneDay);
    clearAllCommand = Command0<void>(_clearAllDays);
    _settings.addListener(_sync);
    _sync();
    unawaited(reloadCommand.execute());
  }

  final MapSettingsRepository _settings;
  final Future<List<DayTrack>> Function()? _loadDays;
  final Future<void> Function(String day)? _deleteDay;
  final Future<void> Function()? _clearAll;

  late final Command0<void> reloadCommand;
  late final Command1<void, String> deleteDayCommand;
  late final Command0<void> clearAllCommand;

  List<DayTrack> _days = const <DayTrack>[];
  bool _loading = true;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = TrackHistoryState(
      days: List<DayTrack>.unmodifiable(_days),
      loading: _loading,
      trackLogOn: _settings.trackLogOn,
    );
    if (next == state) return;
    state = next;
  }

  Future<Result<void>> _reload() async {
    final loader = _loadDays;
    final loaded = loader == null ? const <DayTrack>[] : await loader();
    if (_disposed) return const Ok<void>(null);
    _days = loaded;
    _loading = false;
    _sync();
    return const Ok<void>(null);
  }

  Future<Result<void>> _deleteOneDay(String day) async {
    final deleter = _deleteDay;
    if (deleter != null) {
      await deleter(day);
    }
    if (_disposed) return const Ok<void>(null);
    await _reload();
    return const Ok<void>(null);
  }

  Future<Result<void>> _clearAllDays() async {
    final clearer = _clearAll;
    if (clearer != null) {
      await clearer();
    }
    if (_disposed) return const Ok<void>(null);
    await _reload();
    return const Ok<void>(null);
  }

  void setTrackLogOn(bool value) {
    if (_disposed) return;
    _settings.setTrackLogOn(value);
    _sync();
  }

  List<DayTrack> daysInRange(String fromDay, String toDay) => state.days
      .where(
        (d) => d.day.compareTo(fromDay) >= 0 && d.day.compareTo(toDay) <= 0,
      )
      .toList();

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_sync);
    reloadCommand.dispose();
    deleteDayCommand.dispose();
    clearAllCommand.dispose();
    super.dispose();
  }
}
