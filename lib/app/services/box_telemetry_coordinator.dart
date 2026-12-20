// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/devices/box_link.dart';
import '../../model/device/box_config.dart';
import '../../model/log_entry.dart';
import '../../domain/repositories/box_device_repository.dart';
import '../../domain/device/device_sources.dart';

class BoxTelemetryCoordinator
    with ChangeNotifier
    implements BoxDeviceRepository {
  BoxTelemetryCoordinator({
    BoxLink? box,
    bool Function()? myPositionReportable,
    bool Function()? myHasFix,
    double? Function()? myLat,
    double? Function()? myLng,
    double? Function()? myAlt,
    double? Function()? mySpeed,
    double? Function()? myCourse,
    double Function()? myAccuracy,
    bool Function()? isAprsIsUp,
    int Function()? unreadMessages,
    int? Function()? myHr,
    int? Function()? batteryLevel,
    double? Function()? tripMileageKm,
    double? Function()? totalMileageKm,
    int? Function()? nextBeaconSec,
    int? Function()? beaconIntervalSec,
    int Function()? stepsToday,
    bool Function()? crashDetectEnabled,
    List<BoxNearRow> Function()? nearbyRows,
    bool Function()? isUserDisconnected,
    void Function(bool up)? onAdoptBoxLink,
    Future<String?> Function(String src)? onGuardDeviceConnect,
    VoidCallback? onReloadUi,
    String? Function(String? deviceId)? onDeviceBoundBy,
    void Function(String src, bool up)? onSetLinkUp,
    VoidCallback? onScheduleReconnectIfNeeded,
    VoidCallback? onNotifyRx,
    void Function(LogLevel level, String source, String message)? onLog,
  })  : box = box ?? BoxLink(),
        _myPositionReportable = myPositionReportable,
        _myHasFix = myHasFix,
        _myLat = myLat,
        _myLng = myLng,
        _myAlt = myAlt,
        _mySpeed = mySpeed,
        _myCourse = myCourse,
        _myAccuracy = myAccuracy,
        _isAprsIsUp = isAprsIsUp,
        _unreadMessages = unreadMessages,
        _myHr = myHr,
        _batteryLevel = batteryLevel,
        _tripMileageKm = tripMileageKm,
        _totalMileageKm = totalMileageKm,
        _nextBeaconSec = nextBeaconSec,
        _beaconIntervalSec = beaconIntervalSec,
        _stepsToday = stepsToday,
        _crashDetectEnabled = crashDetectEnabled,
        _nearbyRows = nearbyRows,
        _isUserDisconnected = isUserDisconnected,
        _onAdoptBoxLink = onAdoptBoxLink,
        _onGuardDeviceConnect = onGuardDeviceConnect,
        _onReloadUi = onReloadUi,
        _onDeviceBoundBy = onDeviceBoundBy,
        _onSetLinkUp = onSetLinkUp,
        _onScheduleReconnectIfNeeded = onScheduleReconnectIfNeeded,
        _onNotifyRx = onNotifyRx,
        _onLog = onLog {
    this.box.addListener(_onBoxChanged);
    _eventsSub = this.box.events.listen(_onBoxEvent);
    _closedSub = this.box.closedEvents.listen((_) => _onBoxClosed());
    _syncTimers();
  }

  @override
  final BoxLink box;

  final bool Function()? _myPositionReportable;
  final bool Function()? _myHasFix;
  final double? Function()? _myLat;
  final double? Function()? _myLng;
  final double? Function()? _myAlt;
  final double? Function()? _mySpeed;
  final double? Function()? _myCourse;
  final double Function()? _myAccuracy;
  final bool Function()? _isAprsIsUp;
  final int Function()? _unreadMessages;
  final int? Function()? _myHr;
  final int? Function()? _batteryLevel;
  final double? Function()? _tripMileageKm;
  final double? Function()? _totalMileageKm;
  final int? Function()? _nextBeaconSec;
  final int? Function()? _beaconIntervalSec;
  final int Function()? _stepsToday;
  final bool Function()? _crashDetectEnabled;
  final List<BoxNearRow> Function()? _nearbyRows;
  final bool Function()? _isUserDisconnected;

  final void Function(bool up)? _onAdoptBoxLink;
  final Future<String?> Function(String src)? _onGuardDeviceConnect;
  final VoidCallback? _onReloadUi;
  final String? Function(String? deviceId)? _onDeviceBoundBy;
  final void Function(String src, bool up)? _onSetLinkUp;
  final VoidCallback? _onScheduleReconnectIfNeeded;
  final VoidCallback? _onNotifyRx;
  final void Function(LogLevel level, String source, String message)? _onLog;

  StreamSubscription<({String kind, String text})>? _eventsSub;
  StreamSubscription<void>? _closedSub;
  Timer? _push5sTimer;
  Timer? _push15sTimer;
  bool _disposed = false;

  @override
  bool get myPositionReportable => _myPositionReportable?.call() ?? false;

  @override
  double? get myLat => _myLat?.call();

  @override
  double? get myLng => _myLng?.call();

  @override
  double? get myAlt => _myAlt?.call();

  @override
  double? get mySpeed => _mySpeed?.call();

  @override
  double? get myCourse => _myCourse?.call();

  @override
  void adoptBoxLink(bool up) => _onAdoptBoxLink?.call(up);

  @override
  Future<String?> guardDeviceConnect(String src) =>
      _onGuardDeviceConnect?.call(src) ?? Future<String?>.value(null);

  @override
  void reloadUi() => _onReloadUi?.call();

  @override
  String? deviceBoundBy(String? deviceId) => _onDeviceBoundBy?.call(deviceId);

  void _log(LogLevel level, String source, String message) =>
      _onLog?.call(level, source, message);

  void syncTimers() => _syncTimers();

  void _syncTimers() {
    if (_disposed || !box.config.enabled || !box.connected) {
      _push5sTimer?.cancel();
      _push5sTimer = null;
      _push15sTimer?.cancel();
      _push15sTimer = null;
      return;
    }
    _push5sTimer ??= Timer.periodic(
      const Duration(seconds: 5),
      (_) => _tick5s(),
    );
    _push15sTimer ??= Timer.periodic(
      const Duration(seconds: 15),
      (_) => _tick15s(),
    );
  }

  void _onBoxChanged() {
    if (_disposed) return;
    _syncTimers();
    if (box.config.enabled) {
      _onNotifyRx?.call();
    }
    notifyListeners();
  }

  void _onBoxEvent(({String kind, String text}) event) {
    if (_disposed) return;
    if (event.kind == 'ERR') {
      _log(LogLevel.warn, '盒子', 'ERR ${event.text}');
    }
  }

  void _onBoxClosed() {
    if (_disposed) return;
    _syncTimers();
    _onSetLinkUp?.call(DeviceSources.box, false);
    if (!(_isUserDisconnected?.call() ?? false) && box.config.autoReconnect) {
      _onScheduleReconnectIfNeeded?.call();
    }
    notifyListeners();
  }

  void _tick5s() {
    if (_disposed || !box.config.enabled || !box.connected) return;
    if (!box.config.pushStatus) return;
    box.pushApp(
      fix: _myHasFix?.call() ?? false,
      isUp: _isAprsIsUp?.call() ?? false,
      unread: _unreadMessages?.call() ?? 0,
      speedKmh: mySpeed,
      courseDeg: myCourse,
      altM: myAlt,
    );
    final steps = _stepsToday?.call() ?? 0;
    final acc = _myAccuracy?.call() ?? 0;
    box.pushTel(
      hr: _myHr?.call(),
      bat: _batteryLevel?.call(),
      tripKm: _tripMileageKm?.call(),
      odoKm: _totalMileageKm?.call(),
      nextSec: _nextBeaconSec?.call(),
      ivalSec: _beaconIntervalSec?.call(),
      steps: steps > 0 ? steps : null,
      accM: acc > 0 ? acc : null,
      guard: _crashDetectEnabled?.call(),
    );
  }

  void _tick15s() {
    if (_disposed || !box.config.enabled || !box.connected) return;
    if (box.config.pushStatus) {
      _pushBoxNearby();
    }
    if (box.config.feedPos && myPositionReportable) {
      final lat = myLat;
      final lng = myLng;
      if (lat != null && lng != null) {
        box.feedPos(
          lat: lat,
          lon: lng,
          altM: myAlt,
          speedMps: (mySpeed ?? 0) / 3.6,
          courseDeg: myCourse,
        );
      }
    }
  }

  void _pushBoxNearby() {
    if (!(_myHasFix?.call() ?? false) || myLat == null || myLng == null) {
      box.pushNear(const []);
      return;
    }
    box.pushNear(_nearbyRows?.call() ?? const []);
  }

  Future<void> connectBox() async {
    if (box.connected) return;
    final conflict = await guardDeviceConnect(DeviceSources.box);
    if (conflict != null) {
      box.lastError = conflict;
      _log(LogLevel.warn, '盒子', '设备被别的链路占用，盒子暂不连接。');
      return;
    }
    final ok = await box.connect();
    _onSetLinkUp?.call(DeviceSources.box, ok);
    if (ok) {
      _log(LogLevel.info, '盒子', '已连接 ${box.device?.label ?? ''}');
    }
    _syncTimers();
  }

  void resetTimers() {
    _push5sTimer?.cancel();
    _push5sTimer = null;
    _push15sTimer?.cancel();
    _push15sTimer = null;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    resetTimers();
    box.removeListener(_onBoxChanged);
    unawaited(_eventsSub?.cancel());
    unawaited(_closedSub?.cancel());
    super.dispose();
  }
}
