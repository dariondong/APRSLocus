import 'package:flutter/foundation.dart';

import '../../../domain/radio/k10/k10_aprs_types.dart';
import '../../../domain/repositories/k10_aprs_settings_repository.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../view_models/view_model.dart';

enum K10AprsErrorCode {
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

enum K10AprsActionNotice {
  none,
  saved,
  rebootSent,
  rebootUnconfirmed,
  positionSynced,
  noFix,
  invalidInput,
  failure,
}

class K10AprsActionResult {
  final K10AprsActionNotice notice;
  final K10AprsField? invalidField;
  final K10AprsErrorCode? errorCode;

  const K10AprsActionResult({
    this.notice = K10AprsActionNotice.none,
    this.invalidField,
    this.errorCode,
  });
}

class K10AprsSettingsState {
  final bool connected;
  final bool usingUsb;
  final bool hasSnapshot;
  final String snapshotVersion;
  final bool writable;
  final bool supportsReboot;
  final bool supportsUsbChannels;
  final bool isSnapshotCurrent;
  final bool busy;
  final bool needsRead;
  final int formRevision;
  final K10AprsField? invalidField;
  final Map<K10AprsField, String> baseValues;
  final Map<K10AprsField, String> changes;
  final int? channelNumber;
  final K10AprsChannel? channel;
  final ({bool receive, int ptt, int preset})? channelDraft;
  final bool myPositionReportable;
  final double? myLat;
  final double? myLng;
  final double? myAlt;
  final double? effectiveAltM;

  const K10AprsSettingsState({
    this.connected = false,
    this.usingUsb = false,
    this.hasSnapshot = false,
    this.snapshotVersion = '',
    this.writable = false,
    this.supportsReboot = false,
    this.supportsUsbChannels = false,
    this.isSnapshotCurrent = false,
    this.busy = false,
    this.needsRead = false,
    this.formRevision = 0,
    this.invalidField,
    this.baseValues = const <K10AprsField, String>{},
    this.changes = const <K10AprsField, String>{},
    this.channelNumber = 1,
    this.channel,
    this.channelDraft,
    this.myPositionReportable = false,
    this.myLat,
    this.myLng,
    this.myAlt,
    this.effectiveAltM,
  });

  int? get fixedAltitudeMeters {
    final altitude = effectiveAltM;
    if (altitude == null ||
        !altitude.isFinite ||
        altitude < 0 ||
        altitude > 300000) {
      return null;
    }
    return altitude.round();
  }

  String value(K10AprsField field) =>
      changes[field] ?? baseValues[field] ?? '';

  String originalValue(K10AprsField field) => baseValues[field] ?? '';

  bool get rebootsOnSave => hasSnapshot && supportsReboot;

  bool get canEdit =>
      !busy && !needsRead && connected && writable && isSnapshotCurrent;

  bool get channelChanged {
    final ch = channel;
    final draft = channelDraft;
    return ch != null &&
        draft != null &&
        (draft.receive != ch.receive ||
            draft.ptt != ch.ptt ||
            draft.preset != ch.preset);
  }

  bool get editable => canEdit && !channelChanged;

  bool get channelEditable => canEdit && changes.isEmpty;

  bool get supportsAprsTxChannelAB =>
      k10SupportsAprsTxChannelAB(snapshotVersion);

  bool get canSave => editable && changes.isNotEmpty;

  K10AprsPhoneFix? get phoneFix {
    final latitude = myLat;
    final longitude = myLng;
    if (!myPositionReportable ||
        latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return null;
    }
    return K10AprsPhoneFix(latitude, longitude, myAlt);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10AprsSettingsState &&
          other.connected == connected &&
          other.usingUsb == usingUsb &&
          other.hasSnapshot == hasSnapshot &&
          other.snapshotVersion == snapshotVersion &&
          other.writable == writable &&
          other.supportsReboot == supportsReboot &&
          other.supportsUsbChannels == supportsUsbChannels &&
          other.isSnapshotCurrent == isSnapshotCurrent &&
          other.busy == busy &&
          other.needsRead == needsRead &&
          other.formRevision == formRevision &&
          other.invalidField == invalidField &&
          mapEquals(other.baseValues, baseValues) &&
          mapEquals(other.changes, changes) &&
          other.channelNumber == channelNumber &&
          other.channel == channel &&
          other.channelDraft == channelDraft &&
          other.myPositionReportable == myPositionReportable &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myAlt == myAlt &&
          other.effectiveAltM == effectiveAltM;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        connected,
        usingUsb,
        hasSnapshot,
        snapshotVersion,
        writable,
        supportsReboot,
        supportsUsbChannels,
        isSnapshotCurrent,
        busy,
        needsRead,
        formRevision,
        invalidField,
        Object.hashAll(
          baseValues.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        Object.hashAll(
          changes.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        channelNumber,
        channel,
        channelDraft,
        myPositionReportable,
        myLat,
        myLng,
        myAlt,
        effectiveAltM,
      ]);
}

class K10AprsSettingsViewModel extends ViewModel<K10AprsSettingsState> {
  K10AprsSettingsViewModel({required K10AprsSettingsRepository repo})
      : this._(repo);

  K10AprsSettingsViewModel._(this._repo)
      : super(const K10AprsSettingsState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final K10AprsSettingsRepository _repo;
  dynamic _snapshot;
  final Map<K10AprsField, String> _baseValues = <K10AprsField, String>{};
  final Map<K10AprsField, String> _changes = <K10AprsField, String>{};
  K10AprsField? _invalidField;
  bool _busy = false;
  bool _needsRead = false;
  int _formRevision = 0;
  int? _channelNumber = 1;
  K10AprsChannel? _channel;
  ({bool receive, int ptt, int preset})? _channelDraft;
  bool _disposed = false;

  static K10AprsErrorCode? _mapFailure(Object error) {
    if (error is! Enum) return null;
    return switch (error.name) {
      'disconnected' => K10AprsErrorCode.disconnected,
      'busy' => K10AprsErrorCode.busy,
      'timeout' => K10AprsErrorCode.timeout,
      'transport' => K10AprsErrorCode.transport,
      'unsupported' => K10AprsErrorCode.unsupported,
      'protected' => K10AprsErrorCode.protected,
      'empty' => K10AprsErrorCode.empty,
      'emptyChannel' => K10AprsErrorCode.emptyChannel,
      'conflict' => K10AprsErrorCode.conflict,
      'uncertain' => K10AprsErrorCode.uncertain,
      'txRejected' => K10AprsErrorCode.txRejected,
      'txUncertain' => K10AprsErrorCode.txUncertain,
      'txCancelled' => K10AprsErrorCode.txCancelled,
      'txInvalid' => K10AprsErrorCode.txInvalid,
      _ => null,
    };
  }

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final snapshot = _snapshot;
    final next = K10AprsSettingsState(
      connected: link.connected,
      usingUsb: link.usingUsb,
      hasSnapshot: snapshot != null,
      snapshotVersion: snapshot == null ? '' : snapshot.version as String,
      writable: snapshot == null ? false : snapshot.writable as bool,
      supportsReboot:
          snapshot == null ? false : snapshot.supportsReboot as bool,
      supportsUsbChannels:
          snapshot == null ? false : snapshot.supportsUsbChannels as bool,
      isSnapshotCurrent:
          snapshot != null && link.aprsSettings.isCurrent(snapshot),
      busy: _busy,
      needsRead: _needsRead,
      formRevision: _formRevision,
      invalidField: _invalidField,
      baseValues: Map<K10AprsField, String>.unmodifiable(_baseValues),
      changes: Map<K10AprsField, String>.unmodifiable(_changes),
      channelNumber: _channelNumber,
      channel: _channel,
      channelDraft: _channelDraft,
      myPositionReportable: _repo.myPositionReportable,
      myLat: _repo.myLat,
      myLng: _repo.myLng,
      myAlt: _repo.myAlt,
      effectiveAltM: _repo.effectiveAltM,
    );
    if (next == state) return;
    state = next;
  }

  void _load(dynamic snapshot) {
    _snapshot = snapshot;
    _baseValues.clear();
    final config = snapshot.config as K10AprsConfig;
    for (final field in K10AprsField.values) {
      _baseValues[field] = config.value(field);
    }
    _changes.clear();
    _needsRead = false;
    _invalidField = null;
    _channel = null;
    _channelDraft = null;
    _formRevision++;
  }

  void _setField(K10AprsField field, String value) {
    if (_snapshot == null) return;
    final preserveSpaces =
        field == K10AprsField.comment || field == K10AprsField.replyText;
    final base = _baseValues[field] ?? '';
    if ((preserveSpaces ? value : value.trim()) == base) {
      _changes.remove(field);
    } else {
      _changes[field] = value;
    }
    if (_invalidField == field) _invalidField = null;
  }

  void updateField(K10AprsField field, String value) {
    if (_disposed || _snapshot == null) return;
    _setField(field, value);
    _sync();
  }

  void selectChoice(K10AprsField field, int index) {
    if (_disposed || _snapshot == null) return;
    _setField(field, '$index');
    if (field == K10AprsField.toneType) {
      _changes.remove(K10AprsField.toneValue);
      if (index != 0 && '$index' != (_baseValues[field] ?? '')) {
        _setField(
          K10AprsField.toneValue,
          switch (index) {
            1 => '100.0',
            2 || 3 => '023',
            _ => '0',
          },
        );
      }
    }
    _sync();
  }

  void toggleFilterBit(int bitIndex, bool value) {
    if (_disposed || _snapshot == null) return;
    final mask = int.parse(state.value(K10AprsField.filter));
    _setField(
      K10AprsField.filter,
      '${value ? mask | (1 << bitIndex) : mask & ~(1 << bitIndex)}',
    );
    _sync();
  }

  void fillFixedPosition() {
    if (_disposed) return;
    final fix = state.phoneFix;
    if (!state.editable || fix == null) return;
    final altitude = state.fixedAltitudeMeters;
    _setField(K10AprsField.latitude, fix.latitude.toStringAsFixed(6));
    _setField(K10AprsField.longitude, fix.longitude.toStringAsFixed(6));
    if (altitude != null) {
      _setField(K10AprsField.altitude, altitude.toString());
    }
    _formRevision++;
    _sync();
  }

  void setChannelNumber(int? number) {
    if (_disposed) return;
    _channelNumber = number;
    _channel = null;
    _channelDraft = null;
    _sync();
  }

  void updateChannelDraft({bool? receive, int? ptt, int? preset}) {
    final draft = _channelDraft;
    if (_disposed || draft == null) return;
    _channelDraft = (
      receive: receive ?? draft.receive,
      ptt: ptt ?? draft.ptt,
      preset: preset ?? draft.preset,
    );
    _sync();
  }

  Future<K10AprsActionResult> _run(
    Future<K10AprsActionResult> Function() operation,
  ) async {
    if (_disposed || _busy) return const K10AprsActionResult();
    _busy = true;
    _sync();
    try {
      return await operation();
    } on K10AprsInputError catch (error) {
      if (_disposed) return const K10AprsActionResult();
      _invalidField = error.field;
      _sync();
      return K10AprsActionResult(
        notice: K10AprsActionNotice.invalidInput,
        invalidField: error.field,
      );
    } catch (error) {
      final code = _mapFailure(error);
      if (code == null) rethrow;
      if (_disposed) return const K10AprsActionResult();
      if (code == K10AprsErrorCode.conflict ||
          code == K10AprsErrorCode.uncertain) {
        _needsRead = true;
      }
      _sync();
      return K10AprsActionResult(
        notice: K10AprsActionNotice.failure,
        errorCode: code,
      );
    } finally {
      _busy = false;
      if (!_disposed) _sync();
    }
  }

  Future<K10AprsActionResult> read() => _run(() async {
        final link = _repo.k10;
        link.stopAutoBeacon();
        final snapshot = await link.aprsSettings.read();
        if (_disposed) return const K10AprsActionResult();
        _load(snapshot);
        _sync();
        return const K10AprsActionResult();
      });

  Future<K10AprsActionResult> save() => _run(() async {
        final original = _snapshot;
        if (original == null || state.channelChanged) {
          return const K10AprsActionResult();
        }
        final link = _repo.k10;
        link.stopAutoBeacon();
        final snapshot = await link.aprsSettings.save(
          original,
          Map<K10AprsField, String>.of(_changes),
        );
        if (_disposed) return const K10AprsActionResult();
        _load(snapshot);
        if (identical(snapshot, original)) {
          return const K10AprsActionResult();
        }
        return _applySaved(snapshot);
      });

  Future<K10AprsActionResult> _applySaved(dynamic snapshot) async {
    final link = _repo.k10;
    if (!(snapshot.supportsReboot as bool)) {
      return const K10AprsActionResult(notice: K10AprsActionNotice.saved);
    }
    try {
      await link.rebootAfterAprsSave(snapshot);
      if (_disposed) return const K10AprsActionResult();
      if (!link.connected) _repo.adoptK10Link(false);
      _sync();
      return const K10AprsActionResult(notice: K10AprsActionNotice.rebootSent);
    } catch (error) {
      if (_mapFailure(error) != null) {
        return const K10AprsActionResult(
          notice: K10AprsActionNotice.rebootUnconfirmed,
        );
      }
      rethrow;
    }
  }

  Future<K10AprsActionResult> readChannel() => _run(() async {
        final snapshot = _snapshot;
        final number = _channelNumber;
        if (snapshot == null || number == null) {
          return const K10AprsActionResult();
        }
        _channel = null;
        _channelDraft = null;
        _sync();
        final channel =
            await _repo.k10.aprsSettings.readUsbChannel(snapshot, number);
        if (_disposed) return const K10AprsActionResult();
        _channel = channel;
        _channelDraft = (
          receive: channel.receive,
          ptt: channel.ptt,
          preset: channel.preset,
        );
        _sync();
        return const K10AprsActionResult();
      });

  Future<K10AprsActionResult> saveChannel() => _run(() async {
        if (_changes.isNotEmpty) return const K10AprsActionResult();
        final snapshot = _snapshot;
        final channel = _channel;
        final draft = _channelDraft;
        if (snapshot == null || channel == null || draft == null) {
          return const K10AprsActionResult();
        }
        final written = await _repo.k10.aprsSettings.saveUsbChannel(
          snapshot,
          channel,
          receive: draft.receive,
          ptt: draft.ptt,
          preset: draft.preset,
        );
        if (_disposed) return const K10AprsActionResult();
        if (!written) return const K10AprsActionResult();
        _channel = null;
        _channelDraft = null;
        return _applySaved(snapshot);
      });

  Future<K10AprsActionResult> syncPosition() => _run(() async {
        final snapshot = _snapshot;
        final fix = state.phoneFix;
        if (fix == null) {
          return const K10AprsActionResult(notice: K10AprsActionNotice.noFix);
        }
        if (snapshot == null) return const K10AprsActionResult();
        await _repo.k10.aprsSettings.syncPosition(snapshot, fix);
        if (_disposed) return const K10AprsActionResult();
        return const K10AprsActionResult(
          notice: K10AprsActionNotice.positionSynced,
        );
      });

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
