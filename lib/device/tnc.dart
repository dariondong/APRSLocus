import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';


import '../data/radio/tnc/tnc_link.dart';
import '../domain/radio/kiss_codec.dart';
import '../domain/radio/tnc_framing.dart';



class TncConfig {
  TncFramingMode framing;

  String toCall;

  int txDelayMs;

  int txTailMs;

  int persistence;

  int slotTimeMs;

  bool fullDuplex;

  int channel;

  int maxFrame;

  String path;

  bool autoAck;

  bool rfBeacon;

  int hardwareCmd;

  int hardwareVal;

  bool autoReconnect;

  String initString;

  int initDelayMs;

  bool pushKissParams;

  int serialBaud;

  String txSerialId;

  TncConfig({
    this.framing = TncFramingMode.kiss,
    this.toCall = 'APALOC',
    this.txDelayMs = 300,
    this.txTailMs = 50,
    this.persistence = 63,
    this.slotTimeMs = 100,
    this.fullDuplex = false,
    this.channel = 0,
    this.maxFrame = 330,
    this.path = 'WIDE1-1,WIDE2-1',
    this.autoAck = true,
    this.rfBeacon = false,
    this.hardwareCmd = -1,
    this.hardwareVal = 0,
    this.autoReconnect = true,
    this.initString = '',
    this.initDelayMs = 300,
    this.pushKissParams = false,
    this.serialBaud = 9600,
    this.txSerialId = '',
  });

  static int msToKiss(int ms) => (ms / 10).round().clamp(0, 255);

  static int kissToMs(int v) => v.clamp(0, 255) * 10;

  Map<String, dynamic> toJson() => {
        'framing': framing.wireName,
        'toCall': toCall,
        'txDelayMs': txDelayMs,
        'txTailMs': txTailMs,
        'persistence': persistence,
        'slotTimeMs': slotTimeMs,
        'fullDuplex': fullDuplex,
        'channel': channel,
        'maxFrame': maxFrame,
        'path': path,
        'autoAck': autoAck,
        'rfBeacon': rfBeacon,
        'hardwareCmd': hardwareCmd,
        'hardwareVal': hardwareVal,
        'autoReconnect': autoReconnect,
        'initString': initString,
        'initDelayMs': initDelayMs,
        'pushKissParams': pushKissParams,
        'serialBaud': serialBaud,
        'txSerialId': txSerialId,
      };

  static TncConfig fromJson(Object? j) {
    final c = TncConfig();
    if (j is! Map) return c;
    int i(String k, int fb) => (j[k] as num?)?.toInt() ?? fb;
    bool b(String k, bool fb) => j[k] is bool ? j[k] as bool : fb;
    String s(String k, String fb) => j[k]?.toString() ?? fb;
    var framing = TncFramingMode.fromWire(j['framing']);
    if (framing == TncFramingMode.uvK10) framing = TncFramingMode.kiss;
    return TncConfig(
      framing: framing,
      toCall: s('toCall', c.toCall),
      txDelayMs: i('txDelayMs', c.txDelayMs),
      txTailMs: i('txTailMs', c.txTailMs),
      persistence: i('persistence', c.persistence).clamp(0, 255),
      slotTimeMs: i('slotTimeMs', c.slotTimeMs),
      fullDuplex: b('fullDuplex', c.fullDuplex),
      channel: i('channel', c.channel).clamp(0, 15),
      maxFrame: i('maxFrame', c.maxFrame).clamp(0, 2048),
      path: s('path', c.path),
      autoAck: b('autoAck', c.autoAck),
      rfBeacon: b('rfBeacon', c.rfBeacon),
      hardwareCmd: i('hardwareCmd', -1),
      hardwareVal: i('hardwareVal', 0).clamp(0, 255),
      autoReconnect: b('autoReconnect', c.autoReconnect),
      initString: s('initString', ''),
      initDelayMs: i('initDelayMs', c.initDelayMs).clamp(0, 5000),
      pushKissParams: b('pushKissParams', c.pushKissParams),
      serialBaud: i('serialBaud', c.serialBaud).clamp(1200, 1000000),
      txSerialId: j['txSerialId']?.toString() ?? c.txSerialId,
    );
  }
}

class TncStatus {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String noPermission = 'no-permission';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

class TncLink {
  TncLink({TncTransport? transport})
      : _t = transport ?? createTncTransport() {
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) {
      lastDetail = s;
      _log(s);
    };
    _t.onTxFailed = (reason) {
      txErrors++;
      lastTxError = reason;
      _log('发送失败：$reason');
      _txWait?.complete(-1);
      _txWait = null;
      if (connected) {
        connected = false;
        onSessionEnded?.call();
        status = TncStatus.error;
        _log('发送失败，按链路断开处理');
        onStateChanged?.call();
        onClosed?.call();
      } else {
        onStateChanged?.call();
      }
    };
    _t.onTxAck = (size) {
      txAckedBytes += size;
      lastTxAckAt = DateTime.now();
      _txWait?.complete(size);
      _txWait = null;
    };
  }

  final TncTransport _t;
  TncFraming _framing = KissFraming();

  final TncConfig config = TncConfig();

  TncDevice? device;

  List<TncDevice> devices = const [];

  bool connecting = false;
  bool connected = false;

  String status = TncStatus.idle;

  String lastDetail = '';

  int rxFrames = 0;
  int txFrames = 0;
  int rxBytes = 0;
  int txBytes = 0;
  DateTime? lastRxAt;
  DateTime? lastTxAt;

  String lastError = '';

  int txErrors = 0;
  String lastTxError = '';

  int txAckedBytes = 0;
  DateTime? lastTxAckAt;

  Completer<int>? _txWait;
  bool _disposed = false;

  final List<String> log = [];

  void Function(String line)? onLine;
  void Function(List<int> frame)? onRawAprsFrame;

  void Function()? onClosed;
  void Function()? onSessionEnded;

  void Function()? onStateChanged;

  bool get up => connected;
  bool get supportsTx => _framing.supportsTx;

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
    device = d == null ? null : _migrateLegacyKind(d);
    lastError = '';
    _log(device == null ? '解除绑定' : '绑定 ${device!.label}');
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
    if (connected && target != null && device?.id == target.id) {
      return true;
    }
    if (target == null) {
      status = TncStatus.noDevice;
      lastError = 'no-device';
      onStateChanged?.call();
      return false;
    }
    if (!await supported()) {
      status = TncStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持 TNC 链路');
      onStateChanged?.call();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = TncStatus.connecting;
    lastError = '';
    _framing = createTncFraming(config.framing);
    _framing.onControl = (cmd, payload) {
      _log('KISS 响应 cmd=0x${cmd.toRadixString(16)}'
          '${payload.isEmpty ? '' : ' val=${payload.first}'}');
    };
    _framing.onRaw = (payload) {
      final hex = payload
          .take(48)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      _log('K10 原始数据 ${payload.length}B：$hex'
          '${payload.length > 48 ? ' …' : ''}');
    };
    _framing.reset();
    onStateChanged?.call();
    _log('连接 ${target.label} …（帧格式：${_framing.name}）');
    final wireTarget = target.needsBaud
        ? target.copyWith(baud: config.serialBaud, txSerialId: config.txSerialId)
        : target;
    final err = await _t.connect(wireTarget);
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = err.startsWith('open-') ? TncStatus.openFailed : TncStatus.error;
      _log('连接失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    status = TncStatus.connected;
    lastError = '';
    _log('已连接 ${target.label}');
    await sendInitString();
    if (config.pushKissParams && _framing.supportsKissParams) {
      applyKiss();
    } else if (!_framing.supportsKissParams) {
      _log('当前帧格式不下发 KISS 参数（${_framing.name}）');
    } else {
      _log('跳过 KISS 参数下发（可在设备页打开「连接后下发 KISS 参数」）');
    }
    onStateChanged?.call();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    onSessionEnded?.call();
    connecting = false;
    status = TncStatus.idle;
    await _t.disconnect();
    if (manual) _log('已断开');
    onStateChanged?.call();
  }

  void _onClosed() {
    if (!connected) return;
    connected = false;
    onSessionEnded?.call();
    status = TncStatus.closed;
    _log('链路断开');
    onStateChanged?.call();
    onClosed?.call();
  }


  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    if (_framing is TextAprsFraming) {
      for (final tnc2 in (_framing as TextAprsFraming).feedLines(bytes)) {
        rxFrames++;
        lastRxAt = DateTime.now();
        onLine?.call(tnc2);
      }
      onStateChanged?.call();
      return;
    }
    for (final frame in _framing.feed(bytes)) {
      final tnc2 = Ax25.decodeToTnc2(frame);
      if (tnc2 == null) {
        _log('丢弃非法 AX.25 帧（${frame.length}B）');
        continue;
      }
      rxFrames++;
      lastRxAt = DateTime.now();
      if (_framing is! UvK10Framing ||
          (_framing as UvK10Framing).isNativeAx25(frame)) {
        onRawAprsFrame?.call(List<int>.of(frame));
      }
      onLine?.call(tnc2);
    }
    onStateChanged?.call();
  }


  String? sendTnc2(String tnc2) {
    final frame = Ax25.encodeTnc2(tnc2);
    if (frame == null) {
      lastError = 'bad-format';
      return lastError;
    }
    return sendAx25(frame);
  }

  String? sendAx25(List<int> frame) {
    if (!connected) {
      lastError = 'not-connected';
      return lastError;
    }
    if (!_framing.supportsTx) {
      lastError = 'read-only';
      _log('当前帧格式（${_framing.name}）只支持接收，未发送');
      return lastError;
    }
    if (config.maxFrame > 0 && frame.length > config.maxFrame) {
      lastError = 'frame-too-long';
      _log('帧过长 ${frame.length}B > ${config.maxFrame}B，未发送');
      onStateChanged?.call();
      return lastError;
    }
    final bytes = _framing.encode(frame, port: config.channel);
    _t.send(bytes);
    txFrames++;
    txBytes += bytes.length;
    lastTxAt = DateTime.now();
    lastError = '';
    onStateChanged?.call();
    return null;
  }

  Future<int> sendInitString() async {
    if (!connected) {
      lastError = 'not-connected';
      return 0;
    }
    final raw = config.initString.trim();
    if (raw.isEmpty) return 0;
    final lines = raw
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    for (final line in lines) {
      _t.send(Uint8List.fromList(<int>[...utf8.encode(line), 0x0D, 0x0A]));
      _log('初始化：$line');
      final d = config.initDelayMs;
      if (d > 0) await Future.delayed(Duration(milliseconds: d));
    }
    _log('已发送 ${lines.length} 行 TNC 初始化串');
    onStateChanged?.call();
    return lines.length;
  }

  Future<String?> txSelfTest(
    String fullCall,
    String path, {
    Duration settle = const Duration(milliseconds: 800),
  }) async {
    if (!connected) return 'not-connected';
    final raw = '$fullCall>$path:>APRSlocus TXTEST';
    final wait = Completer<int>();
    _txWait = wait;
    final err = sendTnc2(raw);
    if (err != null) {
      _txWait = null;
      return err;
    }
    final r = await Future.any<int>([
      wait.future,
      Future<int>.delayed(settle, () => -2),
    ]);
    _txWait = null;
    if (r == -1) {
      _log('发射自检失败：链路层报错（$lastTxError）');
      return 'send-failed: $lastTxError';
    }
    if (r == -2) {
      _log('发射自检：已入队但 ${settle.inMilliseconds}ms 内未收到写出确认'
          '（排队 ${txBytes - txAckedBytes} 字节未确认）');
      return null;
    }
    _log('发射自检：链路层确认写出 $r 字节'
        '（累计发 ${txFrames} 帧 / 确认 ${txAckedBytes} 字节 / 写失败 $txErrors 次）');
    return null;
  }

  void applyKiss() {
    if (!connected) {
      lastError = 'not-connected';
      return;
    }
    if (!_framing.supportsKissParams) {
      lastError = 'not-kiss-mode';
      _log('当前帧格式为 ${_framing.name}，KISS 参数不下发');
      onStateChanged?.call();
      return;
    }
    void param(int cmd, int value) =>
        _t.send(Kiss.paramFrame(config.channel, cmd, value));
    param(Kiss.cmdTxDelay, TncConfig.msToKiss(config.txDelayMs));
    param(Kiss.cmdPersistence, config.persistence);
    param(Kiss.cmdSlotTime, TncConfig.msToKiss(config.slotTimeMs));
    param(Kiss.cmdTxTail, TncConfig.msToKiss(config.txTailMs));
    param(Kiss.cmdFullDuplex, config.fullDuplex ? 1 : 0);
    if (config.hardwareCmd >= 0) {
      param(config.hardwareCmd, config.hardwareVal);
    }
    lastError = '';
    _log('已下发 KISS 参数'
        '（TxDelay ${config.txDelayMs}ms / P ${config.persistence}'
        ' / Slot ${config.slotTimeMs}ms / TxTail ${config.txTailMs}ms'
        ' / FullDuplex ${config.fullDuplex ? 1 : 0}'
        ' / 信道 ${config.channel}）');
    onStateChanged?.call();
  }

  void sendKissCommand(int cmd, [int? value]) {
    if (!connected) {
      lastError = 'not-connected';
      return;
    }
    if (!_framing.supportsKissParams) {
      lastError = 'not-kiss-mode';
      _log('当前帧格式为 ${_framing.name}，忽略自定义 KISS 命令');
      return;
    }
    if (value == null) {
      _t.send(Kiss.commandFrame(config.channel, cmd));
    } else {
      _t.send(Kiss.paramFrame(config.channel, cmd, value));
    }
    _log('自定义 KISS cmd=0x${cmd.toRadixString(16)}'
        '${value == null ? '' : ' val=$value'}');
  }

  void kissReturn() {
    if (!connected) {
      lastError = 'not-connected';
      return;
    }
    if (!_framing.supportsKissParams) {
      lastError = 'not-kiss-mode';
      _log('当前帧格式为 ${_framing.name}，没有 KISS RETURN');
      return;
    }
    _t.send(Kiss.commandFrame(config.channel, Kiss.cmdReturn));
    _log('已发送 RETURN（退出 KISS 命令模式）');
    onStateChanged?.call();
  }

  Future<bool> restart() async {
    _log('重启链路…');
    await disconnect(manual: false);
    await Future.delayed(const Duration(milliseconds: 400));
    return connect();
  }


  static const _kConfig = 'tncConfigJson';
  static const _kDevice = 'tncDeviceJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        final parsed = TncConfig.fromJson(jsonDecode(c));
        _copy(parsed, config);
      }
      final d = p.getString(_kDevice);
      if (d != null && d.isNotEmpty) {
        final restored = TncDevice.fromJson(jsonDecode(d));
        if (restored != null) device = _migrateLegacyKind(restored);
      }
    } catch (_) {}
  }

  static TncDevice _migrateLegacyKind(TncDevice d) {
    if (d.kind == 'bluetooth' && d.name.toLowerCase().contains('walkie')) {
      return d.copyWith(kind: 'ble');
    }
    return d;
  }

  static void _copy(TncConfig from, TncConfig to) {
    to
      ..framing = from.framing
      ..toCall = from.toCall
      ..txDelayMs = from.txDelayMs
      ..txTailMs = from.txTailMs
      ..persistence = from.persistence
      ..slotTimeMs = from.slotTimeMs
      ..fullDuplex = from.fullDuplex
      ..channel = from.channel
      ..maxFrame = from.maxFrame
      ..path = from.path
      ..autoAck = from.autoAck
      ..rfBeacon = from.rfBeacon
      ..hardwareCmd = from.hardwareCmd
      ..hardwareVal = from.hardwareVal
      ..autoReconnect = from.autoReconnect
      ..initString = from.initString
      ..initDelayMs = from.initDelayMs
      ..pushKissParams = from.pushKissParams
      ..serialBaud = from.serialBaud
      ..txSerialId = from.txSerialId;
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

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    onLine = null;
    onRawAprsFrame = null;
    onClosed = null;
    onSessionEnded = null;
    onStateChanged = null;
    final wait = _txWait;
    _txWait = null;
    if (wait != null && !wait.isCompleted) wait.complete(-1);
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    _t.onTxFailed = null;
    _t.onTxAck = null;
    unawaited(_t.disconnect());
  }
}
