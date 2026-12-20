import '../../domain/contracts/key_value_store.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';
import '../../domain/satellite/satellite_settings.dart';

class SatelliteSettingsRepository {
  SatelliteSettingsRepository(this._store);

  static const Set<String> prefKeys = SatelliteSettingsCodec.prefKeys;

  final KeyValueStore _store;

  SatelliteSettings read() => SatelliteSettingsCodec.readFrom(_store);

  Future<void> write(SatelliteSettings settings) =>
      SatelliteSettingsCodec.writeTo(_store, settings);

  static SatelliteSettings readFrom(PrefReader store) =>
      SatelliteSettingsCodec.readFrom(store);

  static Future<void> writeTo(
    PrefWriter store,
    SatelliteSettings settings,
  ) =>
      SatelliteSettingsCodec.writeTo(store, settings);
}
