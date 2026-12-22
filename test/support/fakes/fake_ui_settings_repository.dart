import 'package:aprslocus/domain/repositories/ui_settings_repository.dart';
import 'package:flutter/foundation.dart';

class FakeUiSettingsRepository extends ChangeNotifier
    implements UiSettingsRepository {
  final List<String> calls = <String>[];

  @override
  bool lowBatteryAsk = true;

  @override
  void setLowBatteryAsk(bool v) {
    lowBatteryAsk = v;
    calls.add('setLowBatteryAsk:$v');
    notifyListeners();
  }

  @override
  bool sensorAssist = true;

  @override
  void setSensorAssist(bool v) {
    sensorAssist = v;
    calls.add('setSensorAssist:$v');
    notifyListeners();
  }

  @override
  bool gpsDebugOn = false;

  @override
  void setGpsDebugOn(bool v) {
    gpsDebugOn = v;
    calls.add('setGpsDebugOn:$v');
    notifyListeners();
  }

  @override
  int autoStartMode = 0;

  @override
  void setAutoStartMode(int v) {
    autoStartMode = v;
    calls.add('setAutoStartMode:$v');
    notifyListeners();
  }

  @override
  String themeColor = '';

  @override
  void setThemeColor(String hex) {
    themeColor = hex;
    calls.add('setThemeColor:$hex');
    notifyListeners();
  }

  @override
  String uiMaterial = '';

  @override
  void setUiMaterial(String v) {
    uiMaterial = v;
    calls.add('setUiMaterial:$v');
    notifyListeners();
  }

  @override
  double uiScale = 1.0;

  @override
  void setUiScale(double v) {
    uiScale = v;
    calls.add('setUiScale:$v');
    notifyListeners();
  }

  @override
  String settingsLayout = 'list';

  @override
  void setSettingsLayout(String v) {
    final t = v == 'classic' ? 'classic' : 'list';
    settingsLayout = t;
    calls.add('setSettingsLayout:$t');
    notifyListeners();
  }

  @override
  String notifStyle = 'plain';

  @override
  void setNotifStyle(String v) {
    notifStyle = v;
    calls.add('setNotifStyle:$v');
    notifyListeners();
  }

  @override
  bool get notifLiveUpdates => notifStyle == 'live';

  @override
  String notifLiveText = 'default';

  @override
  void setNotifLiveText(String v) {
    notifLiveText = v;
    calls.add('setNotifLiveText:$v');
    notifyListeners();
  }

  @override
  bool autoPerfMode = true;

  @override
  void setAutoPerfMode(bool v) {
    autoPerfMode = v;
    calls.add('setAutoPerfMode:$v');
    notifyListeners();
  }

  @override
  bool devMode = false;

  @override
  void setDevMode(bool v) {
    devMode = v;
    calls.add('setDevMode:$v');
    notifyListeners();
  }

  @override
  bool labLandscape = false;

  @override
  void setLabLandscape(bool v) {
    labLandscape = v;
    calls.add('setLabLandscape:$v');
    notifyListeners();
  }

  @override
  String coordDatum = 'wgs84';

  @override
  void setCoordDatum(String v) {
    coordDatum = v;
    calls.add('setCoordDatum:$v');
    notifyListeners();
  }

  @override
  String coordFormat = 'dec';

  @override
  void setCoordFormat(String v) {
    coordFormat = v;
    calls.add('setCoordFormat:$v');
    notifyListeners();
  }

  @override
  bool mapCenterCoord = false;

  @override
  void setMapCenterCoord(bool v) {
    mapCenterCoord = v;
    calls.add('setMapCenterCoord:$v');
    notifyListeners();
  }

  @override
  bool onAirShowCard = true;

  @override
  void setOnAirShowCard(bool v) {
    onAirShowCard = v;
    calls.add('setOnAirShowCard:$v');
    notifyListeners();
  }

  @override
  bool mapLabelsAlways = false;

  @override
  void setMapLabelsAlways(bool v) {
    mapLabelsAlways = v;
    calls.add('setMapLabelsAlways:$v');
    notifyListeners();
  }

  @override
  int mapRecentHours = 6;

  @override
  void setMapRecentHours(int v) {
    mapRecentHours = v;
    calls.add('setMapRecentHours:$v');
    notifyListeners();
  }

  @override
  int heatLevel = 1;

  @override
  void setHeatLevel(int v) {
    heatLevel = v;
    calls.add('setHeatLevel:$v');
    notifyListeners();
  }

  @override
  int mapFollowMode = 0;

  @override
  void setMapFollowMode(int v) {
    final n = v.clamp(0, 2);
    mapFollowMode = n;
    calls.add('setMapFollowMode:$n');
    notifyListeners();
  }

  final Set<String> guideSeen = <String>{};

  @override
  bool isGuideSeen(String id) => guideSeen.contains(id);

  @override
  void markGuideSeen(String id) {
    if (!guideSeen.add(id)) return;
    calls.add('markGuideSeen:$id');
    notifyListeners();
  }

  @override
  void reloadUi() {
    calls.add('reloadUi');
    notifyListeners();
  }
}
