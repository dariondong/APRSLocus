import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../domain/repositories/feature_settings_repository.dart';
import '../../domain/repositories/system_ui_repository.dart';
import '../../domain/repositories/ui_settings_repository.dart';
import '../../domain/settings/app_mode.dart';
import '../../domain/settings/mini_overlay_catalog.dart';
import '../../model/ui_material.dart';
import '../../utils/coord_format.dart';
import '../../utils/features.dart';
import '../../utils/perf_guard.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

abstract interface class UiSettingsLegacyPort {
  bool get satelliteMode;
  set satelliteMode(bool v);

  bool get lowBatteryAsk;
  void setLowBatteryAsk(bool v);

  int get autoStartMode;
  void setAutoStartMode(int v);

  String get notifStyle;
  void setNotifStyle(String v);
  bool get notifLiveUpdates;
  String get notifLiveText;
  void setNotifLiveText(String v);

  bool isGuideSeen(String id);
  void markGuideSeen(String id);
}

class UiSettingsRepositoryImpl
    with ChangeNotifier
    implements
        UiSettingsRepository,
        FeatureSettingsRepository,
        SystemUiRepository,
        PersistableSection {
  UiSettingsRepositoryImpl({
    required UiSettingsLegacyPort legacy,
    VoidCallback? onPersist,
    VoidCallback? onChanged,
    VoidCallback? onApplyTheme,
    VoidCallback? onUpdateNotification,
    void Function(String lang)? onLocaleChanged,
    void Function(bool bad)? onPerfModeChanged,
    void Function(bool v)? onSensorAssistChanged,
    void Function(String hex)? onThemeColorChanged,
  }) : _legacy = legacy,
       _onPersist = onPersist,
       _onChanged = onChanged,
       _onApplyTheme = onApplyTheme,
       _onUpdateNotification = onUpdateNotification,
       _onLocaleChanged = onLocaleChanged,
       _onPerfModeChanged = onPerfModeChanged,
       _onSensorAssistChanged = onSensorAssistChanged,
       _onThemeColorChanged = onThemeColorChanged;

  final UiSettingsLegacyPort _legacy;
  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;
  final VoidCallback? _onApplyTheme;
  final VoidCallback? _onUpdateNotification;
  final void Function(String lang)? _onLocaleChanged;
  final void Function(bool bad)? _onPerfModeChanged;
  final void Function(bool v)? _onSensorAssistChanged;
  final void Function(String hex)? _onThemeColorChanged;

  @override
  String locale = '';

  @override
  String uiMaterial = '';

  String uiLayout = '';

  @override
  bool liteMode = false;

  @override
  bool lightMode = false;

  @override
  double uiScale = 1.0;

  @override
  String settingsLayout = 'list';

  @override
  String coordDatum = 'wgs84';

  @override
  String coordFormat = 'dec';

  @override
  bool mapCenterCoord = false;

  @override
  bool onAirShowCard = true;

  @override
  bool weatherEnabled = true;

  bool closeToTray = true;

  @override
  bool labLandscape = false;

  @override
  List<String> miniItems = <String>['speed', 'beaconIn'];

  @override
  String miniStyle = 'standard';

  @override
  final Set<String> featuresOff = <String>{};

  @override
  bool autoPerfMode = true;

  int reloadTick = 0;

  @override
  bool devMode = false;

  @override
  bool sensorAssist = true;

  @override
  String themeColor = '';

  Color? get themeColorValue {
    final h = themeColor.trim().replaceAll('#', '');
    if (h.length != 6) return null;
    final v = int.tryParse(h, radix: 16);
    if (v == null) return null;
    return Color(0xFF000000 | v);
  }

  @override
  int heatLevel = 1;

  @override
  bool mapLabelsAlways = false;

  @override
  int mapRecentHours = 6;

  @override
  int mapFollowMode = 0;

  final PerfGuard _perfGuard = PerfGuard();
  TimingsCallback? _timingsCallback;
  bool _disposed = false;

  static const List<String> kMiniItemIds = MiniOverlayCatalog.itemIds;
  static const List<String> kMiniStyles = MiniOverlayCatalog.styles;

  UiMaterial get uiMaterialValue => uiMaterialOf(uiMaterial);
  UiLayout get uiLayoutValue => uiLayoutOf(uiLayout);

  void _emitChanged({bool persist = true}) {
    if (persist) _onPersist?.call();
    notifyListeners();
    _onChanged?.call();
  }

  void startPerfGuard() {
    if (_timingsCallback != null) return;
    _timingsCallback = _onFrameTimings;
    SchedulerBinding.instance.addTimingsCallback(_timingsCallback!);
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (_disposed || !autoPerfMode) return;
    var changed = false;
    final now = DateTime.now();
    for (final t in timings) {
      final ms = t.totalSpan.inMicroseconds / 1000.0;
      if (_perfGuard.add(ms, now)) changed = true;
    }
    if (!changed) return;
    _onPerfModeChanged?.call(_perfGuard.bad);
    _emitChanged(persist: false);
  }

  @override
  void setAutoPerfMode(bool v) {
    if (autoPerfMode == v) return;
    autoPerfMode = v;
    if (!v) {
      _perfGuard.reset();
      _onPerfModeChanged?.call(false);
    }
    _emitChanged();
  }

  @override
  void setLocale(String lang) {
    locale = lang;
    _onLocaleChanged?.call(lang);
    _emitChanged();
  }

  @override
  void setUiMaterial(String v) {
    final n = uiMaterialOf(v);
    uiMaterial = uiMaterialName(n);
    _onApplyTheme?.call();
    _emitChanged();
  }

  void setUiLayout(String v) {
    uiLayout = uiLayoutName(uiLayoutOf(v));
    _legacy.satelliteMode = false;
    liteMode = false;
    lightMode = false;
    _onApplyTheme?.call();
    _emitChanged();
  }

  @override
  AppMode get appMode {
    if (_legacy.satelliteMode) return AppMode.satellite;
    if (liteMode) return AppMode.lite;
    if (lightMode) return AppMode.light;
    return uiLayoutValue == UiLayout.sheet ? AppMode.sheet : AppMode.classic;
  }

  @override
  void setAppMode(AppMode m) {
    if (m == appMode) return;
    if (m == AppMode.classic) {
      _legacy.satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.classic);
    } else if (m == AppMode.sheet) {
      _legacy.satelliteMode = false;
      liteMode = false;
      lightMode = false;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else if (m == AppMode.lite) {
      _legacy.satelliteMode = false;
      lightMode = false;
      liteMode = true;
    } else if (m == AppMode.light) {
      _legacy.satelliteMode = false;
      liteMode = false;
      lightMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    } else {
      liteMode = false;
      lightMode = false;
      _legacy.satelliteMode = true;
      uiLayout = uiLayoutName(UiLayout.sheet);
    }
    _onApplyTheme?.call();
    _emitChanged();
    _onUpdateNotification?.call();
  }

  void enterSatelliteMode() {
    liteMode = false;
    lightMode = false;
    uiLayout = uiLayoutName(UiLayout.sheet);
  }

  void setLiteMode(bool v) {
    if (liteMode == v) return;
    liteMode = v;
    if (v) {
      _legacy.satelliteMode = false;
      lightMode = false;
    }
    _onApplyTheme?.call();
    _emitChanged();
  }

  bool featureOn(String id) =>
      !liteMode && !lightMode && !featuresOff.contains(id);

  @override
  bool featureEnabled(AppFeature f) => featureOn(f.id);

  @override
  void setFeature(String id, bool on) {
    if (appFeatureById(id) == null) return;
    final changed = on ? featuresOff.remove(id) : featuresOff.add(id);
    if (!changed) return;
    _emitChanged();
  }

  @override
  void setWeatherEnabled(bool v) {
    weatherEnabled = v;
    _emitChanged();
  }

  void setCloseToTray(bool v) {
    if (closeToTray == v) return;
    closeToTray = v;
    _emitChanged();
  }

  @override
  void setUiScale(double v) {
    uiScale = v.clamp(0.85, 1.3);
    _emitChanged();
  }

  @override
  void setSettingsLayout(String v) {
    final t = v == 'classic' ? 'classic' : 'list';
    if (settingsLayout == t) return;
    settingsLayout = t;
    _emitChanged();
  }

  @override
  void reloadUi() {
    reloadTick++;
    _emitChanged();
  }

  @override
  void setCoordDatum(String v) {
    if (coordDatum == v) return;
    coordDatum = v;
    _emitChanged();
  }

  @override
  void setCoordFormat(String v) {
    final n = coordFormatName(coordFormatOf(v));
    if (coordFormat == n) return;
    coordFormat = n;
    _emitChanged();
  }

  @override
  void setMapCenterCoord(bool v) {
    if (mapCenterCoord == v) return;
    mapCenterCoord = v;
    _emitChanged();
  }

  @override
  void setOnAirShowCard(bool v) {
    if (onAirShowCard == v) return;
    onAirShowCard = v;
    _emitChanged();
  }

  @override
  void setDevMode(bool v) {
    if (devMode == v) return;
    devMode = v;
    _emitChanged(persist: false);
  }

  @override
  void setLabLandscape(bool v) {
    if (labLandscape == v) return;
    labLandscape = v;
    _emitChanged();
    applyOrientation();
  }

  Future<void> applyOrientation() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations(
        labLandscape
            ? [
                DeviceOrientation.portraitUp,
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : [DeviceOrientation.portraitUp],
      );
    } catch (_) {}
  }

  @override
  Future<void> unlockLandscape() async {
    if (kIsWeb) return;
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (_) {}
  }

  @override
  Future<void> restoreOrientation() => applyOrientation();

  @override
  bool miniHas(String id) => miniItems.contains(id);

  @override
  void toggleMiniItem(String id) {
    if (!kMiniItemIds.contains(id)) return;
    if (miniItems.contains(id)) {
      miniItems.remove(id);
    } else {
      miniItems.add(id);
      miniItems.sort(
        (a, b) => kMiniItemIds.indexOf(a).compareTo(kMiniItemIds.indexOf(b)),
      );
    }
    _emitChanged();
  }

  @override
  void setMiniStyle(String v) {
    if (!kMiniStyles.contains(v) || miniStyle == v) return;
    miniStyle = v;
    _emitChanged();
  }

  @override
  void setSensorAssist(bool v) {
    if (sensorAssist == v) return;
    sensorAssist = v;
    _onSensorAssistChanged?.call(v);
    _emitChanged();
  }

  @override
  bool get gpsDebugOn => _gpsDebugOn;
  bool _gpsDebugOn = false;

  @override
  void setGpsDebugOn(bool v) {
    if (_gpsDebugOn == v) return;
    _gpsDebugOn = v;
    _emitChanged();
  }

  @override
  void setThemeColor(String hex) {
    final v = hex.trim().replaceAll('#', '').toUpperCase();
    themeColor = v;
    _onThemeColorChanged?.call(v);
    _emitChanged();
  }

  @override
  void setHeatLevel(int v) {
    heatLevel = v.clamp(0, 2);
    _emitChanged();
  }

  @override
  void setMapLabelsAlways(bool v) {
    mapLabelsAlways = v;
    _emitChanged();
  }

  @override
  void setMapRecentHours(int v) {
    final n = v < 0 ? 0 : (v > 72 ? 72 : v);
    if (mapRecentHours == n) return;
    mapRecentHours = n;
    _emitChanged();
  }

  @override
  void setMapFollowMode(int v) {
    final n = v.clamp(0, 2);
    if (mapFollowMode == n) return;
    mapFollowMode = n;
    _emitChanged();
  }

  @override
  bool get lowBatteryAsk => _legacy.lowBatteryAsk;
  @override
  void setLowBatteryAsk(bool v) => _legacy.setLowBatteryAsk(v);
  @override
  int get autoStartMode => _legacy.autoStartMode;
  @override
  void setAutoStartMode(int v) => _legacy.setAutoStartMode(v);
  @override
  String get notifStyle => _legacy.notifStyle;
  @override
  void setNotifStyle(String v) => _legacy.setNotifStyle(v);
  @override
  bool get notifLiveUpdates => _legacy.notifLiveUpdates;
  @override
  String get notifLiveText => _legacy.notifLiveText;
  @override
  void setNotifLiveText(String v) => _legacy.setNotifLiveText(v);
  @override
  bool isGuideSeen(String id) => _legacy.isGuideSeen(id);
  @override
  void markGuideSeen(String id) => _legacy.markGuideSeen(id);

  @override
  Set<String> get prefKeys => const {
    'closeToTray',
    'coordDatum',
    'coordFormat',
    'mapCenterCoord',
    'onAirShowCard',
    'weatherEnabled',
    'locale',
    'uiScale',
    'settingsLayout',
    'uiMaterial',
    'uiLayout',
    'liteMode',
    'lightMode',
    'featuresOff',
    'autoPerfMode',
    'labLandscape',
    'miniItems',
    'miniStyle',
    'sensorAssist',
    'gpsDebugOn',
    'themeColor',
    'heatLevel',
    'mapLabelsAlways',
    'mapRecentHours',
    'mapFollowMode',
  };

  @override
  Future<void> load(PrefReader prefs) async {
    closeToTray = prefs.getBool('closeToTray') ?? closeToTray;
    coordDatum = prefs.getString('coordDatum') ?? coordDatum;
    coordFormat = coordFormatName(
      coordFormatOf(prefs.getString('coordFormat') ?? coordFormat),
    );
    mapCenterCoord = prefs.getBool('mapCenterCoord') ?? mapCenterCoord;
    onAirShowCard = prefs.getBool('onAirShowCard') ?? onAirShowCard;
    weatherEnabled = prefs.getBool('weatherEnabled') ?? weatherEnabled;
    locale = prefs.getString('locale') ?? locale;
    uiScale = prefs.getDouble('uiScale') ?? uiScale;
    settingsLayout = (prefs.getString('settingsLayout') == 'classic')
        ? 'classic'
        : 'list';
    uiMaterial = uiMaterialName(
      uiMaterialOf(prefs.getString('uiMaterial') ?? uiMaterial),
    );
    uiLayout = uiLayoutName(
      uiLayoutOf(prefs.getString('uiLayout') ?? uiLayout),
    );
    liteMode = prefs.getBool('liteMode') ?? liteMode;
    lightMode = prefs.getBool('lightMode') ?? lightMode;
    featuresOff
      ..clear()
      ..addAll(
        (prefs.getStringList('featuresOff') ?? const <String>[]).where(
          (id) => appFeatureById(id) != null,
        ),
      );
    autoPerfMode = prefs.getBool('autoPerfMode') ?? autoPerfMode;
    if (!autoPerfMode) {
      _perfGuard.reset();
      _onPerfModeChanged?.call(false);
    }
    labLandscape = prefs.getBool('labLandscape') ?? labLandscape;
    final miniRaw = prefs.getStringList('miniItems');
    if (miniRaw != null) {
      miniItems = <String>[];
      for (final id in miniRaw) {
        if (kMiniItemIds.contains(id) && !miniItems.contains(id)) {
          miniItems.add(id);
        }
      }
      miniItems.sort(
        (a, b) => kMiniItemIds.indexOf(a).compareTo(kMiniItemIds.indexOf(b)),
      );
    }
    final miniSt = prefs.getString('miniStyle');
    if (miniSt != null && kMiniStyles.contains(miniSt)) miniStyle = miniSt;
    sensorAssist = prefs.getBool('sensorAssist') ?? sensorAssist;
    _gpsDebugOn = prefs.getBool('gpsDebugOn') ?? _gpsDebugOn;
    themeColor = prefs.getString('themeColor') ?? themeColor;
    heatLevel = (prefs.getInt('heatLevel') ?? heatLevel).clamp(0, 2);
    mapLabelsAlways = prefs.getBool('mapLabelsAlways') ?? mapLabelsAlways;
    mapRecentHours = prefs.getInt('mapRecentHours') ?? mapRecentHours;
    mapFollowMode = (prefs.getInt('mapFollowMode') ?? mapFollowMode).clamp(
      0,
      2,
    );
    _onLocaleChanged?.call(locale);
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('closeToTray', closeToTray);
    await writer.setString('coordDatum', coordDatum);
    await writer.setString('coordFormat', coordFormat);
    await writer.setBool('mapCenterCoord', mapCenterCoord);
    await writer.setBool('onAirShowCard', onAirShowCard);
    await writer.setBool('weatherEnabled', weatherEnabled);
    await writer.setString('locale', locale);
    await writer.setDouble('uiScale', uiScale);
    await writer.setString('settingsLayout', settingsLayout);
    await writer.setString('uiMaterial', uiMaterial);
    await writer.setString('uiLayout', uiLayout);
    await writer.setBool('liteMode', liteMode);
    await writer.setBool('lightMode', lightMode);
    await writer.setStringList('featuresOff', featuresOff.toList()..sort());
    await writer.setBool('autoPerfMode', autoPerfMode);
    await writer.setBool('labLandscape', labLandscape);
    await writer.setStringList('miniItems', miniItems);
    await writer.setString('miniStyle', miniStyle);
    await writer.setBool('sensorAssist', sensorAssist);
    await writer.setBool('gpsDebugOn', _gpsDebugOn);
    await writer.setString('themeColor', themeColor);
    await writer.setInt('heatLevel', heatLevel);
    await writer.setBool('mapLabelsAlways', mapLabelsAlways);
    await writer.setInt('mapRecentHours', mapRecentHours);
    await writer.setInt('mapFollowMode', mapFollowMode);
  }

  @override
  Future<void> resetToDefaults() async {
    closeToTray = true;
    coordDatum = 'wgs84';
    coordFormat = 'dec';
    mapCenterCoord = false;
    onAirShowCard = true;
    weatherEnabled = true;
    locale = '';
    uiScale = 1.0;
    settingsLayout = 'list';
    uiMaterial = '';
    uiLayout = '';
    liteMode = false;
    lightMode = false;
    featuresOff.clear();
    autoPerfMode = true;
    labLandscape = false;
    miniItems = <String>['speed', 'beaconIn'];
    miniStyle = 'standard';
    sensorAssist = true;
    _gpsDebugOn = false;
    themeColor = '';
    heatLevel = 1;
    mapLabelsAlways = false;
    mapRecentHours = 6;
    mapFollowMode = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_timingsCallback != null) {
      SchedulerBinding.instance.removeTimingsCallback(_timingsCallback!);
      _timingsCallback = null;
    }
    super.dispose();
  }
}
