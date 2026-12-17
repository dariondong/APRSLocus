import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../model/device/pkwdwpl_config.dart';
import '../../view_models/view_model.dart';

enum PkwdwplScanResult { ok, permissionDenied, ignored }

enum PkwdwplToggleOutcome {
  disconnected,
  connected,
  notBound,
  permissionDenied,
  conflict,
  openFailed,
  failed,
  ignored,
}

class PkwdwplToggleResult {
  final PkwdwplToggleOutcome outcome;
  final String detail;

  const PkwdwplToggleResult(this.outcome, {this.detail = ''});
}

class PkwdwplDeviceState {
  final bool scanning;
  final bool supported;
  final bool busy;
  final bool connected;
  final bool connecting;
  final bool tncConnected;
  final bool tncPkwdwplConflict;
  final String status;
  final String lastDetail;
  final TncDevice? device;
  final List<TncDevice> devices;
  final Map<String, String?> boundOwners;
  final int rxFrames;
  final int rxBytes;
  final int rejected;
  final int checksumMismatches;
  final int ignoredLines;
  final int frameOverflows;
  final bool strictChecksum;
  final bool autoReconnect;
  final List<String> logs;

  const PkwdwplDeviceState({
    this.scanning = false,
    this.supported = true,
    this.busy = false,
    this.connected = false,
    this.connecting = false,
    this.tncConnected = false,
    this.tncPkwdwplConflict = false,
    this.status = PkwdwplStatus.idle,
    this.lastDetail = '',
    this.device,
    this.devices = const <TncDevice>[],
    this.boundOwners = const <String, String?>{},
    this.rxFrames = 0,
    this.rxBytes = 0,
    this.rejected = 0,
    this.checksumMismatches = 0,
    this.ignoredLines = 0,
    this.frameOverflows = 0,
    this.strictChecksum = true,
    this.autoReconnect = true,
    this.logs = const <String>[],
  });

  String? boundOwnerOf(String deviceId) => boundOwners[deviceId];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PkwdwplDeviceState &&
          other.scanning == scanning &&
          other.supported == supported &&
          other.busy == busy &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.tncConnected == tncConnected &&
          other.tncPkwdwplConflict == tncPkwdwplConflict &&
          other.status == status &&
          other.lastDetail == lastDetail &&
          other.device == device &&
          listEquals(other.devices, devices) &&
          mapEquals(other.boundOwners, boundOwners) &&
          other.rxFrames == rxFrames &&
          other.rxBytes == rxBytes &&
          other.rejected == rejected &&
          other.checksumMismatches == checksumMismatches &&
          other.ignoredLines == ignoredLines &&
          other.frameOverflows == frameOverflows &&
          other.strictChecksum == strictChecksum &&
          other.autoReconnect == autoReconnect &&
          listEquals(other.logs, logs);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        scanning,
        supported,
        busy,
        connected,
        connecting,
        tncConnected,
        tncPkwdwplConflict,
        status,
        lastDetail,
        device,
        Object.hashAll(devices),
        Object.hashAll(
          boundOwners.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        rxFrames,
        rxBytes,
        rejected,
        checksumMismatches,
        ignoredLines,
        frameOverflows,
        strictChecksum,
        autoReconnect,
        Object.hashAll(logs),
      ]);
}

class PkwdwplDeviceViewModel extends ViewModel<PkwdwplDeviceState> {
  PkwdwplDeviceViewModel({
    required DeviceControlRepository control,
    required DeviceLinksRepository links,
  }) : this._(control, links);

  PkwdwplDeviceViewModel._(this._control, this._links)
      : super(const PkwdwplDeviceState()) {
    _control.addListener(_sync);
    _links.addListener(_sync);
    _sync();
    unawaited(_probe());
  }

  final DeviceControlRepository _control;
  final DeviceLinksRepository _links;
  bool _scanning = false;
  bool _supported = true;
  bool _busy = false;
  bool _disposed = false;

  Future<void> _probe() async {
    final ok = await _links.pkwdwpl.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final link = _links.pkwdwpl;
    final devices = List<TncDevice>.unmodifiable(link.devices);
    final selectedId = link.device?.id;
    final owners = Map<String, String?>.unmodifiable(<String, String?>{
      for (final d in devices)
        if (d.id != selectedId) d.id: _control.deviceBoundBy(d.id),
    });
    final next = PkwdwplDeviceState(
      scanning: _scanning,
      supported: _supported,
      busy: _busy,
      connected: link.connected,
      connecting: link.connecting,
      tncConnected: _links.tnc.connected,
      tncPkwdwplConflict: _control.tncPkwdwplConflict,
      status: link.status,
      lastDetail: link.lastDetail,
      device: link.device,
      devices: devices,
      boundOwners: owners,
      rxFrames: link.rxFrames,
      rxBytes: link.rxBytes,
      rejected: link.rejected,
      checksumMismatches: link.checksumMismatches,
      ignoredLines: link.ignoredLines,
      frameOverflows: link.frameOverflows,
      strictChecksum: link.config.strictChecksum,
      autoReconnect: link.config.autoReconnect,
      logs: List<String>.unmodifiable(link.logs),
    );
    if (next == state) return;
    state = next;
  }

  Future<PkwdwplScanResult> scan() async {
    if (_disposed || _scanning || !_supported) {
      return PkwdwplScanResult.ignored;
    }
    _scanning = true;
    _sync();
    final link = _links.pkwdwpl;
    if (!await link.requestPermissions()) {
      if (_disposed) return PkwdwplScanResult.ignored;
      _scanning = false;
      _sync();
      return PkwdwplScanResult.permissionDenied;
    }
    if (_disposed) return PkwdwplScanResult.ignored;
    await link.scan();
    if (_disposed) return PkwdwplScanResult.ignored;
    _scanning = false;
    _sync();
    return PkwdwplScanResult.ok;
  }

  Future<PkwdwplToggleResult> toggleLink() async {
    if (_disposed || _busy || !_supported) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
    }
    _busy = true;
    _sync();
    final link = _links.pkwdwpl;
    if (link.connected) {
      await link.disconnect();
      if (_disposed) {
        return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
      }
      _control.adoptDeviceLink(DeviceSources.pkwdwpl, false);
      _control.setConnStatus(ConnPhase.manual);
      _control.reloadUi();
      _busy = false;
      _sync();
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.disconnected);
    }
    if (link.device == null) {
      _busy = false;
      _sync();
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.notBound);
    }
    if (!await link.requestPermissions()) {
      if (_disposed) {
        return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
      }
      _busy = false;
      _sync();
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.permissionDenied);
    }
    if (_disposed) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
    }
    final conflict = await _control.guardDeviceConnect(DeviceSources.pkwdwpl);
    if (_disposed) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
    }
    if (conflict != null) {
      _busy = false;
      _sync();
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.conflict);
    }
    final ok = await link.connect();
    if (_disposed) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.ignored);
    }
    _control.adoptDeviceLink(DeviceSources.pkwdwpl, ok);
    if (ok) {
      _control.setConnStatus(
        ConnPhase.pkwdwplConnected,
        arg: link.device?.label ?? '',
      );
    }
    _control.reloadUi();
    _busy = false;
    _sync();
    if (ok) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.connected);
    }
    if (link.status == PkwdwplStatus.openFailed) {
      return const PkwdwplToggleResult(PkwdwplToggleOutcome.openFailed);
    }
    return PkwdwplToggleResult(
      PkwdwplToggleOutcome.failed,
      detail: link.lastDetail,
    );
  }

  void unbindDevice() {
    if (_disposed) return;
    _links.pkwdwpl.bind(null);
    _sync();
  }

  void bindDevice(TncDevice device) {
    if (_disposed) return;
    _control.takeOverDeviceBinding(DeviceSources.pkwdwpl, device);
    _links.pkwdwpl.bind(device);
    _sync();
  }

  Future<void> restart() async {
    if (_disposed) return;
    _busy = true;
    _sync();
    final link = _links.pkwdwpl;
    await link.restart();
    if (_disposed) return;
    _control.adoptDeviceLink(DeviceSources.pkwdwpl, link.connected);
    _control.reloadUi();
    _busy = false;
    _sync();
  }

  Future<void> setStrictChecksum(bool value) async {
    if (_disposed) return;
    final link = _links.pkwdwpl;
    link.config.strictChecksum = value;
    await link.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAutoReconnect(bool value) async {
    if (_disposed) return;
    final link = _links.pkwdwpl;
    link.config.autoReconnect = value;
    await link.persistConfig();
    if (_disposed) return;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _control.removeListener(_sync);
    _links.removeListener(_sync);
    super.dispose();
  }
}
