import 'package:flutter/foundation.dart';

import '../../model/custom_map_source.dart';

abstract class MapSettingsRepository implements Listenable {
  String get mapType;
  void setMapType(String t);
  CustomMapSource? get customMap;
  void setCustomMap(CustomMapSource? source);
  bool get tileCacheOn;
  void setTileCacheOn(bool v);
  bool get offlineOnly;
  void setOfflineOnly(bool v);
  bool get trackLogOn;
  void setTrackLogOn(bool v);
}
