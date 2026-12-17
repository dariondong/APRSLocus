import 'package:aprslocus/domain/repositories/system_ui_repository.dart';

class FakeSystemUiRepository implements SystemUiRepository {
  int unlockCalls = 0;
  int restoreCalls = 0;

  @override
  String locale = 'en';

  @override
  Future<void> unlockLandscape() {
    unlockCalls++;
    return Future<void>.value();
  }

  @override
  Future<void> restoreOrientation() {
    restoreCalls++;
    return Future<void>.value();
  }
}
