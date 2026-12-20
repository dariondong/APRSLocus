import 'package:flutter/foundation.dart';

import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/settings/app_mode.dart';
import '../../../domain/settings/mini_overlay_catalog.dart';
import '../../../utils/features.dart';
import '../../view_models/view_model.dart';

class FeatureState {
  final AppMode appMode;
  final List<String> miniItems;
  final String miniStyle;
  final bool liteMode;
  final bool lightMode;
  final Set<String> featuresOff;
  final Set<AppFeature> disabledFeatures;
  final bool weatherEnabled;

  const FeatureState({
    this.appMode = AppMode.sheet,
    this.miniItems = const <String>[],
    this.miniStyle = 'standard',
    this.liteMode = false,
    this.lightMode = false,
    this.featuresOff = const <String>{},
    this.disabledFeatures = const <AppFeature>{},
    this.weatherEnabled = false,
  });

  bool get modulesLocked => liteMode || lightMode;

  bool miniHas(String id) => miniItems.contains(id);

  bool featureEnabled(AppFeature feature) => !disabledFeatures.contains(feature);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureState &&
          other.appMode == appMode &&
          listEquals(other.miniItems, miniItems) &&
          other.miniStyle == miniStyle &&
          other.liteMode == liteMode &&
          other.lightMode == lightMode &&
          setEquals(other.featuresOff, featuresOff) &&
          setEquals(other.disabledFeatures, disabledFeatures) &&
          other.weatherEnabled == weatherEnabled;

  @override
  int get hashCode => Object.hash(
        appMode,
        Object.hashAll(miniItems),
        miniStyle,
        liteMode,
        lightMode,
        Object.hashAllUnordered(featuresOff),
        Object.hashAllUnordered(disabledFeatures),
        weatherEnabled,
      );
}

class FeatureViewModel extends ViewModel<FeatureState> {
  FeatureViewModel({required FeatureSettingsRepository features})
      : this._(features);

  FeatureViewModel._(this._features) : super(const FeatureState()) {
    _features.addListener(_sync);
    _sync();
  }

  final FeatureSettingsRepository _features;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final miniItems = List<String>.unmodifiable(<String>[
      for (final id in MiniOverlayCatalog.itemIds)
        if (_features.miniHas(id)) id,
      for (final id in _features.miniItems)
        if (!MiniOverlayCatalog.itemIds.contains(id) && _features.miniHas(id))
          id,
    ]);
    final disabledFeatures = Set<AppFeature>.unmodifiable(<AppFeature>{
      for (final f in AppFeature.values)
        if (!_features.featureEnabled(f)) f,
    });
    final next = FeatureState(
      appMode: _features.appMode,
      miniItems: miniItems,
      miniStyle: _features.miniStyle,
      liteMode: _features.liteMode,
      lightMode: _features.lightMode,
      featuresOff: Set<String>.unmodifiable(_features.featuresOff),
      disabledFeatures: disabledFeatures,
      weatherEnabled: _features.weatherEnabled,
    );
    if (next == state) return;
    state = next;
  }

  void setAppMode(AppMode mode) {
    if (_disposed) return;
    _features.setAppMode(mode);
    _sync();
  }

  void toggleMiniItem(String id) {
    if (_disposed) return;
    _features.toggleMiniItem(id);
    _sync();
  }

  void setMiniStyle(String style) {
    if (_disposed) return;
    _features.setMiniStyle(style);
    _sync();
  }

  void setFeature(String id, bool enabled) {
    if (_disposed) return;
    _features.setFeature(id, enabled);
    _sync();
  }

  void setWeatherEnabled(bool enabled) {
    if (_disposed) return;
    _features.setWeatherEnabled(enabled);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _features.removeListener(_sync);
    super.dispose();
  }
}
