import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'k10_aprs_cps.dart';
import 'k10_aprs_tx.dart';
import 'k10_aprs_history_store.dart';
import 'k10_aprs_settings_store.dart';
import '../../radio/tnc/tnc_link.dart';
import '../../../domain/radio/link/contracts/k10_link_contract.dart';
import '../../../domain/radio/kiss_codec.dart';
import '../../../domain/radio/tnc_framing.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../../model/device/k10_config.dart';
import '../../../model/device/k10_history.dart';

class K10Link with ChangeNotifier implements K10LinkContract {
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
      _emitSessionEnded();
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
  final K10AprsHistoryStore _historyStore = K10AprsHistoryStore();
  final K10AprsSettingsStore _settingsStore = K10AprsSettingsStore();
  late final K10AprsCps aprsSettings;
  String? _connectedId;
  static const _maxHistoryPerRing = 256;
  List<K10HistoryEntry> _history = const [];
  Future<void>? _historyLoad;
  Future<void>? _historySync;
  String? _pausedBleHistoryPeer;
  int _connectionSession = 0;
  bool _disposed = false;
  bool _reconnectHold = false;
  bool _rebootingAfterSave = false;

  bool get rebootingAfterSave => _rebootingAfterSave;
  K10AprsFailure? historyFailure;

  List<K10HistoryEntry> get history => _history;
  bool get historyBusy => _historySync != null;
  bool get automaticHistoryPaused =>
      receivingAprs &&
      config.historyWindow != K10HistoryWindow.off &&
      _connectedId != null &&
      _connectedId == _pausedBleHistoryPeer;

  int get connectionSession => _connectionSession;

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
    await _historyStore.clear();
  }

  Future<void> _loadHistory() async {
    try {
      _history = List.unmodifiable(await _historyStore.load());
    } catch (_) {}
  }

  Future<void> syncHistory({K10HistoryRing? ring, Duration? recent}) {
    if (!connected) return Future.value();
    final pending = _historySync;
    if (pending != null) return pending;
    historyFailure = null;
    final sync = _readHistory(_connectionSession, ring, recent).whenComplete(
      () {
        _historySync = null;
        _notifyState();
      },
    );
    _historySync = sync;
    _notifyState();
    return sync;
  }

  Future<void> _syncRecentHistory(int session) async {
    await _historySync;
    if (connected &&
        session == _connectionSession &&
        config.historyWindow != K10HistoryWindow.off &&
        !automaticHistoryPaused) {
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
            ? [
                K10HistoryRing.inbox,
                K10HistoryRing.reports,
                K10HistoryRing.outbox,
              ]
            : [ring],
        onEntry: records.add,
        since: recent == null ? null : now.subtract(recent),
        through: recent == null ? null : now,
      );
      if (recent == null &&
          blePeer != null &&
          blePeer == _pausedBleHistoryPeer &&
          session == _connectionSession) {
        _pausedBleHistoryPeer = null;
      }
    } on K10AprsFailure catch (failure) {
      historyFailure = failure;
      _log('APRS history ${ring?.name ?? 'all'}: ${failure.name}');
      if (recent != null &&
          blePeer != null &&
          session == _connectionSession &&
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
    if (recent != null &&
        !_disposed &&
        session == _connectionSession &&
        config.historyWindow != K10HistoryWindow.off) {
      final reports = records.where(
        (entry) => entry.ring == K10HistoryRing.reports,
      );
      if (reports.isNotEmpty) {
        _recoveredReportsController.add(List.unmodifiable(reports));
      }
    }
    try {
      final merged = {
        for (final entry in [..._history, ...records]) entry.key: entry,
      };
      if (merged.length == _history.length) return;
      final sorted = merged.values.toList()
        ..sort(
          (left, right) => (right.time?.millisecondsSinceEpoch ?? -1).compareTo(
            left.time?.millisecondsSinceEpoch ?? -1,
          ),
        );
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
      await _historyStore.save(archive);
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
    _notifyState();
    return true;
  }

  VoidCallback? onManualAutoBeaconStopped;

  @override
  void stopAutoBeacon({K10AprsFailure? failure, bool manual = false}) {
    if (manual) onManualAutoBeaconStopped?.call();
    if (_autoBeacon == null && _autoBeaconFailure == failure) return;
    _autoBeacon = null;
    _lastAutoAttempt = null;
    _autoBeaconFailure = failure;
    _notifyState();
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
      await aprsSettings.scheduleTransmit(
        snapshot,
        built.bytes,
        priority: K10TxPriority.beacon,
        key: 'beacon',
        lifetime: const Duration(seconds: 15),
        allowed: () => _autoBeacon == snapshot && allowed() && positionReady(),
      );
      _clearAutoBeaconFailure(snapshot);
      onSent?.call(built);
    } on K10AprsFailure catch (error) {
      if (_autoBeacon != snapshot) return;
      if (error == K10AprsFailure.txCancelled || error == K10AprsFailure.busy) {
        return;
      }
      _log('APRS TX: ${error.name}');
      _handleAutoBeaconTxFailure(snapshot, error);
    } on K10AprsInputError catch (error) {
      _log('APRS TX: ${error.field.name}');
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
    } on FormatException {
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
    }
  }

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
        priority: K10TxPriority.beacon,
        key: 'beacon',
        lifetime: const Duration(seconds: 15),
        allowed: () => _autoBeacon == snapshot && allowed(),
      );
      _clearAutoBeaconFailure(snapshot);
      return true;
    } on K10AprsFailure catch (error) {
      if (error == K10AprsFailure.txCancelled || error == K10AprsFailure.busy) {
        return false;
      }
      _log('APRS TX: ${error.name}');
      _handleAutoBeaconTxFailure(snapshot, error);
      rethrow;
    } on FormatException {
      stopAutoBeacon(failure: K10AprsFailure.txInvalid);
      rethrow;
    }
  }

  void _handleAutoBeaconTxFailure(
    K10AprsSnapshot snapshot,
    K10AprsFailure failure,
  ) {
    if (_autoBeacon != snapshot) return;
    if (failure == K10AprsFailure.txUncertain &&
        !aprsSettings.txUncertain &&
        aprsSettings.isCurrent(snapshot)) {
      _autoBeaconFailure = failure;
      _notifyState();
    } else {
      stopAutoBeacon(failure: failure);
    }
  }

  void _clearAutoBeaconFailure(K10AprsSnapshot snapshot) {
    if (_autoBeacon != snapshot || _autoBeaconFailure == null) return;
    _autoBeaconFailure = null;
    _notifyState();
  }

  final K10Config config = K10Config();

  TncDevice? device;

  List<TncDevice> devices = const [];

  bool connecting = false;
  int _connectAttempt = 0;
  Future<String?>? _pendingTransportOpen;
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

  String? lastLine;

  final List<String> log = [];

  void Function(String line)? onLine;
  void Function(String line)? onTextLine;
  void Function(List<int> frame)? onRawAprsFrame;
  void Function()? onClosed;
  void Function()? onSessionEnded;
  void Function()? onStateChanged;

  final StreamController<String> _linesController =
      StreamController<String>.broadcast();
  final StreamController<String> _textLinesController =
      StreamController<String>.broadcast();
  final StreamController<List<int>> _rawAprsFramesController =
      StreamController<List<int>>.broadcast();
  final StreamController<void> _closedController =
      StreamController<void>.broadcast();
  final StreamController<void> _sessionEndedController =
      StreamController<void>.broadcast();
  final StreamController<List<K10HistoryEntry>> _recoveredReportsController =
      StreamController<List<K10HistoryEntry>>.broadcast();

  Stream<String> get lines => _linesController.stream;
  Stream<String> get textLines => _textLinesController.stream;
  Stream<List<int>> get rawAprsFrames => _rawAprsFramesController.stream;
  Stream<void> get closedEvents => _closedController.stream;
  Stream<void> get sessionEndedEvents => _sessionEndedController.stream;
  Stream<List<K10HistoryEntry>> get recoveredReports =>
      _recoveredReportsController.stream;

  void _notifyState() {
    onStateChanged?.call();
    if (!_disposed) notifyListeners();
  }

  @visibleForTesting
  void debugEmitLine(String line) => _emitLine(line);

  @visibleForTesting
  void debugEmitRawAprsFrame(List<int> frame) => _emitRawAprsFrame(frame);

  void debugEmitTextLine(String line) => _emitTextLine(line);

  void _emitLine(String line) {
    if (!_disposed && !_linesController.isClosed) {
      _linesController.add(line);
    }
    onLine?.call(line);
  }

  void _emitTextLine(String line) {
    if (!_disposed && !_textLinesController.isClosed) {
      _textLinesController.add(line);
    }
    (onTextLine ?? onLine)?.call(line);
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
    if (receivingAprs && session != _connectionSession) return devices;
    devices = found;
    _log('扫描到 ${devices.length} 个设备');
    _notifyState();
    return devices;
  }

  void bind(TncDevice? d) {
    if (connecting || (connected && _connectedId != d?.id)) return;
    device = d;
    lastError = '';
    _log(d == null ? '已解除绑定' : '绑定 ${d.label}');
    unawaited(_persistDevice());
    _notifyState();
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
      _notifyState();
      return false;
    }
    connecting = true;
    final attempt = ++_connectAttempt;
    final pending = _pendingTransportOpen;
    if (pending != null) {
      await pending;
      if (_disposed || _connectAttempt != attempt) return false;
    }
    final isSupported = await supported();
    if (_disposed || _connectAttempt != attempt) return false;
    if (!isSupported) {
      connecting = false;
      status = K10Status.unsupported;
      lastError = 'unsupported';
      _log('当前平台不支持 BLE 串口');
      _notifyState();
      return false;
    }
    device = target;
    unawaited(_persistDevice());
    status = K10Status.connecting;
    lastError = '';
    lastDetail = '';
    _framing.reset();
    _framing.usbCps = target.needsBaud;
    _notifyState();
    _log('连接 ${target.label}…');
    final opening = _openTransport(target, attempt);
    _pendingTransportOpen = opening;
    final err = await opening;
    if (identical(_pendingTransportOpen, opening)) {
      _pendingTransportOpen = null;
    }
    if (_disposed || _connectAttempt != attempt) return false;
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = err.startsWith('open-') ? K10Status.openFailed : K10Status.error;
      _log('连接失败：$err');
      _notifyState();
      return false;
    }
    connected = true;
    _connectedId = target.id;
    final session = ++_connectionSession;
    if (receivingAprs) devices = const [];
    status = K10Status.connected;
    lastError = '';
    _log(
      usingUsb ? '已连接 ${target.label}，USB 写频' : '已连接 ${target.label}，等待 APRS 帧',
    );
    _notifyState();
    if (config.historyWindow != K10HistoryWindow.off) {
      unawaited(_syncRecentHistory(session));
    }
    return true;
  }

  Future<String?> _openTransport(TncDevice target, int attempt) async {
    final String? error;
    try {
      error = await _t.connect(
        target.needsBaud ? target.copyWith(baud: 38400) : target,
      );
    } catch (error) {
      return 'open-failed: $error';
    }
    if (error == null && (_disposed || _connectAttempt != attempt)) {
      try {
        await _t.disconnect();
      } catch (error) {
        _log('取消连接后关闭链路失败：$error');
      }
      return 'connect-cancelled';
    }
    return error;
  }

  Future<void> disconnect({bool manual = true}) async {
    _connectAttempt++;
    connected = false;
    _connectedId = null;
    aprsSettings.linkClosed();
    _emitSessionEnded();
    stopAutoBeacon();
    connecting = false;
    status = K10Status.idle;
    _framing.reset();
    await _t.disconnect();
    if (manual) _log('已断开');
    _notifyState();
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
    _rebootingAfterSave = !snapshot.usb;
    try {
      await disconnect(manual: false);
    } finally {
      _rebootingAfterSave = false;
      if (!snapshot.usb &&
          !connected &&
          !connecting &&
          session == _connectionSession &&
          identical(device, target)) {
        _emitClosed();
      }
    }
  }

  void _onClosed() {
    if (!connected) return;
    connected = false;
    _connectedId = null;
    aprsSettings.linkClosed();
    _emitSessionEnded();
    stopAutoBeacon();
    _framing.reset();
    status = K10Status.closed;
    _log(switch (lastDetail) {
      '' || 'connecting' || 'connected' => '链路已断开',
      final detail => '链路已断开（$detail）',
    });
    _notifyState();
    _emitClosed();
  }

  void _onBytes(List<int> bytes) {
    rxBytes += bytes.length;
    final frames = _framing
        .feed(bytes)
        .map((frame) => (frame, _framing.isNativeAx25(frame)))
        .toList();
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
      if (native) {
        _emitLine(tnc2);
      } else {
        _emitTextLine(tnc2);
      }
      if (native && connected) _emitRawAprsFrame(List<int>.of(frame));
    }
    _notifyState();
  }

  String? send(String raw) {
    lastError = 'read-only';
    _log('只读链路已拒绝发送：$raw');
    return lastError;
  }

  Future<void> load() async {
    try {
      final parsed = await _settingsStore.loadConfig();
      if (parsed != null) {
        config
          ..enabled = parsed.enabled
          ..autoReconnect = parsed.autoReconnect
          ..historyWindow = parsed.historyWindow;
      }
      final d = await _settingsStore.loadDevice();
      if (d != null) device = d;
    } catch (_) {}
  }

  Future<void> persistConfig() async {
    try {
      await _settingsStore.persistConfig(config);
    } catch (_) {}
    _notifyState();
  }

  void holdForReconnect(bool hold) {
    if (_reconnectHold == hold) return;
    _reconnectHold = hold;
    unawaited(holdK10TransportForReconnect(_t, hold));
  }

  Future<void> _persistDevice() async {
    try {
      await _settingsStore.persistDevice(device);
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    holdForReconnect(false);
    _connectedId = null;
    _connectionSession++;
    _autoBeacon = null;
    aprsSettings.onSnapshotInvalidated = null;
    aprsSettings.linkClosed();
    if (!_sessionEndedController.isClosed) {
      _sessionEndedController.add(null);
    }
    onSessionEnded?.call();
    onLine = null;
    onTextLine = null;
    onRawAprsFrame = null;
    onClosed = null;
    onSessionEnded = null;
    onStateChanged = null;
    _t.onBytes = null;
    _t.onClosed = null;
    _t.onStatus = null;
    _t.onTxFailed = null;
    _t.onTxAck = null;
    unawaited(_t.disconnect());
    unawaited(_linesController.close());
    unawaited(_textLinesController.close());
    unawaited(_rawAprsFramesController.close());
    unawaited(_closedController.close());
    unawaited(_sessionEndedController.close());
    unawaited(_recoveredReportsController.close());
    super.dispose();
  }
}
