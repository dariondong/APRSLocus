import 'package:flutter/foundation.dart';

import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/app_theme_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/notice_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../domain/result.dart';
import '../../../model/custom_map_source.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class DisplaySettingsState {
  final bool darkMode;
  final bool weatherEnabled;
  final bool noticeBanner;
  final String themeColor;
  final String uiMaterial;
  final double uiScale;
  final bool autoPerfMode;
  final bool closeToTray;
  final String notifStyle;
  final bool notifLiveUpdates;
  final String notifLiveText;
  final String locale;
  final String coordFormat;
  final String coordDatum;
  final String mapType;
  final CustomMapSource? customMap;
  final bool mapCenterCoord;
  final bool onAirShowCard;
  final bool mapLabelsAlways;
  final int mapRecentHours;
  final int heatLevel;

  const DisplaySettingsState({
    this.darkMode = false,
    this.weatherEnabled = false,
    this.noticeBanner = false,
    this.themeColor = '',
    this.uiMaterial = '',
    this.uiScale = 1.0,
    this.autoPerfMode = true,
    this.closeToTray = true,
    this.notifStyle = 'plain',
    this.notifLiveUpdates = false,
    this.notifLiveText = 'default',
    this.locale = '',
    this.coordFormat = 'dec',
    this.coordDatum = 'wgs84',
    this.mapType = 'gaode',
    this.customMap,
    this.mapCenterCoord = false,
    this.onAirShowCard = true,
    this.mapLabelsAlways = false,
    this.mapRecentHours = 6,
    this.heatLevel = 1,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DisplaySettingsState &&
          other.darkMode == darkMode &&
          other.weatherEnabled == weatherEnabled &&
          other.noticeBanner == noticeBanner &&
          other.themeColor == themeColor &&
          other.uiMaterial == uiMaterial &&
          other.uiScale == uiScale &&
          other.autoPerfMode == autoPerfMode &&
          other.closeToTray == closeToTray &&
          other.notifStyle == notifStyle &&
          other.notifLiveUpdates == notifLiveUpdates &&
          other.notifLiveText == notifLiveText &&
          other.locale == locale &&
          other.coordFormat == coordFormat &&
          other.coordDatum == coordDatum &&
          other.mapType == mapType &&
          other.customMap == customMap &&
          other.mapCenterCoord == mapCenterCoord &&
          other.onAirShowCard == onAirShowCard &&
          other.mapLabelsAlways == mapLabelsAlways &&
          other.mapRecentHours == mapRecentHours &&
          other.heatLevel == heatLevel;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        darkMode,
        weatherEnabled,
        noticeBanner,
        themeColor,
        uiMaterial,
        uiScale,
        autoPerfMode,
        closeToTray,
        notifStyle,
        notifLiveUpdates,
        notifLiveText,
        locale,
        coordFormat,
        coordDatum,
        mapType,
        customMap,
        mapCenterCoord,
        onAirShowCard,
        mapLabelsAlways,
        mapRecentHours,
        heatLevel,
      ]);
}

class DisplaySettingsViewModel extends ViewModel<DisplaySettingsState> {
  DisplaySettingsViewModel({
    required AppThemeRepository theme,
    required UiSettingsRepository ui,
    required SystemUiRepository systemUi,
    required MapSettingsRepository mapSettings,
    required FeatureSettingsRepository feature,
    required NoticeRepository notice,
    required AppLifecycleRepository lifecycle,
    required LocationRepository location,
  })  : _theme = theme,
        _ui = ui,
        _systemUi = systemUi,
        _mapSettings = mapSettings,
        _feature = feature,
        _notice = notice,
        _lifecycle = lifecycle,
        _location = location,
        super(const DisplaySettingsState()) {
    notifDiagCommand = Command0<String>(_notifDiag);
    _sources = <Listenable>[
      theme,
      ui,
      mapSettings,
      feature,
      notice,
      lifecycle,
    ];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final AppThemeRepository _theme;
  final UiSettingsRepository _ui;
  final SystemUiRepository _systemUi;
  final MapSettingsRepository _mapSettings;
  final FeatureSettingsRepository _feature;
  final NoticeRepository _notice;
  final AppLifecycleRepository _lifecycle;
  final LocationRepository _location;
  late final List<Listenable> _sources;
  late final Command0<String> notifDiagCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = DisplaySettingsState(
      darkMode: _theme.darkMode,
      weatherEnabled: _feature.weatherEnabled,
      noticeBanner: _notice.noticeBanner,
      themeColor: _ui.themeColor,
      uiMaterial: _ui.uiMaterial,
      uiScale: _ui.uiScale,
      autoPerfMode: _ui.autoPerfMode,
      closeToTray: _lifecycle.closeToTray,
      notifStyle: _ui.notifStyle,
      notifLiveUpdates: _ui.notifLiveUpdates,
      notifLiveText: _ui.notifLiveText,
      locale: _systemUi.locale,
      coordFormat: _ui.coordFormat,
      coordDatum: _ui.coordDatum,
      mapType: _mapSettings.mapType,
      customMap: _mapSettings.customMap,
      mapCenterCoord: _ui.mapCenterCoord,
      onAirShowCard: _ui.onAirShowCard,
      mapLabelsAlways: _ui.mapLabelsAlways,
      mapRecentHours: _ui.mapRecentHours,
      heatLevel: _ui.heatLevel,
    );
    if (next == state) return;
    state = next;
  }

  void setDarkMode(bool v) {
    _theme.darkMode = v;
    _theme.applySavedTheme();
    _theme.persist();
    _theme.notifyChanged();
    _sync();
  }

  void setWeatherEnabled(bool v) {
    _feature.setWeatherEnabled(v);
    _sync();
  }

  void setNoticeBanner(bool v) {
    _notice.setNoticeBanner(v);
    _sync();
  }

  void setThemeColor(String hex) {
    _ui.setThemeColor(hex);
    _sync();
  }

  void setUiMaterial(String v) {
    _ui.setUiMaterial(v);
    _sync();
  }

  void setUiScale(double v) {
    _ui.setUiScale(v);
    _sync();
  }

  void setAutoPerfMode(bool v) {
    _ui.setAutoPerfMode(v);
    _sync();
  }

  void setCloseToTray(bool v) {
    _lifecycle.setCloseToTray(v);
    _sync();
  }

  void setNotifStyle(String v) {
    _ui.setNotifStyle(v);
    _sync();
  }

  void setNotifLiveText(String v) {
    _ui.setNotifLiveText(v);
    _sync();
  }

  void setLocale(String v) {
    _systemUi.setLocale(v);
    _sync();
  }

  void setCoordFormat(String v) {
    _ui.setCoordFormat(v);
    _sync();
  }

  void setCoordDatum(String v) {
    _ui.setCoordDatum(v);
    _sync();
  }

  void setMapType(String v) {
    _mapSettings.setMapType(v);
    _sync();
  }

  void setCustomMap(CustomMapSource? source) => _mapSettings.setCustomMap(source);

  void setMapCenterCoord(bool v) {
    _ui.setMapCenterCoord(v);
    _sync();
  }

  bool get onAirShowCard => state.onAirShowCard;

  void setOnAirShowCard(bool v) {
    _ui.setOnAirShowCard(v);
    _sync();
  }

  void setMapLabelsAlways(bool v) {
    _ui.setMapLabelsAlways(v);
    _sync();
  }

  void setMapRecentHours(int v) {
    _ui.setMapRecentHours(v);
    _sync();
  }

  void setHeatLevel(int v) {
    _ui.setHeatLevel(v);
    _sync();
  }

  void reloadUi() {
    _ui.reloadUi();
    _sync();
  }

  Future<Result<String>> _notifDiag() async {
    if (_disposed) return Error<String>(StateError('disposed'));
    try {
      final text = await _location.notifDiag(
        liveText: _ui.notifLiveText,
        dartRunning: _location.locRunning,
        dartStatus: _location.locStatus,
      );
      return Ok<String>(text);
    } catch (error, stackTrace) {
      return Error<String>(error, stackTrace);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    notifDiagCommand.dispose();
    super.dispose();
  }
}
