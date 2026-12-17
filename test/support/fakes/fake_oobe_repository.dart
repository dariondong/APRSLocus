import 'package:aprslocus/domain/repositories/oobe_repository.dart';
import 'package:flutter/foundation.dart';

class FakeOobeRepository extends ChangeNotifier implements OobeRepository {
  void publish() => notifyListeners();

  int completeCalls = 0;

  @override
  bool oobeDone = false;

  @override
  void completeOobe() {
    completeCalls++;
    oobeDone = true;
    notifyListeners();
  }
}
