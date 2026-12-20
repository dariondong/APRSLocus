enum LogLevel { debug, info, warn, error }

class LogEntry {
  final DateTime time;
  final LogLevel level;
  final String source;
  final String message;
  const LogEntry(this.time, this.level, this.source, this.message);
}
