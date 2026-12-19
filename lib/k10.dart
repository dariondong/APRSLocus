import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'k10_aprs_cps.dart';
import 'k10_aprs_history.dart';
import 'k10_aprs_settings.dart';
import 'k10_aprs_tx.dart';
import 'kiss.dart' show Ax25;
import 'net/tnc.dart';
import 'tnc_framing.dart';

/// 泉盛 Quansheng UV-K10 Pro 的 APRS 接收及配置链路。
///
/// 它**不是 TNC**：电台不提供 KISS 接口。蓝牙串口上
/// 跑的是泉盛自己的 `AB CD … DC BA` 帧。APRS 位置上报交给应用，
/// 配置和手动、定时发射通过 [K10AprsCps] 交换。
///
/// 数据流：
/// ```text
/// BLE 串口字节 -> UvK10Framing（帧头/CRC/可选 XOR）
///              -> AX.25 帧 -> TNC2 文本 -> AppState._onAprsLine
/// ```
class K10Config {
  /// 用户是否启用接收。连接成功后置 true；手动断开置 false。
  /// 下次启动时 AppState 会据此自动连接。
  bool enabled;

  /// 意外掉线后是否自动重连。
  bool autoReconnect;
  K10HistoryWindow historyWindow = K10HistoryWindow.off;

  K10Config({this.enabled = false, this.autoReconnect = true});

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'autoReconnect': autoReconnect,
    'historyMinutes': historyWindow.minutes,
  };

  static K10Config fromJson(Object? j) {
    final c = K10Config();
    if (j is! Map) return c;
    if (j['enabled'] is bool) c.enabled = j['enabled'] as bool;
    if (j['autoReconnect'] is bool) {
      c.autoReconnect = j['autoReconnect'] as bool;
    }
    c.historyWindow = K10HistoryWindow.values.firstWhere(
      (window) => window.minutes == j['historyMinutes'],
      orElse: () => K10HistoryWindow.off,
    );
    return c;
  }
}

/// K10 链路状态码，UI 只做本地化映射。
class K10Status {
  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String noDevice = 'no-device';
  static const String unsupported = 'unsupported';
  static const String openFailed = 'open-failed';
  static const String closed = 'closed';
  static const String error = 'error';
}

class K10Link {
  K10Link({TncTransport? transport}) : _t = transport ?? createK10Transport() {
    aprsSettings = K10AprsCps(
      peer: () => _t.connected ? _connectedId : null,
      send: _t.send,
      usb: () => _framing.usbCps,
      wholeFrameWriteAcks: () => switch (_t) {
        TncFrameWriteAcks transport => transport.wholeFrameWriteAcks,
        _ => false,
      },
    );
    aprsSettings.onSnapshotInvalidated = () {
      stopAutoBeacon();
      onSessionEnded?.call();
    };
    _framing.onCpsReply = aprsSettings.acceptReply;
    _framing.onPossiblyTruncated = () {
      if (connected) aprsSettings.noteRfReceived();
      rxTruncatedFrames++;
      _log('0x02E1: 128B, possibly truncated; dropped (no relay/iGate/ACK)');
    };
    _framing.onRaw = (payload) {
      final hex = payload
          .take(32)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      _log(
        '原始数据 ${payload.length}B：$hex'
        '${payload.length > 32 ? ' …' : ''}',
      );
    };
    _t.onBytes = _onBytes;
    _t.onClosed = _onClosed;
    _t.onStatus = (s) => lastDetail = s;
    _t.onTxFailed = (reason) {
      _log('链路写入失败：$reason');
      aprsSettings.writeFailed();
      onStateChanged?.call();
    };
    _t.onTxAck = aprsSettings.acceptWriteAck;
  }

  final TncTransport _t;
  final UvK10Framing _framing = UvK10Framing();
  late final K10AprsCps aprsSettings;
  String? _connectedId;
  static const _kHistory = 'k10AprsHistoryJson';
  static const _maxHistoryPerRing = 256;
  List<K10HistoryEntry> _history = const [];
  Future<void>? _historyLoad;
  Future<void>? _historySync;
  String? _pausedBleHistoryPeer;
  int _connectionSession = 0;
  K10AprsFailure? historyFailure;

  List<K10HistoryEntry> get history => _history;
  bool get historyBusy => _historySync != null;
  bool get automaticHistoryPaused =>
      receivingAprs &&
      config.historyWindow != K10HistoryWindow.off &&
      _connectedId != null &&
      _connectedId == _pausedBleHistoryPeer;

  Future<void> loadHistory() => _historyLoad ??= _loadHistory();

  Future<void> resetHistory() async {
    config.historyWindow = K10HistoryWindow.off;
    _connectionSession++;
    await _historySync;
    await _historyLoad;
    _history = const [];
    _historyLoad = null;
    _pausedBleHistoryPeer = null;
    historyFailure = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kHistory);
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonDecode(prefs.getString(_kHistory) ?? '[]');
      if (raw is List) {
        _history = List.unmodifiable(
          raw.map(K10HistoryEntry.fromJson).whereType<K10HistoryEntry>(),
        );
      }
    } catch (_) {}
  }

  Future<void> syncHistory({K10HistoryRing? ring, Duration? recent}) {
    if (!connected) return Future.value();
    final pending = _historySync;
    if (pending != null) return pending;
    historyFailure = null;
    final sync = _readHistory(_connectionSession, ring, recent).whenComplete(() {
      _historySync = null;
      onStateChanged?.call();
    });
    _historySync = sync;
    onStateChanged?.call();
    return sync;
  }

  Future<void> _syncRecentHistory(int session) async {
    await _historySync;
    if (connected && session == _connectionSession &&
        config.historyWindow != K10HistoryWindow.off && !automaticHistoryPaused) {
      await syncHistory(recent: config.historyWindow.duration);
    }
  }

  Future<void> _readHistory(
    int session,
    K10HistoryRing? ring,
    Duration? recent,
  ) async {
    await loadHistory();
    if (!connected || session != _connectionSession) return;
    final blePeer = usingUsb ? null : _connectedId;
    final now = DateTime.now();
    final records = <K10HistoryEntry>[];
    try {
      await aprsSettings.readHistory(
        ring == null
            ? [K10HistoryRing.inbox, K10HistoryRing.reports, K10HistoryRing.outbox]
            : [ring],
        onEntry: records.add,
        since: recent == null ? null : now.subtract(recent),
        through: recent == null ? null : now,
      );
      if (recent == null && blePeer != null && blePeer == _pausedBleHistoryPeer &&
          session == _connectionSession) {
        _pausedBleHistoryPeer = null;
      }
    } on K10AprsFailure catch (failure) {
      historyFailure = failure;
      _log('APRS history ${ring?.name ?? 'all'}: ${failure.name}');
      if (recent != null && blePeer != null && session == _connectionSession &&
          (connected || status == K10Status.closed) &&
          (failure == K10AprsFailure.transport ||
              failure == K10AprsFailure.timeout ||
              failure == K10AprsFailure.disconnected)) {
        _pausedBleHistoryPeer = blePeer;
        _log('APRS history: auto sync paused after BLE read failure');
      }
    } catch (error) {
      historyFailure = K10AprsFailure.transport;
      _log('APRS history: $error');
    }
    if (records.isEmpty) return;
    try {
      final merged = {
        for (final entry in [..._history, ...records]) entry.key: entry,
      };
      if (merged.length == _history.length) return;
      final sorted = merged.values.toList()
        ..sort((left, right) => (right.time?.millisecondsSinceEpoch ?? -1)
            .compareTo(left.time?.millisecondsSinceEpoch ?? -1));
      final manualKeys = recent == null
          ? records.map((entry) => entry.key).toSet()
          : const <String>{};
      final archive = <K10HistoryEntry>[];
      for (final category in K10HistoryRing.values) {
        final entries = sorted.where((entry) => entry.ring == category);
        final kept = <String>{
          for (final entry in entries)
            if (manualKeys.contains(entry.key)) entry.key,
        };
        for (final entry in entries) {
          if (kept.length >= _maxHistoryPerRing) break;
          kept.add(entry.key);
        }
        archive.addAll(entries.where((entry) => kept.contains(entry.key)));
      }
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(
        _kHistory,
        jsonEncode(archive.map((entry) => entry.toJson()).toList()),
      )) {
        throw StateError('history persistence failed');
      }
      _history = List.unmodifiable(archive);
    } catch (error) {
      historyFailure = K10AprsFailure.uncertain;
      _log('APRS history: $error');
    }
  }

  K10AprsSnapshot? _autoBeacon;
  DateTime? _lastAutoAttempt;
  K10AprsFailure? _autoBeaconFailure;

  bool get autoBeaconEnabled => _autoBeacon != null;
  K10AprsSnapshot? get autoBeaconSnapshot => _autoBeacon;
  K10AprsFailure? get autoBeaconFailure => _autoBeaconFailure;

  bool armAutoBeacon(K10AprsSnapshot snapshot, DateTime now) {
    if (!snapshot.supportsTx ||
        !aprsSettings.isCurrent(snapshot) ||
        !identical(snapshot, aprsSettings.lastSnapshot) ||
        !K10AprsTx.validPreamble(snapshot.config) ||
        aprsSettings.busy ||
        aprsSettings.txUncertain ||
        snapshot.config.value(K10AprsField.interval) != '0') {
      return false;
    }
    _autoBeacon = snapshot;
    _lastAutoAttempt = now;
    _autoBeaconFailure = null;
    onStateChanged?.call();
    return true;
  }

  void stopAutoBeacon({K10AprsFailure? failure}) {
    if (_autoBeacon == null && _autoBeaconFailure == failure) return;
    _autoBeacon = null;
    _lastAutoAttempt = null;
    _autoBeaconFailure = failure;
    onStateChanged?.call();
  }

  Future<void> tickAutoBeacon(
    DateTime now, {
    required int intervalSeconds,
    required bool Function() allowed,
    required bool Function() positionReady,
    required K10AprsPacket? Function(K10AprsConfig) packet,
    void Function(K10AprsPacket packet)? onSent,
  }) async {
    final snapshot = _autoBeacon;
    if (snapshot == null) return;
    if (!allowed() || !aprsSettings.isCurrent(snapshot)) {
      stopAutoBeacon();
      return;
    }
    final gap = int.parse(snapshot.config.value(K10AprsField.gap));
    final minimumInterval = intervalSeconds < 30 ? 30 : intervalSeconds;
    final interval = gap > minimumInterval ? gap : minimumInterval;
    if (!positionReady() ||
        aprsSettings.busy ||
        now.difference(_lastAutoAttempt!).inSeconds < interval) {
      return;
    }
    try {
      final built = packet(snapshot.config);
      if (built == null) return;
      _lastAutoAttempt = now;
      await aprsSettings.scheduleTransmit(snapshot, built.bytes,
          priority: K10TxPriority.beacon, key: 'beacon',
          lifetime: const Duration(seconds: 15),
          allowed: () => _autoBeacon == snapshot && allowed() && positionReady());
      onSent?.call(built);
    } on K10AprsFailure catch (error) {
      if (_autoBeacon != snapshot) return;
      // busy 只是「用户同时在做读取/同步」的瞬时状态，不该把自动发射停掉。
      if (error == K10AprsFailure.txCancelled || error == K10AprsFailure.busy) {
        return;
      }
      _log('APRS TX: ${error.name}');
      stopAutoBeacon(failure: error);
    } on K10AprsInputError catch (error) {
      _log('APRS TX: ${error.field.name}');
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
    } on FormatException {
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
    }
  }

  /// 跟随应用自动上报：应用每次真正发出自动信标时，顺手在 K10 上发同一帧。
  ///
  /// 只在自动发射已布防、且应用本身不占射频时调用（见 AppState 的跟随钩子）。
  Future<bool> followBeacon(
    K10AprsSnapshot snapshot,
    K10AprsPacket packet, {
    required bool Function() allowed,
  }) async {
    if (_autoBeacon != snapshot) return false;
    try {
      await aprsSettings.scheduleTransmit(
        snapshot,
        packet.bytes,
        priority: K10TxPriority.beacon, key: 'beacon',
        lifetime: const Duration(seconds: 15),
        allowed: () => _autoBeacon == snapshot && allowed(),
      );
      return true;
    } on K10AprsFailure catch (error) {
      if (error == K10AprsFailure.txCancelled || error == K10AprsFailure.busy) {
        return false;
      }
      _log('APRS TX: ${error.name}');
      stopAutoBeacon(failure: error);
      rethrow;
    } on FormatException {
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
      rethrow;
    }
  }

  final K10Config config = K10Config();

  /// 已绑定的 BLE 设备；下次启动自动重连。
  TncDevice? device;

  /// 最近一次扫描到的设备。
  List<TncDevice> devices = const [];

  bool connecting = false;
  bool connected = false;

  String status = K10Status.idle;
  String lastDetail = '';
  String lastError = '';

  int rxFrames = 0;
  int rxNativeFrames = 0;
  int rxTextFrames = 0;
  int rxTruncatedFrames = 0;
  int rxBytes = 0;
  DateTime? lastRxAt;

  /// 最近一条成功解析的 TNC2 报文，便于设备页直接看到收到了什么。
  String? lastLine;

  /// 链路日志，最多 100 条。
  final List<String> log = [];

  void Function(String line)? onLine;
  // Compatibility text is for display only, not validated native RF input.
  void Function(String line)? onTextLine;
  void Function(List<int> frame)? onRawAprsFrame;
  void Function()? onClosed;
  void Function()? onSessionEnded;
  void Function()? onStateChanged;

  bool get up => connected;
  bool get usingUsb => connected && _framing.usbCps;
  bool get receivingAprs => connected && !_framing.usbCps;

  void _log(String s) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
    log.insert(0, '$ts  $s');
    if (log.length > 100) log.removeRange(100, log.length);
  }

  List<String> get logs => List.unmodifiable(log);

  Future<bool> supported() => _t.supported;

  Future<bool> requestPermissions({bool forScan = false}) =>
      !forScan && device?.needsBaud == true
          ? Future.value(true)
          : _t.requestPermissions();

  Future<List<TncDevice>> scan({bool usbOnly = false}) async {
    final session = _connectionSession;
    final found = await listK10Devices(_t, usbOnly: usbOnly);
    // A scan started before a new Bluetooth connection must not reopen the list.
    if (receivingAprs && session != _connectionSession) return devices;
    devices = found;
    _log('扫描到 ${devices.length} 个设备');
    onStateChanged?.call();
    return devices;
  }

  void bind(TncDevice? d) {
    if (connecting || (connected && _connectedId != d?.id)) return;
    device = d;
    lastError = '';
    _log(d == null ? '已解除绑定' : '绑定 ${d.label}');
    unawaited(_persistDevice());
    onStateChanged?.call();
  }

  Future<bool> connect([TncDevice? d]) async {
    final target = d ?? device;
    if (connecting) {
      lastError = 'busy';
      _log('正在连接中，请稍后再试');
      return false;
    }
    if (connected) {
      if (_connectedId == target?.id) return true;
      lastError = 'device-in-use';
      return false;
    }
    if (target == null) {
      status = K10Status.noDevice;
      lastError = 'no-device';
      onStateChanged?.call();
      return false;
    }
    connecting = true;
    if (!await supported()) {
      connecting = false;
      status = K10Status.unsupported;
      lastError = 'unsupported';
      _log('当前平台不支持 BLE 串口');
      onStateChanged?.call();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    status = K10Status.connecting;
    lastError = '';
    lastDetail = '';
    _framing.reset();
    _framing.usbCps = target.needsBaud;
    onStateChanged?.call();
    _log('连接 ${target.label}…');
    final err = await _t.connect(
      target.needsBaud ? target.copyWith(baud: 38400) : target,
    );
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = err.startsWith('open-') ? K10Status.openFailed : K10Status.error;
      _log('连接失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    _connectedId = target.id;
    final session = ++_connectionSession;
    if (receivingAprs) devices = const [];
    status = K10Status.connected;
    lastError = '';
    _log(usingUsb ? '已连接 ${target.label}，USB 写频' : '已连接 ${target.label}，等待 APRS 帧');
    onStateChanged?.call();
    if (config.historyWindow != K10HistoryWindow.off) {
      unawaited(_syncRecentHistory(session));
    }
    return true;
  }

  Future<void> disconnect({bool manual = true}) async {
    // 先置 false，避免底层异步 closed 回调把「手动断开」当成掉线。
    connected = false;
    _connectedId = null;
    aprsSettings.linkClosed();
    onSessionEnded?.call();
    stopAutoBeacon();
    connecting = false;
    status = K10Status.idle;
    _framing.reset();
    await _t.disconnect();
    if (manual) _log('已断开');
    onStateChanged?.call();
  }

  Future<bool> restart() async {
    _log('正在重启链路…');
    await disconnect(manual: false);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return connect();
  }

  Future<void> rebootAfterAprsSave(K10AprsSnapshot snapshot) async {
    await aprsSettings.rebootAfterSave(snapshot);
    if (!aprsSettings.isCurrent(snapshot)) return;
    final target = device;
    final session = _connectionSession;
    await disconnect(manual: false);
    if (!snapshot.usb && !connected && !connecting &&
        session == _connectionSession && identical(device, target)) {
      onClosed?.call();
    }
  }

  void _onClosed() {
    if (!connected) return;
    connected = false;
    _connectedId = null;
    aprsSettings.linkClosed();
    onSessionEnded?.call();
    stopAutoBeacon();
    _framing.reset();
    status = K10Status.closed;
    _log(switch (lastDetail) {
      '' || 'connecting' || 'connected' => '链路已断开',
      final detail => '链路已断开（$detail）',
    });
    onStateChanged?.call();
    onClosed?.call();
  }

  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    // CPS replies may arrive synchronously during a receive callback. Capture
    // the framing metadata before callbacks can feed the framer again.
    final frames = _framing.feed(bytes)
        .map((frame) => (frame, _framing.isNativeAx25(frame))).toList();
    for (final (frame, native) in frames) {
      if (native && connected) aprsSettings.noteRfReceived();
      final tnc2 = Ax25.decodeToTnc2(frame);
      if (tnc2 == null) {
        _log('收到无法解析的 AX.25 帧（${frame.length}B）');
        continue;
      }
      rxFrames++;
      lastRxAt = DateTime.now();
      lastLine = tnc2;
      if (native) {
        rxNativeFrames++;
      } else {
        rxTextFrames++;
      }
      // The local message handler may request an ACK. Give it the first
      // chance at the shared RF channel before considering digipeating.
      if (native) {
        onLine?.call(tnc2);
      } else {
        (onTextLine ?? onLine)?.call(tnc2);
      }
      if (native && connected) onRawAprsFrame?.call(List<int>.of(frame));
    }
    onStateChanged?.call();
  }

  /// 不接受通用链路发送；专用发射必须走 CPS 握手、授权和应答。
  String? send(String raw) {
    lastError = 'read-only';
    _log('只读链路已拒绝发送：$raw');
    return lastError;
  }

  static const _kConfig = 'k10ConfigJson';
  static const _kDevice = 'k10DeviceJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        final parsed = K10Config.fromJson(jsonDecode(c));
        config
          ..enabled = parsed.enabled
          ..autoReconnect = parsed.autoReconnect
          ..historyWindow = parsed.historyWindow;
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

  void dispose() {
    _connectedId = null;
    _connectionSession++;
    _autoBeacon = null;
    aprsSettings.linkClosed();
    onSessionEnded?.call();
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    _t.onTxFailed = null;
    unawaited(_t.disconnect());
  }
}
