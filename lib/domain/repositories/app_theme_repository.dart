import 'package:flutter/foundation.dart';

abstract class AppThemeRepository implements Listenable {
  bool get darkMode;
  set darkMode(bool v);
  void applySavedTheme();
  void persist();
  void notifyChanged();
}
