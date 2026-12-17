import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:flutter/foundation.dart';

class FakeMapSettingsRepository extends ChangeNotifier
    implements MapSettingsRepository {
  int setMapTypeCalls = 0;
  String? lastMapType;

  @override
  String mapType = 'gaode';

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
