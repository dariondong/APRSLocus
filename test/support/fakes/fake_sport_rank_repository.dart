import 'package:aprslocus/domain/health/steps_status.dart';
import 'package:aprslocus/domain/repositories/sport_rank_repository.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter/foundation.dart';

class FakeSportRankRepository extends ChangeNotifier
    implements SportRankRepository {
  @override
  bool beaconIncludeSteps = false;

  @override
  bool hasStepSensor = false;

  @override
  int stepsRaw = -1;

  @override
  int stepsToday = 0;

  @override
  StepsStatus stepsStatus = StepsStatus.unsupported;

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  List<Station> stations = <Station>[];

  bool permissionResult = true;
  int requestStepsPermissionCalls = 0;
  final List<bool> setBeaconIncludeStepsCalls = <bool>[];

  @override
  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
    setBeaconIncludeStepsCalls.add(v);
    notifyListeners();
  }

  @override
  Future<bool> requestStepsPermission() async {
    requestStepsPermissionCalls++;
    notifyListeners();
    return permissionResult;
  }

  @override
  List<(Station, int)> sportRank({int limit = 50}) => const <(Station, int)>[];
}
