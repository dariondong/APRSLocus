import '../../../domain/repositories/gate_repository.dart';
import '../../view_models/view_model.dart';

class DataNoticeState {
  final bool pending;

  const DataNoticeState({
    this.pending = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataNoticeState && other.pending == pending;

  @override
  int get hashCode => pending.hashCode;
}

class DataNoticeViewModel extends ViewModel<DataNoticeState> {
  DataNoticeViewModel({
    required this._gate,
  }) : super(const DataNoticeState()) {
    _gate.addListener(_sync);
    _sync();
  }

  final GateRepository _gate;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = DataNoticeState(pending: _gate.pendingDataNotice);
    if (next == state) return;
    state = next;
  }

  void accept() {
    if (_disposed) return;
    _gate.acceptDataNotice();
  }

  void decline() {
    if (_disposed) return;
    _gate.declineDataNotice();
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    super.dispose();
  }
}
