import 'package:flutter/foundation.dart';

import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/position_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/onair.dart';
import '../../../model/satellite.dart';
import '../../view_models/view_model.dart';

class OnAirState {
  final bool onAirOn;
  final String onAirFreq;
  final String onAirMode;
  final String onAirExtra;
  final int onAirTtlMinutes;
  final int onAirMaxKm;
  final bool onAirLegacyCompat;
  final OnAirInfo onAirInfo;
  final List<OnAirFriend> onAirFriends;
  final bool onAirVisible;
  final bool onAirServerUp;
  final bool msgLinkUp;
  final double? myLat;
  final double? myLng;
  final bool satQsoOn;
  final String satName;
  final int satPassIndex;
  final List<Tle> satTles;
  final String satSyncedAt;
  final bool satSyncing;
  final SatPass? satPickedPass;

  const OnAirState({
    this.onAirOn = false,
    this.onAirFreq = '',
    this.onAirMode = 'FM',
    this.onAirExtra = '',
    this.onAirTtlMinutes = 30,
    this.onAirMaxKm = 0,
    this.onAirLegacyCompat = true,
    this.onAirInfo = const OnAirInfo(freq: ''),
    this.onAirFriends = const <OnAirFriend>[],
    this.onAirVisible = false,
    this.onAirServerUp = false,
    this.msgLinkUp = false,
    this.myLat,
    this.myLng,
    this.satQsoOn = false,
    this.satName = '',
    this.satPassIndex = 0,
    this.satTles = const <Tle>[],
    this.satSyncedAt = '',
    this.satSyncing = false,
    this.satPickedPass,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OnAirState &&
          other.onAirOn == onAirOn &&
          other.onAirFreq == onAirFreq &&
          other.onAirMode == onAirMode &&
          other.onAirExtra == onAirExtra &&
          other.onAirTtlMinutes == onAirTtlMinutes &&
          other.onAirMaxKm == onAirMaxKm &&
          other.onAirLegacyCompat == onAirLegacyCompat &&
          other.onAirInfo == onAirInfo &&
          listEquals(other.onAirFriends, onAirFriends) &&
          other.onAirVisible == onAirVisible &&
          other.onAirServerUp == onAirServerUp &&
          other.msgLinkUp == msgLinkUp &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.satQsoOn == satQsoOn &&
          other.satName == satName &&
          other.satPassIndex == satPassIndex &&
          listEquals(other.satTles, satTles) &&
          other.satSyncedAt == satSyncedAt &&
          other.satSyncing == satSyncing &&
          other.satPickedPass == satPickedPass;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        onAirOn,
        onAirFreq,
        onAirMode,
        onAirExtra,
        onAirTtlMinutes,
        onAirMaxKm,
        onAirLegacyCompat,
        onAirInfo,
        Object.hashAll(onAirFriends),
        onAirVisible,
        onAirServerUp,
        msgLinkUp,
        myLat,
        myLng,
        satQsoOn,
        satName,
        satPassIndex,
        Object.hashAll(satTles),
        satSyncedAt,
        satSyncing,
        satPickedPass,
      ]);
}

class OnAirViewModel extends ViewModel<OnAirState> {
  OnAirViewModel({
    required OnAirRepository onAir,
    required SatelliteCoordinator satellite,
    required PositionRepository position,
    required StationDetailRepository stationDetail,
    required K10UsageRepository k10,
  })  : _onAir = onAir,
        _satellite = satellite,
        _position = position,
        _stationDetail = stationDetail,
        _k10 = k10,
        super(const OnAirState()) {
    _onAir.addListener(_sync);
    _k10.addListener(_sync);
    _satellite.addListener(_sync);
    _sync();
  }

  final OnAirRepository _onAir;
  final SatelliteCoordinator _satellite;
  final PositionRepository _position;
  final StationDetailRepository _stationDetail;
  final K10UsageRepository _k10;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = OnAirState(
      onAirOn: _onAir.onAirOn,
      onAirFreq: _onAir.onAirFreq,
      onAirMode: _onAir.onAirMode,
      onAirExtra: _onAir.onAirExtra,
      onAirTtlMinutes: _onAir.onAirTtlMinutes,
      onAirMaxKm: _onAir.onAirMaxKm,
      onAirLegacyCompat: _onAir.onAirLegacyCompat,
      onAirInfo: _onAir.onAirInfo,
      onAirFriends: List<OnAirFriend>.unmodifiable(_onAir.onAirFriends),
      onAirVisible: _onAir.onAirVisible,
      onAirServerUp: _onAir.onAirServerUp,
      msgLinkUp: _k10.msgLinkUp,
      myLat: _position.myLat,
      myLng: _position.myLng,
      satQsoOn: _satellite.satQsoOn,
      satName: _satellite.satName,
      satPassIndex: _satellite.satPassIndex,
      satTles: _satellite.satTles,
      satSyncedAt: _satellite.satSyncedAt,
      satSyncing: _satellite.satSyncing,
      satPickedPass: _satellite.satPickedPass,
    );
    if (next == state) return;
    state = next;
  }

  void setOnAirOn(bool v) {
    _onAir.setOnAirOn(v);
    _sync();
  }

  void setOnAirTtlMinutes(int v) {
    _onAir.setOnAirTtlMinutes(v);
    _sync();
  }

  void setOnAirMaxKm(int v) {
    _onAir.setOnAirMaxKm(v);
    _sync();
  }

  void setOnAirLegacyCompat(bool v) {
    _onAir.setOnAirLegacyCompat(v);
    _sync();
  }

  bool saveOnAir({
    required String freq,
    required String mode,
    required String extra,
  }) {
    final ok = _onAir.saveOnAir(freq: freq, mode: mode, extra: extra);
    _sync();
    return ok;
  }

  void sendMessage(String to, String text) {
    _stationDetail.sendMessage(to, text);
  }

  void setSatQsoOn(bool v) {
    _satellite.setSatQsoOn(v);
    _sync();
  }

  void setSatName(String name) {
    _satellite.setSatName(name);
    _sync();
  }

  void setSatPassIndex(int i) {
    _satellite.setSatPassIndex(i);
    _sync();
  }

  bool addSatCustomTle(String blob) {
    final ok = _satellite.addSatCustomTle(blob);
    _sync();
    return ok;
  }

  void removeSatCustomTle(String name) {
    _satellite.removeSatCustomTle(name);
    _sync();
  }

  Future<bool> syncSatEphemeris() => _satellite.syncSatEphemeris();

  bool satIsCustom(String name) => _satellite.satIsCustom(name);

  List<SatPass> satPasses() => _satellite.satPasses();

  @override
  void dispose() {
    _disposed = true;
    _onAir.removeListener(_sync);
    _k10.removeListener(_sync);
    _satellite.removeListener(_sync);
    super.dispose();
  }
}
