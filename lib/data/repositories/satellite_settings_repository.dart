import '../../domain/contracts/pref_access.dart';
import '../../domain/satellite/satellite_settings.dart';

class SatelliteSettingsRepository {
  SatelliteSettingsRepository(this._store);

  static const Set<String> prefKeys = {
    'satQsoOn',
    'satName',
    'satPassIndex',
    'satTleText',
    'satCustomTles',
    'satSyncedAt',
    'satelliteMode',
    'satPath',
    'satTone',
    'satUpMhz',
    'satDownMhz',
    'satFavorites',
    'satAutoDoppler',
  };

  final PrefAccess _store;

  SatelliteSettings read() => SatelliteSettings(
        qsoOn: _store.getBool('satQsoOn') ?? false,
        name: _store.getString('satName') ?? '',
        passIndex: _store.getInt('satPassIndex') ?? 0,
        tleText: _store.getString('satTleText') ?? '',
        customTles: _store.getStringList('satCustomTles') ?? const [],
        syncedAt: _store.getString('satSyncedAt') ?? '',
        mode: _store.getBool('satelliteMode') ?? false,
        path: _store.getString('satPath') ?? 'ARISS',
        tone: _store.getString('satTone') ?? '',
        upMhz: _store.getDouble('satUpMhz') ?? 145.825,
        downMhz: _store.getDouble('satDownMhz') ?? 145.825,
        favorites: _store.getStringList('satFavorites') ?? const [],
        autoDoppler: _store.getBool('satAutoDoppler') ?? false,
      );

  Future<void> write(SatelliteSettings settings) async {
    await _store.setBool('satQsoOn', settings.qsoOn);
    await _store.setString('satName', settings.name);
    await _store.setInt('satPassIndex', settings.passIndex);
    await _store.setString('satTleText', settings.tleText);
    await _store.setStringList('satCustomTles', settings.customTles);
    await _store.setString('satSyncedAt', settings.syncedAt);
    await _store.setBool('satelliteMode', settings.mode);
    await _store.setString('satPath', settings.path);
    await _store.setString('satTone', settings.tone);
    await _store.setDouble('satUpMhz', settings.upMhz);
    await _store.setDouble('satDownMhz', settings.downMhz);
    await _store.setStringList('satFavorites', settings.favorites);
    await _store.setBool('satAutoDoppler', settings.autoDoppler);
  }
}
