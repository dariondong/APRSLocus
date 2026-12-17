import 'package:aprslocus/domain/system/log_store.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LogStore 作为 LogRepository 提供日志读写与清空', () {
    final store = LogStore();
    expect(store.logStore, same(store));
    var notified = 0;
    store.addListener(() => notified++);
    store.logLine(LogLevel.info, 'test', 'hello');
    expect(store.logs, hasLength(1));
    expect(store.logs.first.message, 'hello');
    expect(notified, 1);
    store.clearLogs();
    expect(store.logs, isEmpty);
    expect(notified, 2);
    store.clearLogs();
    expect(notified, 2);
    store.dispose();
  });
}
