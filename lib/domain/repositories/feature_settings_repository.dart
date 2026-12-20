import 'package:flutter/foundation.dart';
import '../../utils/features.dart';
import '../settings/app_mode.dart';

abstract class FeatureSettingsRepository implements Listenable {
  AppMode get appMode;
  void setAppMode(AppMode m);
  List<String> get miniItems;
  bool miniHas(String id);
  void toggleMiniItem(String id);
  String get miniStyle;
  void setMiniStyle(String v);
  bool get liteMode;
  bool get lightMode;
  Set<String> get featuresOff;
  bool featureEnabled(AppFeature f);
  void setFeature(String id, bool v);
  bool get weatherEnabled;
  void setWeatherEnabled(bool v);
}
