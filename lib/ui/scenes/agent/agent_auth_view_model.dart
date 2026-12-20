import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/result.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class AgentAuthState {
  final String myFullCall;
  final bool checking;

  const AgentAuthState({
    this.myFullCall = '',
    this.checking = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentAuthState &&
          other.myFullCall == myFullCall &&
          other.checking == checking;

  @override
  int get hashCode => Object.hash(myFullCall, checking);
}

class AgentAuthViewModel extends ViewModel<AgentAuthState> {
  AgentAuthViewModel({
    required this._gate,
  }) : super(const AgentAuthState()) {
    recheckCommand = Command0<bool>(_recheck);
    recheckCommand.addListener(_sync);
    _gate.addListener(_sync);
    _sync();
  }

  final GateRepository _gate;
  late final Command0<bool> recheckCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = AgentAuthState(
      myFullCall: _gate.myFullCall,
      checking: _gate.agentAuthChecking || recheckCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  Future<Result<bool>> _recheck() async {
    final ok = await _gate.submitAgentAuthApplication();
    if (_disposed) return Ok<bool>(ok);
    _sync();
    return Ok<bool>(ok);
  }

  void dismiss() {
    if (_disposed) return;
    _gate.dismissAgentAuth();
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    recheckCommand.removeListener(_sync);
    recheckCommand.dispose();
    super.dispose();
  }
}
