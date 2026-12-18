import '../../data/repositories/gate_repository_impl.dart';
import '../../data/repositories/map_settings_repository_impl.dart';
import '../../data/repositories/power_save_repository_impl.dart';
import '../../data/repositories/preferences_coordinator.dart';
import '../../data/repositories/ui_settings_repository_impl.dart';
import '../../data/sources/track_log_store.dart';
import '../../domain/beacon/beacon_coordinator.dart';
import '../../domain/health/health_and_safety_coordinator.dart';
import '../../domain/notifications/domain_signal.dart';
import '../../domain/position/location_host.dart';
import '../../domain/radio/link_orchestrator.dart';
import '../../domain/radio/rf_relay_and_igate_coordinator.dart';
import '../../domain/station/station_coordinator.dart';
import '../../domain/system/foreground_notification_coordinator.dart';
import '../../model/log_entry.dart';
import 'app_callbacks.dart';

class AppLocationHostAdapter implements LocationHost {
  AppLocationHostAdapter({
    required this.callbacks,
    required this.notifyCoalesced,
    required this.isDisposedCallback,
    required this.locationSignal,
    required this.gateRepository,
    required this.uiSettingsRepository,
    required this.preferencesCoordinator,
    required this.trackLogStore,
    required this.linkOrchestrator,
    required this.rfRelayAndIgateCoordinator,
    required this.beacon,
    required this.notifier,
    required this.healthCoordinator,
    required this.mapSettings,
    required this.powerSaveRepository,
    required this.station,
  });

  final AppCallbacks callbacks;
  final void Function() notifyCoalesced;
  final bool Function() isDisposedCallback;
  final DomainSignal locationSignal;
  final GateRepositoryImpl gateRepository;
  final UiSettingsRepositoryImpl uiSettingsRepository;
  final PreferencesCoordinator preferencesCoordinator;
  final TrackLogStore trackLogStore;
  final LinkOrchestrator Function() linkOrchestrator;
  final RfRelayAndIgateCoordinator Function() rfRelayAndIgateCoordinator;
  final BeaconCoordinator Function() beacon;
  final ForegroundNotificationCoordinator Function() notifier;
  final HealthAndSafetyCoordinator Function() healthCoordinator;
  final MapSettingsRepositoryImpl Function() mapSettings;
  final PowerSaveRepositoryImpl Function() powerSaveRepository;
  final StationCoordinator Function() station;

  @override
  bool get isDisposed => isDisposedCallback();

  @override
  bool get locationReady =>
      gateRepository.initialized && gateRepository.oobeDone;

  @override
  bool get nmeaGpsFresh {
    final link = linkOrchestrator();
    return link.nmeaGpsOn && link.nmeaGps.fresh;
  }

  @override
  bool get garminOn => healthCoordinator().garminOn;

  @override
  bool get garminFresh => healthCoordinator().garminFresh;

  @override
  bool get sensorAssist => uiSettingsRepository.sensorAssist;

  @override
  bool get needMotion => sensorAssist || crashDetectEnabled;

  @override
  bool get crashDetectEnabled => healthCoordinator().crashDetectEnabled;

  @override
  bool get beaconForceCoarse => beacon().beaconForceCoarse;

  @override
  bool get powerSave => powerSaveRepository().powerSave;

  @override
  bool get trackLogOn => mapSettings().trackLogOn;

  @override
  int get maxTrackPts => station().maxTrackPts;

  @override
  int? get myHr => healthCoordinator().myHr;

  @override
  void locationLog(LogLevel level, String source, String message) =>
      callbacks.log(level, source, message);

  @override
  void locationNotify({bool coalesced = false}) {
    if (coalesced) {
      notifyCoalesced();
    } else {
      callbacks.notify();
    }
  }

  @override
  void locationSignalEmit() => locationSignal.emit();

  @override
  void locationUpdateNotification() {
    beacon().tickAutoBeacon();
    notifier().requestRender();
  }

  @override
  Future<void> locationRefreshBattery() => healthCoordinator().refreshBattery();

  @override
  void locationSyncSteps() => healthCoordinator().syncSteps();

  @override
  void locationCheckAlarms(int? hr) {
    healthCoordinator().recordExternalHr(hr);
  }

  @override
  void locationFilterPosition(double lat, double lng) {
    final map = mapSettings();
    if (!map.filterFollow) return;
    map.filterLat = lat;
    map.filterLng = lng;
    preferencesCoordinator.scheduleSection(map);
    linkOrchestrator().refreshFilter();
  }

  @override
  void locationTurnDot(double course) {
    final b = beacon();
    b.onLocationCourse(course);
    b.tickAutoBeacon();
  }

  @override
  void locationTrackPoint(double lat, double lng, double speedKmh,
      double? course, double? alt, double accuracyM, int? hr) {
    if (!mapSettings().trackLogOn) return;
    trackLogStore.record(
      lat: lat,
      lng: lng,
      speedKmh: speedKmh,
      course: course,
      alt: alt,
      accuracyM: accuracyM,
      hr: hr,
    );
  }

  @override
  void locationMileage(double km) => beacon().addMileage(km);

  @override
  void locationFeedK10() =>
      rfRelayAndIgateCoordinator().maybeFeedK10Position();

  @override
  void locationPersist() => callbacks.persist();
}
