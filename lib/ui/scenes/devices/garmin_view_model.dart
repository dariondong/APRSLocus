import '../../../domain/repositories/health_repository.dart';
import '../../../domain/result.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class GarminTrackState {
  final String garminUrl;
  final bool on;
  final int forwarded;
  final DateTime? lastFetchAt;
  final String lastError;
  final bool busy;

  const GarminTrackState({
    this.garminUrl = '',
    this.on = false,
    this.forwarded = 0,
    this.lastFetchAt,
    this.lastError = '',
    this.busy = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GarminTrackState &&
          other.garminUrl == garminUrl &&
          other.on == on &&
          other.forwarded == forwarded &&
          other.lastFetchAt == lastFetchAt &&
          other.lastError == lastError &&
          other.busy == busy;

  @override
  int get hashCode => Object.hash(
        garminUrl,
        on,
        forwarded,
        lastFetchAt,
        lastError,
        busy,
      );
}

class GarminTrackViewModel extends ViewModel<GarminTrackState> {
  GarminTrackViewModel({required HealthRepository health}) : this._(health);

  GarminTrackViewModel._(this._health) : super(const GarminTrackState()) {
    startCommand = Command1<bool, String>(_start);
    stopCommand = Command0<void>(_stop);
    _health.addListener(_sync);
    startCommand.addListener(_sync);
    stopCommand.addListener(_sync);
    _sync();
  }

  final HealthRepository _health;
  late final Command1<bool, String> startCommand;
  late final Command0<void> stopCommand;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = GarminTrackState(
      garminUrl: _health.garminUrl,
      on: _health.garminOn || _health.garminServiceOn,
      forwarded: _health.garminForwarded,
      lastFetchAt: _health.garminLastFetchAt,
      lastError: _health.garminLastError,
      busy: startCommand.running || stopCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  void setGarminUrl(String url) {
    _health.garminUrl = url;
    _sync();
  }

  Future<Result<bool>> _start(String rawUrl) async {
    final typed = rawUrl.trim();
    _health.garminUrl = typed;
    if (typed.isEmpty) {
      _sync();
      return const Ok<bool>(false);
    }
    final ok = await _health.setGarminOn(true);
    if (_disposed) return const Ok<bool>(false);
    _sync();
    return Ok<bool>(ok);
  }

  Future<Result<void>> _stop() async {
    await _health.setGarminOn(false);
    if (_disposed) return const Ok<void>(null);
    _sync();
    return const Ok<void>(null);
  }

  @override
  void dispose() {
    _disposed = true;
    _health.removeListener(_sync);
    startCommand.removeListener(_sync);
    stopCommand.removeListener(_sync);
    startCommand.dispose();
    stopCommand.dispose();
    super.dispose();
  }
}
