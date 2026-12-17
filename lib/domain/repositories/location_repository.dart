import 'package:flutter/foundation.dart';
import '../../data/platform/location_service.dart';
import '../../model/track_point.dart';
import '../position/position_source_now.dart';
import 'position_repository.dart';

abstract class LocationRepository implements PositionRepository, Listenable {
  LocService get loc;
  set myHasFix(bool v);
  set myLat(double? v);
  set myLng(double? v);
  set myAlt(double? v);
  set mySpeed(double? v);
  set myCourse(double? v);
  set myFixCoarse(bool v);
  set myAccuracy(double v);
  set mySats(int? v);
  set myFixAt(DateTime? v);
  set locStatus(String v);
  bool get myPositionReportable;
  bool get myFixCoarse;
  double get myAccuracy;
  int? get mySats;
  DateTime? get myFixAt;
  String get locStatus;
  String get myGrid;
  String get myPosStr;
  bool get useSimLocation;
  String get locationMode;
  int get gpsIntervalSec;
  bool get gpsAdaptive;
  bool get extGpsStandby;
  int get effectiveGpsIntervalSec;
  bool get externalFixFresh;
  bool get nmeaGpsSupplying;
  PositionSourceNow get positionSourceNow;
  List<TrackPt> get myTrack;
  Future<bool> startTracking();
  void stopTracking();
  Future<void> ensureLocationRunning();
  Future<void> requestLocationAfterOobe();
  void setMyPosition(double lat, double lng, {double? alt});
  void setUseSimLocation(bool v);
  void setLocationMode(String v);
  void setGpsIntervalSec(int v);
  void setGpsAdaptive(bool v);
  void setExtGpsStandby(bool v);
  void onPowerSaveChanged();
  void onLocationStatus(String s);
  void syncPhoneGps();
  Future<void> resumePhoneGps();
  bool ingestExternalFix(
    double lat,
    double lng, {
    required String status,
    double? altM,
    double? speedKmh,
    double? courseDeg,
    double? prevLat,
    double? prevLng,
    int? hr,
    double accuracyM = 0,
    int? satellites,
  });
  void debugSetFreshFix();
  void debugSetSavedPosPending();
  void loadExtGpsStandby(bool? v);
  void loadLocationMode(String? v);
  void loadGpsIntervalSec(int? v);
  void loadGpsAdaptive(bool? v);
  void loadUseSimLocation(bool? v);
  void applyLoadedSampling();
  void loadSavedPosition(double? lat, double? lng);
  void resetSelfFix();
  void reset();
  void disposeLocation();
}
