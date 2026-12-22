import 'package:flutter/foundation.dart';

import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/subscription_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../../utils/features.dart';
import '../../view_models/view_model.dart';

class SettingsState {
  final String settingsLayout;
  final String myCall;
  final String mySymbol;
  final String myFullCall;
  final Set<AppFeature> disabledFeatures;
  final int subUnread;
  final AudioSource audioSource;
  final bool useSimLocation;
  final bool tncOn;
  final bool audioOn;
  final bool pkwdwplOn;
  final bool hasSources;
  final bool connected;
  final bool connecting;
  final String connInfo;

  const SettingsState({
    this.settingsLayout = 'list',
    this.myCall = '',
    this.mySymbol = '>',
    this.myFullCall = '',
    this.disabledFeatures = const <AppFeature>{},
    this.subUnread = 0,
    this.audioSource = AudioSource.device,
    this.useSimLocation = false,
    this.tncOn = false,
    this.audioOn = false,
    this.pkwdwplOn = false,
    this.hasSources = true,
    this.connected = false,
    this.connecting = false,
    this.connInfo = '',
  });

  bool featureEnabled(AppFeature feature) =>
      !disabledFeatures.contains(feature);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsState &&
          other.settingsLayout == settingsLayout &&
          other.myCall == myCall &&
          other.mySymbol == mySymbol &&
          other.myFullCall == myFullCall &&
          setEquals(other.disabledFeatures, disabledFeatures) &&
          other.subUnread == subUnread &&
          other.audioSource == audioSource &&
          other.useSimLocation == useSimLocation &&
          other.tncOn == tncOn &&
          other.audioOn == audioOn &&
          other.pkwdwplOn == pkwdwplOn &&
          other.hasSources == hasSources &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.connInfo == connInfo;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        settingsLayout,
        myCall,
        mySymbol,
        myFullCall,
        Object.hashAllUnordered(disabledFeatures),
        subUnread,
        audioSource,
        useSimLocation,
        tncOn,
        audioOn,
        pkwdwplOn,
        hasSources,
        connected,
        connecting,
        connInfo,
      ]);
}

class SettingsViewModel extends ViewModel<SettingsState> {
  SettingsViewModel({
    required UiSettingsRepository uiSettings,
    required IdentityRepository identity,
    required FeatureSettingsRepository feature,
    required SubscriptionRepository subscription,
    required LocationRepository location,
    required DeviceLinksRepository deviceLinks,
    required AprsIsRepository aprsIs,
    required LinkSourceRepository linkSource,
    required AppLifecycleRepository lifecycle,
  })  : _uiSettings = uiSettings,
        _identity = identity,
        _feature = feature,
        _subscription = subscription,
        _location = location,
        _deviceLinks = deviceLinks,
        _aprsIs = aprsIs,
        _linkSource = linkSource,
        _lifecycle = lifecycle,
        super(const SettingsState()) {
    _sources = <Listenable>{
      uiSettings,
      identity,
      feature,
      subscription,
      location,
      deviceLinks,
      aprsIs,
      linkSource,
      lifecycle,
    };
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final UiSettingsRepository _uiSettings;
  final IdentityRepository _identity;
  final FeatureSettingsRepository _feature;
  final SubscriptionRepository _subscription;
  final LocationRepository _location;
  final DeviceLinksRepository _deviceLinks;
  final AprsIsRepository _aprsIs;
  final LinkSourceRepository _linkSource;
  final AppLifecycleRepository _lifecycle;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final disabled = Set<AppFeature>.unmodifiable(<AppFeature>{
      for (final f in AppFeature.values)
        if (!_feature.featureEnabled(f)) f,
    });
    final next = SettingsState(
      settingsLayout: _uiSettings.settingsLayout,
      myCall: _identity.myCall,
      mySymbol: _identity.mySymbol,
      myFullCall: _identity.myFullCall,
      disabledFeatures: disabled,
      subUnread: _subscription.subUnread,
      audioSource: _deviceLinks.audio.config.source,
      useSimLocation: _location.useSimLocation,
      tncOn: _deviceLinks.tncOn,
      audioOn: _deviceLinks.audioOn,
      pkwdwplOn: _deviceLinks.pkwdwplOn,
      hasSources: _linkSource.enabledSources.isNotEmpty,
      connected: _aprsIs.connected,
      connecting: _linkSource.connecting,
      connInfo: _aprsIs.connInfo,
    );
    if (next == state) return;
    state = next;
  }

  void setSettingsLayout(String layout) {
    if (_disposed) return;
    _uiSettings.setSettingsLayout(layout);
    _sync();
  }

  Future<void> toggleConnect() async {
    if (_disposed) return;
    await _linkSource.toggleConnect();
    if (_disposed) return;
    _sync();
  }

  Future<void> shutdownForExit() async {
    if (_disposed) return;
    await _lifecycle.shutdownForExit();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
