import 'package:flutter/foundation.dart';

import '../device/k10_setup.dart';
import '../device/k10_work_mode.dart';
import 'k10_device_repository.dart';

abstract class K10SetupRepository implements K10DeviceRepository {
  String get myFullCall;
  String? get k10RadioCall;
  double? get myLat;
  double? get myLng;
  double? get myAlt;
  K10WorkMode get k10WorkMode;
  int get k10AutoIntervalSec;
  K10WorkMode get k10TopologyMode;
  K10BeaconSource? get k10TopologyBeaconSource;
  bool get k10TopologyModeActive;
  bool get igateEnabled;
  bool get igateActive;
  bool get k10SetupNetworkReady;
  bool get k10SetupNetworkConnected;
  bool get k10SetupPositionReady;
  bool get k10SetupBeaconReady;
  bool get k10SetupBusy;
  Future<void> connectK10SetupNetwork();
  Future<bool> locateForK10Setup();
  Future<void> readK10SetupRadio();
  K10SetupPlan planK10Setup(K10SetupRequest request);
  bool approveK10Setup(K10SetupPlan plan, VoidCallback resume);
  Future<void> applyK10Setup(
    K10SetupPlan plan, {
    required bool Function() active,
    required void Function(K10SetupStep) progress,
  });
  Future<void> sendK10SetupBeacon();
}
