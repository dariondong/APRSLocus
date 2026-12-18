import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

abstract interface class PersistableSection {
  Set<String> get prefKeys;

  Future<void> load(PreferencesDao prefs);

  Future<void> save(PrefWriteCache writer);

  Future<void> resetToDefaults();
}
