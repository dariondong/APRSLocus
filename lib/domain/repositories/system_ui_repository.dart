abstract class SystemUiRepository {
  String get locale;
  void setLocale(String lang);
  Future<void> unlockLandscape();
  Future<void> restoreOrientation();
}
