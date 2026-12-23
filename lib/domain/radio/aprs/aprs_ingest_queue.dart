import 'dart:collection';

import 'aprs_line_parser.dart';

class AprsIngestQueue {
  AprsIngestQueue({
    this.maxPending = 2000,
    this.batchSize = 64,
  });

  final int maxPending;
  final int batchSize;

  final ListQueue<ParsedAprsLine> _priority = ListQueue<ParsedAprsLine>();
  final LinkedHashMap<String, ParsedAprsLine> _normalByKey =
      LinkedHashMap<String, ParsedAprsLine>();
  Set<String> _ignoredCalls = <String>{};
  int droppedCount = 0;

  void setIgnoredCalls(Iterable<String> calls) {
    final next = <String>{};
    for (final call in calls) {
      final normalized = call.trim().toUpperCase();
      if (normalized.isNotEmpty) next.add(normalized);
    }
    _ignoredCalls = next;
  }

  bool _isPriority(ParsedAprsLine item) =>
      item.isServerLine ||
      item.rf ||
      item.type == 'message' ||
      item.telemetry != null ||
      item.telemetryMeta != null;

  bool enqueue(ParsedAprsLine item) {
    if (!item.isServerLine &&
        !item.rf &&
        item.src.isNotEmpty &&
        _ignoredCalls.contains(item.src.toUpperCase())) {
      return false;
    }
    if (_isPriority(item)) {
      _priority.addLast(item);
      return true;
    }
    final key =
        '${item.source}|${item.fromAcn ? 1 : 0}|${item.type}|${item.src.toUpperCase()}';
    if (_normalByKey.containsKey(key)) {
      _normalByKey.remove(key);
      _normalByKey[key] = item;
      return true;
    }
    if (_normalByKey.length >= maxPending) {
      _normalByKey.remove(_normalByKey.keys.first);
      droppedCount++;
    }
    _normalByKey[key] = item;
    return true;
  }

  bool get hasPriority => _priority.isNotEmpty;

  bool get shouldFlushNow =>
      _priority.isNotEmpty || _normalByKey.length >= batchSize;

  bool get isEmpty => _priority.isEmpty && _normalByKey.isEmpty;

  List<ParsedAprsLine> drainBatch() {
    if (isEmpty) return const <ParsedAprsLine>[];
    final out = <ParsedAprsLine>[];
    while (_priority.isNotEmpty && out.length < batchSize) {
      out.add(_priority.removeFirst());
    }
    while (_normalByKey.isNotEmpty && out.length < batchSize) {
      final key = _normalByKey.keys.first;
      out.add(_normalByKey.remove(key)!);
    }
    return out;
  }

  List<ParsedAprsLine> drainAll() {
    if (isEmpty) return const <ParsedAprsLine>[];
    final out = <ParsedAprsLine>[
      ..._priority,
      ..._normalByKey.values,
    ];
    _priority.clear();
    _normalByKey.clear();
    return out;
  }

  void clear() {
    _priority.clear();
    _normalByKey.clear();
  }
}
