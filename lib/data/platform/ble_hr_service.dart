import 'dart:async';

import 'package:flutter/foundation.dart'
    show ChangeNotifier, kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

import '../../domain/health/ble_hr_port.dart';
import '../../model/ble_hr_device.dart';

class BleHrService with ChangeNotifier implements BleHrPort {
  BleHrService._();
  static final BleHrService instance = BleHrService._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/blehr');
  static const EventChannel _ev = EventChannel('com.aprslocus/blehr_events');

  @override
  bool get platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  bool supported = false;
  bool initialized = false;

  @override
  bool scanning = false;
  @override
  final List<BleHrDevice> devices = [];

  bool connecting = false;
  @override
  bool connected = false;
  String? deviceId;
  @override
  String? deviceName;
  bool deviceBonded = false;

  @override
  int? bpm;
  bool contact = true;
  @override
  int? batteryPct;
  DateTime? lastBeatAt;

  @override
  String lastError = '';

  void Function()? onChanged;

  StreamSubscription? _sub;

  bool _disposed = false;
  Future<void>? _disposeFuture;

  void _changed() {
    onChanged?.call();
    notifyListeners();
  }

  @override
  Future<void> ensureInit() async {
    if (initialized) return;
    final pending = _disposeFuture;
    if (pending != null) {
      try {
        await pending;
      } catch (_) {}
    }
    if (initialized) return;
    _disposed = false;
    initialized = true;
    if (!platformSupported) {
      supported = false;
      return;
    }
    _sub ??= _ev.receiveBroadcastStream().listen(_onEvent, onError: (e) {
      lastError = '心率事件流异常: $e';
      _changed();
    });
    try {
      supported = await _ch.invokeMethod<bool>('isSupported') ?? false;
    } catch (e) {
      supported = false;
      lastError = '心率通道不可用: $e';
    }
    _changed();
  }

  @override
  Future<bool> requestPermissions() async {
    if (!platformSupported) return false;
    try {
      return await _ch.invokeMethod<bool>('requestPermissions') ?? false;
    } catch (e) {
      lastError = '申请蓝牙权限失败: $e';
      _changed();
      return false;
    }
  }

  @override
  Future<bool> startScan() async {
    if (!platformSupported || !supported) return false;
    lastError = '';
    try {
      final ok = await _ch.invokeMethod<bool>('startScan') ?? false;
      if (ok) {
        devices.clear();
        scanning = true;
        _changed();
      }
      return ok;
    } catch (e) {
      lastError = '扫描失败: $e';
      scanning = false;
      _changed();
      return false;
    }
  }

  @override
  Future<void> stopScan() async {
    if (!platformSupported) return;
    try {
      await _ch.invokeMethod<void>('stopScan');
    } catch (_) {
    }
    scanning = false;
    _changed();
  }

  @override
  Future<bool> connect(BleHrDevice d, {Set<String> busySppAddresses = const {}}) async {
    if (!platformSupported || !supported) return false;
    if (busySppAddresses.contains(d.id.toUpperCase())) {
      lastError = 'conflict:${d.id}';
      _changed();
      return false;
    }
    lastError = '';
    connecting = true;
    _changed();
    try {
      final ok = await _ch.invokeMethod<bool>('connect', {'address': d.id}) ?? false;
      if (!ok) connecting = false;
      _changed();
      return ok;
    } catch (e) {
      connecting = false;
      lastError = '连接失败: $e';
      _changed();
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    if (!platformSupported) return;
    try {
      await _ch.invokeMethod<void>('disconnect');
    } catch (_) {}
    connected = false;
    connecting = false;
    bpm = null;
    deviceId = null;
    deviceName = null;
    _changed();
  }

  void forget() {
    deviceId = null;
    deviceName = null;
    connected = false;
    bpm = null;
    lastError = '';
    _changed();
  }

  Future<void> reconnectRemembered() async {
    final id = deviceId;
    if (id == null || connected) return;
    await connect(BleHrDevice(id: id, name: deviceName ?? '', rssi: 0));
  }

  void _onEvent(dynamic event) {
    if (_disposed) return;
    if (event is! Map) return;
    final type = event['type'];
    switch (type) {
      case 'scan':
        scanning = event['scanning'] == true;
        if (!scanning) {
        }
        break;
      case 'device':
        final id = event['id'] as String?;
        if (id == null || id.isEmpty) return;
        final name = (event['name'] as String?) ?? '';
        final rssi = (event['rssi'] as num?)?.toInt() ?? 0;
        final i = devices.indexWhere((d) => d.id == id);
        final dev = BleHrDevice(id: id, name: name, rssi: rssi);
        if (i >= 0) {
          devices[i] = dev;
        } else {
          devices.add(dev);
        }
        break;
      case 'state':
        final st = event['state'] as String? ?? '';
        connecting = st == 'connecting';
        connected = st == 'connected';
        if (connected) {
          scanning = false;
          deviceBonded = event['bonded'] == true;
          if (deviceId == null) deviceId = event['id'] as String?;
          if (deviceName == null) deviceName = event['name'] as String?;
        } else if (st == 'disconnected') {
          bpm = null;
          lastBeatAt = null;
          final reason = event['reason'] as String?;
          if (reason != null && reason.isNotEmpty) lastError = reason;
        }
        break;
      case 'hr':
        final v = (event['bpm'] as num?)?.toInt();
        if (v != null && v > 0) {
          bpm = v;
          lastBeatAt = DateTime.now();
        }
        contact = event['contact'] != false;
        break;
      case 'battery':
        batteryPct = (event['level'] as num?)?.toInt();
        break;
    }
    _changed();
  }

  @override
  // ignore: must_call_super
  Future<void> dispose() {
    if (_disposed && _disposeFuture != null) return _disposeFuture!;
    final f = _disposeBody();
    _disposeFuture = f;
    return f.whenComplete(() {
      if (identical(_disposeFuture, f)) _disposeFuture = null;
    });
  }

  Future<void> _disposeBody() async {
    if (_disposed) return;
    _disposed = true;
    initialized = false;
    onChanged = null;
    final sub = _sub;
    _sub = null;
    final wasScanning = scanning;
    final wasConnected = connected || connecting;
    try {
      await sub?.cancel();
    } catch (_) {}
    if (platformSupported) {
      if (wasScanning) {
        try {
          await _ch.invokeMethod<void>('stopScan');
        } catch (_) {}
      }
      if (wasConnected) {
        try {
          await _ch.invokeMethod<void>('disconnect');
        } catch (_) {}
      }
    }
    scanning = false;
    connecting = false;
    connected = false;
    deviceId = null;
    deviceName = null;
    deviceBonded = false;
    bpm = null;
    contact = true;
    batteryPct = null;
    lastBeatAt = null;
    lastError = '';
    devices.clear();
  }
}
