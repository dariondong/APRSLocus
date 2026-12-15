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
