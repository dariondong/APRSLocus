import 'package:flutter/foundation.dart';

abstract class MapSettingsRepository implements Listenable {
  String get mapType;
  bool get tileCacheOn;
  bool get offlineOnly;
  bool get trackLogOn;
  void setTrackLogOn(bool v);
}
