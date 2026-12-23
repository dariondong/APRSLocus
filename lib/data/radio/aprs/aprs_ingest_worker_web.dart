import 'dart:async';

import '../../../domain/radio/aprs/aprs_ingest_queue.dart';
import '../../../domain/radio/aprs/aprs_line_parser.dart';
import 'aprs_ingest_worker.dart';

class _AprsIngestWorkerWeb implements AprsIngestWorker {
  _AprsIngestWorkerWeb({
    required int maxPending,
    required int batchSize,
    required this.flushInterval,
  }) : _queue = AprsIngestQueue(
          maxPending: maxPending,
          batchSize: batchSize,
        );

  final AprsIngestQueue _queue;
  final Duration flushInterval;
  final StreamController<List<ParsedAprsLine>> _batches =
      StreamController<List<ParsedAprsLine>>.broadcast();
  Timer? _timer;
  bool _disposed = false;

  @override
  Stream<List<ParsedAprsLine>> get batches => _batches.stream;

  @override
  int get droppedCount => _queue.droppedCount;

  void _drain({bool all = false}) {
    _timer?.cancel();
    _timer = null;
    if (_disposed || _queue.isEmpty) return;
    final items = all ? _queue.drainAll() : _queue.drainBatch();
    if (!_batches.isClosed && items.isNotEmpty) {
      _batches.add(items);
    }
    if (!all && !_queue.isEmpty) {
      _timer = Timer(flushInterval, _drain);
    }
  }

  @override
  void enqueue({
    required String line,
    required bool rf,
    required String source,
    bool fromAcn = false,
  }) {
    if (_disposed) return;
    _queue.enqueue(
      parseAprsLine(
        line,
        rf: rf,
        source: source,
        fromAcn: fromAcn,
      ),
    );
    if (_queue.shouldFlushNow) {
      _drain();
    } else if (!_queue.isEmpty && _timer == null) {
      _timer = Timer(flushInterval, _drain);
    }
  }

  @override
  void setIgnoredCalls(Set<String> calls) {
    _queue.setIgnoredCalls(calls);
  }

  @override
  Future<void> flush() async {
    _drain(all: true);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _queue.clear();
    await _batches.close();
  }
}

AprsIngestWorker createAprsIngestWorker({
  int maxPending = 2000,
  int batchSize = 64,
  Duration flushInterval = const Duration(milliseconds: 200),
}) =>
    _AprsIngestWorkerWeb(
      maxPending: maxPending,
      batchSize: batchSize,
      flushInterval: flushInterval,
    );
