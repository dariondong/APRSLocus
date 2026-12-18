import '../../data/repositories/guide_repository_impl.dart';
import '../../data/repositories/ui_settings_repository_impl.dart';
import '../../domain/beacon/beacon_coordinator.dart';
import '../../domain/health/health_and_safety_coordinator.dart';
import '../../domain/system/foreground_notification_coordinator.dart';
import '../../domain/satellite/satellite_coordinator.dart';

class UiSettingsLegacyAdapter implements UiSettingsLegacyPort {
  UiSettingsLegacyAdapter({
    required this.satellite,
    required this.health,
    required this.beacon,
    required this.notification,
    required this.guide,
  });

  final SatelliteCoordinator Function() satellite;
  final HealthAndSafetyCoordinator Function() health;
  final BeaconCoordinator Function() beacon;
  final ForegroundNotificationCoordinator Function() notification;
  final GuideRepositoryImpl Function() guide;

  @override
  bool get satelliteMode => satellite().satelliteMode;
  @override
  set satelliteMode(bool v) => satellite().satelliteMode = v;
  @override
  bool get lowBatteryAsk => health().lowBatteryAsk;
  @override
  void setLowBatteryAsk(bool v) => health().setLowBatteryAsk(v);
  @override
  int get autoStartMode => beacon().autoStartMode;
  @override
  void setAutoStartMode(int v) => beacon().setAutoStartMode(v);
  @override
  String get notifStyle => notification().notifStyle;
  @override
  void setNotifStyle(String v) => notification().setNotifStyle(v);
  @override
  bool get notifLiveUpdates => notification().notifLiveUpdates;
  @override
  String get notifLiveText => notification().notifLiveText;
  @override
  void setNotifLiveText(String v) => notification().setNotifLiveText(v);
  @override
  bool isGuideSeen(String id) => guide().isSeen(id);
  @override
  void markGuideSeen(String id) => guide().markSeen(id);
}
