library;

import 'dart:typed_data';

import '../../../domain/radio/audio/audio_base.dart';
import 'audio_wasapi.dart';
import 'audio_winmm.dart';

class WindowsAudioTransport implements AudioTransport {
  WindowsAudioTransport({this.backend = AudioBackend.auto}) {
    _wire();
  }

  final AudioBackend backend;
  final WasapiAudio _wasapi = WasapiAudio();
  final WinmmAudio _winmm = WinmmAudio();

  AudioTransport? _active;
  int _inDev = kAudioDeviceDefault;
  int _outDev = kAudioDeviceDefault;
  bool _loopback = false;

  void _wire() {
    for (final t in <AudioTransport>[_wasapi, _winmm]) {
      t.onPcm = (b) => onPcm?.call(b);
      t.onStatus = (s) => onStatus?.call(s);
      t.onClosed = () => onClosed?.call();
      t.onPlaybackDone = () => onPlaybackDone?.call();
    }
  }

  @override
  void Function(Uint8List pcm16le)? onPcm;
  @override
  void Function(String status)? onStatus;
  @override
  void Function()? onClosed;
  @override
  void Function()? onPlaybackDone;

  @override
  bool get realtime => true;

  @override
  String get backendName {
    final active = _active;
    if (active != null) return active.backendName;
    if (backend == AudioBackend.winmm) return _winmm.backendName;
    if (backend == AudioBackend.wasapi) return _wasapi.backendName;
    return _wasapi.available ? _wasapi.backendName : _winmm.backendName;
  }

  @override
  bool get capturing => _active?.capturing ?? false;

  @override
  bool get playing => _active?.playing ?? false;

  @override
  Future<bool> get supported async {
    if (backend == AudioBackend.winmm) return _winmm.supported;
    if (await _wasapi.supported) return true;
    return backend == AudioBackend.auto && await _winmm.supported;
  }

  @override
  Future<bool> requestPermissions() async => true;

  @override
  bool get supportsLoopback => backend != AudioBackend.winmm;

  @override
  void setInputLoopback(bool value) {
    _loopback = value;
    _wasapi.setInputLoopback(value);
  }

  @override
  void setInputDevice(int id) {
    _inDev = id;
    _wasapi.setInputDevice(id);
    _winmm.setInputDevice(id);
  }

  @override
  void setOutputDevice(int id) {
    _outDev = id;
    _wasapi.setOutputDevice(id);
    _winmm.setOutputDevice(id);
  }

  Future<AudioTransport> _preferred() async {
    if (backend == AudioBackend.winmm) return _winmm;
    if (backend == AudioBackend.wasapi) return _wasapi;
    return await _wasapi.supported ? _wasapi : _winmm;
  }

  @override
  Future<List<AudioDevice>> listInputDevices() async {
    final t = await _preferred();
    t.setInputLoopback(_loopback);
    t.setInputDevice(_inDev);
    return t.listInputDevices();
  }

  @override
  Future<List<AudioDevice>> listOutputDevices() async {
    final t = await _preferred();
    t.setOutputDevice(_outDev);
    return t.listOutputDevices();
  }

  @override
  Future<String?> startCapture({required int sampleRate}) async {
    _wasapi
      ..setInputLoopback(_loopback)
      ..setInputDevice(_inDev)
      ..setOutputDevice(_outDev);
    _winmm
      ..setInputDevice(_inDev)
      ..setOutputDevice(_outDev);

    final preferWasapi =
        backend != AudioBackend.winmm && await _wasapi.supported;
    if (preferWasapi) {
      final err = await _wasapi.startCapture(sampleRate: sampleRate);
      if (err == null) {
        _active = _wasapi;
        return null;
      }
      if (backend == AudioBackend.wasapi) return err;
      if (_loopback) {
        return 'WASAPI 回环不可用（winmm 不支持回环）：$err';
      }
      onStatus?.call('WASAPI 打开失败，回退 winmm：$err');
    } else if (backend == AudioBackend.wasapi) {
      return 'wasapi-unavailable';
    }

    _active = _winmm;
    return _winmm.startCapture(sampleRate: sampleRate);
  }

  @override
  Future<void> stopCapture() async {
    await _wasapi.stopCapture();
    await _winmm.stopCapture();
  }

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async {
    var t = _active ?? await _preferred();
    final err = await t.play(pcm16le, sampleRate: sampleRate);
    if (err != null && identical(t, _wasapi) && backend == AudioBackend.auto) {
      onStatus?.call('WASAPI 播放失败，回退 winmm：$err');
      t = _winmm;
      _active = t;
      return t.play(pcm16le, sampleRate: sampleRate);
    }
    return err;
  }

  @override
  Future<void> stopPlayback() async {
    await _wasapi.stopPlayback();
    await _winmm.stopPlayback();
  }

  @override
  Future<void> dispose() async {
    await _wasapi.dispose();
    await _winmm.dispose();
  }
}

AudioTransport createWindowsAudio({AudioBackend backend = AudioBackend.auto}) =>
    WindowsAudioTransport(backend: backend);
