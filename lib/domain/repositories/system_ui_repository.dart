abstract class SystemUiRepository {
  String get locale;
  Future<void> unlockLandscape();
  Future<void> restoreOrientation();
}
