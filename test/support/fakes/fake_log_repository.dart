import 'package:aprslocus/domain/repositories/log_repository.dart';
import 'package:aprslocus/domain/system/log_store.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter/foundation.dart';

class FakeLogRepository extends ChangeNotifier implements LogRepository {
  @override
  final LogStore logStore = LogStore();

  @override
  List<LogEntry> get logs => logStore.logs;

  void add(LogLevel level, String source, String message) {
    logStore.logs.insert(0, LogEntry(DateTime(2026), level, source, message));
    notifyListeners();
  }

  void publish() => notifyListeners();

  @override
  void logLine(LogLevel level, String source, String message) {
    add(level, source, message);
  }

  @override
  void clearLogs() {
    logStore.logs.clear();
    notifyListeners();
  }
}
