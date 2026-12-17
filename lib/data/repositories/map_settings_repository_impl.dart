import 'package:flutter/foundation.dart';
import '../../domain/repositories/map_settings_repository.dart';

class MapSettingsRepositoryImpl extends ChangeNotifier
    implements MapSettingsRepository {
  String _mapType = 'gaode';
  bool _tileCacheOn = true;
  bool _offlineOnly = false;
  bool _trackLogOn = false;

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

  void reset() {
    _mapType = 'gaode';
    _tileCacheOn = true;
    _offlineOnly = false;
    _trackLogOn = false;
  }
}
