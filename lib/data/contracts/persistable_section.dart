import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

/// 模块化偏好持久化段契约，由各独立 Repository 实现并注册到 [PreferencesCoordinator]。
abstract interface class PersistableSection {
  Future<void> load(PreferencesDao prefs);

  Future<void> save(PrefWriteCache writer);

  Future<void> resetToDefaults();
}
