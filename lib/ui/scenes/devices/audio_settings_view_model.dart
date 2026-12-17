import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../../model/device/audio_device.dart';
import '../../view_models/view_model.dart';

enum AudioToggleOutcome { connected, disconnected, permissionDenied, failed, ignored }

class AudioToggleResult {
  final AudioToggleOutcome outcome;
  final String detail;

  const AudioToggleResult(this.outcome, {this.detail = ''});
}

class AudioWavDecodeResult {
  final List<String> lines;
  final String? error;

  const AudioWavDecodeResult({this.lines = const <String>[], this.error});
}

class AudioWavExportOutcome {
  final bool isOk;
  final String? path;
  final String? error;

  const AudioWavExportOutcome({required this.isOk, this.path, this.error});
}

class AudioSettingsState {
  final bool busy;
  final bool supported;
  final bool connected;
  final bool synced;
  final bool channelBusy;
  final bool transmitting;
  final AudioSource source;
  final AudioBackend backend;
  final String backendName;
  final bool supportsLoopback;
  final bool inputLoopback;
  final int outDeviceId;
  final int inDeviceId;
  final List<int> outDevIds;
  final List<int> inDevIds;
  final Map<int, String> outDevNames;
  final Map<int, String> inDevNames;
  final int sampleRate;
  final double baud;
  final double markHz;
  final double spaceHz;
  final int txDelayMs;
  final double amplitude;
  final String path;
  final String toCall;
  final int maxFrame;
  final int csmaWaitMs;
  final bool txEnabled;
  final bool rfBeacon;
  final bool autoAck;
  final bool autoReconnect;
  final bool usingAudio;
  final String dataSource;
  final String myCall;
  final int badFrames;
  final int rxFrames;
  final int txFrames;
  final int droppedDuringTx;
  final double lastTxSeconds;
  final int txPeakPercent;
  final int lastTxPreamble;
  final bool lastTxClipped;
  final double lastTxPeak;
  final List<String> logs;

  const AudioSettingsState({
    this.busy = false,
    this.supported = true,
    this.connected = false,
    this.synced = false,
    this.channelBusy = false,
    this.transmitting = false,
    this.source = AudioSource.device,
    this.backend = AudioBackend.auto,
    this.backendName = '',
    this.supportsLoopback = false,
    this.inputLoopback = false,
    this.outDeviceId = kAudioDeviceDefault,
    this.inDeviceId = kAudioDeviceDefault,
    this.outDevIds = const <int>[],
    this.inDevIds = const <int>[],
    this.outDevNames = const <int, String>{},
    this.inDevNames = const <int, String>{},
    this.sampleRate = 48000,
    this.baud = 1200,
    this.markHz = 1200,
    this.spaceHz = 2200,
    this.txDelayMs = 200,
    this.amplitude = 0.5,
    this.path = 'WIDE1-1,WIDE2-1',
    this.toCall = 'APALOC',
    this.maxFrame = 330,
    this.csmaWaitMs = 3000,
    this.txEnabled = true,
    this.rfBeacon = false,
    this.autoAck = true,
    this.autoReconnect = true,
    this.usingAudio = false,
    this.dataSource = DeviceSources.aprsIs,
    this.myCall = '',
    this.badFrames = 0,
    this.rxFrames = 0,
    this.txFrames = 0,
    this.droppedDuringTx = 0,
    this.lastTxSeconds = 0,
    this.txPeakPercent = 0,
    this.lastTxPreamble = 0,
    this.lastTxClipped = false,
    this.lastTxPeak = 0,
    this.logs = const <String>[],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioSettingsState &&
          other.busy == busy &&
          other.supported == supported &&
          other.connected == connected &&
          other.synced == synced &&
          other.channelBusy == channelBusy &&
          other.transmitting == transmitting &&
          other.source == source &&
          other.backend == backend &&
          other.backendName == backendName &&
          other.supportsLoopback == supportsLoopback &&
          other.inputLoopback == inputLoopback &&
          other.outDeviceId == outDeviceId &&
          other.inDeviceId == inDeviceId &&
          listEquals(other.outDevIds, outDevIds) &&
          listEquals(other.inDevIds, inDevIds) &&
          mapEquals(other.outDevNames, outDevNames) &&
          mapEquals(other.inDevNames, inDevNames) &&
          other.sampleRate == sampleRate &&
          other.baud == baud &&
          other.markHz == markHz &&
          other.spaceHz == spaceHz &&
          other.txDelayMs == txDelayMs &&
          other.amplitude == amplitude &&
          other.path == path &&
          other.toCall == toCall &&
          other.maxFrame == maxFrame &&
          other.csmaWaitMs == csmaWaitMs &&
          other.txEnabled == txEnabled &&
          other.rfBeacon == rfBeacon &&
          other.autoAck == autoAck &&
          other.autoReconnect == autoReconnect &&
          other.usingAudio == usingAudio &&
          other.dataSource == dataSource &&
          other.myCall == myCall &&
          other.badFrames == badFrames &&
          other.rxFrames == rxFrames &&
          other.txFrames == txFrames &&
          other.droppedDuringTx == droppedDuringTx &&
          other.lastTxSeconds == lastTxSeconds &&
          other.txPeakPercent == txPeakPercent &&
          other.lastTxPreamble == lastTxPreamble &&
          other.lastTxClipped == lastTxClipped &&
          other.lastTxPeak == lastTxPeak &&
          listEquals(other.logs, logs);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        busy,
        supported,
        connected,
        synced,
        channelBusy,
        transmitting,
        source,
        backend,
        backendName,
        supportsLoopback,
        inputLoopback,
        outDeviceId,
        inDeviceId,
        Object.hashAll(outDevIds),
        Object.hashAll(inDevIds),
        Object.hashAll(
          outDevNames.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        Object.hashAll(
          inDevNames.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        sampleRate,
        baud,
        markHz,
        spaceHz,
        txDelayMs,
        amplitude,
        path,
        toCall,
        maxFrame,
        csmaWaitMs,
        txEnabled,
        rfBeacon,
        autoAck,
        autoReconnect,
        usingAudio,
        dataSource,
        myCall,
        badFrames,
        rxFrames,
        txFrames,
        droppedDuringTx,
        lastTxSeconds,
        txPeakPercent,
        lastTxPreamble,
        lastTxClipped,
        lastTxPeak,
        Object.hashAll(logs),
      ]);
}

class AudioSettingsViewModel extends ViewModel<AudioSettingsState> {
  AudioSettingsViewModel({required AudioDeviceRepository repo})
      : this._(repo);

  AudioSettingsViewModel._(this._repo) : super(const AudioSettingsState()) {
    _repo.addListener(_sync);
    _sync();
    unawaited(_probe());
    unawaited(loadDevices());
  }

  final AudioDeviceRepository _repo;
  bool _busy = false;
  bool _supported = true;
  final Map<int, String> _outDevNames = <int, String>{};
  final Map<int, String> _inDevNames = <int, String>{};
  List<int> _outDevIds = const <int>[];
  List<int> _inDevIds = const <int>[];
  Future<void> _chain = Future<void>.value();
  bool _disposed = false;

  ValueListenable<double> get levelListenable => _repo.audio.levelNotifier;

  void _sync() {
    if (_disposed) return;
    final audio = _repo.audio;
    final c = audio.config;
    final afsk = c.afsk;
    final next = AudioSettingsState(
      busy: _busy,
      supported: _supported,
      connected: audio.connected,
      synced: audio.synced,
      channelBusy: audio.channelBusy,
      transmitting: audio.transmitting,
      source: c.source,
      backend: c.backend,
      backendName: audio.backendName,
      supportsLoopback: audio.transport.supportsLoopback,
      inputLoopback: c.inputLoopback,
      outDeviceId: c.outDeviceId,
      inDeviceId: c.inDeviceId,
      outDevIds: List<int>.unmodifiable(_outDevIds),
      inDevIds: List<int>.unmodifiable(_inDevIds),
      outDevNames: Map<int, String>.unmodifiable(_outDevNames),
      inDevNames: Map<int, String>.unmodifiable(_inDevNames),
      sampleRate: afsk.sampleRate,
      baud: afsk.baud,
      markHz: afsk.markHz,
      spaceHz: afsk.spaceHz,
      txDelayMs: afsk.txDelayMs,
      amplitude: afsk.amplitude,
      path: c.path,
      toCall: c.toCall,
      maxFrame: c.maxFrame,
      csmaWaitMs: c.csmaWaitMs,
      txEnabled: c.txEnabled,
      rfBeacon: c.rfBeacon,
      autoAck: c.autoAck,
      autoReconnect: c.autoReconnect,
      usingAudio: _repo.usingAudio,
      dataSource: _repo.dataSource,
      myCall: _repo.myCall,
      badFrames: audio.badFrames,
      rxFrames: audio.rxFrames,
      txFrames: audio.txFrames,
      droppedDuringTx: audio.droppedDuringTx,
      lastTxSeconds: audio.lastTxSeconds,
      txPeakPercent: audio.txPeakPercent,
      lastTxPreamble: audio.lastTxPreamble,
      lastTxClipped: audio.lastTxClipped,
      lastTxPeak: audio.lastTxPeak,
      logs: List<String>.unmodifiable(audio.logs),
    );
    if (next == state) return;
    state = next;
  }

  Future<void> _probe() async {
    final ok = await _repo.audio.supported();
    if (_disposed) return;
    _supported = ok;
    _sync();
  }

  Future<void> loadDevices() async {
    if (_disposed || defaultTargetPlatform != TargetPlatform.windows) return;
    final audio = _repo.audio;
    try {
      audio.transport.setInputLoopback(audio.config.inputLoopback);
      final outs = await audio.transport.listOutputDevices();
      if (_disposed) return;
      final ins = await audio.transport.listInputDevices();
      if (_disposed) return;
      _outDevIds = outs.map((d) => d.id).toList();
      _inDevIds = ins.map((d) => d.id).toList();
      _outDevNames
        ..clear()
        ..addEntries(outs.map((d) => MapEntry(d.id, d.name)));
      _inDevNames
        ..clear()
        ..addEntries(ins.map((d) => MapEntry(d.id, d.name)));
      _sync();
    } catch (error) {
      debugPrint('audio loadDevices failed: $error');
    }
  }

  Future<void> selectDevice({required bool output, required int id}) async {
    if (_disposed) return;
    final audio = _repo.audio;
    if (output) {
      audio.config.outDeviceId = id;
      audio.transport.setOutputDevice(id);
    } else {
      audio.config.inDeviceId = id;
      audio.transport.setInputDevice(id);
    }
    _sync();
    await audio.save();
    if (_disposed) return;
    _sync();
  }

  Future<bool> setBackend(AudioBackend backend) async {
    if (_disposed) return false;
    final audio = _repo.audio;
    if (audio.config.backend == backend) return false;
    audio.config.backend = backend;
    _sync();
    await audio.save();
    if (_disposed) return false;
    await audio.rebuildTransport();
    if (_disposed) return false;
    await _probe();
    if (_disposed) return false;
    await loadDevices();
    return !_disposed;
  }

  Future<bool> setLoopback(bool value) async {
    if (_disposed) return false;
    final audio = _repo.audio;
    if (audio.config.inputLoopback == value) return false;
    audio.config.inputLoopback = value;
    audio.config.inDeviceId = kAudioDeviceDefault;
    _sync();
    audio.transport.setInputLoopback(value);
    await audio.save();
    if (_disposed) return false;
    if (audio.connected) {
      await audio.rebuildTransport();
      if (_disposed) return false;
    }
    await loadDevices();
    return !_disposed;
  }

  Future<void> setRfBeacon(bool value) async {
    if (_disposed) return;
    if (value && !_repo.ensureRfConsent(() => unawaited(setRfBeacon(true)))) {
      return;
    }
    _repo.audio.config.rfBeacon = value;
    await _repo.audio.save();
    if (_disposed) return;
    _repo.reloadUi();
    _sync();
  }

  Future<void> setTxEnabled(bool value) async {
    if (_disposed) return;
    _repo.audio.config.txEnabled = value;
    await _repo.audio.save();
    if (_disposed) return;
    _repo.reloadUi();
    _sync();
  }

  Future<void> setAutoAck(bool value) async {
    if (_disposed) return;
    _repo.audio.config.autoAck = value;
    await _repo.audio.save();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAutoReconnect(bool value) async {
    if (_disposed) return;
    _repo.audio.config.autoReconnect = value;
    await _repo.audio.save();
    if (_disposed) return;
    _sync();
  }

  Future<void> stopTx() async {
    if (_disposed) return;
    await _repo.audio.stopTx();
    if (_disposed) return;
    _sync();
  }

  Future<void> restart() async {
    if (_disposed || _busy) return;
    _busy = true;
    _sync();
    final audio = _repo.audio;
    await audio.restart();
    if (_disposed) return;
    _repo.adoptDeviceLink(DeviceSources.audio, audio.connected);
    _repo.reloadUi();
    _busy = false;
    _sync();
  }

  Future<void> applyConfig({
    required int sampleRate,
    required double baud,
    required double markHz,
    required double spaceHz,
    required int txDelayMs,
    required double amplitude,
    required String path,
    required String toCall,
    required int maxFrame,
    required int csmaWaitMs,
    bool txOnly = false,
  }) {
    final run = _chain.then((_) => _applyNow(
          sampleRate: sampleRate,
          baud: baud,
          markHz: markHz,
          spaceHz: spaceHz,
          txDelayMs: txDelayMs,
          amplitude: amplitude,
          path: path,
          toCall: toCall,
          maxFrame: maxFrame,
          csmaWaitMs: csmaWaitMs,
          txOnly: txOnly,
        ));
    final guarded = run.catchError((_) {});
    _chain = guarded;
    return guarded;
  }

  Future<void> _applyNow({
    required int sampleRate,
    required double baud,
    required double markHz,
    required double spaceHz,
    required int txDelayMs,
    required double amplitude,
    required String path,
    required String toCall,
    required int maxFrame,
    required int csmaWaitMs,
    required bool txOnly,
  }) async {
    if (_disposed) return;
    final audio = _repo.audio;
    final c = audio.config;
    final old = c.afsk;
    final next = old.copyWith(
      sampleRate: sampleRate.clamp(8000, 192000),
      baud: baud.clamp(300, 9600),
      markHz: markHz.clamp(300, 4000),
      spaceHz: spaceHz.clamp(300, 4000),
      txDelayMs: txDelayMs.clamp(0, 2550),
      amplitude: amplitude.clamp(0.05, 1.0),
    );
    c.afsk = next;
    c.path = path.trim();
    final tc = RfToCall.normalize(toCall);
    if (tc != null) c.toCall = tc;
    c.maxFrame = maxFrame.clamp(16, 512);
    c.csmaWaitMs = csmaWaitMs.clamp(0, 10000);
    await audio.save();
    if (_disposed) return;
    if (txOnly) {
      if (next.amplitude != old.amplitude) audio.applyTxParams();
    } else if (next.sampleRate != old.sampleRate ||
        next.baud != old.baud ||
        next.markHz != old.markHz ||
        next.spaceHz != old.spaceHz ||
        next.txDelayMs != old.txDelayMs) {
      await audio.applyParams();
      if (_disposed) return;
      _repo.reloadUi();
    }
    _sync();
  }

  Future<AudioToggleResult> toggleLink({
    required Future<void> Function() beforeConnect,
  }) async {
    if (_disposed || _busy || !_supported) {
      return const AudioToggleResult(AudioToggleOutcome.ignored);
    }
    _busy = true;
    _sync();
    final audio = _repo.audio;
    if (audio.connected) {
      await audio.disconnect();
      if (_disposed) {
        return const AudioToggleResult(AudioToggleOutcome.ignored);
      }
      _repo.adoptDeviceLink(DeviceSources.audio, false);
      _repo.setConnStatus(ConnPhase.manual);
      _repo.reloadUi();
      _busy = false;
      _sync();
      return const AudioToggleResult(AudioToggleOutcome.disconnected);
    }
    await beforeConnect();
    if (_disposed) {
      return const AudioToggleResult(AudioToggleOutcome.ignored);
    }
    if (!await audio.requestPermissions()) {
      if (_disposed) {
        return const AudioToggleResult(AudioToggleOutcome.ignored);
      }
      _busy = false;
      _sync();
      return const AudioToggleResult(AudioToggleOutcome.permissionDenied);
    }
    if (_disposed) {
      return const AudioToggleResult(AudioToggleOutcome.ignored);
    }
    final ok = await audio.connect();
    if (_disposed) {
      return const AudioToggleResult(AudioToggleOutcome.ignored);
    }
    _repo.adoptDeviceLink(DeviceSources.audio, ok);
    _repo.setConnStatus(
      ok ? ConnPhase.audioConnected : ConnPhase.retryAudio,
      arg: ok ? '${audio.config.afsk.sampleRate}Hz' : audio.lastError,
      seconds: ok ? 0 : 8,
    );
    _repo.reloadUi();
    _busy = false;
    _sync();
    if (ok) return const AudioToggleResult(AudioToggleOutcome.connected);
    return AudioToggleResult(
      AudioToggleOutcome.failed,
      detail: audio.lastDetail,
    );
  }

  Future<AudioWavDecodeResult> decodeWavBytes(Uint8List bytes) async {
    if (_disposed || _busy) return const AudioWavDecodeResult();
    _busy = true;
    _sync();
    final res = await _repo.audio.decodeWavBytes(bytes);
    if (_disposed) return const AudioWavDecodeResult();
    _busy = false;
    _sync();
    return AudioWavDecodeResult(lines: res.$1, error: res.$2);
  }

  Future<AudioWavDecodeResult> decodeWavFile(String path) async {
    if (_disposed || _busy) return const AudioWavDecodeResult();
    _busy = true;
    _sync();
    final res = await _repo.audio.decodeWavFile(path);
    if (_disposed) return const AudioWavDecodeResult();
    _busy = false;
    _sync();
    return AudioWavDecodeResult(lines: res.$1, error: res.$2);
  }

  Future<AudioWavExportOutcome> exportWav({
    required String tnc2,
    required String typedPath,
    required String defaultFileName,
    required bool android,
  }) async {
    if (_disposed || _busy) {
      return const AudioWavExportOutcome(isOk: false);
    }
    _busy = true;
    _sync();
    final audio = _repo.audio;
    AudioWavExportOutcome outcome;
    if (!android && typedPath.isNotEmpty) {
      final err = await audio.encodeWavFile(typedPath, tnc2);
      outcome = err == null
          ? AudioWavExportOutcome(isOk: true, path: typedPath)
          : AudioWavExportOutcome(isOk: false, error: err);
    } else {
      final res = await audio.exportWav(tnc2, defaultFileName);
      outcome = AudioWavExportOutcome(
        isOk: res.isOk,
        path: res.path,
        error: res.error,
      );
    }
    if (_disposed) return outcome;
    _busy = false;
    _sync();
    return outcome;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
