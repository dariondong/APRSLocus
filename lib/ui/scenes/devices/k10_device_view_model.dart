import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/k10_device_repository.dart';
import '../../../model/device/k10_config.dart';
import '../../view_models/view_model.dart';

enum K10ScanResult { ok, permissionMissingWarning, ignored }

enum K10ToggleOutcome {
  disconnected,
  connected,
  notBound,
  permissionDenied,
  conflict,
  usbLineCodingFailed,
  openFailed,
  unsupported,
  failed,
  ignored,
}

class K10ToggleResult {
  final K10ToggleOutcome outcome;
  final String detail;

  const K10ToggleResult(this.outcome, {this.detail = ''});
}

class K10DeviceState {
  final bool scanning;
  final bool supported;
  final bool busy;
  final bool connected;
  final bool connecting;
  final bool usingUsb;
  final bool receivingAprs;
  final String status;
  final String lastError;
  final String lastDetail;
  final String k10Mode;
  final TncDevice? device;
  final List<TncDevice> devices;
  final Map<String, String?> boundOwners;
  final int rxFrames;
  final int rxBytes;
  final DateTime? lastRxAt;
  final String? lastLine;
  final bool autoReconnect;
  final List<String> logs;

  const K10DeviceState({
    this.scanning = false,
    this.supported = true,
    this.busy = false,
    this.connected = false,
    this.connecting = false,
    this.usingUsb = false,
    this.receivingAprs = false,
    this.status = K10Status.idle,
    this.lastError = '',
    this.lastDetail = '',
    this.k10Mode = 'radio',
    this.device,
    this.devices = const <TncDevice>[],
    this.boundOwners = const <String, String?>{},
    this.rxFrames = 0,
    this.rxBytes = 0,
    this.lastRxAt,
    this.lastLine,
    this.autoReconnect = true,
    this.logs = const <String>[],
  });

  String? boundOwnerOf(String deviceId) => boundOwners[deviceId];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10DeviceState &&
          other.scanning == scanning &&
          other.supported == supported &&
          other.busy == busy &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.usingUsb == usingUsb &&
          other.receivingAprs == receivingAprs &&
          other.status == status &&
          other.lastError == lastError &&
          other.lastDetail == lastDetail &&
          other.k10Mode == k10Mode &&
          other.device == device &&
          listEquals(other.devices, devices) &&
          mapEquals(other.boundOwners, boundOwners) &&
          other.rxFrames == rxFrames &&
          other.rxBytes == rxBytes &&
          other.lastRxAt == lastRxAt &&
          other.lastLine == lastLine &&
          other.autoReconnect == autoReconnect &&
          listEquals(other.logs, logs);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        scanning,
        supported,
        busy,
        connected,
        connecting,
        usingUsb,
        receivingAprs,
        status,
        lastError,
        lastDetail,
        k10Mode,
        device,
        Object.hashAll(devices),
        Object.hashAll(
          boundOwners.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        rxFrames,
        rxBytes,
        lastRxAt,
        lastLine,
        autoReconnect,
        Object.hashAll(logs),
      ]);
}

class K10DeviceViewModel extends ViewModel<K10DeviceState> {
  K10DeviceViewModel({required K10DeviceRepository repo}) : this._(repo);

  K10DeviceViewModel._(this._repo) : super(const K10DeviceState()) {
    _repo.addListener(_sync);
    _sync();
    unawaited(_probe());
  }

  final K10DeviceRepository _repo;
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;
  Object? _connectRequest;
  bool _disposed = false;

  Future<void> _probe() async {
    final ok = await _repo.k10.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final devices = List<TncDevice>.unmodifiable(link.devices);
    final selectedId = link.device?.id;
    final owners = Map<String, String?>.unmodifiable(<String, String?>{
      for (final d in devices)
        if (d.id != selectedId) d.id: _repo.deviceBoundBy(d.id),
    });
    final next = K10DeviceState(
      scanning: _scanning,
      supported: _supported,
      busy: _busy,
      connected: link.connected,
      connecting: link.connecting,
      usingUsb: link.usingUsb,
      receivingAprs: link.receivingAprs,
      status: link.status,
      lastError: link.lastError,
      lastDetail: link.lastDetail,
      k10Mode: link.connected && !link.usingUsb ? _repo.k10Mode : state.k10Mode,
      device: link.device,
      devices: devices,
      boundOwners: owners,
      rxFrames: link.rxFrames,
      rxBytes: link.rxBytes,
      lastRxAt: link.lastRxAt,
      lastLine: link.lastLine,
      autoReconnect: link.config.autoReconnect,
      logs: List<String>.unmodifiable(link.logs),
    );
    if (next == state) return;
    state = next;
  }

  Future<K10ScanResult> scan({bool usbOnly = false}) async {
    if (_disposed || _scanning || !_supported) return K10ScanResult.ignored;
    _scanning = true;
    _sync();
    final link = _repo.k10;
    final permitted = usbOnly || await link.requestPermissions(forScan: true);
    if (_disposed) return K10ScanResult.ignored;
    await link.scan(usbOnly: usbOnly || !permitted);
    if (_disposed) return K10ScanResult.ignored;
    _scanning = false;
    _sync();
    return permitted
        ? K10ScanResult.ok
        : K10ScanResult.permissionMissingWarning;
  }

  Future<K10ToggleResult> toggleLink() async {
    const ignored = K10ToggleResult(K10ToggleOutcome.ignored);
    if (_disposed || _busy || !_supported) {
      return ignored;
    }
    final link = _repo.k10;
    final disconnecting = link.connected;
    final request = disconnecting ? null : Object();
    _connectRequest = request;
    _busy = true;
    _sync();

    bool current() => !_disposed && identical(_connectRequest, request);

    try {
      if (disconnecting) {
        await _disableLink();
        if (!current()) return ignored;
        _repo.reloadUi();
        return const K10ToggleResult(K10ToggleOutcome.disconnected);
      }
      final target = link.device;
      if (target == null) {
        return const K10ToggleResult(K10ToggleOutcome.notBound);
      }
      final permitted = await link.requestPermissions();
      if (!current()) return ignored;
      if (!permitted) {
        return const K10ToggleResult(K10ToggleOutcome.permissionDenied);
      }
      final conflict = await _repo.guardDeviceConnect(DeviceSources.k10);
      if (!current()) return ignored;
      if (conflict != null) {
        return const K10ToggleResult(K10ToggleOutcome.conflict);
      }
      if (link.connecting ||
          link.device?.id != target.id ||
          link.device?.kind != target.kind) {
        return ignored;
      }
      link.config.enabled = true;
      _repo.beginK10Connect();
      final ok = await link.connect();
      if (!identical(_connectRequest, request) || !link.config.enabled) {
        return ignored;
      }
      final connected = ok && link.connected;
      _repo.adoptK10Link(connected);
      await link.persistConfig();
      if (!current()) return ignored;
      _repo.reloadUi();
      if (connected) return const K10ToggleResult(K10ToggleOutcome.connected);
      if (link.lastError == k10UsbLineCodingError) {
        return const K10ToggleResult(K10ToggleOutcome.usbLineCodingFailed);
      }
      if (link.status == K10Status.openFailed) {
        return const K10ToggleResult(K10ToggleOutcome.openFailed);
      }
      if (link.status == K10Status.unsupported) {
        return const K10ToggleResult(K10ToggleOutcome.unsupported);
      }
      return K10ToggleResult(K10ToggleOutcome.failed, detail: link.lastDetail);
    } finally {
      if (identical(_connectRequest, request)) {
        _connectRequest = null;
        _busy = false;
        _sync();
      }
    }
  }

  Future<void> unbindDevice() async {
    if (_disposed || (_busy && _connectRequest == null)) return;
    _connectRequest = null;
    _busy = true;
    _sync();
    try {
      await _disableLink();
      _repo.k10.bind(null);
      _repo.reloadUi();
    } finally {
      _busy = false;
      _sync();
    }
  }

  Future<void> _disableLink() async {
    final link = _repo.k10;
    link.config.enabled = false;
    _repo.adoptK10Link(false);
    try {
      if (link.connected || link.connecting) await link.disconnect();
    } finally {
      await link.persistConfig();
    }
  }

  void bindDevice(TncDevice device) {
    if (_disposed || _busy) return;
    final link = _repo.k10;
    if (!link.connected &&
        !link.connecting &&
        link.config.enabled &&
        (link.device?.id != device.id || link.device?.kind != device.kind)) {
      link.config.enabled = false;
      _repo.adoptK10Link(false);
      unawaited(link.persistConfig());
    }
    link.bind(device);
    _sync();
  }

  Future<void> setAutoReconnect(bool value) async {
    if (_disposed) return;
    final link = _repo.k10;
    link.config.autoReconnect = value;
    await link.persistConfig();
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
