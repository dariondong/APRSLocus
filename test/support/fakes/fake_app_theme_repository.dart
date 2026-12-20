import 'package:aprslocus/domain/repositories/app_theme_repository.dart';
import 'package:flutter/foundation.dart';

class FakeAppThemeRepository extends ChangeNotifier
    implements AppThemeRepository {
  @override
  bool darkMode = false;

  int applyCalls = 0;
  int persistCalls = 0;
  int notifyCalls = 0;

  @override
  void applySavedTheme() {
    applyCalls++;
  }

  @override
  void persist() {
    persistCalls++;
  }

  @override
  void notifyChanged() {
    notifyCalls++;
    notifyListeners();
  }
}
