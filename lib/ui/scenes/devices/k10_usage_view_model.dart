import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/device/k10_work_mode.dart';
import '../../../domain/device/k10_setup.dart';
import '../../../domain/repositories/igate_repository.dart';
import '../../../domain/repositories/k10_setup_repository.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/repositories/rf_relay_repository.dart';
import '../../../model/aprs_message.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../view_models/view_model.dart';
import 'k10_device_view_model.dart';

class K10GuideViewModel extends ChangeNotifier {
  K10GuideViewModel({required this.repo}) {
    applied = repo.k10TopologyModeActive;
    device = K10DeviceViewModel(repo: repo);
    device.addListener(_update);
    repo.addListener(_update);
    repo.k10.addListener(_update);
  }

  final K10SetupRepository repo;
  late final K10DeviceViewModel device;
  bool _disposed = false;
  bool working = false;
  bool applied = false;
  K10SetupStep? step;
  Object? error;
  K10SetupPlan? _approvedPlan;

  bool get busy => working || repo.k10SetupBusy;
  bool get hasSnapshot {
    final cps = repo.k10.aprsSettings;
    final snapshot = cps.lastSnapshot;
    return snapshot != null && cps.isCurrent(snapshot);
  }

  void _update() {
    if (!_disposed) notifyListeners();
  }

  void clearResult() {
    _approvedPlan = null;
    applied = false;
    error = null;
    _update();
  }

  Future<T?> _run<T>(Future<T> Function() operation) async {
    if (_disposed || busy) return null;
    working = true;
    error = null;
    _update();
    try {
      return await operation();
    } on Exception catch (failure) {
      error = failure;
      return null;
    } finally {
      working = false;
      step = null;
      _update();
    }
  }

  Future<void> readRadio() => _run(repo.readK10SetupRadio);

  Future<K10SetupPlan?> prepare(
    K10WorkMode mode,
    K10SetupRequest Function() request,
  ) {
    clearResult();
    return _run<K10SetupPlan?>(() async {
      if (K10SetupRequest(mode).readsRadio) await repo.readK10SetupRadio();
      return _disposed ? null : repo.planK10Setup(request());
    });
  }

  Future<void> connectInternet() => _run(repo.connectK10SetupNetwork);

  Future<void> locate() => _run(() async {
    if (!await repo.locateForK10Setup()) {
      throw const K10SetupError(K10SetupProblem.position);
    }
  });

  Future<bool> sendBeacon() async =>
      await _run(() async {
        await repo.sendK10SetupBeacon();
        return true;
      }) ??
      false;

  Future<void> apply(K10SetupPlan plan) async {
    _approvedPlan = plan;
    await _continue(plan);
  }

  Future<void> _continue(K10SetupPlan plan) => _run(() async {
    bool active() => !_disposed && identical(_approvedPlan, plan);
    if (!active()) return;
    var approving = true;
    final approved = repo.approveK10Setup(plan, () {
      if (!approving && active()) unawaited(_continue(plan));
    });
    approving = false;
    if (!approved || !active()) return;
    await repo.applyK10Setup(
      plan,
      active: active,
      progress: (value) {
        step = value;
        _update();
      },
    );
    if (active()) applied = true;
    _approvedPlan = null;
  });

  @override
  void dispose() {
    _disposed = true;
    repo.k10.removeListener(_update);
    repo.removeListener(_update);
    device.removeListener(_update);
    device.dispose();
    super.dispose();
  }
}

class K10TopologyState {
  final K10WorkMode mode;
  final bool modeActive;
  final K10BeaconSource? beaconSource;
  final bool autoBeacon;
  final bool networkReady;
  final bool connected;
  final bool connecting;
  final bool receivingAprs;
  final bool usingUsb;
  final bool active;
  final bool gate;
  final bool igateActive;
  final bool igateTwoWay;
  final bool digipeating;
  final bool autoAck;
  final bool beaconReady;
  final bool positionReady;
  final int igateUploaded;
  final int igateDownloaded;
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
    this.mode = K10WorkMode.custom,
    this.modeActive = false,
    this.beaconSource,
    this.autoBeacon = false,
    this.networkReady = false,
    this.connected = false,
    this.connecting = false,
    this.receivingAprs = false,
    this.usingUsb = false,
    this.active = false,
    this.gate = false,
    this.igateActive = false,
    this.igateTwoWay = false,
    this.digipeating = false,
    this.autoAck = false,
    this.beaconReady = false,
    this.positionReady = false,
    this.igateUploaded = 0,
    this.igateDownloaded = 0,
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
          other.mode == mode &&
          other.modeActive == modeActive &&
          other.beaconSource == beaconSource &&
          other.autoBeacon == autoBeacon &&
          other.networkReady == networkReady &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.receivingAprs == receivingAprs &&
          other.usingUsb == usingUsb &&
          other.active == active &&
          other.gate == gate &&
          other.igateActive == igateActive &&
          other.igateTwoWay == igateTwoWay &&
          other.digipeating == digipeating &&
          other.autoAck == autoAck &&
          other.beaconReady == beaconReady &&
          other.positionReady == positionReady &&
          other.igateUploaded == igateUploaded &&
          other.igateDownloaded == igateDownloaded &&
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
  int get hashCode => Object.hashAll([
    mode,
    modeActive,
    beaconSource,
    autoBeacon,
    networkReady,
    connected,
    connecting,
    receivingAprs,
    usingUsb,
    active,
    gate,
    igateActive,
    igateTwoWay,
    digipeating,
    autoAck,
    beaconReady,
    positionReady,
    igateUploaded,
    igateDownloaded,
    transmitting,
    pendingTxCount,
    txAcceptedCount,
    rxFrames,
    rxNativeFrames,
    lastRxAt,
    lastK10Message,
    lastK10MessageAcked,
    lastK10MessageTx,
  ]);
}

class K10TopologyViewModel extends ViewModel<K10TopologyState> {
  K10TopologyViewModel({required K10UsageRepository repo}) : this._(repo);

  K10TopologyViewModel._(this._repo) : super(const K10TopologyState()) {
    _repo.addListener(_sync);
    _repo.k10.addListener(_sync);
    _sync();
  }

  final K10UsageRepository _repo;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final cps = link.aprsSettings;
    final message = _repo.messages.where((m) => m.k10Tx != null).firstOrNull;
    final setup = _repo is K10SetupRepository
        ? _repo as K10SetupRepository
        : null;
    final relay = _repo is RfRelayRepository ? _repo as RfRelayRepository : null;
    final gate = _repo is IgateRepository ? _repo as IgateRepository : null;
    final relaying = relay != null &&
        relay.rfRelaySource == DeviceSources.k10 &&
        relay.rfRelayReady;
    final next = K10TopologyState(
      mode: setup?.k10TopologyMode ?? K10WorkMode.custom,
      modeActive: setup?.k10TopologyModeActive ?? false,
      beaconSource: setup?.k10TopologyBeaconSource,
      autoBeacon: link.autoBeaconEnabled,
      networkReady: setup?.k10SetupNetworkReady ?? false,
      connected: link.connected,
      connecting: link.connecting,
      receivingAprs: link.receivingAprs,
      usingUsb: link.usingUsb,
      active: _repo.dataSourceMsg == DeviceSources.k10 && _repo.msgLinkUp,
      gate: _repo.igateEnabled && _repo.rfRelaySource == DeviceSources.k10,
      igateActive: _repo.igateActive,
      igateTwoWay: _repo.igateTwoWay,
      digipeating: relaying && relay.rfDigipeater,
      autoAck: relaying && relay.rfAutoAck &&
          cps.lastSnapshot?.config.value(K10AprsField.autoReply) == '0',
      beaconReady: setup?.k10SetupBeaconReady ?? false,
      positionReady: setup?.k10SetupPositionReady ?? false,
      igateUploaded: gate?.igateGated ?? 0,
      igateDownloaded: gate?.igateToRf ?? 0,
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
    _repo.k10.removeListener(_sync);
    super.dispose();
  }
}
