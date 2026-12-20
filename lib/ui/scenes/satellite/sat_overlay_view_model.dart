import 'package:flutter/foundation.dart';

import '../../../domain/position/position_source.dart';
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_status_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/satellite.dart';
import '../../view_models/view_model.dart';

class SatOverlayState {
  final bool isDisposed;
  final bool satelliteMode;
  final bool usingRf;
  final bool connected;
  final bool myPositionReportable;
  final String satName;
  final SatPass? satPickedPass;
  final Tle? satSelected;
  final double satUpMhz;
  final double satDownMhz;
  final String satTone;
  final String myFullCall;
  final String miniStyle;
  final List<String> miniItems;
  final double? myLat;
  final double? myLng;
  final bool myHasFix;
  final double? mySpeed;
  final double? myCourse;
  final double? myAlt;
  final String myGrid;
  final int battery;
  final int? myHr;
  final String nextBeaconIn;

  const SatOverlayState({
    this.isDisposed = false,
    this.satelliteMode = false,
    this.usingRf = false,
    this.connected = false,
    this.myPositionReportable = false,
    this.satName = '',
    this.satPickedPass,
    this.satSelected,
    this.satUpMhz = 145.825,
    this.satDownMhz = 145.825,
    this.satTone = '',
    this.myFullCall = '',
    this.miniStyle = 'standard',
    this.miniItems = const <String>[],
    this.myLat,
    this.myLng,
    this.myHasFix = false,
    this.mySpeed,
    this.myCourse,
    this.myAlt,
    this.myGrid = '--',
    this.battery = -1,
    this.myHr,
    this.nextBeaconIn = '--',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SatOverlayState &&
          other.isDisposed == isDisposed &&
          other.satelliteMode == satelliteMode &&
          other.usingRf == usingRf &&
          other.connected == connected &&
          other.myPositionReportable == myPositionReportable &&
          other.satName == satName &&
          other.satPickedPass == satPickedPass &&
          other.satSelected == satSelected &&
          other.satUpMhz == satUpMhz &&
          other.satDownMhz == satDownMhz &&
          other.satTone == satTone &&
          other.myFullCall == myFullCall &&
          other.miniStyle == miniStyle &&
          listEquals(other.miniItems, miniItems) &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myHasFix == myHasFix &&
          other.mySpeed == mySpeed &&
          other.myCourse == myCourse &&
          other.myAlt == myAlt &&
          other.myGrid == myGrid &&
          other.battery == battery &&
          other.myHr == myHr &&
          other.nextBeaconIn == nextBeaconIn;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        isDisposed,
        satelliteMode,
        usingRf,
        connected,
        myPositionReportable,
        satName,
        satPickedPass,
        satSelected,
        satUpMhz,
        satDownMhz,
        satTone,
        myFullCall,
        miniStyle,
        Object.hashAll(miniItems),
        myLat,
        myLng,
        myHasFix,
        mySpeed,
        myCourse,
        myAlt,
        myGrid,
        battery,
        myHr,
        nextBeaconIn,
      ]);
}

class SatOverlayViewModel extends ViewModel<SatOverlayState> {
  SatOverlayViewModel({
    required SatelliteCoordinator coordinator,
    required PositionSource position,
    required TickerRepository ticker,
    required AppLifecycleRepository lifecycle,
    required IdentityRepository identity,
    required LocationRepository location,
    required BeaconRepository beacon,
    required HealthRepository health,
    required FeatureSettingsRepository features,
    required LinkSourceRepository link,
    required DeviceStatusRepository deviceStatus,
    VoidCallback? onShutdown,
  }) : this._(
          coordinator,
          position,
          ticker,
          lifecycle,
          identity,
          location,
          beacon,
          health,
          features,
          link,
          deviceStatus,
          onShutdown,
        );

  SatOverlayViewModel._(
    this._coordinator,
    this._position,
    this._ticker,
    this._lifecycle,
    this._identity,
    this._location,
    this._beacon,
    this._health,
    this._features,
    this._link,
    this._deviceStatus,
    this._onShutdown,
  ) : super(const SatOverlayState()) {
    _coordinator.addListener(_sync);
    for (final source in <Listenable>[
      _lifecycle,
      _identity,
      _location,
      _beacon,
      _health,
      _features,
      _link,
      _deviceStatus,
    ]) {
      if (_sources.any((s) => identical(s, source))) continue;
      _sources.add(source);
      source.addListener(_sync);
    }
    _lifecycle.addShutdownHook(_handleShutdown);
    _hookRegistered = true;
    _sync();
  }

  final SatelliteCoordinator _coordinator;
  final PositionSource _position;
  final TickerRepository _ticker;
  final AppLifecycleRepository _lifecycle;
  final IdentityRepository _identity;
  final LocationRepository _location;
  final BeaconRepository _beacon;
  final HealthRepository _health;
  final FeatureSettingsRepository _features;
  final LinkSourceRepository _link;
  final DeviceStatusRepository _deviceStatus;
  final List<Listenable> _sources = <Listenable>[];
  VoidCallback? _onShutdown;
  bool _hookRegistered = false;
  bool _disposed = false;

  ValueListenable<int> get tick => _ticker.tick;

  void setShutdownHandler(VoidCallback? handler) {
    if (_disposed) return;
    _onShutdown = handler;
    if (handler != null && !_hookRegistered) {
      _lifecycle.addShutdownHook(_handleShutdown);
      _hookRegistered = true;
    }
  }

  void detachShutdownHook() {
    if (!_hookRegistered) return;
    _hookRegistered = false;
    _lifecycle.removeShutdownHook(_handleShutdown);
  }

  void _handleShutdown() {
    if (_disposed) return;
    _onShutdown?.call();
  }

  void _sync() {
    if (_disposed) return;
    final next = SatOverlayState(
      isDisposed: _lifecycle.isDisposed,
      satelliteMode: _coordinator.satelliteMode,
      usingRf: _link.usingRf,
      connected: _link.connected,
      myPositionReportable:
          _location.myPositionReportable || _beacon.myPositionReportable,
      satName: _coordinator.satName,
      satPickedPass: _coordinator.satPickedPass,
      satSelected: _coordinator.satSelected,
      satUpMhz: _coordinator.satUpMhz,
      satDownMhz: _coordinator.satDownMhz,
      satTone: _coordinator.satTone,
      myFullCall: _identity.myFullCall,
      miniStyle: _features.miniStyle,
      miniItems: List<String>.unmodifiable(_features.miniItems),
      myLat: _location.myLat ?? _position.latitude,
      myLng: _location.myLng ?? _position.longitude,
      myHasFix: _location.myHasFix,
      mySpeed: _location.mySpeed,
      myCourse: _location.myCourse,
      myAlt: _location.myAlt,
      myGrid: _location.myGrid,
      battery: _deviceStatus.battery,
      myHr: _health.myHr ?? _beacon.myHr,
      nextBeaconIn: _beacon.nextBeaconIn,
    );
    if (next == state) return;
    state = next;
  }

  void sendBeacon() {
    _beacon.sendBeacon();
  }

  @override
  void dispose() {
    _disposed = true;
    _onShutdown = null;
    detachShutdownHook();
    _coordinator.removeListener(_sync);
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
