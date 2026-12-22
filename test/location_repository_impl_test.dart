import 'package:aprslocus/data/repositories/location_repository_impl.dart';
import 'package:aprslocus/domain/position/location_host.dart';
import 'package:aprslocus/domain/position/position_source_now.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLocationHost implements LocationHost {
  @override
  bool isDisposed = false;

  @override
  bool locationReady = true;

  @override
  bool nmeaGpsFresh = false;

  @override
  bool garminOn = false;

  @override
  bool garminFresh = false;

  @override
  bool sensorAssist = false;
  bool gpsDebug = false;

  @override
  bool needMotion = false;

  @override
  bool crashDetectEnabled = false;

  @override
  bool beaconForceCoarse = false;

  @override
  bool powerSave = false;

  @override
  bool trackLogOn = false;

  @override
  int maxTrackPts = 300;

  @override
  int? myHr;

  final logs = <String>[];
  int notified = 0;
  int coalescedNotified = 0;
  int signals = 0;
  int updates = 0;
  int batteries = 0;
  int steps = 0;
  int alarms = 0;
  int filters = 0;
  int turnDots = 0;
  int trackPoints = 0;
  int mileages = 0;
  int feeds = 0;
  int persists = 0;

  @override
  void locationLog(LogLevel level, String source, String message) {
    logs.add(message);
  }

  @override
  void locationNotify({bool coalesced = false}) {
    if (coalesced) {
      coalescedNotified++;
    } else {
      notified++;
    }
  }

  @override
  void locationSignalEmit() => signals++;

  @override
  void locationUpdateNotification() => updates++;

  @override
  Future<void> locationRefreshBattery() async => batteries++;

  @override
  void locationSyncSteps() => steps++;

  @override
  void locationCheckAlarms(int? hr) => alarms++;

  @override
  void locationFilterPosition(double lat, double lng) => filters++;

  @override
  void locationTurnDot(double course) => turnDots++;

  @override
  void locationTrackPoint(double lat, double lng, double speedKmh,
      double? course, double? alt, double accuracyM, int? hr) {
    trackPoints++;
  }

  @override
  void locationMileage(double km) => mileages++;

  @override
  void locationFeedK10() => feeds++;

  @override
  void locationPersist() => persists++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocationRepositoryImpl 独立管理位置状态、模拟定位与外置定位', () async {
    final host = FakeLocationHost();
    final repo = LocationRepositoryImpl(host: host);
    expect(repo.myHasFix, isFalse);
    expect(repo.myPositionReportable, isFalse);
    expect(repo.myGrid, '--');
    expect(repo.positionSourceNow, PositionSourceNow.none);
    expect(repo.locationMode, 'gps_network');
    expect(repo.effectiveGpsIntervalSec, 1);

    repo.setMyPosition(25.033, 121.565, alt: 10);
    await Future<void>.delayed(Duration.zero);
    expect(repo.myHasFix, isTrue);
    expect(repo.myPositionReportable, isTrue);
    expect(repo.useSimLocation, isTrue);
    expect(repo.locStatus, '模拟位置');
    expect(repo.myGrid, isNot('--'));
    expect(repo.positionSourceNow, PositionSourceNow.sim);
    expect(host.filters, greaterThan(0));
    expect(host.persists, greaterThan(0));

    repo.setLocationMode('network');
    expect(repo.locationMode, 'network');
    repo.setGpsIntervalSec(5);
    expect(repo.gpsIntervalSec, 5);
    host.powerSave = true;
    expect(repo.effectiveGpsIntervalSec, 30);
    repo.setGpsAdaptive(false);
    expect(repo.gpsAdaptive, isFalse);

    repo.setUseSimLocation(false);
    await Future<void>.delayed(Duration.zero);
    expect(repo.useSimLocation, isFalse);

    final first = repo.ingestExternalFix(
      25.1,
      121.6,
      status: '外接 GPS',
      altM: 20,
      speedKmh: 30,
      prevLat: 25.0,
      prevLng: 121.5,
      hr: 120,
      accuracyM: 5,
      satellites: 9,
    );
    expect(first, isFalse);
    expect(repo.myLat, 25.1);
    expect(repo.myLng, 121.6);
    expect(repo.myAlt, 20);
    expect(repo.myCourse, isNotNull);
    expect(repo.myTrack, isNotEmpty);
    expect(host.alarms, 1);
    expect(host.turnDots, greaterThan(0));
    expect(host.trackPoints, greaterThan(0));
    expect(host.coalescedNotified + host.notified, greaterThan(0));

    repo.debugSetSavedPosPending();
    expect(repo.myPositionReportable, isFalse);
    repo.debugSetFreshFix();
    expect(repo.myPositionReportable, isTrue);

    repo.loadLocationMode('gps');
    expect(repo.locationMode, 'gps');
    repo.loadGpsIntervalSec(99);
    expect(repo.gpsIntervalSec, 1);
    repo.loadExtGpsStandby(false);
    expect(repo.extGpsStandby, isFalse);
    repo.reset();
    expect(repo.myHasFix, isFalse);
    expect(repo.myLat, isNull);
    expect(repo.locationMode, 'gps_network');
    repo.disposeLocation();
    repo.dispose();
  });
}
