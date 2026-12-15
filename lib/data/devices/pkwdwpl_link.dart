library;

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../radio/tnc/tnc_link.dart';
import '../../domain/radio/nmea_parser.dart';
import '../../model/device/pkwdwpl_config.dart';
export '../../domain/radio/nmea_parser.dart' show NmeaLineSplitter;

class PkwdwplLink {
  PkwdwplLink({TncTransport? transport})
      : _t = transport ?? createPkwdwplTransport() {
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) => lastDetail = s;
  }

  final TncTransport _t;

  final PkwdwplConfig config = PkwdwplConfig();

  TncDevice? device;

  List<TncDevice> devices = const [];

  bool connecting = false;
  bool connected = false;

  String status = PkwdwplStatus.idle;
  String lastDetail = '';
  String lastError = '';

  int rxFrames = 0;
  int rxBytes = 0;
  DateTime? lastRxAt;

  int checksumMismatches = 0;

  int rejected = 0;

  int ignoredLines = 0;

  int get frameOverflows => _splitter.overflows;

  final NmeaLineSplitter _splitter = NmeaLineSplitter();

  final List<String> log = [];

  void Function(PkwdwplFix fix)? onFix;

  void Function()? onClosed;

  void Function()? onStateChanged;

  bool get up => connected;

  void _log(String s) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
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
      status = PkwdwplStatus.noDevice;
      lastError = 'no-device';
      onStateChanged?.call();
      return false;
    }
    if (!await supported()) {
      status = PkwdwplStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持 PKWDWPL 链路');
      onStateChanged?.call();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = PkwdwplStatus.connecting;
    lastError = '';
    _splitter.reset();
    onStateChanged?.call();
    _log('连接 ${target.label} …');
    final err = await _t.connect(target);
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status =
          err.startsWith('open-') ? PkwdwplStatus.openFailed : PkwdwplStatus.error;
      _log('连接失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    status = PkwdwplStatus.connected;
    lastError = '';
    _log('已连接 ${target.label}（等待 \$PKWDWPL 语句）');
    onStateChanged?.call();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    connecting = false;
    status = PkwdwplStatus.idle;
    _splitter.reset();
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
    status = PkwdwplStatus.closed;
    _log('链路断开');
    onStateChanged?.call();
    onClosed?.call();
  }


  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    for (final line in _splitter.feed(bytes)) {
      _handleLine(line);
    }
    onStateChanged?.call();
  }

  void _handleLine(String line) {
    if (!PkwdwplParser.isWaypointLine(line)) {
      ignoredLines++;
      return;
    }
    final r = PkwdwplParser.parse(line, strictChecksum: config.strictChecksum);
    if (!r.isOk) {
      rejected++;
      if (r.error == PkwdwplErrorCode.checksumMismatch) {
        checksumMismatches++;
        _log('丢弃语句（校验不符 ${r.detail}）');
      } else {
        _log('丢弃语句（${r.error!.name}${r.detail == null ? '' : ' ${r.detail}'}）');
      }
      return;
    }
    final fix = r.fix!;
    if (!fix.checksumValid) {
      checksumMismatches++;
      _log('校验不符（收到 ${fix.checksumClaimed ?? '-'} / 计算 '
          '${fix.checksumComputed}）· 已按宽松模式解析 ${fix.callsign}');
    }
    rxFrames++;
    lastRxAt = DateTime.now();
    onFix?.call(fix);
  }


  String? send(String raw) {
    lastError = 'read-only';
    _log('航点链路为只读，已拒绝发送：$raw');
    return lastError;
  }


  static const _kConfig = 'pkwdwplConfigJson';
  static const _kDevice = 'pkwdwplDeviceJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        final parsed = PkwdwplConfig.fromJson(jsonDecode(c));
        config
          ..strictChecksum = parsed.strictChecksum
          ..autoReconnect = parsed.autoReconnect;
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
