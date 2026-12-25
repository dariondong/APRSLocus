import 'package:flutter/foundation.dart';

import '../../../domain/radio/input_history.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/packet_tx_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/tnc_device_repository.dart';
import '../../../model/packet.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

class PacketsState {
  final List<Packet> packets;
  final int packetsRx;
  final int packetsTx;
  final int packetsPerMin;
  final bool connected;
  final bool usingRf;
  final String txPath;
  final int rfMaxFrame;
  final List<String> searchHistory;

  const PacketsState({
    this.packets = const [],
    this.packetsRx = 0,
    this.packetsTx = 0,
    this.packetsPerMin = 0,
    this.connected = false,
    this.usingRf = false,
    this.txPath = '',
    this.rfMaxFrame = 0,
    this.searchHistory = const [],
  });

  bool get hasSearchHistory => searchHistory.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PacketsState &&
          other.packetsRx == packetsRx &&
          other.packetsTx == packetsTx &&
          other.packetsPerMin == packetsPerMin &&
          other.connected == connected &&
          other.usingRf == usingRf &&
          other.txPath == txPath &&
          other.rfMaxFrame == rfMaxFrame &&
          listEquals(other.packets, packets) &&
          listEquals(other.searchHistory, searchHistory);

  @override
  int get hashCode => Object.hash(
        packetsRx,
        packetsTx,
        packetsPerMin,
        connected,
        usingRf,
        txPath,
        rfMaxFrame,
        Object.hashAll(packets),
        Object.hashAll(searchHistory),
      );
}

class PacketsViewModel extends ViewModel<PacketsState> {
  PacketsViewModel({
    required StationStatsRepository stats,
    required AprsIsRepository aprsIs,
    required K10TxRepository k10Tx,
    required TncDeviceRepository tnc,
    required PacketTxRepository packetTx,
  })  : _stats = stats,
        _aprsIs = aprsIs,
        _k10Tx = k10Tx,
        _tnc = tnc,
        _packetTx = packetTx,
        super(const PacketsState()) {
    _sources = <Listenable>{stats, aprsIs, k10Tx, tnc, packetTx};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final StationStatsRepository _stats;
  final AprsIsRepository _aprsIs;
  final K10TxRepository _k10Tx;
  final TncDeviceRepository _tnc;
  final PacketTxRepository _packetTx;
  late final Set<Listenable> _sources;
  bool _disposed = false;
  bool _active = true;
  bool _dirty = false;

  void setActive(bool active, {bool notify = true}) {
    if (_active == active) return;
    _active = active;
    if (_active && _dirty) {
      _sync(notify: notify);
    }
  }

  void _sync({bool notify = true}) {
    if (_disposed) return;
    if (!_active) {
      _dirty = true;
      return;
    }
    _dirty = false;
    final next = PacketsState(
      packets: List<Packet>.unmodifiable(_stats.packets),
      packetsRx: _stats.packetsRx,
      packetsTx: _stats.packetsTx,
      packetsPerMin: _stats.packetsPerMin,
      connected: _aprsIs.connected,
      usingRf: _k10Tx.usingRf,
      txPath: _tnc.txPath,
      rfMaxFrame: _packetTx.rfMaxFrame,
      searchHistory: List<String>.unmodifiable(_aprsIs.packetSearchHistory),
    );
    if (next == state) return;
    if (notify) {
      state = next;
    } else {
      setStateSilent(next);
    }
  }

  String? sendPacket(String raw) => _packetTx.sendPacket(raw);

  void rememberSearch(String value) =>
      _aprsIs.rememberInput(InputHistory.packetSearch, value);

  void forgetSearch(String value) =>
      _aprsIs.forgetInput(InputHistory.packetSearch, value);

  void clearSearchHistory() =>
      _aprsIs.clearInputHistory(InputHistory.packetSearch);

  Station? stationFor(String call) {
    for (final station in _stats.stations) {
      if (station.call == call) return station;
    }
    return null;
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
