import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../model/track_log.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class TrackOverlayState {
  final List<DayTrack> days;
  final Set<String> hiddenDays;
  final bool loading;
  final String mapType;
  final bool tileCacheOn;
  final bool offlineOnly;
  final bool busy;

  const TrackOverlayState({
    this.days = const <DayTrack>[],
    this.hiddenDays = const <String>{},
    this.loading = true,
    this.mapType = 'gaode',
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.busy = false,
  });

  bool get isEmpty => days.isEmpty;

  bool get hasHiddenDays => hiddenDays.isNotEmpty;

  bool isDayVisible(String day) => !hiddenDays.contains(day);

  int get visibleDayCount {
    var count = 0;
    for (final d in days) {
      if (!hiddenDays.contains(d.day)) count++;
    }
    return count;
  }

  double get visibleDistanceKm {
    var km = 0.0;
    for (final d in days) {
      if (!hiddenDays.contains(d.day)) km += d.distanceKm;
    }
    return km;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackOverlayState &&
          listEquals(other.days, days) &&
          setEquals(other.hiddenDays, hiddenDays) &&
          other.loading == loading &&
          other.mapType == mapType &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.busy == busy;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(days),
        Object.hashAll(hiddenDays),
        loading,
        mapType,
        tileCacheOn,
        offlineOnly,
        busy,
      );
}

class TrackOverlayViewModel extends ViewModel<TrackOverlayState> {
  TrackOverlayViewModel({
    required this._settings,
    this._loadDays,
    this._saveImage,
    this._shareImage,
  }) : super(const TrackOverlayState()) {
    reloadCommand = Command0<void>(_reload);
    exportCommand = Command1<String?, List<int>>(_export);
    shareCommand = Command1<bool, List<int>>(_share);
    exportCommand.addListener(_sync);
    shareCommand.addListener(_sync);
    _settings.addListener(_sync);
    _sync();
    unawaited(reloadCommand.execute());
  }

  final MapSettingsRepository _settings;
  final Future<List<DayTrack>> Function()? _loadDays;
  final Future<String?> Function(String fileName, List<int> bytes)? _saveImage;
  final Future<bool> Function(String fileName, List<int> bytes)? _shareImage;

  late final Command0<void> reloadCommand;
  late final Command1<String?, List<int>> exportCommand;
  late final Command1<bool, List<int>> shareCommand;

  List<DayTrack> _days = const <DayTrack>[];
  final Set<String> _hiddenDays = <String>{};
  bool _loading = true;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = TrackOverlayState(
      days: List<DayTrack>.unmodifiable(_days),
      hiddenDays: Set<String>.unmodifiable(_hiddenDays),
      loading: _loading,
      mapType: _settings.mapType,
      tileCacheOn: _settings.tileCacheOn,
      offlineOnly: _settings.offlineOnly,
      busy: exportCommand.running || shareCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  Future<Result<void>> _reload() async {
    final loader = _loadDays;
    final raw = loader == null ? const <DayTrack>[] : await loader();
    if (_disposed) return const Ok<void>(null);
    _days = raw.where((d) => d.points.isNotEmpty).toList();
    _loading = false;
    _sync();
    return const Ok<void>(null);
  }

  void toggleDay(String day) {
    if (_disposed) return;
    if (!_hiddenDays.remove(day)) {
      _hiddenDays.add(day);
    }
    _sync();
  }

  void showAllDays() {
    if (_disposed || _hiddenDays.isEmpty) return;
    _hiddenDays.clear();
    _sync();
  }

  static String stampFileName([DateTime? now]) {
    final n = now ?? DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'APRSLocus-tracks-${n.year}${two(n.month)}${two(n.day)}'
        '-${two(n.hour)}${two(n.minute)}.png';
  }

  Future<Result<String?>> _export(List<int> bytes) async {
    final saver = _saveImage;
    if (saver == null) return const Ok<String?>(null);
    final path = await saver(stampFileName(), bytes);
    if (_disposed) return Ok<String?>(path);
    return Ok<String?>(path);
  }

  Future<Result<bool>> _share(List<int> bytes) async {
    final sharer = _shareImage;
    if (sharer == null) return const Ok<bool>(false);
    final ok = await sharer(stampFileName(), bytes);
    if (_disposed) return Ok<bool>(ok);
    return Ok<bool>(ok);
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_sync);
    exportCommand.removeListener(_sync);
    shareCommand.removeListener(_sync);
    reloadCommand.dispose();
    exportCommand.dispose();
    shareCommand.dispose();
    super.dispose();
  }
}
