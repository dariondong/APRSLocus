import 'package:flutter/foundation.dart';

import '../../domain/repositories/health_repository.dart';
import '../../model/ble_hr_device.dart';
import '../view_models/view_model.dart';

class HrSettingsState {
  final bool beaconIncludeHr;
  final bool garminOn;
  final bool garminFresh;
  final int? myHr;
  final String bleHrId;
  final String bleHrName;
  final bool platformSupported;
  final bool supported;
  final bool connected;
  final bool scanning;
  final String? deviceName;
  final int? bpm;
  final int? batteryPct;
  final List<BleHrDevice> devices;
  final String lastError;

  const HrSettingsState({
    this.beaconIncludeHr = true,
    this.garminOn = false,
    this.garminFresh = false,
    this.myHr,
    this.bleHrId = '',
    this.bleHrName = '',
    this.platformSupported = true,
    this.supported = true,
    this.connected = false,
    this.scanning = false,
    this.deviceName,
    this.bpm,
    this.batteryPct,
    this.devices = const <BleHrDevice>[],
    this.lastError = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HrSettingsState &&
          other.beaconIncludeHr == beaconIncludeHr &&
          other.garminOn == garminOn &&
          other.garminFresh == garminFresh &&
          other.myHr == myHr &&
          other.bleHrId == bleHrId &&
          other.bleHrName == bleHrName &&
          other.platformSupported == platformSupported &&
          other.supported == supported &&
          other.connected == connected &&
          other.scanning == scanning &&
          other.deviceName == deviceName &&
          other.bpm == bpm &&
          other.batteryPct == batteryPct &&
          listEquals(other.devices, devices) &&
          other.lastError == lastError;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        beaconIncludeHr,
        garminOn,
        garminFresh,
        myHr,
        bleHrId,
        bleHrName,
        platformSupported,
        supported,
        connected,
        scanning,
        deviceName,
        bpm,
        batteryPct,
        Object.hashAll(devices),
        lastError,
      ]);
}

class HrSettingsViewModel extends ViewModel<HrSettingsState> {
  HrSettingsViewModel({required HealthRepository health}) : this._(health);

  HrSettingsViewModel._(this._health) : super(const HrSettingsState()) {
    _health.addListener(_sync);
    _health.bleHr.ensureInit();
    _sync();
  }

  final HealthRepository _health;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final hr = _health.bleHr;
    final next = HrSettingsState(
      beaconIncludeHr: _health.beaconIncludeHr,
      garminOn: _health.garminOn,
      garminFresh: _health.garmin.fresh,
      myHr: _health.myHr,
      bleHrId: _health.bleHrId,
      bleHrName: _health.bleHrName,
      platformSupported: hr.platformSupported,
      supported: hr.supported,
      connected: hr.connected,
      scanning: hr.scanning,
      deviceName: hr.deviceName,
      bpm: hr.bpm,
      batteryPct: hr.batteryPct,
      devices: List<BleHrDevice>.unmodifiable(hr.devices),
      lastError: hr.lastError,
    );
    if (next == state) return;
    state = next;
  }

  void setBeaconIncludeHr(bool enabled) {
    if (_disposed) return;
    _health.setBeaconIncludeHr(enabled);
    _sync();
  }

  Future<void> startScan() async {
    if (_disposed) return;
    final hr = _health.bleHr;
    final ok = await hr.requestPermissions();
    if (_disposed || !ok) return;
    await hr.startScan();
    if (_disposed) return;
    _sync();
  }

  void stopScan() {
    if (_disposed) return;
    _health.bleHr.stopScan();
    _sync();
  }

  Future<void> connectDevice(BleHrDevice device) async {
    if (_disposed) return;
    final ok = await _health.bleHr.connect(device);
    if (_disposed) return;
    if (ok) {
      _health.setBleHrDevice(
        device.id,
        device.name.isEmpty ? device.id : device.name,
      );
    }
    _sync();
  }

  Future<void> connectSaved() {
    return connectDevice(
      BleHrDevice(
        id: state.bleHrId,
        name: state.bleHrName,
        rssi: 0,
      ),
    );
  }

  void disconnect() {
    if (_disposed) return;
    _health.bleHr.disconnect();
    _sync();
  }

  void clearDevice() {
    if (_disposed) return;
    _health.clearBleHrDevice();
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _health.removeListener(_sync);
    super.dispose();
  }
}
