import 'package:flutter/foundation.dart';

import '../../model/log_entry.dart';
import '../repositories/log_repository.dart';

class LogStore extends ChangeNotifier implements LogRepository {
  static const int maxLogs = 500;

  @override
  final List<LogEntry> logs = [];
  bool agentQuiet = false;

  void add(LogLevel level, String source, String message) {
    if (agentQuiet && level.index < LogLevel.warn.index) return;
    logs.insert(0, LogEntry(DateTime.now(), level, source, message));
    if (logs.length > maxLogs) logs.removeLast();
    notifyListeners();
  }

  @override
  void logLine(LogLevel level, String source, String message) =>
      add(level, source, message);

  @override
  LogStore get logStore => this;

  void clear() {
    if (logs.isEmpty) return;
    logs.clear();
    notifyListeners();
  }

  @override
  void clearLogs() => clear();
}
