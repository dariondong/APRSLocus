import '../../../domain/repositories/widget_sync_repository.dart';
import '../../view_models/view_model.dart';

class AppWidgetSyncState {
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final String myGrid;
  final String nextBeaconIn;
  final int stationCount;

  const AppWidgetSyncState({
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myGrid = '',
    this.nextBeaconIn = '',
    this.stationCount = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppWidgetSyncState &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myGrid == myGrid &&
          other.nextBeaconIn == nextBeaconIn &&
          other.stationCount == stationCount;

  @override
  int get hashCode => Object.hash(
        myHasFix,
        myLat,
        myLng,
        myGrid,
        nextBeaconIn,
        stationCount,
      );
}

class AppWidgetSyncViewModel extends ViewModel<AppWidgetSyncState> {
  AppWidgetSyncViewModel({required WidgetSyncRepository widgetSync})
      : this._(widgetSync);

  AppWidgetSyncViewModel._(this._widgetSync)
      : super(const AppWidgetSyncState()) {
    _widgetSync.addListener(_onRepositoryChanged);
    _sync();
  }

  final WidgetSyncRepository _widgetSync;
  bool _disposed = false;

  WidgetSyncRepository get widgetSync => _widgetSync;

  bool get myHasFix => state.myHasFix;

  double? get myLat => state.myLat;

  double? get myLng => state.myLng;

  String get myGrid => state.myGrid;

  String get nextBeaconIn => state.nextBeaconIn;

  int get stationCount => state.stationCount;

  void _onRepositoryChanged() {
    _sync(notifyIfUnchanged: true);
  }

  void _sync({bool notifyIfUnchanged = false}) {
    if (_disposed) return;
    final next = AppWidgetSyncState(
      myHasFix: _widgetSync.myHasFix,
      myLat: _widgetSync.myLat,
      myLng: _widgetSync.myLng,
      myGrid: _widgetSync.myGrid,
      nextBeaconIn: _widgetSync.nextBeaconIn,
      stationCount: _widgetSync.stations.length,
    );
    if (next != state) {
      state = next;
      return;
    }
    if (notifyIfUnchanged) {
      notifyListeners();
    }
  }

  Future<void> ensureLocationRunning() async {
    if (_disposed) return;
    await _widgetSync.ensureLocationRunning();
    if (_disposed) return;
    _sync();
  }

  Future<void> refreshStrongNotice({bool force = false}) async {
    if (_disposed) return;
    await _widgetSync.refreshStrongNotice(force: force);
    if (_disposed) return;
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    _widgetSync.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
