library;

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';


import '../data/radio/tnc/tnc_link.dart';
import '../model/nmea_fix.dart';
import '../domain/radio/nmea_parser.dart';

class NmeaGpsStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';

  static const String silent = 'silent';

  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

class NmeaGpsConfig {
  bool strictChecksum;

  bool autoReconnect;

  NmeaGpsConfig({
    this.strictChecksum = true,
    this.autoReconnect = true,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'strictChecksum': strictChecksum,
        'autoReconnect': autoReconnect,
      };

  static NmeaGpsConfig fromJson(Object? j) {
    final c = NmeaGpsConfig();
    if (j is! Map) return c;
    if (j['strictChecksum'] is bool) {
      c.strictChecksum = j['strictChecksum'] as bool;
    }
    if (j['autoReconnect'] is bool) c.autoReconnect = j['autoReconnect'] as bool;
    return c;
  }
}

class NmeaGpsLink {
  NmeaGpsLink({TncTransport? transport, DateTime Function()? clock})
      : _t = transport ?? createGpsTransport(),
        _now = clock ?? DateTime.now {
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) => lastDetail = s;
    _asm.strictChecksum = config.strictChecksum;
  }

  final TncTransport _t;

  final DateTime Function() _now;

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
        _log('已连接但 ${kSilentAfter.inSeconds}s 没有收到任何语句'
            '（${lastLineAt == null ? '尚未收到数据' : '数据已断流'}）');
      }
      onStateChanged?.call();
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
    onStateChanged?.call();
    return devices;
  }

  void bind(TncDevice? d) {
    device = d;
    lastError = '';
    _log(d == null ? '解除绑定' : '绑定 ${d.label}');
    unawaited(_persistDevice());
    onStateChanged?.call();
  }

  Future<bool> connect([TncDevice? d]) async {
    final target = d ?? device;
    if (connecting) {
      lastError = 'busy';
      _log('已在连接中，忽略本次连接请求');
      return false;
    }
    if (connected && target != null && device?.id == target.id) return true;
    if (target == null) {
      status = NmeaGpsStatus.noDevice;
      lastError = 'no-device';
      onStateChanged?.call();
      return false;
    }
    if (!await supported()) {
      status = NmeaGpsStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持外接 GPS 链路');
      onStateChanged?.call();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = NmeaGpsStatus.connecting;
    lastError = '';
    _resetData();
    onStateChanged?.call();
    _log('连接 ${target.label} …');
    final err = await _t.connect(target);
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status =
          err.startsWith('open-') ? NmeaGpsStatus.openFailed : NmeaGpsStatus.error;
      _log('连接失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    connectedAt = _now();
    status = NmeaGpsStatus.connected;
    lastError = '';
    _log('已连接 ${target.label}（等待 NMEA 语句）');
    onStateChanged?.call();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    connecting = false;
    status = NmeaGpsStatus.idle;
    _resetData();
    await _t.disconnect();
    if (manual) _log('已断开');
    onStateChanged?.call();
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
    status = NmeaGpsStatus.closed;
    _log('链路断开');
    onStateChanged?.call();
    onClosed?.call();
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
    onStateChanged?.call();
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
        onFix?.call(fix);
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
      if (d != null && d.isNotEmpty) device = TncDevice.fromJson(jsonDecode(d));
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

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    onFix = null;
    onClosed = null;
    onStateChanged = null;
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    unawaited(_t.disconnect());
  }
}
