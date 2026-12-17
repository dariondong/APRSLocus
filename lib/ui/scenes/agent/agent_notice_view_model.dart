import '../../../domain/repositories/gate_repository.dart';
import '../../view_models/view_model.dart';

class AgentNoticeState {
  final bool pending;

  const AgentNoticeState({
    this.pending = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentNoticeState && other.pending == pending;

  @override
  int get hashCode => pending.hashCode;
}

class AgentNoticeViewModel extends ViewModel<AgentNoticeState> {
  AgentNoticeViewModel({
    required this._gate,
  }) : super(const AgentNoticeState()) {
    _gate.addListener(_sync);
    _sync();
  }

  final GateRepository _gate;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = AgentNoticeState(pending: _gate.pendingAgentNotice);
    if (next == state) return;
    state = next;
  }

  void accept() {
    if (_disposed) return;
    _gate.acceptAgentNotice();
  }

  void decline() {
    if (_disposed) return;
    _gate.declineAgentNotice();
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    super.dispose();
  }
}
