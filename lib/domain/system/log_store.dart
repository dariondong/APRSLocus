import 'package:flutter/foundation.dart';

import '../../model/log_entry.dart';

class LogStore extends ChangeNotifier {
  static const int maxLogs = 500;

  final List<LogEntry> logs = [];
  bool agentQuiet = false;

  void add(LogLevel level, String source, String message) {
    if (agentQuiet && level.index < LogLevel.warn.index) return;
    logs.insert(0, LogEntry(DateTime.now(), level, source, message));
    if (logs.length > maxLogs) logs.removeLast();
    notifyListeners();
  }

  void logLine(LogLevel level, String source, String message) =>
      add(level, source, message);

  void clear() {
    if (logs.isEmpty) return;
    logs.clear();
    notifyListeners();
  }
}
