import '../../../domain/radio/aprs/aprs_line_parser.dart';
import 'aprs_ingest_worker_web.dart'
    if (dart.library.io) 'aprs_ingest_worker_io.dart' as impl;

abstract class AprsIngestWorker {
  Stream<List<ParsedAprsLine>> get batches;

  int get droppedCount;

  void enqueue({
    required String line,
    required bool rf,
    required String source,
    bool fromAcn = false,
  });

  void setIgnoredCalls(Set<String> calls);

  Future<void> flush();

  Future<void> dispose();
}

AprsIngestWorker createAprsIngestWorker({
  int maxPending = 2000,
  int batchSize = 64,
  Duration flushInterval = const Duration(milliseconds: 200),
}) =>
    impl.createAprsIngestWorker(
      maxPending: maxPending,
      batchSize: batchSize,
      flushInterval: flushInterval,
    );
