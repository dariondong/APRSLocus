import 'package:aprslocus/domain/repositories/feature_settings_repository.dart';
import 'package:aprslocus/domain/settings/app_mode.dart';
import 'package:aprslocus/utils/features.dart';
import 'package:flutter/foundation.dart';

class FakeFeatureSettingsRepository extends ChangeNotifier
    implements FeatureSettingsRepository {
  void publish() => notifyListeners();

  final List<String> calls = <String>[];

  @override
  AppMode appMode = AppMode.sheet;

  @override
  void setAppMode(AppMode m) {
    calls.add('setAppMode:${m.name}');
    appMode = m;
    notifyListeners();
  }

  @override
  List<String> miniItems = <String>['speed', 'beaconIn'];

  @override
  bool miniHas(String id) => miniItems.contains(id);

  @override
  void toggleMiniItem(String id) {
    if (!miniItems.remove(id)) miniItems.add(id);
    notifyListeners();
  }

  @override
  String miniStyle = 'standard';

  @override
  void setMiniStyle(String v) {
    miniStyle = v;
    notifyListeners();
  }

  @override
  bool liteMode = false;

  @override
  bool lightMode = false;

  @override
  final Set<String> featuresOff = <String>{};

  @override
  bool featureEnabled(AppFeature f) => !featuresOff.contains(f.id);

  @override
  void setFeature(String id, bool v) {
    calls.add('setFeature:$id:$v');
    if (v) {
      featuresOff.remove(id);
    } else {
      featuresOff.add(id);
    }
    notifyListeners();
  }

  @override
  bool weatherEnabled = false;

  @override
  void setWeatherEnabled(bool v) {
    calls.add('setWeatherEnabled:$v');
    weatherEnabled = v;
    notifyListeners();
  }
}
