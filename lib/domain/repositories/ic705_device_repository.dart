import 'package:flutter/foundation.dart';
import '../radio/link/contracts/audio_link_contract.dart';

abstract class Ic705DeviceRepository implements Listenable {
  AudioLinkContract get audio;
  Set<String> get enabledSources;
  bool ensureRfConsent([VoidCallback? then]);
  bool get isIcomLanTxMsg;
  Future<void> toggleIcomLan(bool on);
  Future<void> setTxIcomLan({bool forMsg = false});
  Future<void> toggleSource(String src, bool on);
  void adoptDeviceLink(String src, bool up);
  Future<String?> guardDeviceConnect(String src);
}
