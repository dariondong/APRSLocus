import '../../../domain/repositories/acn_repository.dart';
import '../../view_models/view_model.dart';

class AcnLinkState {
  final bool acnOn;
  final bool acnConnected;
  final bool cloudSyncOn;
  final String acnServer;
  final int acnPort;
  final int acnRx;

  const AcnLinkState({
    this.acnOn = false,
    this.acnConnected = false,
    this.cloudSyncOn = false,
    this.acnServer = '',
    this.acnPort = 0,
    this.acnRx = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcnLinkState &&
          other.acnOn == acnOn &&
          other.acnConnected == acnConnected &&
          other.cloudSyncOn == cloudSyncOn &&
          other.acnServer == acnServer &&
          other.acnPort == acnPort &&
          other.acnRx == acnRx;

  @override
  int get hashCode => Object.hash(
        acnOn,
        acnConnected,
        cloudSyncOn,
        acnServer,
        acnPort,
        acnRx,
      );
}

class AcnLinkViewModel extends ViewModel<AcnLinkState> {
  AcnLinkViewModel({required AcnRepository acn}) : this._(acn);

  AcnLinkViewModel._(this._acn) : super(const AcnLinkState()) {
    _acn.addListener(_sync);
    _sync();
  }

  final AcnRepository _acn;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = AcnLinkState(
      acnOn: _acn.acnOn,
      acnConnected: _acn.acnConnected,
      cloudSyncOn: _acn.cloudSyncOn,
      acnServer: _acn.acnServer,
      acnPort: _acn.acnPort,
      acnRx: _acn.acnRx,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> fetchAcnInfo() async {
    if (_disposed) return;
    await _acn.fetchAcnInfo();
    if (_disposed) return;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _acn.removeListener(_sync);
    super.dispose();
  }
}
