import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/repositories/ic705_device_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../../model/device/icom_lan_config.dart';
import '../../view_models/view_model.dart';

enum Ic705ToggleStatus {
  disconnected,
  connected,
  validationError,
  conflict,
  failed,
  error,
  ignored,
}

class Ic705ToggleResult {
  final Ic705ToggleStatus status;
  final String? message;

  const Ic705ToggleResult(this.status, {this.message});
}

class Ic705DeviceState {
  final bool busy;
  final bool isIcomMode;
  final bool isConnected;
  final String? rawPhase;
  final WlanRadioModel model;
  final String host;
  final int controlPort;
  final String username;
  final String password;
  final int radioCivAddress;
  final int txDelayMs;
  final int postTxDelayMs;
  final String path;
  final String toCall;
  final bool rfBeacon;
  final int rxFrames;
  final int txFrames;
  final List<String> logs;

  const Ic705DeviceState({
    this.busy = false,
    this.isIcomMode = false,
    this.isConnected = false,
    this.rawPhase,
    this.model = WlanRadioModel.ic705,
    this.host = '',
    this.controlPort = 50001,
    this.username = '',
    this.password = '',
    this.radioCivAddress = 0xA4,
    this.txDelayMs = 200,
    this.postTxDelayMs = IcomLanConfig.defaultPostTxDelayMs,
    this.path = 'WIDE1-1,WIDE2-1',
    this.toCall = 'APALOC',
    this.rfBeacon = false,
    this.rxFrames = 0,
    this.txFrames = 0,
    this.logs = const <String>[],
  });

  String get civHex =>
      '0x${radioCivAddress.toRadixString(16).toUpperCase()}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ic705DeviceState &&
          other.busy == busy &&
          other.isIcomMode == isIcomMode &&
          other.isConnected == isConnected &&
          other.rawPhase == rawPhase &&
          other.model == model &&
          other.host == host &&
          other.controlPort == controlPort &&
          other.username == username &&
          other.password == password &&
          other.radioCivAddress == radioCivAddress &&
          other.txDelayMs == txDelayMs &&
          other.postTxDelayMs == postTxDelayMs &&
          other.path == path &&
          other.toCall == toCall &&
          other.rfBeacon == rfBeacon &&
          other.rxFrames == rxFrames &&
          other.txFrames == txFrames &&
          listEquals(other.logs, logs);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        busy,
        isIcomMode,
        isConnected,
        rawPhase,
        model,
        host,
        controlPort,
        username,
        password,
        radioCivAddress,
        txDelayMs,
        postTxDelayMs,
        path,
        toCall,
        rfBeacon,
        rxFrames,
        txFrames,
        Object.hashAll(logs),
      ]);
}

class Ic705DeviceViewModel extends ViewModel<Ic705DeviceState> {
  Ic705DeviceViewModel({required Ic705DeviceRepository repo}) : this._(repo);

  Ic705DeviceViewModel._(this._repo) : super(const Ic705DeviceState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final Ic705DeviceRepository _repo;
  bool _busy = false;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final audio = _repo.audio;
    final config = audio.config;
    final isIcomMode = config.source == AudioSource.icomLan;
    final next = Ic705DeviceState(
      busy: _busy,
      isIcomMode: isIcomMode,
      isConnected: audio.connected && isIcomMode,
      rawPhase: audio.icomLanLink?.phaseLabel,
      model: config.icomLan.model,
      host: config.icomLan.host,
      controlPort: config.icomLan.controlPort,
      username: config.icomLan.username,
      password: config.icomLan.password,
      radioCivAddress: config.icomLan.radioCivAddress,
      txDelayMs: config.afsk.txDelayMs,
      postTxDelayMs: config.icomLan.postTxDelayMs,
      path: config.path,
      toCall: config.toCall,
      rfBeacon: config.rfBeacon,
      rxFrames: audio.rxFrames,
      txFrames: audio.txFrames,
      logs: List<String>.unmodifiable(audio.logs),
    );
    if (next == state) return;
    state = next;
  }

  Future<void> setRfBeacon(bool value) async {
    if (_disposed) return;
    if (value && !_repo.ensureRfConsent(() => unawaited(setRfBeacon(true)))) {
      return;
    }
    _repo.audio.config.rfBeacon = value;
    await _repo.audio.save();
    if (_disposed) return;
    _sync();
  }

  Future<void> saveConfig({
    required String host,
    required int controlPort,
    required String username,
    required String password,
    required WlanRadioModel model,
    required int radioCivAddress,
    required int txDelayMs,
    required int postTxDelayMs,
    required String path,
    required String toCall,
    bool? enabled,
  }) async {
    if (_disposed) return;
    final audio = _repo.audio;
    final c = audio.config;
    final oldDelay = c.afsk.txDelayMs;
    final civ = radioCivAddress.clamp(0x01, 0xFF);
    final delay = txDelayMs.clamp(0, 2000);
    final tail = postTxDelayMs.clamp(0, IcomLanConfig.maxPostTxDelayMs);

    c.icomLan = IcomLanConfig(
      host: host.trim(),
      controlPort: controlPort.clamp(1, 65533),
      username: username.trim(),
      password: password,
      model: model,
      radioCivAddress: civ,
      controllerCivAddress: c.icomLan.controllerCivAddress,
      clientName: c.icomLan.clientName,
      postTxDelayMs: tail,
    );

    c.afsk = c.afsk.copyWith(txDelayMs: delay);
    c.path = path.trim();
    final tc = RfToCall.normalize(toCall);
    if (tc != null) c.toCall = tc;

    if (enabled != null) {
      if (enabled) {
        c.source = AudioSource.icomLan;
        if (!_repo.enabledSources.contains(DeviceSources.audio)) {
          await _repo.toggleSource(DeviceSources.audio, true);
          if (_disposed) return;
        }
      } else {
        c.source = AudioSource.device;
      }
    }

    await audio.save();
    if (_disposed) return;
    if (delay != oldDelay) audio.applyTxParams();
    _sync();
  }

  Future<Ic705ToggleResult> toggleConnection() async {
    if (_disposed || _busy) {
      return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
    }
    _busy = true;
    _sync();
    final audio = _repo.audio;
    try {
      if (audio.connected && audio.usingIcomLan) {
        await audio.disconnect();
        if (_disposed) {
          return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
        }
        _repo.adoptDeviceLink(DeviceSources.audio, false);
        return const Ic705ToggleResult(Ic705ToggleStatus.disconnected);
      }

      final err = audio.config.icomLan.validate();
      if (err != null) {
        return Ic705ToggleResult(
          Ic705ToggleStatus.validationError,
          message: err,
        );
      }

      audio.config.source = AudioSource.icomLan;
      if (!_repo.enabledSources.contains(DeviceSources.audio)) {
        await _repo.toggleSource(DeviceSources.audio, true);
        if (_disposed) {
          return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
        }
      }
      await audio.save();
      if (_disposed) {
        return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
      }

      final conflict = await _repo.guardDeviceConnect(DeviceSources.audio);
      if (_disposed) {
        return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
      }
      if (conflict != null) {
        return Ic705ToggleResult(
          Ic705ToggleStatus.conflict,
          message: conflict,
        );
      }

      final ok = await audio.connect();
      if (_disposed) {
        return const Ic705ToggleResult(Ic705ToggleStatus.ignored);
      }
      _repo.adoptDeviceLink(DeviceSources.audio, ok);
      return Ic705ToggleResult(
        ok ? Ic705ToggleStatus.connected : Ic705ToggleStatus.failed,
      );
    } catch (e) {
      return Ic705ToggleResult(Ic705ToggleStatus.error, message: '$e');
    } finally {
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
