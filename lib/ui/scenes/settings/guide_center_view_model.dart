import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../view_models/view_model.dart';

class GuideCenterState {
  final bool isDisposed;
  final int restartRequests;

  const GuideCenterState({
    this.isDisposed = false,
    this.restartRequests = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GuideCenterState &&
          other.isDisposed == isDisposed &&
          other.restartRequests == restartRequests;

  @override
  int get hashCode => Object.hash(isDisposed, restartRequests);
}

class GuideCenterViewModel extends ViewModel<GuideCenterState> {
  GuideCenterViewModel({required AppLifecycleRepository lifecycle})
      : this._(lifecycle);

  GuideCenterViewModel._(this._lifecycle) : super(const GuideCenterState()) {
    _lifecycle.addListener(_sync);
    _sync();
  }

  final AppLifecycleRepository _lifecycle;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = GuideCenterState(
      isDisposed: _lifecycle.isDisposed,
      restartRequests: state.restartRequests,
    );
    if (next == state) return;
    state = next;
  }

  void restartOobe() {
    if (_disposed) return;
    _lifecycle.restartOobe();
    if (_disposed) return;
    state = GuideCenterState(
      isDisposed: _lifecycle.isDisposed,
      restartRequests: state.restartRequests + 1,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.removeListener(_sync);
    super.dispose();
  }
}
