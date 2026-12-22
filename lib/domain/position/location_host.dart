import '../../model/log_entry.dart';

abstract class LocationHost {
  bool get isDisposed;
  bool get locationReady;
  bool get nmeaGpsFresh;
  bool get garminOn;
  bool get garminFresh;
  bool get sensorAssist;
  bool get gpsDebug;
  bool get needMotion;
  bool get crashDetectEnabled;
  bool get beaconForceCoarse;
  bool get powerSave;
  bool get trackLogOn;
  int get maxTrackPts;
  int? get myHr;
  void locationLog(LogLevel level, String source, String message);
  void locationNotify({bool coalesced = false});
  void locationSignalEmit();
  void locationUpdateNotification();
  Future<void> locationRefreshBattery();
  void locationSyncSteps();
  void locationCheckAlarms(int? hr);
  void locationFilterPosition(double lat, double lng);
  void locationTurnDot(double course);
  void locationTrackPoint(double lat, double lng, double speedKmh,
      double? course, double? alt, double accuracyM, int? hr);
  void locationMileage(double km);
  void locationFeedK10();
  void locationPersist();
}
