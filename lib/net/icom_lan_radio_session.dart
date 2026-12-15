
library;

import 'dart:typed_data';

import 'icom_lan_rx_session_engine.dart' show IcomLanSessionState;

abstract class IcomLanRadioSession {
  IcomLanSessionState get state;
  bool get isTransmitting;

  void start();
  void stop();

  bool transmitAudio(Uint8List pcm);

  void close([void Function()? onClosed]);
}
