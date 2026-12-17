import 'dart:async';

import 'package:aprslocus/domain/radio/rig/rig_daemon_base.dart';
import 'package:aprslocus/domain/repositories/rig_repository.dart';
import 'package:flutter/foundation.dart';

class FakeRigDaemon implements RigDaemon {
  @override
  bool supported = false;

  @override
  bool running = false;

  @override
  bool reused = false;

  @override
  String exe = '';

  @override
  RigDaemonError error = RigDaemonError.none;

  @override
  String log = '';

  int locateCalls = 0;
  int startCalls = 0;
  int stopCalls = 0;
  List<RigModel> models = const <RigModel>[];
  List<String> ports = const <String>[];
  Completer<void>? locateGate;
  Completer<void>? startGate;
  Completer<void>? stopGate;
  RigDaemonConfig? lastConfig;
  bool? lastReuseExisting;

  @override
  Future<String> locate() async {
    locateCalls++;
    final gate = locateGate;
    if (gate != null) await gate.future;
    return exe;
  }

  @override
  Future<bool> start(RigDaemonConfig cfg, {bool reuseExisting = false}) async {
    startCalls++;
    lastConfig = cfg;
    lastReuseExisting = reuseExisting;
    final gate = startGate;
    if (gate != null) await gate.future;
    running = true;
    reused = reuseExisting;
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    final gate = stopGate;
    if (gate != null) await gate.future;
    running = false;
    reused = false;
  }

  @override
  Future<List<RigModel>> listModels() async => models;

  @override
  Future<List<String>> listPorts() async => ports;
}

class FakeRigRepository extends ChangeNotifier implements RigRepository {
  final FakeRigDaemon daemon = FakeRigDaemon();
  final List<String> calls = <String>[];
  Completer<void>? stopGate;
  Completer<void>? startGate;

  @override
  bool rigOn = false;

  @override
  String rigHost = '';

  @override
  int rigPort = 0;

  @override
  bool rigConnected = false;

  @override
  bool rigBusy = false;

  @override
  String rigError = '';

  @override
  String rigInfo = '';

  @override
  int? rigFreqHz;

  @override
  String rigMode = '';

  @override
  bool rigPtt = false;

  @override
  String rigAddr = '';

  @override
  bool rigLocalOn = false;

  @override
  String rigLocalDevice = '';

  @override
  int rigLocalModel = 0;

  @override
  int rigLocalBaud = 0;

  @override
  String rigLocalPttType = 'RIG';

  @override
  int rigLocalPort = 0;

  @override
  bool rigReuseExisting = true;

  @override
  bool rigDaemonBusy = false;

  @override
  RigDaemonError rigDaemonError = RigDaemonError.none;

  @override
  RigDaemon get rigDaemon => daemon;

  @override
  bool rigKeyTx = true;

  @override
  int rigTxFreqHz = 0;

  @override
  String rigTxMode = '';

  void publish() => notifyListeners();

  @override
  void setRigHost(String v) {
    calls.add('setRigHost');
    rigHost = v.trim();
    notifyListeners();
  }

  @override
  void setRigPort(int v) {
    calls.add('setRigPort');
    rigPort = v;
    notifyListeners();
  }

  @override
  void setRigLocalModel(int v) {
    calls.add('setRigLocalModel');
    rigLocalModel = v;
    notifyListeners();
  }

  @override
  void setRigLocalDevice(String v) {
    calls.add('setRigLocalDevice');
    rigLocalDevice = v;
    notifyListeners();
  }

  @override
  void setRigLocalBaud(int v) {
    calls.add('setRigLocalBaud');
    rigLocalBaud = v;
    notifyListeners();
  }

  @override
  void setRigLocalPttType(String v) {
    calls.add('setRigLocalPttType');
    rigLocalPttType = v;
    notifyListeners();
  }

  @override
  void setRigLocalPort(int v) {
    calls.add('setRigLocalPort');
    rigLocalPort = v;
    notifyListeners();
  }

  @override
  void setRigKeyTx(bool v) {
    calls.add('setRigKeyTx');
    rigKeyTx = v;
    notifyListeners();
  }

  @override
  void setRigTxFreq(int hz) {
    calls.add('setRigTxFreq');
    rigTxFreqHz = hz;
    notifyListeners();
  }

  @override
  void setRigTxMode(String mode) {
    calls.add('setRigTxMode');
    rigTxMode = mode;
    notifyListeners();
  }

  @override
  Future<void> setRigLocalOn(bool v) async {
    calls.add('setRigLocalOn');
    rigLocalOn = v;
    notifyListeners();
  }

  @override
  Future<void> setRigReuseExisting(bool v) async {
    calls.add('setRigReuseExisting');
    rigReuseExisting = v;
    notifyListeners();
  }

  @override
  Future<void> setRigOn(bool v) async {
    calls.add('setRigOn');
    rigOn = v;
    notifyListeners();
  }

  @override
  Future<void> reconnectRig() async {
    calls.add('reconnectRig');
  }

  @override
  Future<bool> startRigDaemon({bool connect = true}) async {
    calls.add('startRigDaemon');
    final gate = startGate;
    if (gate != null) await gate.future;
    rigDaemonBusy = false;
    notifyListeners();
    return true;
  }

  @override
  Future<void> stopRigDaemon() async {
    calls.add('stopRigDaemon');
    final gate = stopGate;
    if (gate != null) await gate.future;
    rigDaemonBusy = false;
    notifyListeners();
  }

  @override
  Future<void> rigSetFreq(int hz) async {
    calls.add('rigSetFreq');
    rigFreqHz = hz;
    notifyListeners();
  }

  @override
  Future<void> rigSetMode(String mode) async {
    calls.add('rigSetMode');
    rigMode = mode;
    notifyListeners();
  }

  @override
  Future<void> rigSetPtt(bool on) async {
    calls.add('rigSetPtt:$on');
  }
}
