import 'package:aprslocus/domain/repositories/link_source_repository.dart';
import 'package:flutter/foundation.dart';

class FakeLinkSourceRepository extends ChangeNotifier
    implements LinkSourceRepository {
  int toggleCalls = 0;

  @override
  bool connected = false;

  @override
  bool connecting = false;

  @override
  bool usingTnc = false;

  @override
  bool usingAudio = false;

  @override
  bool isIcomLanTx = false;

  @override
  bool txSourceUp = false;

  @override
  bool readOnlyMode = false;

  @override
  Future<void> toggleConnect() async {
    toggleCalls++;
    connected = !connected;
    notifyListeners();
  }
}
