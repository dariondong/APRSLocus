import 'package:flutter/foundation.dart';

import '../../../domain/position/gps_debug_log.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/repositories/guide_repository.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/repositories/packet_tx_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../view_models/view_model.dart';

class AdvancedSettingsState {
  final bool devMode;
  final bool labLandscape;
  final bool gpsDebugOn;
  final bool agentAllowed;
  final int packetsRx;
  final int packetsTx;
  final int stationCount;
  final int logCount;
  final String connInfo;

  const AdvancedSettingsState({
    this.devMode = false,
    this.labLandscape = false,
    this.gpsDebugOn = false,
    this.agentAllowed = false,
    this.packetsRx = 0,
    this.packetsTx = 0,
    this.stationCount = 0,
    this.logCount = 0,
    this.connInfo = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdvancedSettingsState &&
          other.devMode == devMode &&
          other.labLandscape == labLandscape &&
          other.gpsDebugOn == gpsDebugOn &&
          other.agentAllowed == agentAllowed &&
          other.packetsRx == packetsRx &&
          other.packetsTx == packetsTx &&
          other.stationCount == stationCount &&
          other.logCount == logCount &&
          other.connInfo == connInfo;

  @override
  int get hashCode => Object.hash(
        devMode,
        labLandscape,
        gpsDebugOn,
        agentAllowed,
        packetsRx,
        packetsTx,
        stationCount,
        logCount,
        connInfo,
      );
}

class AdvancedSettingsViewModel extends ViewModel<AdvancedSettingsState> {
  AdvancedSettingsViewModel({
    required UiSettingsRepository ui,
    required GateRepository gate,
    required LogRepository logs,
    required GuideRepository guides,
    required AppLifecycleRepository lifecycle,
    required StationStatsRepository stats,
    required PacketTxRepository packetTx,
    required AprsIsRepository aprs,
  })  : _ui = ui,
        _gate = gate,
        _logs = logs,
        _guides = guides,
        _lifecycle = lifecycle,
        _stats = stats,
        _packetTx = packetTx,
        _aprs = aprs,
        super(const AdvancedSettingsState()) {
    _sources = <Listenable>[ui, gate, logs, guides, lifecycle, stats, packetTx, aprs];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final UiSettingsRepository _ui;
  final GateRepository _gate;
  final LogRepository _logs;
  final GuideRepository _guides;
  final AppLifecycleRepository _lifecycle;
  final StationStatsRepository _stats;
  final PacketTxRepository _packetTx;
  final AprsIsRepository _aprs;
  late final List<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = AdvancedSettingsState(
      devMode: _ui.devMode,
      labLandscape: _ui.labLandscape,
      gpsDebugOn: _ui.gpsDebugOn,
      agentAllowed: _gate.agentAllowed,
      packetsRx: _stats.packetsRx,
      packetsTx: _stats.packetsTx,
      stationCount: _stats.stations.length,
      logCount: _logs.logs.length,
      connInfo: _aprs.connInfo,
    );
    if (next == state) return;
    state = next;
  }

  void setDevMode(bool v) {
    _ui.setDevMode(v);
    _sync();
  }

  void setLabLandscape(bool v) {
    _ui.setLabLandscape(v);
    _sync();
  }

  void setAgentEnabled(bool v) {
    _gate.setAgentEnabled(v);
    _sync();
  }

  void setGpsDebugOn(bool v) {
    if (v && !_ui.gpsDebugOn) {
      GpsDebugLog.instance.clear();
      GpsDebugLog.instance.add('开启 GPS 调试记录');
    }
    _ui.setGpsDebugOn(v);
    _sync();
  }

  void resetGuides() {
    _guides.resetSeen();
    _sync();
  }

  void restartOobe() {
    _lifecycle.restartOobe();
    _sync();
  }

  String injectRawPacket(String raw) => _packetTx.injectRawPacket(raw);

  void clearPackets() {
    _packetTx.clearPackets();
    _sync();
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
