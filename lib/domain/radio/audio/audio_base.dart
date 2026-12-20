library;

import 'dart:typed_data';

import '../../../model/device/audio_device.dart';
export '../../../model/device/audio_device.dart';

abstract class AudioTransport {
  Future<bool> get supported;

  bool get realtime;

  String get backendName;

  bool get capturing;

  bool get playing;

  void Function(Uint8List pcm16le)? onPcm;

  void Function(String status)? onStatus;

  void Function()? onClosed;

  void Function()? onPlaybackDone;

  Future<bool> requestPermissions();

  Future<String?> startCapture({required int sampleRate});

  Future<void> stopCapture();

  Future<String?> play(Uint8List pcm16le, {required int sampleRate});

  Future<void> stopPlayback();

  Future<void> dispose();


  void setOutputDevice(int id) {}

  void setInputDevice(int id) {}

  bool get supportsLoopback => false;

  void setInputLoopback(bool value) {}

  Future<List<AudioDevice>> listOutputDevices() async => const [];

  Future<List<AudioDevice>> listInputDevices() async => const [];
}
