import 'package:flutter/foundation.dart';
import '../../model/station.dart';

abstract class HrAlarmRepository implements Listenable {
  int get hrAlarmSeq;
  int get crashAlarmSeq;
  int? get hrAlarm;
  int get hrAlarmLow;
  int get hrAlarmHigh;
  String? get crashAlarm;
  String get crashAlarmKind;
  String get emergencyTel;
  int? get myHr;
  bool get myPositionReportable;
  double? get myLat;
  double? get myLng;
  List<Station> nearbyStations(double radiusKm, {int limit = 5});
  void clearHrAlarm();
  void clearCrashAlarm();
  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall});
}
