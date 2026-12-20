import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../radio/tnc/tnc_link.dart';
import '../../domain/radio/kiss_codec.dart';
import '../../domain/radio/link/contracts/tnc_link_contract.dart';
import '../../domain/radio/tnc_framing.dart';
import '../../model/device/tnc_config.dart';

class TncLink with ChangeNotifier implements TncLinkContract {
  TncLink({TncTransport? transport}) : _t = transport ?? createTncTransport() {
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
        _emitSessionEnded();
        status = TncStatus.error;
        _log('发送失败，按链路断开处理');
        _notifyState();
        _emitClosed();
      } else {
        _notifyState();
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

  final StreamController<String> _linesController =
      StreamController<String>.broadcast();
  final StreamController<List<int>> _rawAprsFramesController =
      StreamController<List<int>>.broadcast();
  final StreamController<void> _closedController =
      StreamController<void>.broadcast();
  final StreamController<void> _sessionEndedController =
      StreamController<void>.broadcast();

  Stream<String> get lines => _linesController.stream;
  Stream<List<int>> get rawAprsFrames => _rawAprsFramesController.stream;
  Stream<void> get closedEvents => _closedController.stream;
  Stream<void> get sessionEndedEvents => _sessionEndedController.stream;

  void _notifyState() {
    onStateChanged?.call();
    if (!_disposed) notifyListeners();
  }

  @visibleForTesting
  void debugEmitLine(String line) => _emitLine(line);

  @visibleForTesting
  void debugEmitRawAprsFrame(List<int> frame) => _emitRawAprsFrame(frame);

  void _emitLine(String line) {
    if (!_disposed && !_linesController.isClosed) {
      _linesController.add(line);
    }
    onLine?.call(line);
  }

  void _emitRawAprsFrame(List<int> frame) {
    if (!_disposed && !_rawAprsFramesController.isClosed) {
      _rawAprsFramesController.add(frame);
    }
    onRawAprsFrame?.call(frame);
  }

  void _emitClosed() {
    if (!_disposed && !_closedController.isClosed) {
      _closedController.add(null);
    }
    onClosed?.call();
  }

  void _emitSessionEnded() {
    if (!_disposed && !_sessionEndedController.isClosed) {
      _sessionEndedController.add(null);
    }
    onSessionEnded?.call();
  }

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
    _notifyState();
    return devices;
  }

  void bind(TncDevice? d) {
    device = d == null ? null : _migrateLegacyKind(d);
    lastError = '';
    _log(device == null ? '解除绑定' : '绑定 ${device!.label}');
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
    if (connected && target != null && device?.id == target.id) {
      return true;
    }
    if (target == null) {
      status = TncStatus.noDevice;
      lastError = 'no-device';
      _notifyState();
      return false;
    }
    if (!await supported()) {
      status = TncStatus.unsupported;
      lastError = 'unsupported';
      _log('平台不支持 TNC 链路');
      _notifyState();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    connecting = true;
    status = TncStatus.connecting;
    lastError = '';
    _framing = target.usesK10Plugin(_t)
        ? _K10PluginKiss()
        : createTncFraming(config.framing);
    _framing.onControl = (cmd, payload) {
      _log(
        'KISS 响应 cmd=0x${cmd.toRadixString(16)}'
        '${payload.isEmpty ? '' : ' val=${payload.first}'}',
      );
    };
    _framing.onRaw = (payload) {
      final hex = payload
          .take(48)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      _log(
        'K10 原始数据 ${payload.length}B：$hex'
        '${payload.length > 48 ? ' …' : ''}',
      );
    };
    _framing.reset();
    _notifyState();
    _log('连接 ${target.label} …（帧格式：${_framing.name}）');
    final wireTarget = target.needsBaud
        ? target.copyWith(
            baud: config.serialBaud,
            txSerialId: config.txSerialId,
          )
        : target;
    final err = await _t.connect(wireTarget);
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = err.startsWith('open-') ? TncStatus.openFailed : TncStatus.error;
      _log('连接失败：$err');
      _notifyState();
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
    _notifyState();
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    connected = false;
    _emitSessionEnded();
    connecting = false;
    status = TncStatus.idle;
    await _t.disconnect();
    if (manual) _log('已断开');
    _notifyState();
  }

  void _onClosed() {
    if (!connected) return;
    connected = false;
    _emitSessionEnded();
    status = TncStatus.closed;
    _log('链路断开');
    _notifyState();
    _emitClosed();
  }

  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    if (_framing is TextAprsFraming) {
      for (final tnc2 in (_framing as TextAprsFraming).feedLines(bytes)) {
        rxFrames++;
        lastRxAt = DateTime.now();
        _emitLine(tnc2);
      }
      _notifyState();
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
        _emitRawAprsFrame(List<int>.of(frame));
      }
      _emitLine(tnc2);
    }
    _notifyState();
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
      _notifyState();
      return lastError;
    }
    final bytes = _framing.encode(frame, port: config.channel);
    _t.send(bytes);
    txFrames++;
    txBytes += bytes.length;
    lastTxAt = DateTime.now();
    lastError = '';
    _notifyState();
    return null;
  }

  Future<int> sendInitString() async {
    if (!connected) {
      lastError = 'not-connected';
      return 0;
    }
    if (_framing is _K10PluginKiss) return 0;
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
    _notifyState();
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
      _log(
        '发射自检：已入队但 ${settle.inMilliseconds}ms 内未收到写出确认'
        '（排队 ${txBytes - txAckedBytes} 字节未确认）',
      );
      return null;
    }
    _log(
      '发射自检：链路层确认写出 $r 字节'
      '（累计发 ${txFrames} 帧 / 确认 ${txAckedBytes} 字节 / 写失败 $txErrors 次）',
    );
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
      _notifyState();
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
    _log(
      '已下发 KISS 参数'
      '（TxDelay ${config.txDelayMs}ms / P ${config.persistence}'
      ' / Slot ${config.slotTimeMs}ms / TxTail ${config.txTailMs}ms'
      ' / FullDuplex ${config.fullDuplex ? 1 : 0}'
      ' / 信道 ${config.channel}）',
    );
    _notifyState();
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
    _log(
      '自定义 KISS cmd=0x${cmd.toRadixString(16)}'
      '${value == null ? '' : ' val=$value'}',
    );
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
    _notifyState();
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

  TncDevice _migrateLegacyKind(TncDevice d) {
    if (d.kind == 'bluetooth' && d.name.toLowerCase().contains('walkie')) {
      return d.copyWith(kind: 'ble');
    }
    return d.pluginBinding(_t);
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

  @override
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
    unawaited(_linesController.close());
    unawaited(_rawAprsFramesController.close());
    unawaited(_closedController.close());
    unawaited(_sessionEndedController.close());
    super.dispose();
  }
}

class _K10PluginKiss extends KissFraming {
  @override
  bool get supportsTx => false;

  @override
  bool get supportsKissParams => false;
}
