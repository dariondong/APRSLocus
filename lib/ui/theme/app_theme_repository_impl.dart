import 'package:flutter/material.dart';
import '../../domain/repositories/app_theme_repository.dart';
import '../../domain/theme/theme_controller.dart';
import '../../domain/contracts/persistable_section.dart';
import 'theme.dart';
import 'theme_backdrop.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class AppThemeRepositoryImpl extends ChangeNotifier
    implements AppThemeRepository, PersistableSection {
  AppThemeRepositoryImpl({
    required UiMaterial Function() material,
    required UiLayout Function() layout,
    required bool Function() liteMode,
    required bool Function() lightMode,
    required Color? Function() primary,
    required void Function() onPersist,
    required void Function() onNotify,
  })  : _material = material,
        _layout = layout,
        _liteMode = liteMode,
        _lightMode = lightMode,
        _primary = primary,
        _onPersist = onPersist,
        _onNotify = onNotify;

  final UiMaterial Function() _material;
  final UiLayout Function() _layout;
  final bool Function() _liteMode;
  final bool Function() _lightMode;
  final Color? Function() _primary;
  final void Function() _onPersist;
  final void Function() _onNotify;
  bool _darkMode = false;

  @override
  bool get darkMode => _darkMode;

  @override
  set darkMode(bool v) {
    _darkMode = v;
  }

  @override
  void applySavedTheme() {
    C.material = _material();
    C.layout = _layout();
    C.liteMode = _liteMode();
    C.lightMode = _lightMode();
    ThemeController.instance.applyColors(
      isDark: _darkMode,
      legacyPrimary: _primary(),
    );
  }

  @override
  void persist() => _onPersist();

  @override
  void notifyChanged() {
    _onNotify();
    notifyListeners();
  }

  @override
  Set<String> get prefKeys => const {'darkMode'};

  @override
  Future<void> load(PrefReader prefs) async {
    loadDarkMode(prefs.getBool('darkMode') ?? _darkMode);
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('darkMode', _darkMode);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void setDarkMode(bool v) {
    _darkMode = v;
    applySavedTheme();
    persist();
    notifyChanged();
  }

  void loadDarkMode(bool v) {
    _darkMode = v;
  }

  void reset() {
    _darkMode = false;
  }
}
