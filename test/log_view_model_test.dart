import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/system/log_store.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/ui/scenes/system/log_view_model.dart';

void main() {
  test('log view model snapshots, refreshes and clears log store', () {
    final store = LogStore();
    store.add(LogLevel.info, 'A', 'first');
    final changes = ValueNotifier<int>(0);
    final vm = LogViewModel(store: store, changes: changes);

    expect(vm.value.logs.length, 1);
    expect(vm.value.count, 1);
    expect(vm.value.logs.first.message, 'first');

    store.add(LogLevel.warn, 'B', 'second');
    expect(vm.value.logs.length, 1);

    changes.value++;
    expect(vm.value.logs.length, 2);
    expect(vm.value.logs.first.message, 'second');

    vm.clearLogs();
    expect(store.logs, isEmpty);
    expect(vm.value.isEmpty, isTrue);

    vm.dispose();
    changes.dispose();
  });

  test('log view model uses onClear callback without touching store twice', () {
    final store = LogStore();
    store.add(LogLevel.error, 'C', 'boom');
    var cleared = 0;
    final vm = LogViewModel(
      store: store,
      onClear: () {
        cleared++;
        store.clear();
      },
    );

    vm.clearLogs();
    expect(cleared, 1);
    expect(store.logs, isEmpty);
    expect(vm.value.logs, isEmpty);
    vm.dispose();
  });
}
