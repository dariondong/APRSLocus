import '../../../domain/repositories/health_repository.dart';
import '../../view_models/view_model.dart';

class LifeGuardState {
  final int hrAlarmHigh;
  final int hrAlarmLow;
  final bool hrAlarmEnabled;
  final String emergencyTel;
  final bool crashDetectEnabled;
  final String crashSensitivity;
  final bool hasCrashSensor;
  final bool impactPending;

  const LifeGuardState({
    this.hrAlarmHigh = 150,
    this.hrAlarmLow = 40,
    this.hrAlarmEnabled = false,
    this.emergencyTel = '120',
    this.crashDetectEnabled = false,
    this.crashSensitivity = 'standard',
    this.hasCrashSensor = false,
    this.impactPending = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LifeGuardState &&
          other.hrAlarmHigh == hrAlarmHigh &&
          other.hrAlarmLow == hrAlarmLow &&
          other.hrAlarmEnabled == hrAlarmEnabled &&
          other.emergencyTel == emergencyTel &&
          other.crashDetectEnabled == crashDetectEnabled &&
          other.crashSensitivity == crashSensitivity &&
          other.hasCrashSensor == hasCrashSensor &&
          other.impactPending == impactPending;

  @override
  int get hashCode => Object.hash(
        hrAlarmHigh,
        hrAlarmLow,
        hrAlarmEnabled,
        emergencyTel,
        crashDetectEnabled,
        crashSensitivity,
        hasCrashSensor,
        impactPending,
      );
}

class LifeGuardViewModel extends ViewModel<LifeGuardState> {
  LifeGuardViewModel({required HealthRepository health}) : this._(health);

  LifeGuardViewModel._(this._health) : super(const LifeGuardState()) {
    _health.addListener(_sync);
    _sync();
  }

  final HealthRepository _health;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = LifeGuardState(
      hrAlarmHigh: _health.hrAlarmHigh,
      hrAlarmLow: _health.hrAlarmLow,
      hrAlarmEnabled: _health.hrAlarmEnabled,
      emergencyTel: _health.emergencyTel,
      crashDetectEnabled: _health.crashDetectEnabled,
      crashSensitivity: _health.crashSensitivity,
      hasCrashSensor: _health.hasCrashSensor,
      impactPending: _health.impactPending,
    );
    if (next == state) return;
    state = next;
  }

  void setHrAlarmEnabled(bool v) {
    _health.setHrAlarmEnabled(v);
    _sync();
  }

  void setHrAlarmThresholds({int? high, int? low}) {
    _health.setHrAlarmThresholds(high: high, low: low);
    _sync();
  }

  void setEmergencyTel(String v) {
    _health.setEmergencyTel(v);
    _sync();
  }

  void setCrashDetectEnabled(bool v) {
    _health.setCrashDetectEnabled(v);
    _sync();
  }

  void setCrashSensitivity(String v) {
    _health.setCrashSensitivity(v);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _health.removeListener(_sync);
    super.dispose();
  }
}
