// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/contracts/persistable_section.dart';
import '../../data/radio/rig/rig_daemon.dart';
import '../../data/radio/rig/rig_link.dart';
import '../../data/sources/pref_write_cache.dart';
import '../../data/sources/preferences_dao.dart';
import '../../model/log_entry.dart';
import '../repositories/rig_repository.dart';
import 'tx_ptt_hook.dart';

/// 电台 CAT 控制与本机 rigctld 守护进程协调器。
class RigControllerImpl
    with ChangeNotifier
    implements RigRepository, TxPttHook, PersistableSection {
  RigControllerImpl({
    RigLink? rigLink,
    RigDaemon? rigDaemon,
    VoidCallback? onPersist,
    VoidCallback? onChanged,
    void Function(LogLevel level, String source, String message)? onLog,
  })  : rigLink = rigLink ?? createRigLink(),
        rigDaemon = rigDaemon ?? createRigDaemon(),
        _onPersist = onPersist,
        _onChanged = onChanged,
        _onLog = onLog;

  static const int kRigDefaultPort = rigDefaultPort;

  final RigLink rigLink;

  @override
  final RigDaemon rigDaemon;

  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;
  final void Function(LogLevel level, String source, String message)? _onLog;

  @override
  bool rigOn = false;
  @override
  String rigHost = '';
  @override
  int rigPort = 0;
  @override
  bool rigConnected = false;
  @override
  bool rigBusy = false;
  @override
  String rigError = '';
  @override
  String rigInfo = '';
  @override
  int? rigFreqHz;
  @override
  String rigMode = '';
  @override
  bool rigPtt = false;

  @override
  bool rigLocalOn = false;
  @override
  bool rigReuseExisting = true;
  @override
  int rigLocalModel = 0;
  @override
  String rigLocalDevice = '';
  @override
  int rigLocalBaud = 0;
  @override
  String rigLocalPttType = 'RIG';
  @override
  int rigLocalPort = 0;
  @override
  bool rigDaemonBusy = false;
  @override
  RigDaemonError rigDaemonError = RigDaemonError.none;

  @override
  bool rigKeyTx = true;
  @override
  int rigTxFreqHz = 0;
  @override
  String rigTxMode = '';

  int? _rigPreTxFreq;
  String _rigPreTxMode = '';
  DateTime? _rigPollAt;
  DateTime? _rigAutoAt;
  Timer? _timer;
  bool _disposed = false;

  int get rigListenPort => rigLocalPort > 0 ? rigLocalPort : kRigDefaultPort;

  String get rigEffHost => rigLocalOn ? '127.0.0.1' : rigHost.trim();

  int get rigEffPort => rigLocalOn ? rigListenPort : rigPort;

  @override
  String get rigAddr {
    final h = rigEffHost;
    final port = rigEffPort;
    return h.isEmpty || port <= 0 ? '' : '$h:$port';
  }

  bool get _rigLocalReady =>
      rigLocalModel > 0 &&
      (rigLocalDevice.trim().isNotEmpty || rigLocalModel == 1);

  void _notify() {
    if (_disposed) return;
    notifyListeners();
    _onChanged?.call();
  }

  void _persist() => _onPersist?.call();

  void _log(LogLevel level, String source, String message) =>
      _onLog?.call(level, source, message);

  void _syncTimer() {
    if (_disposed || kIsWeb || !rigOn) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_disposed || kIsWeb || !rigOn) return;
    final now = DateTime.now();
    if (!rigConnected &&
        !rigBusy &&
        rigEffHost.isNotEmpty &&
        rigEffPort > 0) {
      final last = _rigAutoAt;
      if (last == null || now.difference(last).inSeconds >= 8) {
        _rigAutoAt = now;
        unawaited(_connectRig());
      }
      return;
    }
    if (!rigConnected) return;
    final last = _rigPollAt;
    if (last != null && now.difference(last).inSeconds < 3) return;
    _rigPollAt = now;
    unawaited(_refreshRig());
  }

  @override
  Set<String> get prefKeys => const {
        'rigOn',
        'rigHost',
        'rigPort',
        'rigKeyTx',
        'rigTxFreqHz',
        'rigTxMode',
        'rigLocalOn',
        'rigReuseExisting',
        'rigLocalModel',
        'rigLocalDevice',
        'rigLocalBaud',
        'rigLocalPttType',
        'rigLocalPort',
      };

  @override
  Future<void> load(PreferencesDao prefs) async {
    rigOn = prefs.getBool('rigOn') ?? rigOn;
    rigHost = prefs.getString('rigHost') ?? rigHost;
    rigPort = prefs.getInt('rigPort') ?? rigPort;
    rigKeyTx = prefs.getBool('rigKeyTx') ?? rigKeyTx;
    rigTxFreqHz = prefs.getInt('rigTxFreqHz') ?? rigTxFreqHz;
    rigTxMode = prefs.getString('rigTxMode') ?? rigTxMode;
    rigLocalOn = prefs.getBool('rigLocalOn') ?? rigLocalOn;
    rigReuseExisting = prefs.getBool('rigReuseExisting') ?? rigReuseExisting;
    rigLocalModel = prefs.getInt('rigLocalModel') ?? rigLocalModel;
    rigLocalDevice = prefs.getString('rigLocalDevice') ?? rigLocalDevice;
    rigLocalBaud = prefs.getInt('rigLocalBaud') ?? rigLocalBaud;
    rigLocalPttType = prefs.getString('rigLocalPttType') ?? rigLocalPttType;
    rigLocalPort = prefs.getInt('rigLocalPort') ?? rigLocalPort;
    _syncTimer();
  }

  @override
  Future<void> save(PrefWriteCache writer) async {
    await writer.setBool('rigOn', rigOn);
    await writer.setString('rigHost', rigHost);
    await writer.setInt('rigPort', rigPort);
    await writer.setBool('rigKeyTx', rigKeyTx);
    await writer.setInt('rigTxFreqHz', rigTxFreqHz);
    await writer.setString('rigTxMode', rigTxMode);
    await writer.setBool('rigLocalOn', rigLocalOn);
    await writer.setBool('rigReuseExisting', rigReuseExisting);
    await writer.setInt('rigLocalModel', rigLocalModel);
    await writer.setString('rigLocalDevice', rigLocalDevice);
    await writer.setInt('rigLocalBaud', rigLocalBaud);
    await writer.setString('rigLocalPttType', rigLocalPttType);
    await writer.setInt('rigLocalPort', rigLocalPort);
  }

  @override
  Future<void> resetToDefaults() async {
    rigOn = false;
    _syncTimer();
    rigHost = '';
    rigPort = 0;
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    rigError = '';
    _rigPollAt = null;
    _rigAutoAt = null;
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    rigKeyTx = true;
    rigTxFreqHz = 0;
    rigTxMode = '';
    unawaited(rigDaemon.stop());
    rigLocalOn = false;
    rigReuseExisting = true;
    rigLocalModel = 0;
    rigLocalDevice = '';
    rigLocalBaud = 0;
    rigLocalPttType = 'RIG';
    rigLocalPort = 0;
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    _notify();
  }

  @override
  void setRigHost(String v) {
    final t = v.trim();
    if (rigHost == t) return;
    rigHost = t;
    _persist();
    _notify();
  }

  @override
  void setRigPort(int v) {
    if (rigPort == v) return;
    rigPort = v;
    _persist();
    _notify();
  }

  @override
  void setRigLocalModel(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalModel == n) return;
    rigLocalModel = n;
    _persist();
    _notify();
    _maybeStartRigDaemon();
  }

  @override
  void setRigLocalDevice(String v) {
    final t = v.trim();
    if (rigLocalDevice == t) return;
    rigLocalDevice = t;
    _persist();
    _notify();
    _maybeStartRigDaemon();
  }

  @override
  void setRigLocalBaud(int v) {
    final n = v < 0 ? 0 : v;
    if (rigLocalBaud == n) return;
    rigLocalBaud = n;
    _persist();
    _notify();
  }

  @override
  void setRigLocalPttType(String v) {
    final t = v.trim().toUpperCase();
    if (rigLocalPttType == t) return;
    rigLocalPttType = t.isEmpty ? 'RIG' : t;
    _persist();
    _notify();
  }

  @override
  void setRigLocalPort(int v) {
    final n = v > 65535 ? 0 : (v < 0 ? 0 : v);
    if (rigLocalPort == n) return;
    rigLocalPort = n;
    _persist();
    _notify();
  }

  void _maybeStartRigDaemon() {
    if (!rigLocalOn || rigDaemon.running || !_rigLocalReady || _disposed) return;
    unawaited(startRigDaemon(connect: rigOn));
  }

  @override
  Future<void> setRigLocalOn(bool v) async {
    if (rigLocalOn == v) return;
    rigLocalOn = v;
    rigDaemonError = RigDaemonError.none;
    _persist();
    _notify();
    if (v) {
      if (_rigLocalReady) await startRigDaemon();
      return;
    }
    await rigDaemon.stop();
    rigDaemonError = RigDaemonError.none;
    if (rigOn) await reconnectRig();
    _notify();
  }

  @override
  Future<bool> startRigDaemon({bool connect = true}) async {
    if (kIsWeb || _disposed) return false;
    if (rigDaemon.running) return true;
    if (!rigDaemon.supported) {
      rigDaemonError = RigDaemonError.unsupported;
      _notify();
      return false;
    }
    if (rigLocalModel <= 0) {
      rigDaemonError = RigDaemonError.noModel;
      _notify();
      return false;
    }
    rigDaemonBusy = true;
    rigDaemonError = RigDaemonError.none;
    _notify();
    final cfg = RigDaemonConfig(
      model: rigLocalModel,
      device: rigLocalDevice,
      baud: rigLocalBaud,
      port: rigListenPort,
      pttType: rigLocalPttType,
    );
    final ok = await rigDaemon.start(cfg, reuseExisting: rigReuseExisting);
    if (_disposed) return ok;
    rigDaemonBusy = false;
    rigDaemonError = ok ? RigDaemonError.none : rigDaemon.error;
    _log(
      ok ? LogLevel.info : LogLevel.warn,
      '电台控制',
      ok
          ? '已起本机 rigctld（型号 $rigLocalModel，端口 $rigListenPort）'
          : '起不来本机 rigctld：${rigDaemon.error.name}'
              '${rigDaemon.log.isEmpty ? '' : ' ${rigDaemon.log}'}',
    );
    _notify();
    if (ok && connect && rigOn) await _connectRig();
    return ok;
  }

  @override
  Future<void> stopRigDaemon() async {
    rigDaemonBusy = true;
    _notify();
    await rigDaemon.stop();
    rigDaemonBusy = false;
    rigDaemonError = RigDaemonError.none;
    _notify();
  }

  @override
  Future<void> setRigReuseExisting(bool v) async {
    if (rigReuseExisting == v) return;
    rigReuseExisting = v;
    _persist();
    _notify();
    if (v) {
      if (rigLocalOn && !rigDaemon.running) {
        await startRigDaemon(connect: rigOn);
      }
    } else if (rigDaemon.reused) {
      await stopRigDaemon();
      if (rigOn) await reconnectRig();
    }
  }

  @override
  Future<void> setRigOn(bool v) async {
    if (rigOn == v) return;
    rigOn = v;
    _syncTimer();
    _persist();
    if (v) {
      if (rigLocalOn && !rigDaemon.running) await startRigDaemon(connect: false);
      await _connectRig();
    } else {
      _dropRig('');
    }
    _notify();
  }

  @override
  Future<void> reconnectRig() async {
    _dropRig('');
    if (!rigOn) return;
    await _connectRig();
  }

  void _dropRig(String why) {
    rigLink.disconnect();
    rigConnected = false;
    rigBusy = false;
    rigPtt = false;
    rigFreqHz = null;
    rigMode = '';
    rigInfo = '';
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (why.isNotEmpty) rigError = why;
    _notify();
  }

  Future<void> _connectRig() async {
    if (kIsWeb || _disposed) return;
    final host = rigEffHost;
    final port = rigEffPort;
    if (host.isEmpty || port <= 0) {
      rigConnected = false;
      rigError = 'no-address';
      _notify();
      return;
    }
    rigBusy = true;
    rigError = '';
    _notify();
    final ok = await rigLink.connect(host, port);
    if (_disposed) return;
    rigBusy = false;
    rigConnected = ok;
    if (ok) {
      rigError = '';
      _log(LogLevel.info, '电台控制', '已连上 rigctld $host:$port');
      await _refreshRig();
    } else {
      rigError = rigLink.lastError;
      _log(LogLevel.warn, '电台控制', '连不上 rigctld：${rigLink.lastError}');
    }
    _notify();
  }

  Future<void> _refreshRig() async {
    if (!rigConnected || _disposed) return;
    final beforeF = rigFreqHz;
    final beforeM = rigMode;
    final beforeI = rigInfo;
    final st = await rigLink.status();
    if (_disposed || !rigConnected) return;
    if (st != null) {
      if (st.freqHz != null) rigFreqHz = st.freqHz;
      if (st.mode.isNotEmpty) rigMode = st.mode;
      if (st.info.isNotEmpty) rigInfo = st.info;
    }
    if (beforeF != rigFreqHz || beforeM != rigMode || beforeI != rigInfo) {
      _notify();
    }
  }

  @override
  Future<void> rigSetFreq(int hz) async {
    final ok = await rigLink.setFreq(hz);
    if (ok) rigFreqHz = hz;
    _notify();
  }

  @override
  Future<void> rigSetMode(String mode) async {
    final ok = await rigLink.setMode(mode);
    if (ok) rigMode = mode;
    _notify();
  }

  @override
  Future<void> rigSetPtt(bool on) async {
    final ok = await rigLink.setPtt(on);
    rigPtt = ok && on;
    _notify();
  }

  @override
  void setRigKeyTx(bool v) {
    if (rigKeyTx == v) return;
    rigKeyTx = v;
    _persist();
    _notify();
  }

  @override
  void setRigTxFreq(int hz) {
    final v = hz < 0 ? 0 : hz;
    if (rigTxFreqHz == v) return;
    rigTxFreqHz = v;
    _persist();
    _notify();
  }

  @override
  void setRigTxMode(String mode) {
    final v = mode.trim().toUpperCase();
    if (rigTxMode == v) return;
    rigTxMode = v;
    _persist();
    _notify();
  }

  @override
  Future<bool> beforeTx() => _rigKeyForTx();

  @override
  Future<void> afterTx() => _rigUnkey();

  @visibleForTesting
  Future<bool> debugRigKeyForTx() => _rigKeyForTx();

  @visibleForTesting
  Future<void> debugRigUnkey() => _rigUnkey();

  Future<bool> _rigKeyForTx() async {
    if (!rigKeyTx || !rigOn || !rigConnected) return true;
    _rigPreTxFreq = rigFreqHz;
    _rigPreTxMode = rigMode;
    var changed = false;
    if (rigTxFreqHz > 0 && rigFreqHz != rigTxFreqHz) {
      if (await rigLink.setFreq(rigTxFreqHz)) {
        rigFreqHz = rigTxFreqHz;
        changed = true;
      }
    }
    var txMode = rigTxMode.trim().toUpperCase();
    if (txMode.isEmpty && rigTxFreqHz > 0) txMode = 'FM';
    if (txMode.isNotEmpty && rigMode.toUpperCase() != txMode) {
      if (await rigLink.setMode(txMode)) {
        rigMode = txMode;
        changed = true;
      }
    }
    if (!changed) {
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
    }
    if (_disposed || !rigConnected) return false;
    final ok = await rigLink.setPtt(true);
    rigPtt = ok;
    if (!ok) {
      rigError = rigLink.lastError;
      _log(
        LogLevel.warn,
        '电台控制',
        'PTT 没按下去（${rigLink.lastError}），这条没有发',
      );
      await _rigRestoreRx();
    }
    _notify();
    return ok;
  }

  Future<void> _rigRestoreRx() async {
    final f = _rigPreTxFreq;
    final m = _rigPreTxMode;
    _rigPreTxFreq = null;
    _rigPreTxMode = '';
    if (!rigConnected) return;
    if (f != null && rigFreqHz != f) {
      if (await rigLink.setFreq(f)) rigFreqHz = f;
    }
    if (m.isNotEmpty && rigMode.toUpperCase() != m.toUpperCase()) {
      if (await rigLink.setMode(m)) rigMode = m;
    }
    _notify();
  }

  Future<void> _rigUnkey() async {
    if (!rigPtt) return;
    if (!rigConnected) {
      rigPtt = false;
      _rigPreTxFreq = null;
      _rigPreTxMode = '';
      return;
    }
    final ok = await rigLink.setPtt(false);
    rigPtt = false;
    if (!ok) {
      _log(LogLevel.warn, '电台控制', '放开 PTT 失败（${rigLink.lastError}）');
    }
    await _rigRestoreRx();
    _notify();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    rigLink.disconnect();
    unawaited(rigDaemon.stop());
    super.dispose();
  }
}
