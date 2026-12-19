import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

class SatelliteSettings {
  final bool qsoOn;
  final String name;
  final int passIndex;
  final String tleText;
  final List<String> customTles;
  final String syncedAt;
  final bool mode;
  final String path;
  final String tone;
  final double upMhz;
  final double downMhz;
  final List<String> favorites;
  final bool autoDoppler;

  const SatelliteSettings({
    this.qsoOn = false,
    this.name = '',
    this.passIndex = 0,
    this.tleText = '',
    this.customTles = const [],
    this.syncedAt = '',
    this.mode = false,
    this.path = 'ARISS',
    this.tone = '',
    this.upMhz = 145.825,
    this.downMhz = 145.825,
    this.favorites = const [],
    this.autoDoppler = false,
  });
}

class SatelliteSettingsCodec {
  const SatelliteSettingsCodec._();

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

  static SatelliteSettings readFrom(PrefReader store) => SatelliteSettings(
        qsoOn: store.getBool('satQsoOn') ?? false,
        name: store.getString('satName') ?? '',
        passIndex: store.getInt('satPassIndex') ?? 0,
        tleText: store.getString('satTleText') ?? '',
        customTles: store.getStringList('satCustomTles') ?? const [],
        syncedAt: store.getString('satSyncedAt') ?? '',
        mode: store.getBool('satelliteMode') ?? false,
        path: store.getString('satPath') ?? 'ARISS',
        tone: store.getString('satTone') ?? '',
        upMhz: store.getDouble('satUpMhz') ?? 145.825,
        downMhz: store.getDouble('satDownMhz') ?? 145.825,
        favorites: store.getStringList('satFavorites') ?? const [],
        autoDoppler: store.getBool('satAutoDoppler') ?? false,
      );

  static Future<void> writeTo(
    PrefWriter store,
    SatelliteSettings settings,
  ) async {
    await store.setBool('satQsoOn', settings.qsoOn);
    await store.setString('satName', settings.name);
    await store.setInt('satPassIndex', settings.passIndex);
    await store.setString('satTleText', settings.tleText);
    await store.setStringList('satCustomTles', settings.customTles);
    await store.setString('satSyncedAt', settings.syncedAt);
    await store.setBool('satelliteMode', settings.mode);
    await store.setString('satPath', settings.path);
    await store.setString('satTone', settings.tone);
    await store.setDouble('satUpMhz', settings.upMhz);
    await store.setDouble('satDownMhz', settings.downMhz);
    await store.setStringList('satFavorites', settings.favorites);
    await store.setBool('satAutoDoppler', settings.autoDoppler);
  }
}
