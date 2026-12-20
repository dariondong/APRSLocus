import 'dart:async';

import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/result.dart';
import '../../../model/blacklist.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class BlacklistState {
  final BlacklistHit hit;
  final String deviceId;
  final bool busy;

  const BlacklistState({
    required this.hit,
    this.deviceId = '',
    this.busy = false,
  });

  bool get hasReason => hit.reason.isNotEmpty;

  bool get hasDeviceId => deviceId.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlacklistState &&
          other.hit.reason == hit.reason &&
          other.hit.matched == hit.matched &&
          other.hit.hard == hit.hard &&
          other.deviceId == deviceId &&
          other.busy == busy;

  @override
  int get hashCode =>
      Object.hash(hit.reason, hit.matched, hit.hard, deviceId, busy);
}

class BlacklistViewModel extends ViewModel<BlacklistState> {
  BlacklistViewModel({
    required this._gate,
    required BlacklistHit hit,
    this._loadDeviceId,
    this._setLocalExempt,
  }) : super(BlacklistState(hit: hit)) {
    retryCommand = Command0<void>(_retry);
    exemptLocallyCommand = Command0<void>(_exemptLocally);
    retryCommand.addListener(_sync);
    exemptLocallyCommand.addListener(_sync);
    _gate.addListener(_sync);
    _sync();
    unawaited(_initDeviceId());
  }

  final GateRepository _gate;
  final Future<String> Function()? _loadDeviceId;
  final Future<void> Function(bool)? _setLocalExempt;
  late final Command0<void> retryCommand;
  late final Command0<void> exemptLocallyCommand;
  String _deviceId = '';
  bool _disposed = false;

  Future<void> _initDeviceId() async {
    final loader = _loadDeviceId;
    if (loader == null) return;
    final id = await loader();
    if (_disposed) return;
    _deviceId = id;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final next = BlacklistState(
      hit: state.hit,
      deviceId: _deviceId,
      busy: retryCommand.running || exemptLocallyCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  Future<Result<void>> _retry() async {
    await _gate.recheckBlacklist(force: true);
    if (_disposed) return const Ok<void>(null);
    return const Ok<void>(null);
  }

  Future<Result<void>> _exemptLocally() async {
    if (state.hit.hard) return const Ok<void>(null);
    final setExempt = _setLocalExempt;
    if (setExempt != null) {
      await setExempt(true);
    }
    if (_disposed) return const Ok<void>(null);
    await _gate.recheckBlacklist(force: true);
    return const Ok<void>(null);
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    retryCommand.removeListener(_sync);
    exemptLocallyCommand.removeListener(_sync);
    retryCommand.dispose();
    exemptLocallyCommand.dispose();
    super.dispose();
  }
}
