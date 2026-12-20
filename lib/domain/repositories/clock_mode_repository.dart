import 'package:flutter/foundation.dart';
import '../../model/clock_mode_config.dart';
import '../../model/station.dart';

abstract class ClockModeRepository implements Listenable {
  ClockModeConfig get clockMode;
  void setClockMode(ClockModeConfig v);
  int get packetsRx;
  List<Station> get stations;
  String get myFullCall;
  String get myGrid;
  bool get igateActive;
}
