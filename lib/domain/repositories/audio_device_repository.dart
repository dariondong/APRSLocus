import 'package:flutter/foundation.dart';
import '../../data/devices/audio_link.dart';
import '../radio/tnc/conn_phase.dart';

abstract class AudioDeviceRepository implements Listenable {
  AudioLink get audio;
  String get myCall;
  String get dataSource;
  bool get usingAudio;
  bool get audioDeviceOn;
  bool get isAudioDeviceTx;
  bool get isAudioDeviceTxMsg;
  Future<void> toggleAudioDevice(bool on);
  Future<void> setTxAudioDevice({bool forMsg = false});
  bool ensureRfConsent([VoidCallback? then]);
  void adoptDeviceLink(String src, bool up);
  void reloadUi();
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0});
}
