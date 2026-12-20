import '../../domain/services/strategy_event_sink.dart';
import '../../model/log_entry.dart';
import 'app_callbacks.dart';

class StrategyEventSinkAdapter implements StrategyEventSink {
  const StrategyEventSinkAdapter({required this.callbacks});

  final AppCallbacks callbacks;

  @override
  void onChanged() => callbacks.notify();

  @override
  void onLog(LogLevel level, String source, String message) =>
      callbacks.log(level, source, message);
}
