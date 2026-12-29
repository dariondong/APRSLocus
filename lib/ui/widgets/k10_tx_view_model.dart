import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/device/k10_rf_blocker.dart';
import '../../domain/device/k10_work_mode.dart';
import '../../domain/repositories/k10_tx_repository.dart';
import '../../model/device/k10_aprs_config.dart';
import '../view_models/view_model.dart';

enum K10TxErrorCode {
  disconnected,
  busy,
  timeout,
  transport,
  unsupported,
  protected,
  empty,
  emptyChannel,
  conflict,
  uncertain,
  txRejected,
  txUncertain,
  txCancelled,
  txInvalid,
}

enum K10AutoBeaconOutcome {
  stopped,
  armed,
  followNeedsApp,
  followUseIndependent,
  duplicateRf,
  nativeTimer,
  awaitingConsent,
  ignored,
}

enum K10TxTransmitOutcome {
  accepted,
  failure,
  awaitingConsent,
  ignored,
}

class K10TxTransmitResult {
  final K10TxTransmitOutcome outcome;
  final K10TxErrorCode? errorCode;

  const K10TxTransmitResult(this.outcome, {this.errorCode});
}

enum K10TxFeedOutcome {
  synced,
  noFix,
  failure,
  ignored,
}

class K10TxFeedResult {
  final K10TxFeedOutcome outcome;
  final K10TxErrorCode? errorCode;

  const K10TxFeedResult(this.outcome, {this.errorCode});
}

K10TxErrorCode? _mapK10Failure(Object? error) {
  if (error is! Enum) return null;
  return switch (error.name) {
    'disconnected' => K10TxErrorCode.disconnected,
    'busy' => K10TxErrorCode.busy,
    'timeout' => K10TxErrorCode.timeout,
    'transport' => K10TxErrorCode.transport,
    'unsupported' => K10TxErrorCode.unsupported,
    'protected' => K10TxErrorCode.protected,
    'empty' => K10TxErrorCode.empty,
    'emptyChannel' => K10TxErrorCode.emptyChannel,
    'conflict' => K10TxErrorCode.conflict,
    'uncertain' => K10TxErrorCode.uncertain,
    'txRejected' => K10TxErrorCode.txRejected,
    'txUncertain' => K10TxErrorCode.txUncertain,
    'txCancelled' => K10TxErrorCode.txCancelled,
    'txInvalid' => K10TxErrorCode.txInvalid,
    _ => null,
  };
}

class K10TxState {
  final bool connected;
  final bool hasSnapshot;
  final bool supportsTx;
  final bool isSnapshotCurrent;
  final bool isSnapshotLatest;
  final bool busy;
  final bool feeding;
  final bool cpsBusy;
  final bool txUncertain;
  final bool autoBeaconEnabled;
  final K10TxErrorCode? autoBeaconFailure;
  final String? nativeInterval;
  final K10TxErrorCode? loadError;
  final bool loadErrorUnexpected;
  final bool k10ScheduledByApp;
  final bool k10AutoFollow;
  final int k10AutoIntervalSec;
  final bool usingRf;
  final bool rfBeaconEnabled;
  final bool myPositionReportable;
  final double? myLat;
  final double? myLng;
  final double? myAlt;

  const K10TxState({
    this.connected = false,
    this.hasSnapshot = false,
    this.supportsTx = false,
    this.isSnapshotCurrent = false,
    this.isSnapshotLatest = false,
    this.busy = false,
    this.feeding = false,
    this.cpsBusy = false,
    this.txUncertain = false,
    this.autoBeaconEnabled = false,
    this.autoBeaconFailure,
    this.nativeInterval,
    this.loadError,
    this.loadErrorUnexpected = false,
    this.k10ScheduledByApp = false,
    this.k10AutoFollow = false,
    this.k10AutoIntervalSec = 300,
    this.usingRf = false,
    this.rfBeaconEnabled = false,
    this.myPositionReportable = false,
    this.myLat,
    this.myLng,
    this.myAlt,
  });

  bool get canTransmit =>
      connected &&
      hasSnapshot &&
      supportsTx &&
      !busy &&
      !cpsBusy &&
      !txUncertain &&
      isSnapshotLatest &&
      isSnapshotCurrent;

  K10TxErrorCode? get visibleFailure =>
      txUncertain ? K10TxErrorCode.txUncertain : autoBeaconFailure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10TxState &&
          other.connected == connected &&
          other.hasSnapshot == hasSnapshot &&
          other.supportsTx == supportsTx &&
          other.isSnapshotCurrent == isSnapshotCurrent &&
          other.isSnapshotLatest == isSnapshotLatest &&
          other.busy == busy &&
          other.feeding == feeding &&
          other.cpsBusy == cpsBusy &&
          other.txUncertain == txUncertain &&
          other.autoBeaconEnabled == autoBeaconEnabled &&
          other.autoBeaconFailure == autoBeaconFailure &&
          other.nativeInterval == nativeInterval &&
          other.loadError == loadError &&
          other.loadErrorUnexpected == loadErrorUnexpected &&
          other.k10ScheduledByApp == k10ScheduledByApp &&
          other.k10AutoFollow == k10AutoFollow &&
          other.k10AutoIntervalSec == k10AutoIntervalSec &&
          other.usingRf == usingRf &&
          other.rfBeaconEnabled == rfBeaconEnabled &&
          other.myPositionReportable == myPositionReportable &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myAlt == myAlt;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        connected,
        hasSnapshot,
        supportsTx,
        isSnapshotCurrent,
        isSnapshotLatest,
        busy,
        feeding,
        cpsBusy,
        txUncertain,
        autoBeaconEnabled,
        autoBeaconFailure,
        nativeInterval,
        loadError,
        loadErrorUnexpected,
        k10ScheduledByApp,
        k10AutoFollow,
        k10AutoIntervalSec,
        usingRf,
        rfBeaconEnabled,
        myPositionReportable,
        myLat,
        myLng,
        myAlt,
      ]);
}

class K10TxViewModel extends ViewModel<K10TxState> {
  K10TxViewModel({required K10TxRepository repo}) : this._(repo);

  K10TxViewModel._(this._repo) : super(const K10TxState()) {
    _repo.addListener(_sync);
    _sync();
    unawaited(read());
  }

  final K10TxRepository _repo;
  dynamic _snapshot;
  K10TxErrorCode? _loadError;
  bool _loadErrorUnexpected = false;
  bool _busy = false;
  bool _feeding = false;
  bool _disposed = false;
  Future<void>? _reading;

  K10AprsConfig? get snapshotConfig =>
      _snapshot == null ? null : _snapshot.config as K10AprsConfig;

  int get beaconAmbiguity => _repo.beaconAmbiguity;

  bool isActiveSnapshot(Object? token) => identical(_snapshot, token);

  Object? get snapshotToken => _snapshot;

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final cps = link.aprsSettings;
    final snapshot = _snapshot;
    final next = K10TxState(
      connected: link.connected,
      hasSnapshot: snapshot != null,
      supportsTx: snapshot == null ? false : snapshot.supportsTx as bool,
      isSnapshotCurrent: snapshot != null && cps.isCurrent(snapshot),
      isSnapshotLatest:
          snapshot != null && identical(snapshot, cps.lastSnapshot),
      busy: _busy,
      feeding: _feeding,
      cpsBusy: cps.busy,
      txUncertain: cps.txUncertain,
      autoBeaconEnabled: link.autoBeaconEnabled,
      autoBeaconFailure: _mapK10Failure(link.autoBeaconFailure),
      nativeInterval: snapshot == null
          ? null
          : (snapshot.config as K10AprsConfig).value(K10AprsField.interval),
      loadError: _loadError,
      loadErrorUnexpected: _loadErrorUnexpected,
      k10ScheduledByApp: _repo.k10ScheduledByApp,
      k10AutoFollow: _repo.k10AutoFollow,
      k10AutoIntervalSec: _repo.k10AutoIntervalSec,
      usingRf: _repo.usingRf,
      rfBeaconEnabled: _repo.rfBeaconEnabled,
      myPositionReportable: _repo.myPositionReportable,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
      myAlt: _repo.myAlt,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> read() {
    if (_disposed || !_repo.k10.connected) return Future<void>.value();
    final active = _reading;
    if (active != null) return active;
    final future = _performRead();
    _reading = future;
    return future.whenComplete(() {
      if (identical(_reading, future)) _reading = null;
    });
  }

  Future<void> _performRead() async {
    if (_disposed || !_repo.k10.connected) return;
    final cps = _repo.k10.aprsSettings;
    try {
      final cached = cps.lastSnapshot;
      final snapshot =
          cached != null && cps.isCurrent(cached) ? cached : await cps.read();
      if (_disposed) return;
      _snapshot = snapshot;
      _loadError = null;
      _loadErrorUnexpected = false;
      _sync();
    } catch (error) {
      if (_disposed) return;
      final code = _mapK10Failure(error);
      if (code != null) {
        _loadError = code;
        _loadErrorUnexpected = false;
      } else {
        _loadError = null;
        _loadErrorUnexpected = true;
      }
      _sync();
    }
  }

  void setAutoFollow(bool enabled) {
    if (_disposed) return;
    _repo.setK10AutoFollow(enabled);
    _sync();
  }

  void setAutoIntervalSec(int seconds) {
    if (_disposed) return;
    _repo.setK10AutoIntervalSec(seconds);
    _sync();
  }

  K10AutoBeaconOutcome _armAutoBeacon(dynamic snapshot) {
    if (_disposed ||
        !state.canTransmit ||
        !identical(_snapshot, snapshot) ||
        !_repo.canK10Transmit) {
      return K10AutoBeaconOutcome.ignored;
    }
    final ok = _repo.k10.armAutoBeacon(snapshot, DateTime.now());
    _sync();
    return ok ? K10AutoBeaconOutcome.armed : K10AutoBeaconOutcome.nativeTimer;
  }

  K10AutoBeaconOutcome setAutoBeacon(
    bool enabled, {
    void Function(K10AutoBeaconOutcome outcome)? onConsentOutcome,
  }) {
    if (_disposed) return K10AutoBeaconOutcome.ignored;
    if (!enabled) {
      _repo.k10.stopAutoBeacon(manual: true);
      _sync();
      return K10AutoBeaconOutcome.stopped;
    }
    final snapshot = _snapshot;
    if (!state.canTransmit || snapshot == null || _repo.k10ScheduledByApp) {
      return K10AutoBeaconOutcome.ignored;
    }
    if (_repo.k10AutoFollow) {
      if (!_repo.beaconEnabled) {
        return K10AutoBeaconOutcome.followNeedsApp;
      }
      if (_repo.usingRf) {
        return K10AutoBeaconOutcome.followUseIndependent;
      }
    } else if (_repo.usingRf && _repo.rfBeaconEnabled) {
      return K10AutoBeaconOutcome.duplicateRf;
    }
    var consentedImmediately = false;
    late K10AutoBeaconOutcome outcome;
    final allowed = _repo.ensureRfConsent(() {
      if (_disposed) return;
      consentedImmediately = true;
      outcome = _armAutoBeacon(snapshot);
      onConsentOutcome?.call(outcome);
    });
    if (!allowed) return K10AutoBeaconOutcome.awaitingConsent;
    if (consentedImmediately) return outcome;
    return _armAutoBeacon(snapshot);
  }

  Future<K10TxTransmitResult> requestTransmit({
    required Object? snapshotToken,
    required List<int> bytes,
    required String preview,
    required Object priority,
    required bool isMessage,
    void Function(K10TxTransmitResult result)? onDelayedResult,
  }) async {
    if (_disposed || !state.canTransmit || !identical(_snapshot, snapshotToken)) {
      return const K10TxTransmitResult(K10TxTransmitOutcome.ignored);
    }
    final snapshot = _snapshot;
    var immediate = false;
    Future<K10TxTransmitResult>? pending;
    final allowed = _repo.ensureRfConsent(() {
      immediate = true;
      pending = _transmit(
        snapshot,
        bytes: bytes,
        preview: preview,
        priority: priority,
        isMessage: isMessage,
      );
      unawaited(pending!.then((res) {
        if (!_disposed) onDelayedResult?.call(res);
      }));
    });
    if (!allowed) {
      return const K10TxTransmitResult(K10TxTransmitOutcome.awaitingConsent);
    }
    if (immediate && pending != null) {
      return pending!;
    }
    return _transmit(
      snapshot,
      bytes: bytes,
      preview: preview,
      priority: priority,
      isMessage: isMessage,
    );
  }

  Future<K10TxTransmitResult> _transmit(
    dynamic snapshot, {
    required List<int> bytes,
    required String preview,
    required Object priority,
    required bool isMessage,
  }) async {
    if (_disposed || !state.canTransmit || !identical(_snapshot, snapshot)) {
      return const K10TxTransmitResult(K10TxTransmitOutcome.ignored);
    }
    _busy = true;
    _sync();
    try {
      final dynamic cps = _repo.k10.aprsSettings;
      await cps.scheduleTransmit(
        snapshot,
        bytes,
        priority: priority,
        key: preview,
        allowed: () =>
            !_disposed && _repo.canK10Transmit && identical(_snapshot, snapshot),
      );
      if (_disposed) {
        return const K10TxTransmitResult(K10TxTransmitOutcome.ignored);
      }
      _repo.noteK10Tx(preview, kind: isMessage ? 'message' : 'position');
      _sync();
      return const K10TxTransmitResult(K10TxTransmitOutcome.accepted);
    } catch (error) {
      final code = _mapK10Failure(error);
      if (code == null) rethrow;
      if (_disposed) {
        return const K10TxTransmitResult(K10TxTransmitOutcome.ignored);
      }
      return K10TxTransmitResult(
        K10TxTransmitOutcome.failure,
        errorCode: code,
      );
    } finally {
      _busy = false;
      if (!_disposed) _sync();
    }
  }

  Future<K10TxFeedResult> feedPosition() async {
    if (_disposed || _busy) {
      return const K10TxFeedResult(K10TxFeedOutcome.ignored);
    }
    final snapshot = _snapshot;
    final lat = _repo.myLat;
    final lng = _repo.myLng;
    if (snapshot == null ||
        lat == null ||
        lng == null ||
        !_repo.myPositionReportable) {
      return const K10TxFeedResult(K10TxFeedOutcome.noFix);
    }
    _feeding = true;
    _busy = true;
    _sync();
    try {
      await _repo.k10.aprsSettings
          .syncPosition(snapshot, K10AprsPhoneFix(lat, lng, _repo.myAlt));
      if (_disposed) {
        return const K10TxFeedResult(K10TxFeedOutcome.ignored);
      }
      return const K10TxFeedResult(K10TxFeedOutcome.synced);
    } catch (error) {
      final code = _mapK10Failure(error);
      if (code == null) rethrow;
      if (_disposed) {
        return const K10TxFeedResult(K10TxFeedOutcome.ignored);
      }
      return K10TxFeedResult(K10TxFeedOutcome.failure, errorCode: code);
    } finally {
      _feeding = false;
      _busy = false;
      if (!_disposed) _sync();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}

class K10InteropState {
  final bool connected;
  final bool reading;
  final bool cpsBusy;
  final bool hasSnapshot;
  final String? snapshotInterval;
  final int preambleMs;
  final K10WorkMode k10WorkMode;
  final K10WorkMode? selectedMode;
  final String k10Mode;
  final bool k10AutoFeed;
  final bool k10ForwardArmed;
  final bool igateActive;
  final List<K10RfBlocker> k10RfBlockers;
  final List<String> presetBlockers;

  const K10InteropState({
    this.connected = false,
    this.reading = false,
    this.cpsBusy = false,
    this.hasSnapshot = false,
    this.snapshotInterval,
    this.preambleMs = 0,
    this.k10WorkMode = K10WorkMode.radio,
    this.selectedMode,
    this.k10Mode = 'radio',
    this.k10AutoFeed = false,
    this.k10ForwardArmed = false,
    this.igateActive = false,
    this.k10RfBlockers = const <K10RfBlocker>[],
    this.presetBlockers = const <String>[],
  });

  K10WorkMode get effectiveMode => selectedMode ?? k10WorkMode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10InteropState &&
          other.connected == connected &&
          other.reading == reading &&
          other.cpsBusy == cpsBusy &&
          other.hasSnapshot == hasSnapshot &&
          other.snapshotInterval == snapshotInterval &&
          other.preambleMs == preambleMs &&
          other.k10WorkMode == k10WorkMode &&
          other.selectedMode == selectedMode &&
          other.k10Mode == k10Mode &&
          other.k10AutoFeed == k10AutoFeed &&
          other.k10ForwardArmed == k10ForwardArmed &&
          other.igateActive == igateActive &&
          listEquals(other.k10RfBlockers, k10RfBlockers) &&
          listEquals(other.presetBlockers, presetBlockers);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        connected,
        reading,
        cpsBusy,
        hasSnapshot,
        snapshotInterval,
        preambleMs,
        k10WorkMode,
        selectedMode,
        k10Mode,
        k10AutoFeed,
        k10ForwardArmed,
        igateActive,
        Object.hashAll(k10RfBlockers),
        Object.hashAll(presetBlockers),
      ]);
}

class K10InteropViewModel extends ViewModel<K10InteropState> {
  K10InteropViewModel({required K10TxRepository repo}) : this._(repo);

  K10InteropViewModel._(this._repo) : super(const K10InteropState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final K10TxRepository _repo;
  K10WorkMode? _selectedMode;
  bool _reading = false;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final cps = link.aprsSettings;
    final snapshot = cps.lastSnapshot;
    final effectiveMode = _selectedMode ?? _repo.k10WorkMode;
    final interval = snapshot?.config.value(K10AprsField.interval);
    final preambleText = snapshot == null
        ? ''
        : snapshot.config.value(K10AprsField.preamble);
    final next = K10InteropState(
      connected: link.connected,
      reading: _reading,
      cpsBusy: cps.busy,
      hasSnapshot: snapshot != null,
      snapshotInterval: interval,
      preambleMs: int.tryParse(preambleText) ?? 0,
      k10WorkMode: _repo.k10WorkMode,
      selectedMode: _selectedMode,
      k10Mode: _repo.k10Mode,
      k10AutoFeed: _repo.k10AutoFeed,
      k10ForwardArmed: _repo.k10ForwardArmed,
      igateActive: _repo.igateActive,
      k10RfBlockers: List<K10RfBlocker>.unmodifiable(_repo.k10RfBlockers),
      presetBlockers: List<String>.unmodifiable(
        _repo.k10PresetBlockers(effectiveMode),
      ),
    );
    if (next == state) return;
    state = next;
  }

  void selectMode(K10WorkMode mode) {
    if (_disposed) return;
    _selectedMode = mode;
    _sync();
  }

  Future<String?> readForPreset() async {
    if (_disposed || _reading) return null;
    _reading = true;
    _sync();
    try {
      await _repo.k10.aprsSettings.read();
      if (_disposed) return null;
      _repo.reloadUi();
      return null;
    } catch (error) {
      return '$error';
    } finally {
      _reading = false;
      if (!_disposed) _sync();
    }
  }

  bool applyWorkMode(K10WorkMode mode) {
    if (_disposed) return false;
    final applied = _repo.applyK10WorkMode(mode);
    if (applied) _selectedMode = null;
    _sync();
    return applied;
  }

  void setK10Mode(String mode) {
    if (_disposed) return;
    _repo.setK10Mode(mode);
    _sync();
  }

  void setK10AutoFeed(bool enabled) {
    if (_disposed) return;
    _repo.setK10AutoFeed(enabled);
    _sync();
  }

  void armK10Forwarding(bool enabled) {
    if (_disposed) return;
    _repo.armK10Forwarding(enabled);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
