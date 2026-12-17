import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/clock_mode_repository.dart';
import '../../../model/clock_mode_config.dart';
import '../../../model/hf_state.dart';
import '../../view_models/view_model.dart';

class ClockModeState {
  final ClockModeConfig config;
  final int packetsRx;
  final int stationCount;
  final String myFullCall;
  final String myGrid;
  final bool igateActive;
  final HfNow? hf;

  const ClockModeState({
    this.config = const ClockModeConfig(),
    this.packetsRx = 0,
    this.stationCount = 0,
    this.myFullCall = '',
    this.myGrid = '',
    this.igateActive = false,
    this.hf,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClockModeState &&
          other.config == config &&
          other.packetsRx == packetsRx &&
          other.stationCount == stationCount &&
          other.myFullCall == myFullCall &&
          other.myGrid == myGrid &&
          other.igateActive == igateActive &&
          other.hf == hf;

  @override
  int get hashCode => Object.hash(
        config,
        packetsRx,
        stationCount,
        myFullCall,
        myGrid,
        igateActive,
        hf,
      );
}

class ClockModeViewModel extends ViewModel<ClockModeState> {
  ClockModeViewModel({
    required ClockModeRepository repo,
    Future<void> Function()? loadHf,
    HfNow? Function()? readHf,
    Listenable? hfVersion,
  }) : this._(repo, readHf, hfVersion, loadHf);

  ClockModeViewModel._(
    this._repo,
    this._readHf,
    this._hfVersion,
    Future<void> Function()? loadHf,
  ) : super(const ClockModeState()) {
    _repo.addListener(_sync);
    _hfVersion?.addListener(_sync);
    _sync();
    if (loadHf != null) {
      unawaited(loadHf());
    }
  }

  final ClockModeRepository _repo;
  final HfNow? Function()? _readHf;
  final Listenable? _hfVersion;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = ClockModeState(
      config: _repo.clockMode,
      packetsRx: _repo.packetsRx,
      stationCount: _repo.stations.length,
      myFullCall: _repo.myFullCall,
      myGrid: _repo.myGrid,
      igateActive: _repo.igateActive,
      hf: _readHf?.call(),
    );
    if (next == state) return;
    state = next;
  }

  void setClockMode(ClockModeConfig value) {
    _repo.setClockMode(value);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    _hfVersion?.removeListener(_sync);
    super.dispose();
  }
}
