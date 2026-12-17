import '../../../domain/radio/rig/rig_daemon_base.dart';
import '../../../domain/repositories/rig_repository.dart';
import '../../view_models/view_model.dart';

class RigLinkState {
  final bool rigOn;
  final String rigHost;
  final int rigPort;
  final bool rigConnected;
  final bool rigBusy;
  final String rigError;
  final String rigInfo;
  final int? rigFreqHz;
  final String rigMode;
  final int rigTxFreqHz;
  final String rigTxMode;
  final bool rigKeyTx;
  final bool rigLocalOn;
  final String rigLocalDevice;
  final int rigLocalModel;
  final int rigLocalBaud;
  final int rigLocalPort;
  final String rigLocalPttType;
  final bool rigReuseExisting;
  final bool rigDaemonBusy;
  final RigDaemonError rigDaemonError;
  final String rigAddr;
  final bool daemonSupported;
  final bool daemonRunning;
  final bool daemonReused;
  final String daemonExe;
  final String daemonLog;

  const RigLinkState({
    this.rigOn = false,
    this.rigHost = '',
    this.rigPort = 0,
    this.rigConnected = false,
    this.rigBusy = false,
    this.rigError = '',
    this.rigInfo = '',
    this.rigFreqHz,
    this.rigMode = '',
    this.rigTxFreqHz = 0,
    this.rigTxMode = '',
    this.rigKeyTx = true,
    this.rigLocalOn = false,
    this.rigLocalDevice = '',
    this.rigLocalModel = 0,
    this.rigLocalBaud = 0,
    this.rigLocalPort = 0,
    this.rigLocalPttType = 'RIG',
    this.rigReuseExisting = true,
    this.rigDaemonBusy = false,
    this.rigDaemonError = RigDaemonError.none,
    this.rigAddr = '',
    this.daemonSupported = false,
    this.daemonRunning = false,
    this.daemonReused = false,
    this.daemonExe = '',
    this.daemonLog = '',
  });

  String get rigFreqText {
    final hz = rigFreqHz;
    if (hz == null) return '—';
    return '${(hz / 1000000).toStringAsFixed(3)} MHz';
  }

  int get daemonLogLineCount =>
      daemonLog.split('\n').where((e) => e.trim().isNotEmpty).length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RigLinkState &&
          other.rigOn == rigOn &&
          other.rigHost == rigHost &&
          other.rigPort == rigPort &&
          other.rigConnected == rigConnected &&
          other.rigBusy == rigBusy &&
          other.rigError == rigError &&
          other.rigInfo == rigInfo &&
          other.rigFreqHz == rigFreqHz &&
          other.rigMode == rigMode &&
          other.rigTxFreqHz == rigTxFreqHz &&
          other.rigTxMode == rigTxMode &&
          other.rigKeyTx == rigKeyTx &&
          other.rigLocalOn == rigLocalOn &&
          other.rigLocalDevice == rigLocalDevice &&
          other.rigLocalModel == rigLocalModel &&
          other.rigLocalBaud == rigLocalBaud &&
          other.rigLocalPort == rigLocalPort &&
          other.rigLocalPttType == rigLocalPttType &&
          other.rigReuseExisting == rigReuseExisting &&
          other.rigDaemonBusy == rigDaemonBusy &&
          other.rigDaemonError == rigDaemonError &&
          other.rigAddr == rigAddr &&
          other.daemonSupported == daemonSupported &&
          other.daemonRunning == daemonRunning &&
          other.daemonReused == daemonReused &&
          other.daemonExe == daemonExe &&
          other.daemonLog == daemonLog;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        rigOn,
        rigHost,
        rigPort,
        rigConnected,
        rigBusy,
        rigError,
        rigInfo,
        rigFreqHz,
        rigMode,
        rigTxFreqHz,
        rigTxMode,
        rigKeyTx,
        rigLocalOn,
        rigLocalDevice,
        rigLocalModel,
        rigLocalBaud,
        rigLocalPort,
        rigLocalPttType,
        rigReuseExisting,
        rigDaemonBusy,
        rigDaemonError,
        rigAddr,
        daemonSupported,
        daemonRunning,
        daemonReused,
        daemonExe,
        daemonLog,
      ]);
}

class RigLinkViewModel extends ViewModel<RigLinkState> {
  RigLinkViewModel({required RigRepository rig}) : this._(rig);

  RigLinkViewModel._(this._rig) : super(const RigLinkState()) {
    _rig.addListener(_sync);
    _sync();
  }

  final RigRepository _rig;
  bool _disposed = false;
  bool _restarting = false;

  void _sync() {
    if (_disposed) return;
    final daemon = _rig.rigDaemon;
    final next = RigLinkState(
      rigOn: _rig.rigOn,
      rigHost: _rig.rigHost,
      rigPort: _rig.rigPort,
      rigConnected: _rig.rigConnected,
      rigBusy: _rig.rigBusy,
      rigError: _rig.rigError,
      rigInfo: _rig.rigInfo,
      rigFreqHz: _rig.rigFreqHz,
      rigMode: _rig.rigMode,
      rigTxFreqHz: _rig.rigTxFreqHz,
      rigTxMode: _rig.rigTxMode,
      rigKeyTx: _rig.rigKeyTx,
      rigLocalOn: _rig.rigLocalOn,
      rigLocalDevice: _rig.rigLocalDevice,
      rigLocalModel: _rig.rigLocalModel,
      rigLocalBaud: _rig.rigLocalBaud,
      rigLocalPort: _rig.rigLocalPort,
      rigLocalPttType: _rig.rigLocalPttType,
      rigReuseExisting: _rig.rigReuseExisting,
      rigDaemonBusy: _rig.rigDaemonBusy,
      rigDaemonError: _rig.rigDaemonError,
      rigAddr: _rig.rigAddr,
      daemonSupported: daemon.supported,
      daemonRunning: daemon.running,
      daemonReused: daemon.reused,
      daemonExe: daemon.exe,
      daemonLog: daemon.log,
    );
    if (next == state) return;
    state = next;
  }

  void setRigHost(String v) => _rig.setRigHost(v);

  void setRigPort(int v) => _rig.setRigPort(v);

  void setRigLocalModel(int v) => _rig.setRigLocalModel(v);

  void setRigLocalDevice(String v) => _rig.setRigLocalDevice(v);

  void setRigLocalBaud(int v) => _rig.setRigLocalBaud(v);

  void setRigLocalPttType(String v) => _rig.setRigLocalPttType(v);

  void setRigLocalPort(int v) => _rig.setRigLocalPort(v);

  void setRigKeyTx(bool v) => _rig.setRigKeyTx(v);

  void setRigTxFreq(int hz) => _rig.setRigTxFreq(hz);

  void setRigTxMode(String mode) => _rig.setRigTxMode(mode);

  Future<void> setRigLocalOn(bool v) => _rig.setRigLocalOn(v);

  Future<void> setRigReuseExisting(bool v) => _rig.setRigReuseExisting(v);

  Future<void> setRigOn(bool v) => _rig.setRigOn(v);

  Future<void> reconnectRig() => _rig.reconnectRig();

  Future<bool> startRigDaemon({bool connect = true}) =>
      _rig.startRigDaemon(connect: connect);

  Future<void> stopRigDaemon() => _rig.stopRigDaemon();

  Future<void> rigSetFreq(int hz) => _rig.rigSetFreq(hz);

  Future<void> rigSetMode(String mode) => _rig.rigSetMode(mode);

  Future<void> rigSetPtt(bool on) => _rig.rigSetPtt(on);

  Future<void> locateDaemon() async {
    await _rig.rigDaemon.locate();
    if (_disposed) return;
    _sync();
  }

  Future<List<RigModel>> listModels() => _rig.rigDaemon.listModels();

  Future<List<String>> listPorts() => _rig.rigDaemon.listPorts();

  Future<void> restartRigDaemon() async {
    if (_restarting || _disposed) return;
    _restarting = true;
    try {
      await _rig.stopRigDaemon();
      if (_disposed) return;
      await _rig.startRigDaemon();
    } finally {
      _restarting = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _rig.removeListener(_sync);
    super.dispose();
  }
}
