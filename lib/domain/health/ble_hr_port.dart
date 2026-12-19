import 'package:flutter/foundation.dart';

import '../../model/ble_hr_device.dart';

abstract interface class BleHrPort implements Listenable {
  bool get platformSupported;
  bool get supported;
  bool get scanning;
  List<BleHrDevice> get devices;
  bool get connected;
  String? get deviceName;
  int? get bpm;
  int? get batteryPct;
  String get lastError;
  Future<void> ensureInit();
  Future<bool> requestPermissions();
  Future<bool> startScan();
  Future<void> stopScan();
  Future<bool> connect(
    BleHrDevice d, {
    Set<String> busySppAddresses = const {},
  });
  Future<void> disconnect();
}
