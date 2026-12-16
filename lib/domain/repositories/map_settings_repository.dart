import 'package:flutter/foundation.dart';

abstract class MapSettingsRepository implements Listenable {
  String get mapType;
  bool get tileCacheOn;
  void setTileCacheOn(bool v);
  bool get offlineOnly;
  void setOfflineOnly(bool v);
  bool get trackLogOn;
  void setTrackLogOn(bool v);
}
