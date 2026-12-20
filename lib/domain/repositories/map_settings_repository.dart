import 'package:flutter/foundation.dart';

abstract class MapSettingsRepository implements Listenable {
  String get mapType;
  void setMapType(String t);
  bool get tileCacheOn;
  void setTileCacheOn(bool v);
  bool get offlineOnly;
  void setOfflineOnly(bool v);
  bool get trackLogOn;
  void setTrackLogOn(bool v);
}
