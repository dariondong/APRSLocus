library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';



import '../data/radio/audio/audio_link.dart';
import '../data/radio/audio/audio_export.dart';
import '../data/radio/audio/audio_file.dart';
import '../data/radio/icom/icom_lan_link.dart';
import '../utils/wav.dart';
import '../domain/radio/afsk_codec.dart';
import '../domain/radio/kiss_codec.dart';

class AudioStatus {
  AudioStatus._();

  static const String idle = 'idle';
  static const String connecting = 'connecting';
  static const String connected = 'connected';
  static const String closed = 'closed';
  static const String error = 'error';
  static const String unsupported = 'unsupported';
  static const String noPermission = 'no-permission';
}

enum AudioSource {
  device('device', '系统声卡（麦克风/喇叭）'),
  icomLan('ic705', 'IC-705 Wi-Fi（局域网直连）');

  const AudioSource(this.wireName, this.label);

  final String wireName;
  final String label;

  static AudioSource fromWire(String? value) => values.firstWhere(
        (s) => s.wireName == value,
        orElse: () => AudioSource.device,
      );
}

class AudioConfig {
  AfskParams afsk;

  String path;

  String toCall;

  int maxFrame;

  bool txEnabled;

  bool rfBeacon;

  bool autoAck;

  bool autoReconnect;

  int csmaWaitMs;

  int outDeviceId;

  int inDeviceId;

  AudioSource source;

  AudioBackend backend;

  bool inputLoopback;

  IcomLanConfig icomLan;

  AudioConfig({
    this.afsk = const AfskParams(),
    this.path = 'WIDE1-1,WIDE2-1',
    this.toCall = 'APALOC',
    this.maxFrame = 330,
    this.txEnabled = true,
    this.rfBeacon = false,
    this.autoAck = true,
    this.autoReconnect = true,
    this.csmaWaitMs = 3000,
    this.outDeviceId = kAudioDeviceDefault,
    this.inDeviceId = kAudioDeviceDefault,
    this.source = AudioSource.device,
    this.backend = AudioBackend.auto,
    this.inputLoopback = false,
    this.icomLan = const IcomLanConfig(host: '', username: '', password: ''),
  });

  Map<String, dynamic> toJson() => {
        'afsk': afsk.toJson(),
        'path': path,
        'toCall': toCall,
        'maxFrame': maxFrame,
        'txEnabled': txEnabled,
        'rfBeacon': rfBeacon,
        'autoAck': autoAck,
        'autoReconnect': autoReconnect,
        'csmaWaitMs': csmaWaitMs,
        'outDeviceId': outDeviceId,
        'inDeviceId': inDeviceId,
        'source': source.wireName,
        'backend': backend.wireName,
        'inputLoopback': inputLoopback,
        'icomLan': icomLan.toJson(),
      };

  static AudioConfig fromJson(Object? j) {
    if (j is! Map) return AudioConfig();
    int i(Object? v, int d) => v is num ? v.toInt() : d;
    bool b(Object? v, bool d) => v is bool ? v : d;
    return AudioConfig(
      afsk: AfskParams.fromJson(j['afsk']),
      path: j['path']?.toString() ?? 'WIDE1-1,WIDE2-1',
      toCall: j['toCall']?.toString() ?? 'APALOC',
      maxFrame: i(j['maxFrame'], 330).clamp(16, 512),
      txEnabled: b(j['txEnabled'], true),
      rfBeacon: b(j['rfBeacon'], false),
      autoAck: b(j['autoAck'], true),
      autoReconnect: b(j['autoReconnect'], true),
      csmaWaitMs: i(j['csmaWaitMs'], 3000).clamp(0, 10000),
      outDeviceId: i(j['outDeviceId'], kAudioDeviceDefault),
      inDeviceId: i(j['inDeviceId'], kAudioDeviceDefault),
      source: AudioSource.fromWire(j['source']?.toString()),
      backend: AudioBackend.fromWire(j['backend']),
      inputLoopback: b(j['inputLoopback'], false),
      icomLan: IcomLanConfig.fromJson(j['icomLan']),
    );
  }
}

class AudioLink {
  AudioLink({AudioTransport? transport})
      : _t = transport ?? createAudioTransport(),
        _injectedTransport = transport != null {
    _bindTransport();
    _rebuildModem();
  }

  AudioTransport _t;

  final bool _injectedTransport;

  AudioBackend _backendInUse = AudioBackend.auto;

  IcomLanLink? _icomLan;

  void _bindTransport() {
    _t.onPcm = _onPcm;
    _t.onStatus = (s) {
      if (_disposed) return;
      _log(s);
      onStateChanged?.call();
    };
    _t.onClosed = _onClosed;
    _t.onPlaybackDone = () {
      if (_disposed) return;
      _playing = false;
      _playDone?.complete();
      _playDone = null;
      onStateChanged?.call();
    };
  }

  AudioConfig config = AudioConfig();

  bool connecting = false;
  bool connected = false;

  String status = AudioStatus.idle;

  String lastDetail = '';
  String lastError = '';

  String get backendName => _t.backendName;

  bool get realtime => _t.realtime;

  int rxFrames = 0;
  int txFrames = 0;
  int rxBytes = 0;
  int txBytes = 0;
  DateTime? lastRxAt;
  DateTime? lastTxAt;

  int get badFrames => _demod.badFrameCount;

  int droppedDuringTx = 0;


  double lastTxPeak = 0;

  double lastTxSeconds = 0;

  int lastTxPreamble = 0;

  bool lastTxClipped = false;

  int get txPeakPercent => (lastTxPeak * 100).clamp(0, 100).round();

  final List<String> log = [];

  final ValueNotifier<double> levelNotifier = ValueNotifier<double>(0);

  int _levelAt = 0;

  void Function(String line)? onLine;
  void Function(List<int> frame)? onRawAprsFrame;

  void Function()? onClosed;
  void Function()? onSessionEnded;

  void Function()? onStateChanged;

  Future<bool> Function()? onTxKey;
  Future<void> Function()? onTxUnkey;

  bool get up => connected;

  AudioTransport get transport => _t;


  late AfskModulator _mod;
  late AfskDemodulator _demod;

  void _rebuildModem() {
    _mod = AfskModulator(config.afsk);
    _demod = AfskDemodulator(config.afsk);
  }

  double get level => _demod.level;

  double get peak => _demod.peak;

  bool get synced => _demod.synced;

  bool get channelBusy => connected && (_demod.level > 0.18 && _demod.synced);

  void _pushLevel() {
    if (_disposed || _levelNotifierDisposed) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _levelAt < 60) return;
    _levelAt = now;
    levelNotifier.value = level.clamp(0.0, 1.0);
  }

  bool get transmitting => _txActive;

  bool get playing => _playing;
  bool _txActive = false;
  bool _playing = false;
  bool _disposed = false;
  bool _levelNotifierDisposed = false;
  Future<void>? _disposeFuture;
  Future<void>? _disconnectFuture;
  Future<void>? _stopTxFuture;

  void _log(String s) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
    log.insert(0, '$ts  $s');
    if (log.length > 100) log.removeRange(100, log.length);
  }

  List<String> get logs => List.unmodifiable(log);


  Future<bool> supported() => _t.supported;

  Future<bool> requestPermissions() => _t.requestPermissions();

  bool get usingIcomLan => _t is IcomLanLink;

  IcomLanLink? get icomLanLink => _icomLan;

  Future<void> _selectTransport() async {
    if (_injectedTransport) return;
    final wantIcom = config.source == AudioSource.icomLan;
    if (wantIcom == usingIcomLan && _backendInUse == config.backend) {
      if (wantIcom) _syncIcomSampleRate();
      return;
    }
    await _t.dispose();
    _t = wantIcom
        ? createIcomLanLink(config: config.icomLan)
        : createAudioTransport(backend: config.backend);
    _backendInUse = config.backend;
    _icomLan = _t is IcomLanLink ? _t as IcomLanLink : null;
    _log(wantIcom
        ? '数据源切换为 IC-705 Wi-Fi（${config.icomLan.host}）'
        : '数据源切换回系统声卡（${_t.backendName}）');
    _bindTransport();
    if (wantIcom) _syncIcomSampleRate();
    _rebuildModem();
    onStateChanged?.call();
  }

  Future<void> rebuildTransport() async {
    if (_injectedTransport) return;
    final wasConnected = connected;
    await disconnect(manual: false);
    await _t.dispose();
    _t = config.source == AudioSource.icomLan
        ? createIcomLanLink(config: config.icomLan)
        : createAudioTransport(backend: config.backend);
    _backendInUse = config.backend;
    _icomLan = _t is IcomLanLink ? _t as IcomLanLink : null;
    _bindTransport();
    _rebuildModem();
    onStateChanged?.call();
    if (wasConnected) await connect();
  }

  void _syncIcomSampleRate() {
    const target = 12000;
    if (config.afsk.sampleRate == target) return;
    config.afsk = config.afsk.copyWith(sampleRate: target);
    _log('IC-705 音频固定 $target Hz，已同步 AFSK 采样率');
  }

  Future<bool> connect() async {
    if (_disposed) return false;
    if (connected) return true;
    await _selectTransport();
    if (_disposed) return false;
    if (!await _t.supported) {
      if (_disposed) return false;
      status = AudioStatus.unsupported;
      lastError = 'unsupported';
      _log('当前平台不支持实时音频（可用 WAV 文件模式）');
      onStateChanged?.call();
      return false;
    }
    if (!await _t.requestPermissions()) {
      if (_disposed) return false;
      status = AudioStatus.noPermission;
      lastError = 'no-permission';
      _log('缺少录音权限（RECORD_AUDIO）');
      onStateChanged?.call();
      return false;
    }
    if (_disposed) return false;
    connecting = true;
    status = AudioStatus.connecting;
    lastError = '';
    _log('打开音频采集 @${config.afsk.sampleRate}Hz（${_t.backendName}）…');
    onStateChanged?.call();
    _rebuildModem();
    _t.setInputLoopback(config.inputLoopback);
    _t.setInputDevice(config.inDeviceId);
    _t.setOutputDevice(config.outDeviceId);
    final err = await _t.startCapture(sampleRate: config.afsk.sampleRate);
    if (_disposed) return false;
    connecting = false;
    if (err != null) {
      connected = false;
      lastError = err;
      lastDetail = err;
      status = AudioStatus.error;
      _log('打开采集失败：$err');
      onStateChanged?.call();
      return false;
    }
    connected = true;
    status = AudioStatus.connected;
    _log('音频链路已建立（${_t.backendName} @${config.afsk.sampleRate}Hz）');
    onStateChanged?.call();
    return true;
  }

  Future<void> disconnect({bool manual = true}) {
    if (_disposed) return Future<void>.value();
    final f = _disconnectBody(manual: manual);
    _disconnectFuture = f;
    return f.whenComplete(() {
      if (identical(_disconnectFuture, f)) _disconnectFuture = null;
    });
  }

  Future<void> _disconnectBody({required bool manual}) async {
    if (_disposed) return;
    onSessionEnded?.call();
    connected = false;
    connecting = false;
    await _t.stopCapture();
    if (_disposed) return;
    await _t.stopPlayback();
    if (_disposed) return;
    _txQueue.clear();
    connected = false;
    connecting = false;
    _txActive = false;
    _playing = false;
    if (!_levelNotifierDisposed) levelNotifier.value = 0;
    status = AudioStatus.idle;
    if (manual) _log('已断开');
    onStateChanged?.call();
  }

  void _onClosed() {
    if (_disposed) return;
    if (!connected) return;
    connected = false;
    onSessionEnded?.call();
    status = AudioStatus.closed;
    if (!_levelNotifierDisposed) levelNotifier.value = 0;
    _log('音频采集被系统中断');
    onStateChanged?.call();
    onClosed?.call();
  }

  Future<bool> restart() async {
    _log('重启音频链路…');
    await disconnect(manual: false);
    await Future.delayed(const Duration(milliseconds: 200));
    return connect();
  }

  Future<void> applyParams({bool restartIfConnected = true}) async {
    _rebuildModem();
    if (connected && restartIfConnected) {
      await restart();
    }
    onStateChanged?.call();
  }

  void applyTxParams() {
    _mod = AfskModulator(config.afsk);
    onStateChanged?.call();
  }


  void _onPcm(Uint8List bytes) {
    if (_disposed) return;
    if (bytes.isEmpty) return;
    rxBytes += bytes.length;
    if (_txActive) {
      droppedDuringTx += bytes.length;
      return;
    }
    final frames = _demod.feedBytes(bytes);
    _pushLevel();
    for (final f in frames) {
      final tnc2 = Ax25.decodeToTnc2(f);
      if (tnc2 == null) {
        _log('丢弃非法 AX.25 帧（${f.length}B）');
        continue;
      }
      rxFrames++;
      lastRxAt = DateTime.now();
      onRawAprsFrame?.call(List<int>.of(f));
      onLine?.call(tnc2);
    }
    onStateChanged?.call();
  }


  final List<({List<int> frame, String preview, bool Function()? allowed})> _txQueue = [];
  bool _txRunning = false;
  Completer<void>? _playDone;

  String? sendTnc2(String tnc2) {
    final frame = Ax25.encodeTnc2(tnc2);
    if (frame == null) {
      lastError = 'bad-format';
      return lastError;
    }
    return sendAx25(frame, preview: tnc2);
  }

  String? sendAx25(List<int> frame,
      {String? preview, bool Function()? allowed}) {
    if (!connected) {
      lastError = 'not-connected';
      return lastError;
    }
    if (!config.txEnabled) {
      lastError = 'tx-disabled';
      return lastError;
    }
    if (config.maxFrame > 0 && frame.length > config.maxFrame) {
      lastError = 'frame-too-long';
      _log('帧过长 ${frame.length}B > ${config.maxFrame}B，未发送');
      onStateChanged?.call();
      return lastError;
    }
    if (_txQueue.length >= 16) {
      lastError = 'queue-full';
      _log('发射队列已满（16 条），丢弃本包');
      onStateChanged?.call();
      return lastError;
    }
    _txQueue.add((frame: List<int>.of(frame),
        preview: preview ?? Ax25.decodeToTnc2(frame) ?? '', allowed: allowed));
    lastError = '';
    unawaited(_pumpTx());
    return null;
  }

  Future<void> _pumpTx() async {
    if (_txRunning) return;
    _txRunning = true;
    try {
      while (_txQueue.isNotEmpty && connected && !_disposed) {
        final packet = _txQueue.removeAt(0);
        await _txOne(packet.frame, packet.preview, allowed: packet.allowed);
      }
    } finally {
      _txRunning = false;
      if (!_disposed) onStateChanged?.call();
    }
  }

  Future<void> _txOne(List<int> frame, String tnc2,
      {bool Function()? allowed}) async {
    if (_disposed || !connected || allowed?.call() == false) return;
    if (config.csmaWaitMs > 0 && channelBusy) {
      final deadline = DateTime.now().add(Duration(milliseconds: config.csmaWaitMs));
      while (channelBusy && connected && !_disposed &&
          DateTime.now().isBefore(deadline)) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      if (channelBusy) _log('信道持续占用，延后发射');
    }
    if (_disposed || !connected || allowed?.call() == false) return;
    final audio = _mod.modulate(frame);
    final pcm = Uint8List.view(audio.buffer, audio.offsetInBytes, audio.lengthInBytes);
    final seconds = audio.length / config.afsk.sampleRate;

    var peak = 0;
    for (final s in audio) {
      final v = s.abs();
      if (v > peak) peak = v;
    }
    lastTxPeak = peak / 32767.0;
    lastTxSeconds = seconds;
    lastTxPreamble = config.afsk.preambleFlags;
    lastTxClipped = lastTxPeak >= 0.999;
    _log('发射：${_trunc(tnc2)}'
        ' · ${seconds.toStringAsFixed(2)}s · 前导 $lastTxPreamble flag'
        ' · 峰值 $txPeakPercent%');
    if (lastTxClipped) {
      _log('⚠ 发射波形削顶：请把「输出幅度」调到 0.8 以下（削顶会产生谐波）');
    } else if (lastTxPeak < 0.15) {
      _log('⚠ 发射电平偏低：对方可能解不出，请调高「输出幅度」与设备音量');
    }

    var keyed = false;
    if (onTxKey != null) {
      keyed = await onTxKey!();
      if (!keyed) {
        lastError = 'ptt-failed';
        _log('发射中止：电台没有按下 PTT');
        onStateChanged?.call();
        return;
      }
    }
    if (_disposed) {
      if (keyed) await onTxUnkey?.call();
      return;
    }
    try {
      if (allowed?.call() == false) return;
      if (_disposed) return;
      _txActive = true;
      _playing = true;
      _playDone = Completer<void>();
      _t.setOutputDevice(config.outDeviceId);
      final err = await _t.play(pcm, sampleRate: config.afsk.sampleRate);
      if (_disposed) return;
      if (err != null) {
        lastError = err;
        _log('发射失败（$err）：${_trunc(tnc2)}');
        _txActive = false;
        _playing = false;
        _playDone = null;
        onStateChanged?.call();
        return;
      }
      txFrames++;
      txBytes += pcm.length;
      lastTxAt = DateTime.now();
      await _playDone?.future.timeout(
        Duration(milliseconds: (seconds * 1000).round() + 1500),
        onTimeout: () {},
      );
      if (_disposed) return;
      _txActive = false;
      _playing = false;
      _demod.reset();
      onStateChanged?.call();
    } finally {
      if (keyed) await onTxUnkey?.call();
    }
  }

  Future<void> stopTx() {
    if (_disposed) return Future<void>.value();
    final f = _stopTxBody();
    _stopTxFuture = f;
    return f.whenComplete(() {
      if (identical(_stopTxFuture, f)) _stopTxFuture = null;
    });
  }

  Future<void> _stopTxBody() async {
    _txQueue.clear();
    await _t.stopPlayback();
    if (_disposed) return;
    _txActive = false;
    _playing = false;
    onStateChanged?.call();
  }

  Future<void> dispose() {
    final existing = _disposeFuture;
    if (existing != null) return existing;
    final f = _disposeBody();
    _disposeFuture = f;
    return f;
  }

  Future<void> _disposeBody() async {
    if (_disposed) return;
    _disposed = true;
    onLine = null;
    onRawAprsFrame = null;
    onClosed = null;
    onSessionEnded = null;
    onStateChanged = null;
    onTxKey = null;
    onTxUnkey = null;
    _txQueue.clear();
    final done = _playDone;
    _playDone = null;
    if (done != null && !done.isCompleted) done.complete();
    connected = false;
    connecting = false;
    _txActive = false;
    _playing = false;
    _t.onPcm = null;
    _t.onStatus = null;
    _t.onClosed = null;
    _t.onPlaybackDone = null;
    final pendingDisconnect = _disconnectFuture;
    if (pendingDisconnect != null) {
      try {
        await pendingDisconnect;
      } catch (_) {}
    }
    final pendingStopTx = _stopTxFuture;
    if (pendingStopTx != null) {
      try {
        await pendingStopTx;
      } catch (_) {}
    }
    _icomLan = null;
    try {
      await _t.dispose();
    } catch (_) {}
    if (!_levelNotifierDisposed) {
      _levelNotifierDisposed = true;
      levelNotifier.value = 0;
      levelNotifier.dispose();
    }
  }


  Future<(List<String>, String?)> decodeWavFile(String path) async {
    final bytes = await readAudioFile(path);
    if (bytes == null) return (const <String>[], 'read-failed');
    return decodeWavBytes(Uint8List.fromList(bytes));
  }

  Future<(List<String>, String?)> decodeWavBytes(Uint8List bytes) async {
    final wav = Wav.decode(bytes);
    if (wav == null) return (const <String>[], 'bad-wav');
    final dem = AfskDemodulator(config.afsk.copyWith(sampleRate: wav.sampleRate));
    final out = <String>[];
    for (final f in dem.feed(wav.samples)) {
      final t = Ax25.decodeToTnc2(f);
      if (t != null) out.add(t);
    }
    return (out, null);
  }

  Future<(Uint8List?, String?)> encodeWavBytes(String tnc2) async {
    final frame = Ax25.encodeTnc2(tnc2);
    if (frame == null) return (null, 'bad-format');
    final audio = _mod.modulate(frame);
    final bytes = Wav.encode(audio, sampleRate: config.afsk.sampleRate);
    final (back, err) = await decodeWavBytes(bytes);
    if (err != null) return (null, err);
    final want = Ax25.decodeToTnc2(frame);
    if (back.length != 1 || back.first != want) {
      return (null, 'verify-failed');
    }
    return (bytes, null);
  }

  Future<AudioExportResult> exportWav(String tnc2, String filename) async {
    final (bytes, err) = await encodeWavBytes(tnc2);
    if (bytes == null) return AudioExportResult.fail(err ?? 'bad-format');
    return saveAudioBytes(filename, bytes);
  }

  Future<String?> encodeWavFile(String path, String tnc2) async {
    final (bytes, err) = await encodeWavBytes(tnc2);
    if (bytes == null) return err;
    return writeAudioFile(path, bytes);
  }


  static const _kConfig = 'audioConfigJson';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) config = AudioConfig.fromJson(jsonDecode(c));
    } catch (_) {}
    _rebuildModem();
  }

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kConfig, jsonEncode(config.toJson()));
    } catch (_) {}
  }
}

String _trunc(String s) => s.length <= 80 ? s : '${s.substring(0, 80)}…';
