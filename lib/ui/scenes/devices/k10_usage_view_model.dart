import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/device/k10_work_mode.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/result.dart';
import '../../../model/aprs_message.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum K10GuideReadError {
  busy,
  disconnected,
  protected,
  unsupported,
  commError,
  connectFailed,
}

class K10GuideState {
  final bool connected;
  final bool receivingAprs;
  final bool usingUsb;
  final bool hasSnapshot;
  final String? k10RadioCall;
  final String k10Mode;
  final String myFullCall;
  final List<String> blockers;
  final bool ready;
  final bool aprsSettingsBusy;
  final bool reading;
  final K10GuideReadError? readError;

  const K10GuideState({
    this.connected = false,
    this.receivingAprs = false,
    this.usingUsb = false,
    this.hasSnapshot = false,
    this.k10RadioCall,
    this.k10Mode = 'radio',
    this.myFullCall = '',
    this.blockers = const <String>[],
    this.ready = false,
    this.aprsSettingsBusy = false,
    this.reading = false,
    this.readError,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10GuideState &&
          other.connected == connected &&
          other.receivingAprs == receivingAprs &&
          other.usingUsb == usingUsb &&
          other.hasSnapshot == hasSnapshot &&
          other.k10RadioCall == k10RadioCall &&
          other.k10Mode == k10Mode &&
          other.myFullCall == myFullCall &&
          listEquals(other.blockers, blockers) &&
          other.ready == ready &&
          other.aprsSettingsBusy == aprsSettingsBusy &&
          other.reading == reading &&
          other.readError == readError;

  @override
  int get hashCode => Object.hash(
        connected,
        receivingAprs,
        usingUsb,
        hasSnapshot,
        k10RadioCall,
        k10Mode,
        myFullCall,
        Object.hashAll(blockers),
        ready,
        aprsSettingsBusy,
        reading,
        readError,
      );
}

class K10GuideViewModel extends ViewModel<K10GuideState> {
  K10GuideViewModel({required K10UsageRepository repo}) : this._(repo);

  K10GuideViewModel._(this._repo) : super(const K10GuideState()) {
    readRadioCommand = Command0<void>(_readRadio);
    _repo.addListener(_sync);
    readRadioCommand.addListener(_sync);
    _sync();
  }

  final K10UsageRepository _repo;
  late final Command0<void> readRadioCommand;
  K10GuideReadError? _readError;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final next = K10GuideState(
      connected: link.connected,
      receivingAprs: link.receivingAprs,
      usingUsb: link.usingUsb,
      hasSnapshot: link.aprsSettings.lastSnapshot != null,
      k10RadioCall: _repo.k10RadioCall,
      k10Mode: _repo.k10Mode,
      myFullCall: _repo.myFullCall,
      blockers: List<String>.unmodifiable(
        _repo.k10PresetBlockers(K10WorkMode.bluetoothTnc),
      ),
      ready: _repo.dataSourceMsg == DeviceSources.k10 && _repo.msgLinkUp,
      aprsSettingsBusy: link.aprsSettings.busy,
      reading: readRadioCommand.running,
      readError: _readError,
    );
    if (next == state) return;
    state = next;
  }

  Future<Result<void>> _readRadio() async {
    _readError = null;
    _sync();
    try {
      await _repo.k10.aprsSettings.read();
      if (_disposed) return const Ok<void>(null);
      _sync();
      return const Ok<void>(null);
    } on Enum catch (failure) {
      if (_disposed) return const Ok<void>(null);
      _readError = switch (failure.name) {
        'busy' => K10GuideReadError.busy,
        'disconnected' => K10GuideReadError.disconnected,
        'protected' => K10GuideReadError.protected,
        'unsupported' => K10GuideReadError.unsupported,
        _ when _repo.k10.usingUsb => K10GuideReadError.connectFailed,
        _ => K10GuideReadError.commError,
      };
      _sync();
      return Ok<void>(null);
    }
  }

  bool useK10ForMessages() {
    final ok = _repo.useK10ForMessages();
    _sync();
    return ok;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    readRadioCommand.removeListener(_sync);
    readRadioCommand.dispose();
    super.dispose();
  }
}

class K10TopologyState {
  final bool connected;
  final bool connecting;
  final bool receivingAprs;
  final bool usingUsb;
  final bool active;
  final bool gate;
  final bool igateActive;
  final bool igateTwoWay;
  final bool transmitting;
  final int pendingTxCount;
  final int txAcceptedCount;
  final int rxFrames;
  final int rxNativeFrames;
  final DateTime? lastRxAt;
  final AprsMsg? lastK10Message;
  final bool? lastK10MessageAcked;
  final K10MessageTx? lastK10MessageTx;

  const K10TopologyState({
    this.connected = false,
    this.connecting = false,
    this.receivingAprs = false,
    this.usingUsb = false,
    this.active = false,
    this.gate = false,
    this.igateActive = false,
    this.igateTwoWay = false,
    this.transmitting = false,
    this.pendingTxCount = 0,
    this.txAcceptedCount = 0,
    this.rxFrames = 0,
    this.rxNativeFrames = 0,
    this.lastRxAt,
    this.lastK10Message,
    this.lastK10MessageAcked,
    this.lastK10MessageTx,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10TopologyState &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.receivingAprs == receivingAprs &&
          other.usingUsb == usingUsb &&
          other.active == active &&
          other.gate == gate &&
          other.igateActive == igateActive &&
          other.igateTwoWay == igateTwoWay &&
          other.transmitting == transmitting &&
          other.pendingTxCount == pendingTxCount &&
          other.txAcceptedCount == txAcceptedCount &&
          other.rxFrames == rxFrames &&
          other.rxNativeFrames == rxNativeFrames &&
          other.lastRxAt == lastRxAt &&
          other.lastK10Message == lastK10Message &&
          other.lastK10MessageAcked == lastK10MessageAcked &&
          other.lastK10MessageTx == lastK10MessageTx;

  @override
  int get hashCode => Object.hash(
        connected,
        connecting,
        receivingAprs,
        usingUsb,
        active,
        gate,
        igateActive,
        igateTwoWay,
        transmitting,
        pendingTxCount,
        txAcceptedCount,
        rxFrames,
        rxNativeFrames,
        lastRxAt,
        lastK10Message,
        lastK10MessageAcked,
        lastK10MessageTx,
      );
}

class K10TopologyViewModel extends ViewModel<K10TopologyState> {
  K10TopologyViewModel({required K10UsageRepository repo}) : this._(repo);

  K10TopologyViewModel._(this._repo) : super(const K10TopologyState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final K10UsageRepository _repo;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final cps = link.aprsSettings;
    final message = _repo.messages.where((m) => m.k10Tx != null).firstOrNull;
    final next = K10TopologyState(
      connected: link.connected,
      connecting: link.connecting,
      receivingAprs: link.receivingAprs,
      usingUsb: link.usingUsb,
      active: _repo.dataSourceMsg == DeviceSources.k10 && _repo.msgLinkUp,
      gate: _repo.igateEnabled && _repo.rfRelaySource == DeviceSources.k10,
      igateActive: _repo.igateActive,
      igateTwoWay: _repo.igateTwoWay,
      transmitting: cps.transmitting,
      pendingTxCount: cps.pendingTxCount,
      txAcceptedCount: cps.txAcceptedCount,
      rxFrames: link.rxFrames,
      rxNativeFrames: link.rxNativeFrames,
      lastRxAt: link.lastRxAt,
      lastK10Message: message,
      lastK10MessageAcked: message?.acked,
      lastK10MessageTx: message?.k10Tx,
    );
    if (next == state) return;
    state = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
