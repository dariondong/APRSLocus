import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/tnc/tnc_base.dart';
import '../../../domain/repositories/device_control_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../model/device/nmea_gps_config.dart';
import '../../../model/nmea_fix.dart';
import '../../view_models/view_model.dart';

enum ExtGpsScanResult { ok, permissionDenied, ignored }

enum ExtGpsToggleOutcome {
  disconnected,
  connected,
  notBound,
  permissionDenied,
  conflict,
  openFailed,
  unsupported,
  failed,
  ignored,
}

class ExtGpsToggleResult {
  final ExtGpsToggleOutcome outcome;
  final String detail;

  const ExtGpsToggleResult(this.outcome, {this.detail = ''});
}

class ExtGpsDeviceState {
  final bool scanning;
  final bool supported;
  final bool busy;
  final bool connected;
  final bool connecting;
  final bool silent;
  final bool waitingFix;
  final bool fresh;
  final String status;
  final String lastDetail;
  final TncDevice? device;
  final List<TncDevice> devices;
  final Map<String, String?> boundOwners;
  final int fixes;
  final int rxBytes;
  final int noFixYet;
  final int checksumMismatches;
  final int rejected;
  final int ignored;
  final String fixType;
  final NmeaFix? lastFix;
  final bool strictChecksum;
  final bool autoReconnect;
  final List<String> logs;

  const ExtGpsDeviceState({
    this.scanning = false,
    this.supported = true,
    this.busy = false,
    this.connected = false,
    this.connecting = false,
    this.silent = false,
    this.waitingFix = false,
    this.fresh = false,
    this.status = NmeaGpsStatus.idle,
    this.lastDetail = '',
    this.device,
    this.devices = const <TncDevice>[],
    this.boundOwners = const <String, String?>{},
    this.fixes = 0,
    this.rxBytes = 0,
    this.noFixYet = 0,
    this.checksumMismatches = 0,
    this.rejected = 0,
    this.ignored = 0,
    this.fixType = '',
    this.lastFix,
    this.strictChecksum = true,
    this.autoReconnect = true,
    this.logs = const <String>[],
  });

  String? boundOwnerOf(String deviceId) => boundOwners[deviceId];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExtGpsDeviceState &&
          other.scanning == scanning &&
          other.supported == supported &&
          other.busy == busy &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.silent == silent &&
          other.waitingFix == waitingFix &&
          other.fresh == fresh &&
          other.status == status &&
          other.lastDetail == lastDetail &&
          other.device == device &&
          listEquals(other.devices, devices) &&
          mapEquals(other.boundOwners, boundOwners) &&
          other.fixes == fixes &&
          other.rxBytes == rxBytes &&
          other.noFixYet == noFixYet &&
          other.checksumMismatches == checksumMismatches &&
          other.rejected == rejected &&
          other.ignored == ignored &&
          other.fixType == fixType &&
          other.lastFix == lastFix &&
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
        silent,
        waitingFix,
        fresh,
        status,
        lastDetail,
        device,
        Object.hashAll(devices),
        Object.hashAll(
          boundOwners.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        fixes,
        rxBytes,
        noFixYet,
        checksumMismatches,
        rejected,
        ignored,
        fixType,
        lastFix,
        strictChecksum,
        autoReconnect,
        Object.hashAll(logs),
      ]);
}

class ExtGpsDeviceViewModel extends ViewModel<ExtGpsDeviceState> {
  ExtGpsDeviceViewModel({
    required DeviceControlRepository control,
    required DeviceLinksRepository links,
  }) : this._(control, links);

  ExtGpsDeviceViewModel._(this._control, this._links)
      : super(const ExtGpsDeviceState()) {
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
    final ok = await _links.nmeaGps.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final link = _links.nmeaGps;
    final devices = List<TncDevice>.unmodifiable(link.devices);
    final selectedId = link.device?.id;
    final owners = Map<String, String?>.unmodifiable(<String, String?>{
      for (final d in devices)
        if (d.id != selectedId) d.id: _control.deviceBoundBy(d.id),
    });
    final next = ExtGpsDeviceState(
      scanning: _scanning,
      supported: _supported,
      busy: _busy,
      connected: link.connected,
      connecting: link.connecting,
      silent: link.silent,
      waitingFix: link.waitingFix,
      fresh: link.fresh,
      status: link.status,
      lastDetail: link.lastDetail,
      device: link.device,
      devices: devices,
      boundOwners: owners,
      fixes: link.fixes,
      rxBytes: link.rxBytes,
      noFixYet: link.noFixYet,
      checksumMismatches: link.checksumMismatches,
      rejected: link.rejected,
      ignored: link.ignored,
      fixType: link.fixType,
      lastFix: link.lastFix,
      strictChecksum: link.config.strictChecksum,
      autoReconnect: link.config.autoReconnect,
      logs: List<String>.unmodifiable(link.logs),
    );
    if (next == state) return;
    state = next;
  }

  Future<ExtGpsScanResult> scan() async {
    if (_disposed || _scanning || !_supported) {
      return ExtGpsScanResult.ignored;
    }
    _scanning = true;
    _sync();
    final link = _links.nmeaGps;
    if (!await link.requestPermissions()) {
      if (_disposed) return ExtGpsScanResult.ignored;
      _scanning = false;
      _sync();
      return ExtGpsScanResult.permissionDenied;
    }
    if (_disposed) return ExtGpsScanResult.ignored;
    await link.scan();
    if (_disposed) return ExtGpsScanResult.ignored;
    _scanning = false;
    _sync();
    return ExtGpsScanResult.ok;
  }

  Future<ExtGpsToggleResult> toggleLink() async {
    if (_disposed || _busy || !_supported) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
    }
    _busy = true;
    _sync();
    final link = _links.nmeaGps;
    if (link.connected) {
      await link.disconnect();
      if (_disposed) {
        return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
      }
      _control.adoptDeviceLink(DeviceSources.nmeaGps, false);
      _control.reloadUi();
      _busy = false;
      _sync();
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.disconnected);
    }
    if (link.device == null) {
      _busy = false;
      _sync();
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.notBound);
    }
    if (!await link.requestPermissions()) {
      if (_disposed) {
        return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
      }
      _busy = false;
      _sync();
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.permissionDenied);
    }
    if (_disposed) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
    }
    final conflict = await _control.guardDeviceConnect(DeviceSources.nmeaGps);
    if (_disposed) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
    }
    if (conflict != null) {
      _busy = false;
      _sync();
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.conflict);
    }
    final ok = await link.connect();
    if (_disposed) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.ignored);
    }
    _control.adoptDeviceLink(DeviceSources.nmeaGps, ok);
    _control.reloadUi();
    _busy = false;
    _sync();
    if (ok) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.connected);
    }
    if (link.status == NmeaGpsStatus.openFailed) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.openFailed);
    }
    if (link.status == NmeaGpsStatus.unsupported) {
      return const ExtGpsToggleResult(ExtGpsToggleOutcome.unsupported);
    }
    return ExtGpsToggleResult(
      ExtGpsToggleOutcome.failed,
      detail: link.lastDetail,
    );
  }

  void bindDevice(TncDevice? device) {
    if (_disposed) return;
    _links.nmeaGps.bind(device);
    _sync();
  }

  Future<void> restart() async {
    if (_disposed) return;
    _busy = true;
    _sync();
    final link = _links.nmeaGps;
    await link.restart();
    if (_disposed) return;
    _control.adoptDeviceLink(DeviceSources.nmeaGps, link.connected);
    _control.reloadUi();
    _busy = false;
    _sync();
  }

  Future<void> setStrictChecksum(bool value) async {
    if (_disposed) return;
    final link = _links.nmeaGps;
    link.config.strictChecksum = value;
    await link.persistConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAutoReconnect(bool value) async {
    if (_disposed) return;
    final link = _links.nmeaGps;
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
