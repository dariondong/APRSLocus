import 'package:flutter/foundation.dart';
import '../../domain/repositories/map_settings_repository.dart';
import '../contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

class MapSettingsRepositoryImpl extends ChangeNotifier
    implements MapSettingsRepository, PersistableSection {
  String _mapType = 'gaode';
  bool _tileCacheOn = true;
  bool _offlineOnly = false;
  bool _trackLogOn = false;
  double filterLat = 39.9042;
  double filterLng = 116.4074;
  int filterRadius = 300;
  bool filterFollow = true;

  @override
  String get mapType => _mapType;

  @override
  void setMapType(String t) {
    _mapType = t;
    notifyListeners();
  }

  @override
  bool get tileCacheOn => _tileCacheOn;

  @override
  void setTileCacheOn(bool v) {
    _tileCacheOn = v;
    notifyListeners();
  }

  @override
  bool get offlineOnly => _offlineOnly;

  @override
  void setOfflineOnly(bool v) {
    _offlineOnly = v;
    notifyListeners();
  }

  @override
  bool get trackLogOn => _trackLogOn;

  @override
  void setTrackLogOn(bool v) {
    if (_trackLogOn == v) return;
    _trackLogOn = v;
    notifyListeners();
  }

  void loadTrackLogOn(bool v) {
    _trackLogOn = v;
  }

  void loadMapType(String v) {
    _mapType = v;
  }

  void loadTileCacheOn(bool v) {
    _tileCacheOn = v;
  }

  void loadOfflineOnly(bool v) {
    _offlineOnly = v;
  }

  @override
  Set<String> get prefKeys => const {
        'trackLogOn',
        'mapType',
        'tileCacheOn',
        'offlineOnly',
        'filterLat',
        'filterLng',
        'filterRadius',
        'filterFollow',
      };

  @override
  Future<void> load(PreferencesDao prefs) async {
    _trackLogOn = prefs.getBool('trackLogOn') ?? _trackLogOn;
    _mapType = prefs.getString('mapType') ?? _mapType;
    _tileCacheOn = prefs.getBool('tileCacheOn') ?? _tileCacheOn;
    _offlineOnly = prefs.getBool('offlineOnly') ?? _offlineOnly;
    filterLat = prefs.getDouble('filterLat') ?? filterLat;
    filterLng = prefs.getDouble('filterLng') ?? filterLng;
    filterRadius = prefs.getInt('filterRadius') ?? filterRadius;
    filterFollow = prefs.getBool('filterFollow') ?? filterFollow;
  }

  @override
  Future<void> save(PrefWriteCache writer) async {
    await writer.setBool('trackLogOn', _trackLogOn);
    await writer.setString('mapType', _mapType);
    await writer.setBool('tileCacheOn', _tileCacheOn);
    await writer.setBool('offlineOnly', _offlineOnly);
    await writer.setDouble('filterLat', filterLat);
    await writer.setDouble('filterLng', filterLng);
    await writer.setInt('filterRadius', filterRadius);
    await writer.setBool('filterFollow', filterFollow);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    _mapType = 'gaode';
    _tileCacheOn = true;
    _offlineOnly = false;
    _trackLogOn = false;
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    filterFollow = true;
  }
}
