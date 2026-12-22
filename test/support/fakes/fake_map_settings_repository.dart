import 'package:aprslocus/data/repositories/map_settings_repository_impl.dart';

class FakeMapSettingsRepository extends MapSettingsRepositoryImpl {
  int setMapTypeCalls = 0;
  String? lastMapType;

  set mapType(String value) => loadMapType(value);

  @override
  bool tileCacheOn = true;

  @override
  bool offlineOnly = false;

  @override
  bool trackLogOn = false;

  @override
  void setMapType(String t) {
    setMapTypeCalls++;
    lastMapType = t;
    mapType = t;
    notifyListeners();
  }

  @override
  void setTileCacheOn(bool v) {
    tileCacheOn = v;
    notifyListeners();
  }

  @override
  void setOfflineOnly(bool v) {
    offlineOnly = v;
    notifyListeners();
  }

  @override
  void setTrackLogOn(bool v) {
    trackLogOn = v;
    notifyListeners();
  }
}
