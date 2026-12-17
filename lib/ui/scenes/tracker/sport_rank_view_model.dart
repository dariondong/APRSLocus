import 'package:flutter/foundation.dart';

import '../../../domain/health/steps_status.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/repositories/sport_rank_repository.dart';
import '../../../domain/result.dart';
import '../../../model/station.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class SportRankState {
  final bool beaconIncludeSteps;
  final bool hasStepSensor;
  final int stepsRaw;
  final int stepsToday;
  final StepsStatus stepsStatus;
  final String myFullCall;
  final double? myLat;
  final double? myLng;
  final List<(Station, int)> ranked;
  final List<Station> noSteps;
  final bool permissionBusy;

  const SportRankState({
    this.beaconIncludeSteps = false,
    this.hasStepSensor = false,
    this.stepsRaw = -1,
    this.stepsToday = 0,
    this.stepsStatus = StepsStatus.unsupported,
    this.myFullCall = '',
    this.myLat,
    this.myLng,
    this.ranked = const <(Station, int)>[],
    this.noSteps = const <Station>[],
    this.permissionBusy = false,
  });

  int get myRank {
    if (!beaconIncludeSteps) return -1;
    final iAmListed = ranked.any((e) => e.$1.call == myFullCall);
    if (stepsToday <= 0 || iAmListed) return -1;
    return 1 + ranked.where((e) => e.$2 > stepsToday).length;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SportRankState &&
          other.beaconIncludeSteps == beaconIncludeSteps &&
          other.hasStepSensor == hasStepSensor &&
          other.stepsRaw == stepsRaw &&
          other.stepsToday == stepsToday &&
          other.stepsStatus == stepsStatus &&
          other.myFullCall == myFullCall &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          listEquals(other.ranked, ranked) &&
          listEquals(other.noSteps, noSteps) &&
          other.permissionBusy == permissionBusy;

  @override
  int get hashCode => Object.hash(
        beaconIncludeSteps,
        hasStepSensor,
        stepsRaw,
        stepsToday,
        stepsStatus,
        myFullCall,
        myLat,
        myLng,
        Object.hashAll(ranked),
        Object.hashAll(noSteps),
        permissionBusy,
      );
}

class SportRankViewModel extends ViewModel<SportRankState> {
  SportRankViewModel({required SportRankRepository repo}) : this._(repo);

  SportRankViewModel._(this._repo) : super(const SportRankState()) {
    requestStepsPermissionCommand = Command0<bool>(_requestStepsPermission);
    _repo.addListener(_sync);
    requestStepsPermissionCommand.addListener(_sync);
    _sync();
  }

  static final RegExp _stepsCommentRe = RegExp(r'STEPS=\d+');

  final SportRankRepository _repo;
  late final Command0<bool> requestStepsPermissionCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final include = _repo.beaconIncludeSteps;
    final call = _repo.myFullCall;
    final ranked = include
        ? List<(Station, int)>.unmodifiable(_repo.sportRank())
        : const <(Station, int)>[];
    final noSteps = include
        ? List<Station>.unmodifiable(
            (_repo.stations
                .where((x) =>
                    x.toCall == RfToCall.apaloc &&
                    !_stepsCommentRe.hasMatch(x.comment ?? '') &&
                    x.call != call)
                .toList()
              ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard))),
          )
        : const <Station>[];
    final next = SportRankState(
      beaconIncludeSteps: include,
      hasStepSensor: _repo.hasStepSensor,
      stepsRaw: _repo.stepsRaw,
      stepsToday: _repo.stepsToday,
      stepsStatus: _repo.stepsStatus,
      myFullCall: call,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
      ranked: ranked,
      noSteps: noSteps,
      permissionBusy: requestStepsPermissionCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  void setBeaconIncludeSteps(bool v) {
    _repo.setBeaconIncludeSteps(v);
    _sync();
  }

  Future<Result<bool>> _requestStepsPermission() async {
    final ok = await _repo.requestStepsPermission();
    if (_disposed) return const Ok<bool>(false);
    _sync();
    return Ok<bool>(ok);
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    requestStepsPermissionCommand.removeListener(_sync);
    requestStepsPermissionCommand.dispose();
    super.dispose();
  }
}
