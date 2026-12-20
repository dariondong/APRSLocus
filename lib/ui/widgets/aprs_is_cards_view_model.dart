import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/device/device_sources.dart';
import '../../domain/radio/input_history.dart';
import '../../domain/repositories/aprs_is_repository.dart';
import '../../domain/result.dart';
import '../view_models/command.dart';
import '../view_models/view_model.dart';

class AprsIsCardsState {
  final bool aprsIsOn;
  final String connInfo;
  final bool up;
  final String server;
  final int port;
  final String? wsUrl;
  final String passcode;
  final bool advChannels;
  final bool posTxAprsIs;
  final String dataSourceMsg;
  final bool connected;
  final List<String> serverHistory;
  final bool reconnecting;

  const AprsIsCardsState({
    this.aprsIsOn = false,
    this.connInfo = '',
    this.up = false,
    this.server = '',
    this.port = 0,
    this.wsUrl,
    this.passcode = '-1',
    this.advChannels = false,
    this.posTxAprsIs = false,
    this.dataSourceMsg = '',
    this.connected = false,
    this.serverHistory = const <String>[],
    this.reconnecting = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AprsIsCardsState &&
          other.aprsIsOn == aprsIsOn &&
          other.connInfo == connInfo &&
          other.up == up &&
          other.server == server &&
          other.port == port &&
          other.wsUrl == wsUrl &&
          other.passcode == passcode &&
          other.advChannels == advChannels &&
          other.posTxAprsIs == posTxAprsIs &&
          other.dataSourceMsg == dataSourceMsg &&
          other.connected == connected &&
          listEquals(other.serverHistory, serverHistory) &&
          other.reconnecting == reconnecting;

  @override
  int get hashCode => Object.hash(
        aprsIsOn,
        connInfo,
        up,
        server,
        port,
        wsUrl,
        passcode,
        advChannels,
        posTxAprsIs,
        dataSourceMsg,
        connected,
        Object.hashAll(serverHistory),
        reconnecting,
      );
}

class AprsIsCardsViewModel extends ViewModel<AprsIsCardsState> {
  AprsIsCardsViewModel({required AprsIsRepository repo}) : this._(repo);

  AprsIsCardsViewModel._(this._repo) : super(const AprsIsCardsState()) {
    reconnectCommand = Command0<bool>(_reconnect);
    _repo.addListener(_sync);
    reconnectCommand.addListener(_sync);
    _sync();
  }

  final AprsIsRepository _repo;
  late final Command0<bool> reconnectCommand;
  Timer? _saveTimer;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final aprs = _repo.aprs;
    final next = AprsIsCardsState(
      aprsIsOn: _repo.aprsIsOn,
      connInfo: _repo.connInfo,
      up: _repo.isUp(DeviceSources.aprsIs),
      server: aprs.server,
      port: aprs.port,
      wsUrl: aprs.wsUrl,
      passcode: aprs.passcode,
      advChannels: _repo.advChannels,
      posTxAprsIs: _repo.posTxHas(DeviceSources.aprsIs),
      dataSourceMsg: _repo.dataSourceMsg,
      connected: _repo.connected,
      serverHistory: List<String>.unmodifiable(_repo.serverHistory),
      reconnecting: reconnectCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  void toggleEnabled(bool v) {
    _repo.toggleSource(DeviceSources.aprsIs, v);
    _sync();
  }

  void updateServer(String raw) {
    _repo.aprs.server = raw.trim();
    _sync();
    _scheduleSave();
  }

  void updatePort(String raw) {
    final n = int.tryParse(raw);
    if (n != null) {
      _repo.aprs.port = n;
    }
    _sync();
    _scheduleSave();
  }

  void updatePasscode(String raw) {
    final trimmed = raw.trim();
    _repo.aprs.passcode = trimmed.isEmpty ? '-1' : trimmed;
    _sync();
    _scheduleSave();
  }

  void updateWsUrl(String raw) {
    final trimmed = raw.trim();
    _repo.aprs.wsUrl = trimmed.isEmpty ? null : trimmed;
    _sync();
    _scheduleSave();
  }

  void togglePosTx() {
    _repo.togglePosTx(DeviceSources.aprsIs);
    _sync();
  }

  void setTxMsgSource() {
    _repo.setTxMsgSource(DeviceSources.aprsIs);
    _sync();
  }

  void rememberServer(String value) {
    _repo.rememberInput(InputHistory.server, value);
    _sync();
  }

  void forgetServer(String value) {
    _repo.forgetInput(InputHistory.server, value);
    _sync();
  }

  void clearServerHistory() {
    _repo.clearInputHistory(InputHistory.server);
    _sync();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      if (_disposed) return;
      _repo.persist();
    });
  }

  Future<Result<bool>> _reconnect() async {
    await _repo.reconnect();
    if (_disposed) return const Ok<bool>(false);
    _sync();
    return Ok<bool>(_repo.connected);
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    _repo.removeListener(_sync);
    reconnectCommand.removeListener(_sync);
    reconnectCommand.dispose();
    super.dispose();
  }
}
