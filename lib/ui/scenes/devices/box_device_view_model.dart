import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/box_device_repository.dart';
import '../../../model/device/box_config.dart';
import '../../view_models/view_model.dart';

enum BoxScanResult { ok, permissionDenied, ignored }

enum BoxToggleOutcome {
  disconnected,
  connected,
  notBound,
  permissionDenied,
  conflict,
  openFailed,
  failed,
  ignored,
}

class BoxToggleResult {
  final BoxToggleOutcome outcome;
  final String detail;

  const BoxToggleResult(this.outcome, {this.detail = ''});
}

class BoxDeviceState {
  final bool scanning;
  final bool supported;
  final bool busy;
  final bool connected;
  final bool connecting;
  final String status;
  final String lastDetail;
  final TncDevice? device;
  final List<TncDevice> devices;
  final Map<String, String?> boundOwners;
  final int txCount;
  final int rxLines;
  final int beaconCount;
  final int rxMsgCount;
  final int ackCount;
  final int errCount;
  final String lastEvent;
  final Map<String, String> cfg;
  final DateTime? cfgAt;
  final List<String> logs;
  final int baud;
  final bool pushStatus;
  final bool feedPosEnabled;
  final bool myPositionReportable;
  final String mode;

  const BoxDeviceState({
    this.scanning = false,
    this.supported = true,
    this.busy = false,
    this.connected = false,
    this.connecting = false,
    this.status = BoxStatus.idle,
    this.lastDetail = '',
    this.device,
    this.devices = const <TncDevice>[],
    this.boundOwners = const <String, String?>{},
    this.txCount = 0,
    this.rxLines = 0,
    this.beaconCount = 0,
    this.rxMsgCount = 0,
    this.ackCount = 0,
    this.errCount = 0,
    this.lastEvent = '',
    this.cfg = const <String, String>{},
    this.cfgAt,
    this.logs = const <String>[],
    this.baud = 115200,
    this.pushStatus = true,
    this.feedPosEnabled = false,
    this.myPositionReportable = false,
    this.mode = 'auto',
  });

  bool get cardMode => boxCardMode(mode, cfg);

  String? get linkModeName => switch (cfg['link']) {
    '0' => 'wifi',
    '1' => 'bt',
    '2' => 'both',
    _ => null,
  };

  bool get passIsRxOnly => (cfg['pass'] ?? '') == '-1';

  bool get btWontWork =>
      device != null && device!.isBluetooth && linkModeName == 'wifi';

  String? boundOwnerOf(String deviceId) => boundOwners[deviceId];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoxDeviceState &&
          other.scanning == scanning &&
          other.supported == supported &&
          other.busy == busy &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.status == status &&
          other.lastDetail == lastDetail &&
          other.device == device &&
          listEquals(other.devices, devices) &&
          mapEquals(other.boundOwners, boundOwners) &&
          other.txCount == txCount &&
          other.rxLines == rxLines &&
          other.beaconCount == beaconCount &&
          other.rxMsgCount == rxMsgCount &&
          other.ackCount == ackCount &&
          other.errCount == errCount &&
          other.lastEvent == lastEvent &&
          mapEquals(other.cfg, cfg) &&
          other.cfgAt == cfgAt &&
          listEquals(other.logs, logs) &&
          other.baud == baud &&
          other.pushStatus == pushStatus &&
          other.feedPosEnabled == feedPosEnabled &&
          other.myPositionReportable == myPositionReportable &&
          other.mode == mode;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    scanning,
    supported,
    busy,
    connected,
    connecting,
    status,
    lastDetail,
    device,
    Object.hashAll(devices),
    Object.hashAll(boundOwners.entries.map((e) => Object.hash(e.key, e.value))),
    txCount,
    rxLines,
    beaconCount,
    rxMsgCount,
    ackCount,
    errCount,
    lastEvent,
    Object.hashAll(cfg.entries.map((e) => Object.hash(e.key, e.value))),
    cfgAt,
    Object.hashAll(logs),
    baud,
    pushStatus,
    feedPosEnabled,
    myPositionReportable,
    mode,
  ]);
}

class BoxDeviceViewModel extends ViewModel<BoxDeviceState> {
  BoxDeviceViewModel({required BoxDeviceRepository repo}) : this._(repo);

  BoxDeviceViewModel._(this._repo) : super(const BoxDeviceState()) {
    _repo.addListener(_sync);
    _sync();
    unawaited(_probe());
  }

  final BoxDeviceRepository _repo;
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;
  bool _disposed = false;

  Future<void> _probe() async {
    final ok = await _repo.box.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final link = _repo.box;
    final devices = List<TncDevice>.unmodifiable(link.devices);
    final owners = Map<String, String?>.unmodifiable(<String, String?>{
      for (final d in devices) d.id: _repo.deviceBoundBy(d.id),
    });
    final next = BoxDeviceState(
      scanning: _scanning,
      supported: _supported,
      busy: _busy,
      connected: link.connected,
      connecting: link.connecting,
      status: link.status,
      lastDetail: link.lastDetail,
      device: link.device,
      devices: devices,
      boundOwners: owners,
      txCount: link.txCount,
      rxLines: link.rxLines,
      beaconCount: link.beaconCount,
      rxMsgCount: link.rxMsgCount,
      ackCount: link.ackCount,
      errCount: link.errCount,
      lastEvent: link.lastEvent,
      cfg: Map<String, String>.unmodifiable(link.cfg),
      cfgAt: link.cfgAt,
      logs: List<String>.unmodifiable(link.logs),
      baud: link.config.baud,
      pushStatus: link.config.pushStatus,
      feedPosEnabled: link.config.feedPos,
      myPositionReportable: _repo.myPositionReportable,
      mode: link.config.mode,
    );
    if (next == state) return;
    state = next;
  }

  Future<BoxScanResult> scan() async {
    if (_disposed || _scanning || !_supported) return BoxScanResult.ignored;
    _scanning = true;
    _sync();
    final link = _repo.box;
    if (!await link.requestPermissions()) {
      if (_disposed) return BoxScanResult.ignored;
      _scanning = false;
      _sync();
      return BoxScanResult.permissionDenied;
    }
    if (_disposed) return BoxScanResult.ignored;
    await link.scan();
    if (_disposed) return BoxScanResult.ignored;
    _scanning = false;
    _sync();
    return BoxScanResult.ok;
  }

  Future<BoxToggleResult> toggleLink() async {
    if (_disposed || _busy || !_supported) {
      return const BoxToggleResult(BoxToggleOutcome.ignored);
    }
    _busy = true;
    _sync();
    final link = _repo.box;
    if (link.connected) {
      link.config.enabled = false;
      await link.persistConfig();
      if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
      await link.disconnect();
      if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
      _repo.adoptBoxLink(false);
      _busy = false;
      _sync();
      return const BoxToggleResult(BoxToggleOutcome.disconnected);
    }
    if (link.device == null) {
      _busy = false;
      _sync();
      return const BoxToggleResult(BoxToggleOutcome.notBound);
    }
    if (!await link.requestPermissions()) {
      if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
      _busy = false;
      _sync();
      return const BoxToggleResult(BoxToggleOutcome.permissionDenied);
    }
    if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
    final conflict = await _repo.guardDeviceConnect(DeviceSources.box);
    if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
    if (conflict != null) {
      _busy = false;
      _sync();
      return const BoxToggleResult(BoxToggleOutcome.conflict);
    }
    final ok = await link.connect();
    if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
    link.config.enabled = ok;
    await link.persistConfig();
    if (_disposed) return const BoxToggleResult(BoxToggleOutcome.ignored);
    _repo.adoptBoxLink(ok);
    _busy = false;
    _sync();
    if (ok) return const BoxToggleResult(BoxToggleOutcome.connected);
    if (link.status == BoxStatus.openFailed) {
      return const BoxToggleResult(BoxToggleOutcome.openFailed);
    }
    return BoxToggleResult(BoxToggleOutcome.failed, detail: link.lastDetail);
  }

  Future<void> setBaud(int baud) async {
    if (_disposed || baud <= 0) return;
    _repo.box.config.baud = baud;
    await _repo.box.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setMode(String mode) async {
    if (_disposed) return;
    _repo.box.config.mode = mode;
    await _repo.box.persistConfig();
    if (_disposed) return;
    _sync();
  }

  void bindDevice(TncDevice? device) {
    if (_disposed) return;
    _repo.box.bind(device);
    _sync();
  }

  Future<void> restart() async {
    if (_disposed) return;
    _busy = true;
    _sync();
    await _repo.box.restart();
    if (_disposed) return;
    _repo.reloadUi();
    _busy = false;
    _sync();
  }

  void readCfg() {
    if (_disposed) return;
    _repo.box.readCfg();
    _sync();
  }

  bool setCfg(String key, String value) {
    if (_disposed) return false;
    final ok = _repo.box.setCfg(key, value);
    _sync();
    return ok;
  }

  Future<void> refreshCfgDelayed() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (_disposed) return;
    _repo.box.readCfg();
    _sync();
  }

  Future<void> setPushStatus(bool value) async {
    if (_disposed) return;
    _repo.box.config.pushStatus = value;
    await _repo.box.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setFeedPos(bool value) async {
    if (_disposed) return;
    _repo.box.config.feedPos = value;
    await _repo.box.persistConfig();
    if (_disposed) return;
    _sync();
  }

  bool feedNow() {
    if (_disposed || !_repo.myPositionReportable) return false;
    final lat = _repo.myLat;
    final lng = _repo.myLng;
    if (lat == null || lng == null) return false;
    final ok = _repo.box.feedPos(
      lat: lat,
      lon: lng,
      altM: _repo.myAlt,
      speedMps: (_repo.mySpeed ?? 0) / 3.6,
      courseDeg: _repo.myCourse,
    );
    _sync();
    return ok;
  }

  void clearPos() {
    if (_disposed) return;
    _repo.box.clearPos();
    _sync();
  }

  void beacon() {
    if (_disposed) return;
    _repo.box.beacon();
    _sync();
  }

  void sendStatusPacket() {
    if (_disposed) return;
    _repo.box.sendStatusPacket();
    _sync();
  }

  void reconnectNet() {
    if (_disposed) return;
    _repo.box.reconnectNet();
    _sync();
  }

  void clearStations() {
    if (_disposed) return;
    _repo.box.clearStations();
    _sync();
  }

  void selfTest() {
    if (_disposed) return;
    _repo.box.selfTest();
    _sync();
  }

  void rebootBox() {
    if (_disposed) return;
    _repo.box.rebootBox();
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
