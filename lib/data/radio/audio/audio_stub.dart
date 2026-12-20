import 'dart:typed_data';

import '../../../domain/radio/audio/audio_base.dart';

class AudioStub implements AudioTransport {
  @override
  void setOutputDevice(int id) {}

  @override
  void setInputDevice(int id) {}

  @override
  bool get supportsLoopback => false;

  @override
  void setInputLoopback(bool value) {}

  @override
  Future<List<AudioDevice>> listOutputDevices() async => const [];

  @override
  Future<List<AudioDevice>> listInputDevices() async => const [];
  @override
  bool get realtime => false;

  @override
  String get backendName => 'unsupported';

  @override
  bool get capturing => false;

  @override
  bool get playing => false;

  @override
  void Function(Uint8List pcm16le)? onPcm;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function()? onPlaybackDone;

  @override
  Future<bool> get supported async => false;

  @override
  Future<bool> requestPermissions() async => false;

  @override
  Future<String?> startCapture({required int sampleRate}) async => 'unsupported';

  @override
  Future<void> stopCapture() async {}

  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async =>
      'unsupported';

  @override
  Future<void> stopPlayback() async {}

  @override
  Future<void> dispose() async {}
}

AudioTransport createAudioTransport(
        {AudioBackend backend = AudioBackend.auto}) =>
    AudioStub();
