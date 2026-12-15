library;

import 'dart:typed_data';

class AudioDevice {
  final int id;
  final String name;
  const AudioDevice(this.id, this.name);

  @override
  bool operator ==(Object other) => other is AudioDevice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

const int kAudioDeviceDefault = -1;

enum AudioBackend {
  auto('auto'),
  wasapi('wasapi'),
  winmm('winmm');

  const AudioBackend(this.wireName);
  final String wireName;

  static AudioBackend fromWire(Object? value) {
    final v = value?.toString();
    return values.firstWhere(
      (e) => e.wireName == v,
      orElse: () => AudioBackend.auto,
    );
  }
}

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
