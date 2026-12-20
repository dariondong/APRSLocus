import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/radio/tnc_framing.dart';
import '../../../domain/repositories/tnc_device_repository.dart';
import '../../../model/device/tnc_config.dart';
import '../../view_models/view_model.dart';

enum TncScanResult { ok, permissionDenied, ignored }

enum TncToggleOutcome {
  disconnected,
  connected,
  notBound,
  permissionDenied,
  openFailed,
  failed,
  ignored,
}

class TncToggleResult {
  final TncToggleOutcome outcome;
  final String detail;

  const TncToggleResult(this.outcome, {this.detail = ''});
}

enum TncApplyResult {
  needConnected,
  framingChanged,
  paramsSent,
  ignored,
}

class TncTxTestResult {
  final bool ok;
  final int txFrames;
  final String? error;

  const TncTxTestResult({
    required this.ok,
    required this.txFrames,
    this.error,
  });
}

class TncDeviceState {
  final bool scanning;
  final bool supported;
  final bool busy;
  final bool connected;
  final bool connecting;
  final bool pkwdwplConnected;
  final bool tncPkwdwplConflict;
  final String status;
  final String lastError;
  final String lastDetail;
  final TncDevice? device;
  final List<TncDevice> devices;
  final List<TncDevice> serialDevices;
  final Map<String, String?> boundOwners;
  final int rxFrames;
  final int txFrames;
  final TncFramingMode framing;
  final int txDelayMs;
  final int txTailMs;
  final int persistence;
  final int slotTimeMs;
  final int channel;
  final int maxFrame;
  final String path;
  final String toCall;
  final int hardwareCmd;
  final int hardwareVal;
  final String initString;
  final int initDelayMs;
  final int serialBaud;
  final String txSerialId;
  final bool pushKissParams;
  final bool fullDuplex;
  final bool rfBeacon;
  final bool autoAck;
  final bool autoReconnect;

  const TncDeviceState({
    this.scanning = false,
    this.supported = true,
    this.busy = false,
    this.connected = false,
    this.connecting = false,
    this.pkwdwplConnected = false,
    this.tncPkwdwplConflict = false,
    this.status = TncStatus.idle,
    this.lastError = '',
    this.lastDetail = '',
    this.device,
    this.devices = const <TncDevice>[],
    this.serialDevices = const <TncDevice>[],
    this.boundOwners = const <String, String?>{},
    this.rxFrames = 0,
    this.txFrames = 0,
    this.framing = TncFramingMode.kiss,
    this.txDelayMs = 300,
    this.txTailMs = 50,
    this.persistence = 63,
    this.slotTimeMs = 100,
    this.channel = 0,
    this.maxFrame = 330,
    this.path = 'WIDE1-1,WIDE2-1',
    this.toCall = 'APALOC',
    this.hardwareCmd = -1,
    this.hardwareVal = 0,
    this.initString = '',
    this.initDelayMs = 300,
    this.serialBaud = 9600,
    this.txSerialId = '',
    this.pushKissParams = false,
    this.fullDuplex = false,
    this.rfBeacon = false,
    this.autoAck = true,
    this.autoReconnect = true,
  });

  String? boundOwnerOf(String deviceId) => boundOwners[deviceId];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TncDeviceState &&
          other.scanning == scanning &&
          other.supported == supported &&
          other.busy == busy &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.pkwdwplConnected == pkwdwplConnected &&
          other.tncPkwdwplConflict == tncPkwdwplConflict &&
          other.status == status &&
          other.lastError == lastError &&
          other.lastDetail == lastDetail &&
          other.device == device &&
          listEquals(other.devices, devices) &&
          listEquals(other.serialDevices, serialDevices) &&
          mapEquals(other.boundOwners, boundOwners) &&
          other.rxFrames == rxFrames &&
          other.txFrames == txFrames &&
          other.framing == framing &&
          other.txDelayMs == txDelayMs &&
          other.txTailMs == txTailMs &&
          other.persistence == persistence &&
          other.slotTimeMs == slotTimeMs &&
          other.channel == channel &&
          other.maxFrame == maxFrame &&
          other.path == path &&
          other.toCall == toCall &&
          other.hardwareCmd == hardwareCmd &&
          other.hardwareVal == hardwareVal &&
          other.initString == initString &&
          other.initDelayMs == initDelayMs &&
          other.serialBaud == serialBaud &&
          other.txSerialId == txSerialId &&
          other.pushKissParams == pushKissParams &&
          other.fullDuplex == fullDuplex &&
          other.rfBeacon == rfBeacon &&
          other.autoAck == autoAck &&
          other.autoReconnect == autoReconnect;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        scanning,
        supported,
        busy,
        connected,
        connecting,
        pkwdwplConnected,
        tncPkwdwplConflict,
        status,
        lastError,
        lastDetail,
        device,
        Object.hashAll(devices),
        Object.hashAll(serialDevices),
        Object.hashAll(
          boundOwners.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        rxFrames,
        txFrames,
        framing,
        txDelayMs,
        txTailMs,
        persistence,
        slotTimeMs,
        channel,
        maxFrame,
        path,
        toCall,
        hardwareCmd,
        hardwareVal,
        initString,
        initDelayMs,
        serialBaud,
        txSerialId,
        pushKissParams,
        fullDuplex,
        rfBeacon,
        autoAck,
        autoReconnect,
      ]);
}

class TncDeviceViewModel extends ViewModel<TncDeviceState> {
  TncDeviceViewModel({required TncDeviceRepository repo}) : this._(repo);

  TncDeviceViewModel._(this._repo) : super(const TncDeviceState()) {
    _repo.addListener(_sync);
    _sync();
    unawaited(_probe());
  }

  final TncDeviceRepository _repo;
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;
  List<TncDevice> _serialDevices = const <TncDevice>[];
  bool _disposed = false;

  bool get _desktopSerial =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;

  Future<void> _probe() async {
    final ok = await _repo.tnc.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final tnc = _repo.tnc;
    final c = tnc.config;
    final devices = List<TncDevice>.unmodifiable(tnc.devices);
    final selectedId = tnc.device?.id;
    final owners = Map<String, String?>.unmodifiable(<String, String?>{
      for (final d in devices)
        if (d.id != selectedId) d.id: _repo.deviceBoundBy(d.id),
    });
    final next = TncDeviceState(
      scanning: _scanning,
      supported: _supported,
      busy: _busy,
      connected: tnc.connected,
      connecting: tnc.connecting,
      pkwdwplConnected: _repo.pkwdwpl.connected,
      tncPkwdwplConflict: _repo.tncPkwdwplConflict,
      status: tnc.status,
      lastError: tnc.lastError,
      lastDetail: tnc.lastDetail,
      device: tnc.device,
      devices: devices,
      serialDevices: List<TncDevice>.unmodifiable(_serialDevices),
      boundOwners: owners,
      rxFrames: tnc.rxFrames,
      txFrames: tnc.txFrames,
      framing: c.framing,
      txDelayMs: c.txDelayMs,
      txTailMs: c.txTailMs,
      persistence: c.persistence,
      slotTimeMs: c.slotTimeMs,
      channel: c.channel,
      maxFrame: c.maxFrame,
      path: c.path,
      toCall: c.toCall,
      hardwareCmd: c.hardwareCmd,
      hardwareVal: c.hardwareVal,
      initString: c.initString,
      initDelayMs: c.initDelayMs,
      serialBaud: c.serialBaud,
      txSerialId: c.txSerialId,
      pushKissParams: c.pushKissParams,
      fullDuplex: c.fullDuplex,
      rfBeacon: c.rfBeacon,
      autoAck: c.autoAck,
      autoReconnect: c.autoReconnect,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> loadSerials() async {
    if (_disposed || !_desktopSerial) return;
    try {
      await _repo.tnc.scan();
      if (_disposed) return;
      _serialDevices =
          _repo.tnc.devices.where((d) => d.needsBaud).toList();
      _sync();
    } catch (error) {
      debugPrint('tnc loadSerials failed: $error');
    }
  }

  Future<void> setTxSerialId(String id) async {
    if (_disposed) return;
    _repo.tnc.config.txSerialId = id;
    _sync();
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<({String toCall, int serialBaud})> saveConfig({
    required int txDelayMs,
    required int txTailMs,
    required int persistence,
    required int slotTimeMs,
    required int channel,
    required int maxFrame,
    required String path,
    required String toCall,
    required int? hardwareCmd,
    required int hardwareVal,
    required String initString,
    required int initDelayMs,
    required int serialBaud,
  }) async {
    final tnc = _repo.tnc;
    final c = tnc.config;
    if (_disposed) {
      return (toCall: c.toCall, serialBaud: c.serialBaud);
    }
    c.txDelayMs = txDelayMs.clamp(0, 2550);
    c.txTailMs = txTailMs.clamp(0, 2550);
    c.persistence = persistence.clamp(0, 255);
    c.slotTimeMs = slotTimeMs.clamp(0, 2550);
    c.channel = channel.clamp(0, 15);
    c.maxFrame = maxFrame.clamp(0, 2048);
    c.path = path.trim();
    final tc = RfToCall.normalize(toCall);
    if (tc != null) c.toCall = tc;
    c.hardwareCmd =
        (hardwareCmd == null || hardwareCmd < 0) ? -1 : hardwareCmd.clamp(0, 15);
    c.hardwareVal = hardwareVal.clamp(0, 255);
    c.initString = initString;
    c.initDelayMs = initDelayMs.clamp(0, 5000);
    c.serialBaud = serialBaud.clamp(1200, 1000000);
    await tnc.persistConfig();
    if (_disposed) {
      return (toCall: c.toCall, serialBaud: c.serialBaud);
    }
    _sync();
    return (toCall: c.toCall, serialBaud: c.serialBaud);
  }

  Future<bool> setFraming(TncFramingMode mode) async {
    if (_disposed) return false;
    final tnc = _repo.tnc;
    if (tnc.config.framing == mode) return false;
    tnc.config.framing = mode;
    _sync();
    await tnc.persistConfig();
    if (_disposed) return false;
    if (tnc.connected) {
      await tnc.disconnect();
      if (_disposed) return false;
      await tnc.connect();
      if (_disposed) return false;
    }
    _repo.reloadUi();
    _sync();
    return true;
  }

  Future<TncApplyResult> applyParams({
    required Future<void> Function() beforeApply,
  }) async {
    if (_disposed) return TncApplyResult.ignored;
    await beforeApply();
    if (_disposed) return TncApplyResult.ignored;
    final tnc = _repo.tnc;
    if (!tnc.connected) return TncApplyResult.needConnected;
    if (tnc.config.framing == TncFramingMode.ax25Hdlc ||
        tnc.config.framing == TncFramingMode.textAprs) {
      if (tnc.device?.needsBaud == true) {
        await tnc.disconnect();
        if (_disposed) return TncApplyResult.ignored;
        await tnc.connect();
        if (_disposed) return TncApplyResult.ignored;
      }
      _sync();
      return TncApplyResult.framingChanged;
    }
    tnc.applyKiss();
    if (tnc.device?.needsBaud == true) {
      await tnc.disconnect();
      if (_disposed) return TncApplyResult.ignored;
      await tnc.connect();
      if (_disposed) return TncApplyResult.ignored;
    }
    _sync();
    return TncApplyResult.paramsSent;
  }

  Future<TncScanResult> scan() async {
    if (_disposed || _scanning || !_supported) return TncScanResult.ignored;
    _scanning = true;
    _sync();
    final tnc = _repo.tnc;
    if (!await tnc.requestPermissions()) {
      if (_disposed) return TncScanResult.ignored;
      _scanning = false;
      _sync();
      return TncScanResult.permissionDenied;
    }
    if (_disposed) return TncScanResult.ignored;
    await tnc.scan();
    if (_disposed) return TncScanResult.ignored;
    _scanning = false;
    _sync();
    return TncScanResult.ok;
  }

  Future<TncToggleResult> toggleLink({
    required Future<void> Function() beforeConnect,
  }) async {
    if (_disposed || _busy || !_supported) {
      return const TncToggleResult(TncToggleOutcome.ignored);
    }
    _busy = true;
    _sync();
    final tnc = _repo.tnc;
    if (tnc.connected) {
      await tnc.disconnect();
      if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
      _repo.adoptDeviceLink(DeviceSources.tnc, false);
      _repo.setConnStatus(ConnPhase.manual);
      _repo.reloadUi();
      _busy = false;
      _sync();
      return const TncToggleResult(TncToggleOutcome.disconnected);
    }
    if (tnc.device == null) {
      _busy = false;
      _sync();
      return const TncToggleResult(TncToggleOutcome.notBound);
    }
    if (!await tnc.requestPermissions()) {
      if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
      _busy = false;
      _sync();
      return const TncToggleResult(TncToggleOutcome.permissionDenied);
    }
    if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
    await _repo.guardDeviceConnect(DeviceSources.tnc);
    if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
    await beforeConnect();
    if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
    final ok = await tnc.connect();
    if (_disposed) return const TncToggleResult(TncToggleOutcome.ignored);
    _repo.adoptDeviceLink(DeviceSources.tnc, ok);
    if (ok) {
      _repo.setConnStatus(
        ConnPhase.tncConnected,
        arg: tnc.device?.label ?? '',
      );
      _repo.reloadUi();
      _busy = false;
      _sync();
      return const TncToggleResult(TncToggleOutcome.connected);
    }
    _repo.setConnStatus(ConnPhase.retryTnc, arg: tnc.lastError, seconds: 8);
    _repo.reloadUi();
    _busy = false;
    _sync();
    if (tnc.status == TncStatus.openFailed) {
      return const TncToggleResult(TncToggleOutcome.openFailed);
    }
    return TncToggleResult(TncToggleOutcome.failed, detail: tnc.lastDetail);
  }

  void unbindDevice() {
    if (_disposed) return;
    _repo.tnc.bind(null);
    _sync();
  }

  void bindDevice(TncDevice device) {
    if (_disposed) return;
    _repo.takeOverDeviceBinding(DeviceSources.tnc, device);
    _repo.tnc.bind(device);
    _sync();
  }

  Future<void> restart() async {
    if (_disposed || _busy) return;
    _busy = true;
    _sync();
    final tnc = _repo.tnc;
    await tnc.restart();
    if (_disposed) return;
    _repo.adoptDeviceLink(DeviceSources.tnc, tnc.connected);
    _repo.reloadUi();
    _busy = false;
    _sync();
  }

  Future<int?> sendInitString({
    required Future<void> Function() beforeSend,
  }) async {
    if (_disposed || !_repo.tnc.connected) return null;
    await beforeSend();
    if (_disposed) return null;
    final sent = await _repo.tnc.sendInitString();
    if (_disposed) return null;
    _sync();
    return sent;
  }

  bool kissReturn() {
    if (_disposed || !_repo.tnc.connected) return false;
    _repo.tnc.kissReturn();
    _sync();
    return true;
  }

  Future<TncTxTestResult> txSelfTest({
    required Future<void> Function() beforeTest,
  }) async {
    if (_disposed) {
      return TncTxTestResult(
        ok: false,
        txFrames: state.txFrames,
        error: 'disposed',
      );
    }
    await beforeTest();
    if (_disposed) {
      return TncTxTestResult(
        ok: false,
        txFrames: state.txFrames,
        error: 'disposed',
      );
    }
    final err = await _repo.tnc.txSelfTest(_repo.myFullCall, _repo.txPath);
    if (_disposed) {
      return TncTxTestResult(
        ok: err == null,
        txFrames: state.txFrames,
        error: err,
      );
    }
    _sync();
    return TncTxTestResult(
      ok: err == null,
      txFrames: _repo.tnc.txFrames,
      error: err,
    );
  }

  Future<void> setPushKissParams(bool value) async {
    if (_disposed) return;
    _repo.tnc.config.pushKissParams = value;
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setFullDuplex(bool value) async {
    if (_disposed) return;
    _repo.tnc.config.fullDuplex = value;
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setRfBeacon(bool value) async {
    if (_disposed) return;
    if (value && !_repo.ensureRfConsent(() => unawaited(setRfBeacon(true)))) {
      return;
    }
    _repo.tnc.config.rfBeacon = value;
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _repo.reloadUi();
    _sync();
  }

  Future<void> setAutoAck(bool value) async {
    if (_disposed) return;
    _repo.tnc.config.autoAck = value;
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAutoReconnect(bool value) async {
    if (_disposed) return;
    _repo.tnc.config.autoReconnect = value;
    await _repo.tnc.persistConfig();
    if (_disposed) return;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
