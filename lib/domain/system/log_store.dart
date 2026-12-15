import '../../model/log_entry.dart';

class LogStore {
  static const int maxLogs = 500;

  final List<LogEntry> logs = [];
  bool agentQuiet = false;

  void add(LogLevel level, String source, String message) {
    if (agentQuiet && level.index < LogLevel.warn.index) return;
    logs.insert(0, LogEntry(DateTime.now(), level, source, message));
    if (logs.length > maxLogs) logs.removeLast();
  }

  void logLine(LogLevel level, String source, String message) =>
      add(level, source, message);

  void clear() {
    logs.clear();
  }
}
