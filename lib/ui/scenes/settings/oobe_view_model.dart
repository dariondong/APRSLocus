import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/oobe_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../../utils/features.dart';
import '../../../utils/ssid.dart';
import '../../view_models/view_model.dart';

enum OobeCallError { none, empty, invalidCall, invalidSsid }

class OobeCallResult {
  final OobeCallError error;
  final String base;
  final String ssid;

  const OobeCallResult({
    required this.error,
    required this.base,
    required this.ssid,
  });

  bool get ok => error == OobeCallError.none;
}

class OobeState {
  final bool oobeDone;
  final String myCall;
  final String mySsid;
  final String mySymbol;
  final String locale;
  final bool acnOn;
  final String aprsServer;
  final int aprsPort;
  final String aprsPasscode;
  final String acnServer;
  final int acnPort;
  final String acnPasscode;
  final bool weatherEnabled;
  final List<String> featuresOff;
  final List<String> receiveCountries;
  final bool receiveOthers;

  const OobeState({
    this.oobeDone = false,
    this.myCall = '',
    this.mySsid = '',
    this.mySymbol = '>',
    this.locale = '',
    this.acnOn = false,
    this.aprsServer = '',
    this.aprsPort = 14580,
    this.aprsPasscode = '-1',
    this.acnServer = '',
    this.acnPort = 0,
    this.acnPasscode = '',
    this.weatherEnabled = false,
    this.featuresOff = const <String>[],
    this.receiveCountries = const <String>[],
    this.receiveOthers = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OobeState &&
          other.oobeDone == oobeDone &&
          other.myCall == myCall &&
          other.mySsid == mySsid &&
          other.mySymbol == mySymbol &&
          other.locale == locale &&
          other.acnOn == acnOn &&
          other.aprsServer == aprsServer &&
          other.aprsPort == aprsPort &&
          other.aprsPasscode == aprsPasscode &&
          other.acnServer == acnServer &&
          other.acnPort == acnPort &&
          other.acnPasscode == acnPasscode &&
          other.weatherEnabled == weatherEnabled &&
          listEquals(other.featuresOff, featuresOff) &&
          listEquals(other.receiveCountries, receiveCountries) &&
          other.receiveOthers == receiveOthers;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        oobeDone,
        myCall,
        mySsid,
        mySymbol,
        locale,
        acnOn,
        aprsServer,
        aprsPort,
        aprsPasscode,
        acnServer,
        acnPort,
        acnPasscode,
        weatherEnabled,
        Object.hashAll(featuresOff),
        Object.hashAll(receiveCountries),
        receiveOthers,
      ]);
}

class OobeViewModel extends ViewModel<OobeState> {
  OobeViewModel({
    required OobeRepository oobe,
    required IdentityRepository identity,
    required SystemUiRepository systemUi,
    required AprsIsRepository aprs,
    required AcnRepository acn,
    required FeatureSettingsRepository feature,
    required MapSettingsRepository mapSettings,
    required StationStatsRepository stats,
    required LinkSourceRepository linkSource,
    required BackupRepository backup,
  })  : _oobe = oobe,
        _identity = identity,
        _systemUi = systemUi,
        _aprs = aprs,
        _acn = acn,
        _feature = feature,
        _mapSettings = mapSettings,
        _stats = stats,
        _linkSource = linkSource,
        _backup = backup,
        super(const OobeState()) {
    _oobe.addListener(_sync);
    _aprs.addListener(_sync);
    _acn.addListener(_sync);
    _feature.addListener(_sync);
    _stats.addListener(_sync);
    _sync();
  }

  final OobeRepository _oobe;
  final IdentityRepository _identity;
  final SystemUiRepository _systemUi;
  final AprsIsRepository _aprs;
  final AcnRepository _acn;
  final FeatureSettingsRepository _feature;
  final MapSettingsRepository _mapSettings;
  final StationStatsRepository _stats;
  final LinkSourceRepository _linkSource;
  final BackupRepository _backup;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final featuresOff = _feature.featuresOff.toList()..sort();
    final next = OobeState(
      oobeDone: _oobe.oobeDone,
      myCall: _identity.myCall,
      mySsid: _identity.mySsid,
      mySymbol: _identity.mySymbol,
      locale: _systemUi.locale,
      acnOn: _acn.acnOn,
      aprsServer: _aprs.aprs.server,
      aprsPort: _aprs.aprs.port,
      aprsPasscode: _aprs.aprs.passcode,
      acnServer: _acn.acnServer,
      acnPort: _acn.acnPort,
      acnPasscode: _acn.acnPasscode,
      weatherEnabled: _feature.weatherEnabled,
      featuresOff: List<String>.unmodifiable(featuresOff),
      receiveCountries: List<String>.unmodifiable(_stats.receiveCountries),
      receiveOthers: _stats.receiveOthers,
    );
    if (next == state) return;
    state = next;
  }

  void setLocale(String lang) {
    _systemUi.setLocale(lang);
    _sync();
  }

  OobeCallResult submitCallsign(String rawInput, String currentSsid) {
    final raw = rawInput.trim().toUpperCase();
    if (raw.isEmpty) {
      return OobeCallResult(
        error: OobeCallError.empty,
        base: raw,
        ssid: currentSsid,
      );
    }
    final dash = raw.indexOf('-');
    final base = (dash < 0 ? raw : raw.substring(0, dash)).trim();
    final typedSsid = dash < 0 ? '' : raw.substring(dash + 1).trim();
    if (!StationCoordinator.isValidCallsign(base)) {
      return OobeCallResult(
        error: OobeCallError.invalidCall,
        base: base,
        ssid: currentSsid,
      );
    }
    var nextSsid = currentSsid;
    if (typedSsid.isNotEmpty) {
      final v = normalizeSsid(typedSsid);
      if (v == null) {
        return OobeCallResult(
          error: OobeCallError.invalidSsid,
          base: base,
          ssid: currentSsid,
        );
      }
      nextSsid = v;
    }
    _identity.applyCallsign(base, nextSsid);
    _sync();
    return OobeCallResult(
      error: OobeCallError.none,
      base: base,
      ssid: nextSsid,
    );
  }

  void applySymbol(String symbol) {
    _identity.applySymbol(symbol);
    _sync();
  }

  void applyReceiveFilter(List<String> countries, bool receiveOthers) {
    _stats.setReceiveCountries(List<String>.from(countries));
    _stats.setReceiveOthers(receiveOthers);
    _sync();
  }

  void applyTrackLogOn() {
    final tracksOn = !_feature.featuresOff.contains(AppFeature.tracks.id);
    _mapSettings.setTrackLogOn(tracksOn);
    _sync();
  }

  void saveServerConfig({
    required bool acn,
    required String serverInput,
    required String portInput,
    required String passInput,
  }) {
    final server = serverInput.trim();
    final port = int.tryParse(portInput.trim()) ?? 14580;
    final trimmedPass = passInput.trim();
    final pass = trimmedPass.isEmpty ? (acn ? '' : '-1') : trimmedPass;
    if (acn) {
      _acn.applyAcnServerConfig(
        server: server,
        port: port,
        passcode: pass,
      );
    } else {
      _aprs.applyAprsServerConfig(
        server: server,
        port: port,
        passcode: pass,
      );
    }
    _sync();
  }

  void setWeatherEnabled(bool v) {
    _feature.setWeatherEnabled(v);
    _sync();
  }

  void setFeature(String id, bool v) {
    _feature.setFeature(id, v);
    _sync();
  }

  Future<void> reloadFromPrefs() async {
    if (_disposed) return;
    await _backup.reloadFromPrefs();
    if (_disposed) return;
    _sync();
  }

  Future<void> finish({
    required bool acn,
    required String serverInput,
  }) async {
    if (_disposed) return;
    final server = serverInput.trim();
    _oobe.completeOobe();
    _sync();
    if (server.isEmpty) return;
    if (acn) {
      await _linkSource.toggleSource(DeviceSources.acn, true);
      if (_disposed) return;
      await _linkSource.toggleSource(DeviceSources.aprsIs, false);
      if (_disposed) return;
    }
    unawaited(_linkSource.toggleConnect());
  }

  @override
  void dispose() {
    _disposed = true;
    _oobe.removeListener(_sync);
    _aprs.removeListener(_sync);
    _acn.removeListener(_sync);
    _feature.removeListener(_sync);
    _stats.removeListener(_sync);
    super.dispose();
  }
}
