import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/radio/tnc/tnc_link.dart';


class BoxStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

const String kBoxMaskedValue = '***';

class BoxLineSplitter {
  BoxLineSplitter({this.maxBuffer = 512});

  final int maxBuffer;

  final List<int> _buf = <int>[];

  int overflows = 0;

  List<String> feed(List<int> bytes) {
    final out = <String>[];
    for (final b in bytes) {
      if (b == 0x0A || b == 0x0D) {
        if (_buf.isNotEmpty) {
          out.add(_decode(_buf));
          _buf.clear();
        }
        continue;
      }
      _buf.add(b);
      if (_buf.length > maxBuffer) {
        _buf.clear();
        overflows++;
      }
    }
    return out;
  }

  void reset() => _buf.clear();

  static String _decode(List<int> bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return String.fromCharCodes(bytes);
    }
  }
}

class BoxConfig {
  bool enabled;

  bool autoReconnect;

  bool feedPos;

  bool pushStatus;

  int baud;

  BoxConfig({
    this.enabled = false,
    this.autoReconnect = true,
    this.feedPos = false,
    this.pushStatus = true,
    this.baud = 115200,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enabled': enabled,
        'autoReconnect': autoReconnect,
        'feedPos': feedPos,
        'pushStatus': pushStatus,
        'baud': baud,
      };

  static BoxConfig fromJson(Object? j) {
    final c = BoxConfig();
    if (j is! Map) return c;
    if (j['enabled'] is bool) c.enabled = j['enabled'] as bool;
    if (j['autoReconnect'] is bool) c.autoReconnect = j['autoReconnect'] as bool;
    if (j['feedPos'] is bool) c.feedPos = j['feedPos'] as bool;
    if (j['pushStatus'] is bool) c.pushStatus = j['pushStatus'] as bool;
    if (j['baud'] is int) c.baud = j['baud'] as int;
    return c;
  }
}

class BoxNearRow {
  final String call;
  final int distM;
  final int brg;
  final int ageSec;
  final String comment;

  const BoxNearRow({
    required this.call,
    required this.distM,
    this.brg = -1,
    this.ageSec = -1,
    this.comment = '',
  });
}

class BoxLink {
  BoxLink({TncTransport? transport})
      : _t = transport ?? createBoxTransport() {
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) => lastDetail = s;
  }

  final TncTransport _t;

  final BoxConfig config = BoxConfig();

  TncDevice? device;

  List<TncDevice> devices = const [];

  bool connecting = false;
  bool connected = false;

  String status = BoxStatus.idle;
  String lastDetail = '';
  String lastError = '';


  final Map<String, String> cfg = <String, String>{};

  DateTime? cfgAt;

  int cfgLines = 0;


  int txCount = 0;

  int beaconCount = 0;

  int rxMsgCount = 0;

  int ackCount = 0;

  int errCount = 0;

  String lastEvent = '';
  DateTime? lastEventAt;

  int rxLines = 0;
  int rxBytes = 0;

  int txCmds = 0;

  DateTime? lastRxAt;

  int get lineOverflows => _splitter.overflows;

  final BoxLineSplitter _splitter = BoxLineSplitter();

  final List<String> log = [];

  void Function()? onClosed;

  void Function()? onStateChanged;

  void Function(String kind, String text)? onEvent;

  bool get up => connected;

  void _log(String s) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
    log.insert(0, '$ts  $s');
    if (log.length > 200) log.removeRange(200, log.length);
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
      status = BoxStatus.noDevice;
      lastError = 'no-device';
      onStateChanged?.call();
      return false;
    }
    if (!await supported()) {
      status = BoxStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持串口/蓝牙链路');
      onStateChanged?.call();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = BoxStatus.connecting;
    lastError = '';
    _splitter.reset();
    onStateChanged?.call();
    _log('连接 ${target.label} …');
    final err = await _t.connect(target.copyWith(baud: config.baud));
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status =
          err.startsWith('open-') ? BoxStatus.openFailed : BoxStatus.error;
      _log('连接失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    status = BoxStatus.connected;
    lastError = '';
    _log('已连接 ${target.label}');
    onStateChanged?.call();
    readCfg();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    connecting = false;
    status = BoxStatus.idle;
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
    status = BoxStatus.closed;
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

  void handleLine(String line) => _handleLine(line);

  void _handleLine(String raw) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) return;
    rxLines++;
    lastRxAt = DateTime.now();

    if (line.startsWith('CFG ')) {
      final kv = line.substring(4);
      final i = kv.indexOf('=');
      if (i > 0) {
        cfg[kv.substring(0, i)] = kv.substring(i + 1);
        cfgLines++;
        cfgAt = DateTime.now();
      }
      onStateChanged?.call();
      return;
    }

    if (line.startsWith('EVT ')) {
      _handleEvent(line.substring(4), line);
      return;
    }

    _log(line);
    if (line.startsWith('unknown') || line.startsWith('usage')) {
      lastError = line;
    }
    onStateChanged?.call();
  }

  void _handleEvent(String body, String fullLine) {
    final sp = body.indexOf(' ');
    final kind = (sp < 0 ? body : body.substring(0, sp)).toUpperCase();
    final text = sp < 0 ? '' : body.substring(sp + 1);
    switch (kind) {
      case 'TX':
        txCount++;
        break;
      case 'BEACON':
        beaconCount++;
        break;
      case 'RXMSG':
        rxMsgCount++;
        break;
      case 'ACK':
        ackCount++;
        break;
      case 'ERR':
        errCount++;
        break;
      default:
        break;
    }
    lastEvent = body;
    lastEventAt = DateTime.now();
    _log(fullLine);
    onEvent?.call(kind, text);
    onStateChanged?.call();
  }


  bool send(String cmd) {
    if (!connected) {
      lastError = 'not-connected';
      return false;
    }
    final line = cmd.trim();
    if (line.isEmpty) return false;
    _t.send(Uint8List.fromList(utf8.encode('$line\n')));
    txCmds++;
    _log('> $line');
    return true;
  }

  bool readCfg() => send('CFG');

  bool setCfg(String key, String value) => send('CFG $key=$value');

  bool beacon() => send('BEACON');
  bool sendStatusPacket() => send('STATUS');
  bool reconnectNet() => send('NET');
  bool rebootBox() => send('REBOOT');
  bool clearStations() => send('CLEAR');
  bool selfTest() => send('TEST');
  bool say(String text) => send('SAY $text');

  bool feedPos({
    required double lat,
    required double lon,
    double? altM,
    double? speedMps,
    double? courseDeg,
  }) {
    final b = StringBuffer(
        'POS ${lat.toStringAsFixed(5)} ${lon.toStringAsFixed(5)}');
    if (altM != null) {
      b.write(' ${altM.toStringAsFixed(1)}');
      if (speedMps != null) {
        b.write(' ${speedMps.toStringAsFixed(2)}');
        if (courseDeg != null) b.write(' ${courseDeg.toStringAsFixed(0)}');
      }
    }
    return send(b.toString());
  }

  bool clearPos() => send('POS OFF');

  bool pushApp({
    required bool fix,
    required bool isUp,
    required int unread,
    double? speedKmh,
    double? courseDeg,
    double? altM,
  }) {
    String n(double? v, int dp) => v == null ? '-1' : v.toStringAsFixed(dp);
    return send('APP ${n(speedKmh, 1)} ${n(courseDeg, 0)} ${n(altM, 0)} '
        '${fix ? 1 : 0} ${isUp ? 1 : 0} $unread');
  }

  bool pushTel({
    int? hr,
    int? bat,
    double? tripKm,
    double? odoKm,
    int? nextSec,
    int? ivalSec,
    int? steps,
    double? accM,
    bool? guard,
  }) {
    final parts = <String>[];
    if (hr != null && hr > 0) parts.add('hr=$hr');
    if (bat != null && bat >= 0) parts.add('bat=$bat');
    if (tripKm != null) parts.add('trip=${tripKm.toStringAsFixed(1)}');
    if (odoKm != null) parts.add('odo=${odoKm.toStringAsFixed(1)}');
    if (nextSec != null) parts.add('next=$nextSec');
    if (ivalSec != null && ivalSec > 0) parts.add('ival=$ivalSec');
    if (steps != null && steps >= 0) parts.add('step=$steps');
    if (accM != null && accM > 0) parts.add('acc=${accM.toStringAsFixed(0)}');
    if (guard != null) parts.add('guard=${guard ? 1 : 0}');
    if (parts.isEmpty) return false;
    return send('TEL ${parts.join(' ')}');
  }

  bool pushNear(List<BoxNearRow> rows) {
    if (!connected) {
      lastError = 'not-connected';
      return false;
    }
    if (rows.isEmpty) return send('NEAR 0');
    var ok = true;
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      final cmt = r.comment.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
      ok = send('NEAR ${rows.length} ${i + 1} ${r.call} ${r.distM} '
              '${r.brg} ${r.ageSec}${cmt.isEmpty ? '' : ' $cmt'}') &&
          ok;
    }
    return ok;
  }


  static const _kConfig = 'boxConfigJson';
  static const _kDevice = 'boxDeviceJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        final parsed = BoxConfig.fromJson(jsonDecode(c));
        config
          ..enabled = parsed.enabled
          ..autoReconnect = parsed.autoReconnect
          ..feedPos = parsed.feedPos
          ..pushStatus = parsed.pushStatus
          ..baud = parsed.baud;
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
    onClosed = null;
    onStateChanged = null;
    onEvent = null;
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    unawaited(_t.disconnect());
  }
}
