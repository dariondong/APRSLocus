library;

import '../audio/audio_base.dart';
import 'icom_lan_settings.dart';

export '../audio/audio_base.dart' show AudioDevice;

abstract class IcomLanLink implements AudioTransport {
  IcomLanConfig get config;

  bool get isReceiving;

  String get phaseLabel;

  List<String> get logs;

  String? validateConfig();

  @override
  bool get supportsLoopback => false;

  @override
  void setInputLoopback(bool value) {}
}
