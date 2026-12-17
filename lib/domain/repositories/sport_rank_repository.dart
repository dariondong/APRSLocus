import 'package:flutter/foundation.dart';
import '../../model/station.dart';
import '../health/steps_status.dart';

abstract class SportRankRepository implements Listenable {
  bool get beaconIncludeSteps;
  void setBeaconIncludeSteps(bool v);
  bool get hasStepSensor;
  int get stepsRaw;
  int get stepsToday;
  StepsStatus get stepsStatus;
  Future<bool> requestStepsPermission();
  List<(Station, int)> sportRank({int limit = 50});
  String get myFullCall;
  double? get myLat;
  double? get myLng;
  List<Station> get stations;
}
