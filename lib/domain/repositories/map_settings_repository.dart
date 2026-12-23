import 'package:flutter/foundation.dart';

import '../../model/custom_map_source.dart';

abstract class MapSettingsRepository implements Listenable {
  String get mapType;
  void setMapType(String t);
  CustomMapSource? get customMap;
  List<CustomMapSource> get customMaps;
  void saveCustomMaps(List<CustomMapSource> sources, {String? replaceId});
  void selectCustomMap(String id);
  void removeCustomMap(String id);
  bool get tileCacheOn;
  void setTileCacheOn(bool v);
  bool get offlineOnly;
  void setOfflineOnly(bool v);
  bool get trackLogOn;
  void setTrackLogOn(bool v);
}
