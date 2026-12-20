import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/k10_repository.dart';
import '../../../domain/result.dart';
import '../../../model/device/k10_history.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum K10HistoryFailure {
  unsupported,
  protected,
  busy,
  disconnected,
  failed,
}

class K10HistoryState {
  final K10HistoryRing ring;
  final String? selectedKey;
  final K10HistoryWindow historyWindow;
  final bool connected;
  final bool historyBusy;
  final bool automaticHistoryPaused;
  final K10HistoryFailure? historyFailure;
  final List<K10HistoryEntry> ringEntries;

  const K10HistoryState({
    this.ring = K10HistoryRing.inbox,
    this.selectedKey,
    this.historyWindow = K10HistoryWindow.off,
    this.connected = false,
    this.historyBusy = false,
    this.automaticHistoryPaused = false,
    this.historyFailure,
    this.ringEntries = const <K10HistoryEntry>[],
  });

  bool get canRead => connected && !historyBusy;

  K10HistoryEntry? get selectedEntry {
    if (ringEntries.isEmpty) return null;
    return ringEntries.firstWhere(
      (entry) => entry.key == selectedKey,
      orElse: () => ringEntries.first,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is K10HistoryState &&
          other.ring == ring &&
          other.selectedKey == selectedKey &&
          other.historyWindow == historyWindow &&
          other.connected == connected &&
          other.historyBusy == historyBusy &&
          other.automaticHistoryPaused == automaticHistoryPaused &&
          other.historyFailure == historyFailure &&
          listEquals(other.ringEntries, ringEntries);

  @override
  int get hashCode => Object.hash(
        ring,
        selectedKey,
        historyWindow,
        connected,
        historyBusy,
        automaticHistoryPaused,
        historyFailure,
        Object.hashAll(ringEntries),
      );
}

class K10HistoryViewModel extends ViewModel<K10HistoryState> {
  K10HistoryViewModel({required K10Repository repo}) : this._(repo);

  K10HistoryViewModel._(this._repo) : super(const K10HistoryState()) {
    syncHistoryCommand = Command0<void>(_syncHistory);
    _repo.addListener(_sync);
    syncHistoryCommand.addListener(_sync);
    _sync();
    unawaited(_loadInitialHistory());
  }

  final K10Repository _repo;
  late final Command0<void> syncHistoryCommand;
  K10HistoryRing _ring = K10HistoryRing.inbox;
  String? _selectedKey;
  bool _disposed = false;

  Future<void> _loadInitialHistory() async {
    await _repo.k10.loadHistory();
    if (_disposed) return;
    _sync();
  }

  static K10HistoryFailure? _mapFailure(String? name) => switch (name) {
        null => null,
        'unsupported' => K10HistoryFailure.unsupported,
        'protected' => K10HistoryFailure.protected,
        'busy' => K10HistoryFailure.busy,
        'disconnected' => K10HistoryFailure.disconnected,
        _ => K10HistoryFailure.failed,
      };

  void _sync() {
    if (_disposed) return;
    final link = _repo.k10;
    final next = K10HistoryState(
      ring: _ring,
      selectedKey: _selectedKey,
      historyWindow: link.config.historyWindow,
      connected: link.connected,
      historyBusy: link.historyBusy || syncHistoryCommand.running,
      automaticHistoryPaused: link.automaticHistoryPaused,
      historyFailure: _mapFailure(link.historyFailure?.name),
      ringEntries: List<K10HistoryEntry>.unmodifiable(
        link.history.where((entry) => entry.ring == _ring),
      ),
    );
    if (next == state) return;
    state = next;
  }

  void selectRing(K10HistoryRing ring) {
    _ring = ring;
    _selectedKey = null;
    _sync();
  }

  void selectEntry(String? key) {
    _selectedKey = key;
    _sync();
  }

  void setHistoryWindow(K10HistoryWindow window) {
    _repo.k10.config.historyWindow = window;
    _sync();
    unawaited(_repo.k10.persistConfig());
  }

  Future<Result<void>> _syncHistory() async {
    final sync = _repo.k10.syncHistory(ring: _ring);
    _sync();
    await sync;
    if (_disposed) return const Ok<void>(null);
    _sync();
    return const Ok<void>(null);
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    syncHistoryCommand.removeListener(_sync);
    syncHistoryCommand.dispose();
    super.dispose();
  }
}
