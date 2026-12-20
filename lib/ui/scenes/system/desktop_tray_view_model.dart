import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../view_models/view_model.dart';

class DesktopTrayState {
  final bool closeToTray;
  final bool isDisposed;

  const DesktopTrayState({
    this.closeToTray = true,
    this.isDisposed = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DesktopTrayState &&
          other.closeToTray == closeToTray &&
          other.isDisposed == isDisposed;

  @override
  int get hashCode => Object.hash(closeToTray, isDisposed);
}

class DesktopTrayViewModel extends ViewModel<DesktopTrayState> {
  DesktopTrayViewModel({required AppLifecycleRepository lifecycle})
      : this._(lifecycle);

  DesktopTrayViewModel._(this._lifecycle) : super(const DesktopTrayState()) {
    _lifecycle.addListener(_sync);
    _sync();
  }

  final AppLifecycleRepository _lifecycle;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = DesktopTrayState(
      closeToTray: _lifecycle.closeToTray,
      isDisposed: _lifecycle.isDisposed,
    );
    if (next == state) return;
    state = next;
  }

  Future<bool> shutdownForExit() async {
    if (_disposed || _lifecycle.isDisposed) return false;
    await _lifecycle.shutdownForExit();
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.removeListener(_sync);
    super.dispose();
  }
}
