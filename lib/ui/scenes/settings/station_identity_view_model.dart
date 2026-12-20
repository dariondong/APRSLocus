import 'package:flutter/foundation.dart';

import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../view_models/view_model.dart';

class IdentityTransmit {
  final bool sentPosition;
  final bool noFix;

  const IdentityTransmit({required this.sentPosition, required this.noFix});
}

class StationIdentityState {
  final String myCall;
  final String myFullCall;
  final String mySsid;
  final String mySymbol;
  final String myComment;
  final String aprsStatusText;
  final int statusIntervalSec;
  final bool connected;
  final bool myPositionReportable;
  final bool hasPhg;
  final String phgPreview;
  final String autoAltExtension;
  final double? beaconAltOverrideM;
  final double? beaconPowerW;
  final double? beaconAntennaHeightFt;
  final double? beaconGainDb;

  const StationIdentityState({
    this.myCall = '',
    this.myFullCall = '',
    this.mySsid = '',
    this.mySymbol = '>',
    this.myComment = '',
    this.aprsStatusText = '',
    this.statusIntervalSec = 30,
    this.connected = false,
    this.myPositionReportable = false,
    this.hasPhg = false,
    this.phgPreview = '',
    this.autoAltExtension = '',
    this.beaconAltOverrideM,
    this.beaconPowerW,
    this.beaconAntennaHeightFt,
    this.beaconGainDb,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationIdentityState &&
          other.myCall == myCall &&
          other.myFullCall == myFullCall &&
          other.mySsid == mySsid &&
          other.mySymbol == mySymbol &&
          other.myComment == myComment &&
          other.aprsStatusText == aprsStatusText &&
          other.statusIntervalSec == statusIntervalSec &&
          other.connected == connected &&
          other.myPositionReportable == myPositionReportable &&
          other.hasPhg == hasPhg &&
          other.phgPreview == phgPreview &&
          other.autoAltExtension == autoAltExtension &&
          other.beaconAltOverrideM == beaconAltOverrideM &&
          other.beaconPowerW == beaconPowerW &&
          other.beaconAntennaHeightFt == beaconAntennaHeightFt &&
          other.beaconGainDb == beaconGainDb;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    myCall,
    myFullCall,
    mySsid,
    mySymbol,
    myComment,
    aprsStatusText,
    statusIntervalSec,
    connected,
    myPositionReportable,
    hasPhg,
    phgPreview,
    autoAltExtension,
    beaconAltOverrideM,
    beaconPowerW,
    beaconAntennaHeightFt,
    beaconGainDb,
  ]);
}

class StationIdentityViewModel extends ViewModel<StationIdentityState> {
  StationIdentityViewModel({
    required IdentityRepository identity,
    required AprsIsRepository aprs,
    required BeaconRepository beacon,
  }) : _identity = identity,
       _aprs = aprs,
       _beacon = beacon,
       super(const StationIdentityState()) {
    _sources = <Listenable>[identity, aprs, beacon];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final IdentityRepository _identity;
  final AprsIsRepository _aprs;
  final BeaconRepository _beacon;
  late final List<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = StationIdentityState(
      myCall: _identity.myCall,
      myFullCall: _identity.myFullCall,
      mySsid: _identity.mySsid,
      mySymbol: _identity.mySymbol,
      myComment: _identity.myComment,
      aprsStatusText: _aprs.aprsStatusText,
      statusIntervalSec: _aprs.statusIntervalSec,
      connected: _beacon.connected,
      myPositionReportable: _beacon.myPositionReportable,
      hasPhg: _beacon.hasPhg,
      phgPreview: _beacon.phgPreview,
      autoAltExtension: _beacon.autoAltExtension,
      beaconAltOverrideM: _beacon.beaconAltOverrideM,
      beaconPowerW: _beacon.beaconPowerW,
      beaconAntennaHeightFt: _beacon.beaconAntennaHeightFt,
      beaconGainDb: _beacon.beaconGainDb,
    );
    if (next == state) return;
    state = next;
  }

  void setCall(String raw) {
    final v = raw.trim().toUpperCase();
    if (v.isEmpty) return;
    _identity.setCall(v);
    _sync();
  }

  void setComment(String raw) {
    _identity.setComment(raw.trim());
    _sync();
  }

  bool setSsid(String raw) {
    final ok = _identity.setSsid(raw);
    _sync();
    return ok;
  }

  void setAprsStatusText(String v) {
    _aprs.setAprsStatusText(v);
    _sync();
  }

  void setStatusIntervalSec(int v) {
    _aprs.setStatusIntervalSec(v);
    _sync();
  }

  void setBeaconAltOverride(double? m) {
    _beacon.setBeaconAltOverride(m);
    _sync();
  }

  void setBeaconPower(double? w) {
    _beacon.setBeaconPower(w);
    _sync();
  }

  void setBeaconAntennaHeight(double? ft) {
    _beacon.setBeaconAntennaHeight(ft);
    _sync();
  }

  void setBeaconGain(double? db) {
    _beacon.setBeaconGain(db);
    _sync();
  }

  IdentityTransmit transmit() {
    final hasExt = _beacon.hasPhg;
    final reportable = _beacon.myPositionReportable;
    final sentPosition = hasExt && reportable;
    if (sentPosition) _beacon.sendBeacon();
    _aprs.sendStatus();
    return IdentityTransmit(
      sentPosition: sentPosition,
      noFix: hasExt && !reportable,
    );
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
