import 'package:flutter/foundation.dart';

import '../../../domain/system/log_store.dart';
import '../../../model/log_entry.dart';
import '../../view_models/view_model.dart';

class LogState {
  final List<LogEntry> logs;

  const LogState({this.logs = const []});

  int get count => logs.length;

  bool get isEmpty => logs.isEmpty;
}

class LogViewModel extends ViewModel<LogState> {
  LogViewModel({
    required LogStore store,
    VoidCallback? onClear,
    Listenable? changes,
  })  : _store = store,
        _onClear = onClear,
        _changes = changes ?? store,
        super(const LogState()) {
    _sync();
    _changes.addListener(_handleChanged);
  }

  final LogStore _store;
  final VoidCallback? _onClear;
  final Listenable _changes;

  void _handleChanged() {
    _sync();
  }

  void refresh() {
    _sync();
  }

  void _sync() {
    state = LogState(
      logs: List<LogEntry>.unmodifiable(_store.logs),
    );
  }

  void clearLogs() {
    final clear = _onClear;
    if (clear != null) {
      clear();
    } else {
      _store.clear();
    }
    _sync();
  }

  @override
  void dispose() {
    _changes.removeListener(_handleChanged);
    super.dispose();
  }
}
