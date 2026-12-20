import 'package:flutter/foundation.dart';

import '../../../domain/repositories/log_repository.dart';
import '../../../domain/repositories/maintenance_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../../domain/result.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class DataSettingsState {
  final int maxStations;
  final int maxPackets;
  final int maxTrackPts;
  final int onlineWindowMin;
  final int stationRetentionDays;
  final int messageCount;
  final int stationCount;
  final int chatGroupCount;
  final int logCount;
  final int packetCount;
  final String myFullCall;

  const DataSettingsState({
    this.maxStations = 100,
    this.maxPackets = 2000,
    this.maxTrackPts = 0,
    this.onlineWindowMin = 5,
    this.stationRetentionDays = 0,
    this.messageCount = 0,
    this.stationCount = 0,
    this.chatGroupCount = 0,
    this.logCount = 0,
    this.packetCount = 0,
    this.myFullCall = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataSettingsState &&
          other.maxStations == maxStations &&
          other.maxPackets == maxPackets &&
          other.maxTrackPts == maxTrackPts &&
          other.onlineWindowMin == onlineWindowMin &&
          other.stationRetentionDays == stationRetentionDays &&
          other.messageCount == messageCount &&
          other.stationCount == stationCount &&
          other.chatGroupCount == chatGroupCount &&
          other.logCount == logCount &&
          other.packetCount == packetCount &&
          other.myFullCall == myFullCall;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        maxStations,
        maxPackets,
        maxTrackPts,
        onlineWindowMin,
        stationRetentionDays,
        messageCount,
        stationCount,
        chatGroupCount,
        logCount,
        packetCount,
        myFullCall,
      ]);
}

class DataSettingsViewModel extends ViewModel<DataSettingsState> {
  DataSettingsViewModel({
    required StationStatsRepository stats,
    required MessageRepository messages,
    required TrackGroupRepository groups,
    required LogRepository logs,
    required MaintenanceRepository maintenance,
  })  : _stats = stats,
        _messages = messages,
        _groups = groups,
        _logs = logs,
        _maintenance = maintenance,
        super(const DataSettingsState()) {
    factoryResetCommand = Command0<void>(_factoryReset);
    _sources = <Listenable>[stats, messages, groups, logs, maintenance];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final StationStatsRepository _stats;
  final MessageRepository _messages;
  final TrackGroupRepository _groups;
  final LogRepository _logs;
  final MaintenanceRepository _maintenance;
  late final List<Listenable> _sources;
  late final Command0<void> factoryResetCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = DataSettingsState(
      maxStations: _stats.maxStations,
      maxPackets: _stats.maxPackets,
      maxTrackPts: _stats.maxTrackPts,
      onlineWindowMin: _stats.onlineWindowMin,
      stationRetentionDays: _stats.stationRetentionDays,
      messageCount: _messages.messages.length,
      stationCount: _stats.stations.length,
      chatGroupCount: _groups.chatGroups.length,
      logCount: _logs.logs.length,
      packetCount: _stats.packets.length,
      myFullCall: _groups.myFullCall,
    );
    if (next == state) return;
    state = next;
  }

  void setMaxStations(int n) {
    _stats.setMaxStations(n);
    _sync();
  }

  void setMaxPackets(int n) {
    _stats.setMaxPackets(n);
    _sync();
  }

  void setMaxTrackPts(int n) {
    _stats.setMaxTrackPts(n);
    _sync();
  }

  void setOnlineWindowMin(int n) {
    _stats.setOnlineWindowMin(n);
    _sync();
  }

  void setStationRetentionDays(int n) {
    _stats.setStationRetentionDays(n);
    _sync();
  }

  int prunableStationCountFor(int days) =>
      _stats.prunableStationCountFor(days);

  int pruneOldStations(int days) {
    final removed = _stats.pruneOldStations(days);
    _sync();
    return removed;
  }

  void clearMessages() {
    _messages.clearMessages();
    _sync();
  }

  void clearStations() {
    _stats.clearStations();
    _sync();
  }

  void clearAllData() {
    _maintenance.clearAllData();
    _sync();
  }

  Future<Result<void>> _factoryReset() async {
    if (_disposed) return Error<void>(StateError('disposed'));
    try {
      await _maintenance.factoryReset();
      if (_disposed) return Error<void>(StateError('disposed'));
      _sync();
      return Ok<void>(null);
    } catch (error, stackTrace) {
      return Error<void>(error, stackTrace);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    factoryResetCommand.dispose();
    super.dispose();
  }
}
