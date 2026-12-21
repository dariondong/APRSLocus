import 'package:aprslocus/data/platform/location_service.dart';
import 'package:aprslocus/domain/position/position_source_now.dart';
import 'package:aprslocus/domain/repositories/location_repository.dart';
import 'package:aprslocus/model/track_point.dart';
import 'package:flutter/foundation.dart';

class FakeLocationRepository extends ChangeNotifier
    implements LocationRepository {
  @override
  final LocService loc = LocService();

  @override
  bool get locRunning => loc.running;

  @override
  Future<String> notifDiag({
    String liveText = '',
    bool dartRunning = false,
    String dartStatus = '',
  }) =>
      loc.notifDiag(
        liveText: liveText,
        dartRunning: dartRunning,
        dartStatus: dartStatus,
      );

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  double? myAlt;

  @override
  double? mySpeed;

  @override
  double? myCourse;

  @override
  bool myPositionReportable = false;

  @override
  double myAccuracy = 0;

  @override
  List<TrackPt> myTrack = <TrackPt>[];

  int setMyPositionCalls = 0;
  double? lastPosLat;
  double? lastPosLng;

  @override
  void setMyPosition(double lat, double lng, {double? alt}) {
    setMyPositionCalls++;
    lastPosLat = lat;
    lastPosLng = lng;
    myLat = lat;
    myLng = lng;
    myHasFix = true;
    notifyListeners();
  }

  @override
  void setUseSimLocation(bool v) {
    useSimLocation = v;
    notifyListeners();
  }

  int ensureLocationRunningCalls = 0;

  @override
  Future<void> ensureLocationRunning() async {
    ensureLocationRunningCalls++;
  }

  @override
  void setLocationMode(String v) {
    locationMode = v;
    notifyListeners();
  }

  @override
  String locStatus = '未定位';

  @override
  bool nmeaGpsSupplying = false;

  @override
  int? mySats;

  @override
  String locationMode = 'gps';

  @override
  int gpsIntervalSec = 1;

  @override
  bool gpsAdaptive = true;

  @override
  bool extGpsStandby = false;

  @override
  bool useSimLocation = false;

  @override
  PositionSourceNow positionSourceNow = PositionSourceNow.none;

  @override
  bool myFixCoarse = false;

  @override
  String get myGrid => myHasFix ? 'OL63' : '--';

  @override
  String get myPosStr => myHasFix && myLat != null && myLng != null
      ? '${myLat!.toStringAsFixed(4)}, ${myLng!.toStringAsFixed(4)}'
      : '--';

  void markLocationRunning() {
    loc.debugMarkRunning();
    notifyListeners();
  }

  void publish() => notifyListeners();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
