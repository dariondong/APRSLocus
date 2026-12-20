library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../radio/tnc/tnc_link.dart';
import '../../model/nmea_fix.dart';
import '../../domain/radio/link/contracts/nmea_gps_link_contract.dart';
import '../../domain/radio/nmea_parser.dart';
import '../../domain/services/clock.dart';
import '../../model/device/nmea_gps_config.dart';

class NmeaGpsLink
    with ChangeNotifier
    implements TimerService, NmeaGpsLinkContract {
  NmeaGpsLink({
    TncTransport? transport,
    DateTime Function()? clock,
    TimerFactory? timers,
  }) : _t = transport ?? createGpsTransport(),
       _now = clock ?? DateTime.now,
       _timers = timers ?? const SystemTimerFactory() {
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) => lastDetail = s;
    _asm.strictChecksum = config.strictChecksum;
  }

  final TncTransport _t;

  final DateTime Function() _now;
  final TimerFactory _timers;
  TimerHandle? _heartbeatTimer;
  bool _timersActive = false;

  void _cancelHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _armHeartbeat() {
    _cancelHeartbeat();
    if (!_timersActive || !connected || _disposed) return;
    _heartbeatTimer = _timers.periodic(const Duration(seconds: 1), () {
      if (!_disposed && connected) heartbeat();
    });
  }

  @override
  void startTimers() {
    _timersActive = true;
    _armHeartbeat();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelHeartbeat();
  }

  @override
  void resumeTimers() {
    _timersActive = true;
    _armHeartbeat();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelHeartbeat();
  }

  final NmeaGpsConfig config = NmeaGpsConfig();

  TncDevice? device;

  List<TncDevice> devices = const [];

  bool connecting = false;
  bool connected = false;

  DateTime? connectedAt;

  String status = NmeaGpsStatus.idle;
  String lastDetail = '';
  String lastError = '';

  int rxBytes = 0;
  int rxFrames = 0;

  int fixes = 0;

  int rejected = 0;

  int checksumMismatches = 0;

  int ignored = 0;

  int noFixYet = 0;

  DateTime? lastLineAt;
  DateTime? lastFixAt;

  NmeaFix? lastFix;

  int get frameOverflows => _splitter.overflows;

  final NmeaLineSplitter _splitter = NmeaLineSplitter();
  final NmeaAssembler _asm = NmeaAssembler();

  final List<String> log = [];

  void Function(NmeaFix fix)? onFix;

  void Function()? onClosed;

  void Function()? onStateChanged;

  final StreamController<NmeaFix> _fixesController =
      StreamController<NmeaFix>.broadcast();
  final StreamController<void> _closedController =
      StreamController<void>.broadcast();

  Stream<NmeaFix> get fixesStream => _fixesController.stream;
  Stream<void> get closedEvents => _closedController.stream;

  void _notifyState() {
    onStateChanged?.call();
    if (!_disposed) notifyListeners();
  }

  void _emitFix(NmeaFix fix) {
    if (!_disposed && !_fixesController.isClosed) {
      _fixesController.add(fix);
    }
    onFix?.call(fix);
  }

  void _emitClosed() {
    if (!_disposed && !_closedController.isClosed) {
      _closedController.add(null);
    }
    onClosed?.call();
  }

  bool get up => connected;

  static const Duration kSilentAfter = Duration(seconds: 10);

  static const Duration kFixFresh = Duration(seconds: 30);

  static const Duration kEmitInterval = Duration(seconds: 1);

  DateTime? _lastEmitAt;

  bool get fresh {
    final t = lastFixAt;
    return t != null && _now().difference(t) < kFixFresh;
  }

  bool get silent {
    if (!connected) return false;
    final t = lastLineAt ?? connectedAt;
    return t != null && _now().difference(t) > kSilentAfter;
  }

  bool get waitingFix => connected && lastFix == null;

  int? get satellites => lastFix?.satellites;
  double? get hdop => lastFix?.hdop;
  double? get accuracyM => lastFix?.accuracyM;

  String get fixType => _asm.fixType;

  void heartbeat() {
    if (!connected) return;
    final want = silent ? NmeaGpsStatus.silent : NmeaGpsStatus.connected;
    if (status != want) {
      status = want;
      if (want == NmeaGpsStatus.silent) {
        _log(
          '已连接但 ${kSilentAfter.inSeconds}s 没有收到任何语句'
          '（${lastLineAt == null ? '尚未收到数据' : '数据已断流'}）',
        );
      }
      _notifyState();
    }
  }

  void _log(String s) {
    final ts = _now().toIso8601String().substring(11, 19);
    log.insert(0, '$ts  $s');
    if (log.length > 100) log.removeRange(100, log.length);
  }

  List<String> get logs => List.unmodifiable(log);

  Future<bool> supported() => _t.supported;

  Future<bool> requestPermissions() => _t.requestPermissions();

  Future<List<TncDevice>> scan() async {
    devices = await _t.listDevices();
    _log('扫描到 ${devices.length} 个设备');
    _notifyState();
    return devices;
  }

  void bind(TncDevice? d) {
    device = d?.pluginBinding(_t);
    lastError = '';
    _log(d == null ? '解除绑定' : '绑定 ${d.label}');
    unawaited(_persistDevice());
    _notifyState();
  }

  Future<bool> connect([TncDevice? d]) async {
    final target = (d ?? device)?.pluginBinding(_t);
    if (connecting) {
      lastError = 'busy';
      _log('已在连接中，忽略本次连接请求');
      return false;
    }
    if (connected && target != null && device?.id == target.id) return true;
    if (target == null) {
      status = NmeaGpsStatus.noDevice;
      lastError = 'no-device';
      _notifyState();
      return false;
    }
    if (!await supported()) {
      status = NmeaGpsStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持外接 GPS 链路');
      _notifyState();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = NmeaGpsStatus.connecting;
    lastError = '';
    _resetData();
    _notifyState();
    _log('连接 ${target.label} …');
    final err = await _t.connect(target);
    connecting = false;
    if (err != null) {
      connected = false;
      _cancelHeartbeat();
      lastError = err;
      lastDetail = err;
      status = err.startsWith('open-')
          ? NmeaGpsStatus.openFailed
          : NmeaGpsStatus.error;
      _log('连接失败：$err');
      _notifyState();
      return false;
    }
    connected = true;
    connectedAt = _now();
    status = NmeaGpsStatus.connected;
    lastError = '';
    _log('已连接 ${target.label}（等待 NMEA 语句）');
    _armHeartbeat();
    _notifyState();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    connecting = false;
    _cancelHeartbeat();
    status = NmeaGpsStatus.idle;
    _resetData();
    await _t.disconnect();
    if (manual) _log('已断开');
    _notifyState();
  }

  Future<bool> restart() async {
    _log('重启链路…');
    await disconnect(manual: false);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return connect();
  }

  void _onClosed() {
    if (!connected) return;
    connected = false;
    _cancelHeartbeat();
    status = NmeaGpsStatus.closed;
    _log('链路断开');
    _notifyState();
    _emitClosed();
  }

  void _resetData() {
    _splitter.reset();
    _asm.reset();
    _asm.strictChecksum = config.strictChecksum;
    lastFix = null;
    lastFixAt = null;
    lastLineAt = null;
    connectedAt = connected ? _now() : null;
    _lastEmitAt = null;
  }

  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    final now = _now();
    lastLineAt = now;
    for (final line in _splitter.feed(bytes)) {
      _handleLine(line, now: now);
    }
    if (connected && status == NmeaGpsStatus.silent) {
      status = NmeaGpsStatus.connected;
      _log('数据恢复');
    }
    _notifyState();
  }

  void _handleLine(String line, {DateTime? now}) {
    final at = now ?? _now();
    _asm.strictChecksum = config.strictChecksum;
    final fix = _asm.feed(line, now: at);
    if (fix != null) {
      rxFrames++;
      fixes++;
      lastFix = fix;
      lastFixAt = at;
      if (!fix.checksumValid) {
        checksumMismatches++;
      }
      final last = _lastEmitAt;
      if (last == null || at.difference(last) >= kEmitInterval) {
        _lastEmitAt = at;
        _emitFix(fix);
      }
      return;
    }
    switch (_asm.lastError) {
      case NmeaErrorCode.noFix:
        rxFrames++;
        noFixYet++;
      case NmeaErrorCode.checksumMismatch:
        rxFrames++;
        checksumMismatches++;
        rejected++;
        _log('丢弃语句（校验不符 ${_asm.lastDetail}）');
      case NmeaErrorCode.unknownSentence:
        ignored++;
      case NmeaErrorCode.notNmea:
        ignored++;
      case null:
        ignored++;
      default:
        rejected++;
        _log('丢弃语句（${_asm.lastError!.name} ${_asm.lastDetail}）');
    }
  }

  String? send(String raw) {
    lastError = 'read-only';
    _log('外接 GPS 链路为只读，已拒绝发送：$raw');
    return lastError;
  }

  static const _kConfig = 'gpsConfigJson';
  static const _kDevice = 'gpsDeviceJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        final parsed = NmeaGpsConfig.fromJson(jsonDecode(c));
        config
          ..strictChecksum = parsed.strictChecksum
          ..autoReconnect = parsed.autoReconnect;
        _asm.strictChecksum = config.strictChecksum;
      }
      final d = p.getString(_kDevice);
      if (d != null && d.isNotEmpty)
        device = TncDevice.fromJson(jsonDecode(d))?.pluginBinding(_t);
    } catch (_) {}
  }

  Future<void> persistConfig() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kConfig, jsonEncode(config.toJson()));
    } catch (_) {}
  }

  Future<void> _persistDevice() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (device == null) {
        await p.remove(_kDevice);
      } else {
        await p.setString(_kDevice, jsonEncode(device!.toJson()));
      }
    } catch (_) {}
  }

  bool _disposed = false;

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeTimers();
    onFix = null;
    onClosed = null;
    onStateChanged = null;
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    unawaited(_t.disconnect());
    unawaited(_fixesController.close());
    unawaited(_closedController.close());
    super.dispose();
  }
}
