import 'dart:async';

import '../../domain/device/device_sources.dart';
import '../../domain/repositories/acn_repository.dart';
import '../../domain/result.dart';
import '../../model/acn.dart';
import '../view_models/command.dart';
import '../view_models/view_model.dart';

class AcnCardsState {
  final bool acnOn;
  final bool acnConnected;
  final String? acnLogin;
  final String acnServer;
  final int acnPort;
  final int acnHttpPort;
  final String acnPasscode;
  final String acnAccount;
  final String acnPassword;
  final bool advChannels;
  final bool posTxAcn;
  final String dataSourceMsg;
  final AcnInfo? acnInfo;
  final AcnSyncResult? acnLast;
  final bool acnSyncing;
  final bool reconnecting;

  const AcnCardsState({
    this.acnOn = false,
    this.acnConnected = false,
    this.acnLogin,
    this.acnServer = '',
    this.acnPort = 0,
    this.acnHttpPort = 0,
    this.acnPasscode = '',
    this.acnAccount = '',
    this.acnPassword = '',
    this.advChannels = false,
    this.posTxAcn = false,
    this.dataSourceMsg = '',
    this.acnInfo,
    this.acnLast,
    this.acnSyncing = false,
    this.reconnecting = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcnCardsState &&
          other.acnOn == acnOn &&
          other.acnConnected == acnConnected &&
          other.acnLogin == acnLogin &&
          other.acnServer == acnServer &&
          other.acnPort == acnPort &&
          other.acnHttpPort == acnHttpPort &&
          other.acnPasscode == acnPasscode &&
          other.acnAccount == acnAccount &&
          other.acnPassword == acnPassword &&
          other.advChannels == advChannels &&
          other.posTxAcn == posTxAcn &&
          other.dataSourceMsg == dataSourceMsg &&
          other.acnInfo == acnInfo &&
          other.acnLast == acnLast &&
          other.acnSyncing == acnSyncing &&
          other.reconnecting == reconnecting;

  @override
  int get hashCode => Object.hash(
        acnOn,
        acnConnected,
        acnLogin,
        acnServer,
        acnPort,
        acnHttpPort,
        acnPasscode,
        acnAccount,
        acnPassword,
        advChannels,
        posTxAcn,
        dataSourceMsg,
        acnInfo,
        acnLast,
        acnSyncing,
        reconnecting,
      );
}

class AcnCardsViewModel extends ViewModel<AcnCardsState> {
  AcnCardsViewModel({required AcnRepository repo}) : this._(repo);

  AcnCardsViewModel._(this._repo) : super(const AcnCardsState()) {
    reconnectCommand = Command0<void>(_reconnect);
    syncStationsCommand = Command0<AcnSyncResult>(_syncStations);
    _repo.addListener(_sync);
    reconnectCommand.addListener(_sync);
    syncStationsCommand.addListener(_sync);
    _sync();
  }

  final AcnRepository _repo;
  late final Command0<void> reconnectCommand;
  late final Command0<AcnSyncResult> syncStationsCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = AcnCardsState(
      acnOn: _repo.acnOn,
      acnConnected: _repo.acnConnected,
      acnLogin: _repo.acnLogin,
      acnServer: _repo.acnServer,
      acnPort: _repo.acnPort,
      acnHttpPort: _repo.acnHttpPort,
      acnPasscode: _repo.acnPasscode,
      acnAccount: _repo.acnAccount,
      acnPassword: _repo.acnPassword,
      advChannels: _repo.advChannels,
      posTxAcn: _repo.posTxHas(DeviceSources.acn),
      dataSourceMsg: _repo.dataSourceMsg,
      acnInfo: _repo.acnInfo,
      acnLast: _repo.acnLast,
      acnSyncing: _repo.acnSyncing || syncStationsCommand.running,
      reconnecting: reconnectCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  void setAcnOn(bool v) {
    _repo.setAcnOn(v);
    _sync();
  }

  void updateServer(String raw, {required String origServer}) {
    _repo.dropSyncSessionIfMoved(origServer);
    _repo.acnServer = raw.trim();
    _sync();
  }

  void updatePort(String raw) {
    final n = int.tryParse(raw.trim());
    if (n != null && n > 0 && n <= 65535) {
      _repo.acnPort = n;
    }
    _sync();
  }

  void updateHttpPort(String raw, {required int origHttpPort}) {
    final n = int.tryParse(raw.trim());
    if (n == null || n <= 0 || n > 65535) return;
    _repo.acnHttpPort = n;
    _repo.dropSyncSessionIfMoved(_repo.acnServer, origHttpPort);
    _repo.persist();
    _repo.notifyChanged();
    _sync();
  }

  void updatePasscode(String raw) {
    _repo.acnPasscode = raw.trim();
    _sync();
  }

  void updateAccount(String raw) {
    _repo.acnAccount = raw.trim();
    _sync();
  }

  void updatePassword(String raw) {
    _repo.acnPassword = raw;
    _sync();
  }

  void commitDirty() {
    _repo.persist();
    _repo.notifyChanged();
    _sync();
  }

  void togglePosTx() {
    _repo.togglePosTx(DeviceSources.acn);
    _sync();
  }

  void setTxMsgSource() {
    _repo.setTxMsgSource(DeviceSources.acn);
    _sync();
  }

  Future<void> fetchAcnInfo() async {
    await _repo.fetchAcnInfo();
    if (_disposed) return;
    _sync();
  }

  Future<Result<void>> _reconnect() async {
    await _repo.reconnectAcn();
    if (_disposed) return const Ok<void>(null);
    _sync();
    unawaited(fetchAcnInfo());
    return const Ok<void>(null);
  }

  Future<Result<AcnSyncResult>> _syncStations() async {
    final result = await _repo.syncAcnStations();
    if (_disposed) return Ok<AcnSyncResult>(result);
    _sync();
    return Ok<AcnSyncResult>(result);
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    reconnectCommand.removeListener(_sync);
    syncStationsCommand.removeListener(_sync);
    reconnectCommand.dispose();
    syncStationsCommand.dispose();
    super.dispose();
  }
}
