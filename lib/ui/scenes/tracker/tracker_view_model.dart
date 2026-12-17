import 'package:flutter/foundation.dart';

import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../model/aprs_message.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

class TrackerState {
  final String mapType;
  final String myFullCall;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final Station? myStation;
  final List<Station> stations;
  final int stationsVersion;
  final List<AprsMsg> messages;
  final bool connected;

  const TrackerState({
    this.mapType = 'gaode',
    this.myFullCall = '',
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myStation,
    this.stations = const <Station>[],
    this.stationsVersion = 0,
    this.messages = const <AprsMsg>[],
    this.connected = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackerState &&
          other.mapType == mapType &&
          other.myFullCall == myFullCall &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myStation == myStation &&
          listEquals(other.stations, stations) &&
          other.stationsVersion == stationsVersion &&
          listEquals(other.messages, messages) &&
          other.connected == connected;

  @override
  int get hashCode => Object.hash(
        mapType,
        myFullCall,
        myHasFix,
        myLat,
        myLng,
        myStation,
        Object.hashAll(stations),
        stationsVersion,
        Object.hashAll(messages),
        connected,
      );
}

class TrackerViewModel extends ViewModel<TrackerState> {
  TrackerViewModel({
    required MessageRepository messages,
    required IdentityRepository identity,
    required LocationRepository location,
    required StationDetailRepository detail,
    required StationStatsRepository stats,
    required MapSettingsRepository mapSettings,
    required LinkSourceRepository link,
    required SystemUiRepository systemUi,
  })  : _messages = messages,
        _identity = identity,
        _location = location,
        _detail = detail,
        _stats = stats,
        _mapSettings = mapSettings,
        _link = link,
        _systemUi = systemUi,
        super(const TrackerState()) {
    for (final source in <Listenable>[
      messages,
      location,
      detail,
      stats,
      mapSettings,
      link,
    ]) {
      if (_sources.any((s) => identical(s, source))) continue;
      _sources.add(source);
      source.addListener(_sync);
    }
    _sync();
  }

  final MessageRepository _messages;
  final IdentityRepository _identity;
  final LocationRepository _location;
  final StationDetailRepository _detail;
  final StationStatsRepository _stats;
  final MapSettingsRepository _mapSettings;
  final LinkSourceRepository _link;
  final SystemUiRepository _systemUi;
  final List<Listenable> _sources = <Listenable>[];
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = TrackerState(
      mapType: _mapSettings.mapType,
      myFullCall: _identity.myFullCall,
      myHasFix: _location.myHasFix,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myStation: _detail.myStation,
      stations: List<Station>.unmodifiable(_stats.stations),
      stationsVersion: _stats.stationsVersion,
      messages: List<AprsMsg>.unmodifiable(_messages.messages),
      connected: _link.connected,
    );
    if (next == state) return;
    state = next;
  }

  String? sendMessage(
    String to,
    String text, {
    String? sentAs,
    String? fromCall,
  }) {
    final error = _messages.sendMessage(
      to,
      text,
      sentAs: sentAs,
      fromCall: fromCall,
    );
    _sync();
    return error;
  }

  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    final r = _messages.sendGroupMessage(
      groupCall,
      text,
      groupId: groupId,
    );
    _sync();
    return r;
  }

  Future<void> unlockLandscape() => _systemUi.unlockLandscape();

  Future<void> restoreOrientation() => _systemUi.restoreOrientation();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    _sources.clear();
    super.dispose();
  }
}
