import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/position_repository.dart';
import '../../domain/result.dart';
import '../../model/hf_state.dart';
import '../../model/weather.dart';
import '../view_models/command.dart';
import '../view_models/view_model.dart';

class WeatherSnapshot {
  final bool simulating;
  final bool hasData;
  final bool loading;
  final int errorCode;
  final WeatherNow? now;
  final AirNow? air;
  final List<WeatherDaily> daily;
  final List<WeatherDaily> daily15;
  final bool loading15;
  final int errorCode15;

  const WeatherSnapshot({
    this.simulating = false,
    this.hasData = false,
    this.loading = false,
    this.errorCode = 0,
    this.now,
    this.air,
    this.daily = const [],
    this.daily15 = const [],
    this.loading15 = false,
    this.errorCode15 = 0,
  });
}

class WeatherState {
  final bool simulating;
  final bool hasPosition;
  final bool hasData;
  final bool loading;
  final int errorCode;
  final WeatherNow? now;
  final AirNow? air;
  final List<WeatherDaily> daily;
  final List<WeatherDaily> daily15;
  final bool loading15;
  final int errorCode15;
  final HfNow? hfNow;
  final bool tipsExpanded;

  WeatherState({
    this.simulating = false,
    this.hasPosition = false,
    this.hasData = false,
    this.loading = false,
    this.errorCode = 0,
    this.now,
    this.air,
    List<WeatherDaily> daily = const [],
    List<WeatherDaily> daily15 = const [],
    this.loading15 = false,
    this.errorCode15 = 0,
    this.hfNow,
    this.tipsExpanded = false,
  })  : daily = List<WeatherDaily>.unmodifiable(daily),
        daily15 = List<WeatherDaily>.unmodifiable(daily15);

  const WeatherState.initial()
      : simulating = false,
        hasPosition = false,
        hasData = false,
        loading = false,
        errorCode = 0,
        now = null,
        air = null,
        daily = const [],
        daily15 = const [],
        loading15 = false,
        errorCode15 = 0,
        hfNow = null,
        tipsExpanded = false;

  WeatherState copyWith({
    bool? simulating,
    bool? hasPosition,
    bool? hasData,
    bool? loading,
    int? errorCode,
    WeatherNow? now,
    AirNow? air,
    List<WeatherDaily>? daily,
    List<WeatherDaily>? daily15,
    bool? loading15,
    int? errorCode15,
    HfNow? hfNow,
    bool? tipsExpanded,
  }) {
    return WeatherState(
      simulating: simulating ?? this.simulating,
      hasPosition: hasPosition ?? this.hasPosition,
      hasData: hasData ?? this.hasData,
      loading: loading ?? this.loading,
      errorCode: errorCode ?? this.errorCode,
      now: now ?? this.now,
      air: air ?? this.air,
      daily: daily ?? this.daily,
      daily15: daily15 ?? this.daily15,
      loading15: loading15 ?? this.loading15,
      errorCode15: errorCode15 ?? this.errorCode15,
      hfNow: hfNow ?? this.hfNow,
      tipsExpanded: tipsExpanded ?? this.tipsExpanded,
    );
  }
}

typedef WeatherSnapshotReader = WeatherSnapshot Function();
typedef WeatherLoadCallback = Future<void> Function(double lat, double lng);
typedef WeatherLoad15Callback = Future<void> Function();
typedef HfNowReader = HfNow? Function();
typedef HfLoadCallback = Future<void> Function();

class WeatherViewModel extends ViewModel<WeatherState> {
  final PositionRepository _position;
  final WeatherSnapshotReader _readWeather;
  final WeatherLoadCallback _loadWeather;
  final WeatherLoad15Callback _loadDaily15;
  final HfNowReader _readHfNow;
  final HfLoadCallback _loadHf;
  final Listenable? _weatherChanges;
  final Listenable? _hfChanges;

  late final Command0<void> loadWeatherCommand;
  late final Command0<void> loadDaily15Command;
  late final Command0<void> loadHfCommand;

  bool _disposed = false;

  WeatherViewModel({
    required this._position,
    required this._readWeather,
    required this._loadWeather,
    required this._loadDaily15,
    required this._readHfNow,
    required this._loadHf,
    this._weatherChanges,
    this._hfChanges,
    bool autoLoad = true,
  }) : super(const WeatherState.initial()) {
    loadWeatherCommand = Command0<void>(_runLoadWeather);
    loadDaily15Command = Command0<void>(_runLoadDaily15);
    loadHfCommand = Command0<void>(_runLoadHf);
    _weatherChanges?.addListener(_onSourceChanged);
    _hfChanges?.addListener(_onSourceChanged);
    _sync();
    if (autoLoad) {
      loadWeatherIfNeeded();
    }
  }

  void _onSourceChanged() {
    if (_disposed) return;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final snap = _readWeather();
    final hf = _readHfNow();
    final hasFix = _position.myHasFix &&
        _position.myLat != null &&
        _position.myLng != null;
    final hasPos = snap.simulating || hasFix;
    state = WeatherState(
      simulating: snap.simulating,
      hasPosition: hasPos,
      hasData: snap.hasData,
      loading: snap.loading,
      errorCode: snap.errorCode,
      now: snap.now,
      air: snap.air,
      daily: snap.daily,
      daily15: snap.daily15,
      loading15: snap.loading15,
      errorCode15: snap.errorCode15,
      hfNow: hf,
      tipsExpanded: state.tipsExpanded,
    );
  }

  void loadWeatherIfNeeded() {
    if (_disposed) return;
    final snap = _readWeather();
    final hasFix = _position.myHasFix &&
        _position.myLat != null &&
        _position.myLng != null;
    if (!snap.simulating && hasFix) {
      unawaited(loadWeatherCommand.execute());
    } else {
      _sync();
    }
  }

  void syncPositionIfNeeded() {
    if (_disposed) return;
    final hasFix = _position.myHasFix &&
        _position.myLat != null &&
        _position.myLng != null;
    if (!state.simulating && !state.hasPosition && hasFix) {
      Future.microtask(loadWeatherIfNeeded);
    }
  }

  void refreshPanel() {
    if (_disposed) return;
    loadWeatherIfNeeded();
    unawaited(loadHfCommand.execute());
  }

  void loadDaily15() {
    if (_disposed) return;
    unawaited(loadDaily15Command.execute());
  }

  void toggleTipsExpanded() {
    if (_disposed) return;
    state = state.copyWith(tipsExpanded: !state.tipsExpanded);
  }

  Future<Result<void>> _runLoadWeather() async {
    final lat = _position.myLat;
    final lng = _position.myLng;
    if (!_position.myHasFix || lat == null || lng == null) {
      return const Ok<void>(null);
    }
    try {
      await _loadWeather(lat, lng);
      if (_disposed) return const Ok<void>(null);
      _sync();
      return const Ok<void>(null);
    } on Object catch (error) {
      if (_disposed) return Error<void>(error);
      _sync();
      return Error<void>(error);
    }
  }

  Future<Result<void>> _runLoadDaily15() async {
    try {
      await _loadDaily15();
      if (_disposed) return const Ok<void>(null);
      _sync();
      return const Ok<void>(null);
    } on Object catch (error) {
      if (_disposed) return Error<void>(error);
      _sync();
      return Error<void>(error);
    }
  }

  Future<Result<void>> _runLoadHf() async {
    try {
      await _loadHf();
      if (_disposed) return const Ok<void>(null);
      _sync();
      return const Ok<void>(null);
    } on Object catch (error) {
      if (_disposed) return Error<void>(error);
      _sync();
      return Error<void>(error);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _weatherChanges?.removeListener(_onSourceChanged);
    _hfChanges?.removeListener(_onSourceChanged);
    loadWeatherCommand.dispose();
    loadDaily15Command.dispose();
    loadHfCommand.dispose();
    super.dispose();
  }
}
