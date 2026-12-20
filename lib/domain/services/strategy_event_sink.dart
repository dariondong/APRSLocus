import '../../model/log_entry.dart';

abstract class StrategyEventSink {
  void onChanged();

  void onLog(LogLevel level, String source, String message);
}
