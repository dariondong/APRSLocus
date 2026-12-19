import 'pref_reader.dart';
import 'pref_writer.dart';

abstract interface class PersistableSection {
  Set<String> get prefKeys;

  Future<void> load(PrefReader prefs);

  Future<void> save(PrefWriter writer);

  Future<void> resetToDefaults();
}
