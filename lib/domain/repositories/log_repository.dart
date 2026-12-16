import 'package:flutter/foundation.dart';

import '../system/log_store.dart';
import '../../model/log_entry.dart';

abstract class LogRepository implements Listenable {
  LogStore get logStore;
  List<LogEntry> get logs;
  void logLine(LogLevel level, String source, String message);
  void clearLogs();
}
