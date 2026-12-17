import 'package:aprslocus/domain/repositories/audio_device_repository.dart';
import 'package:flutter/foundation.dart';

class FakeAudioDeviceRepository extends ChangeNotifier
    implements AudioDeviceRepository {
  final List<String> calls = <String>[];

  @override
  bool audioDeviceOn = false;

  @override
  bool isAudioDeviceTx = false;

  @override
  bool isAudioDeviceTxMsg = false;

  void publish() => notifyListeners();

  @override
  Future<void> toggleAudioDevice(bool on) async {
    calls.add('toggleAudioDevice:$on');
    audioDeviceOn = on;
    notifyListeners();
  }

  @override
  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    calls.add('setTxAudioDevice:$forMsg');
    if (forMsg) {
      isAudioDeviceTxMsg = true;
    } else {
      isAudioDeviceTx = true;
    }
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
