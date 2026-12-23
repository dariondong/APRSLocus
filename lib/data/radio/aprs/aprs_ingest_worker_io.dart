import 'dart:async';
import 'dart:isolate';

import '../../../domain/radio/aprs/aprs_ingest_queue.dart';
import '../../../domain/radio/aprs/aprs_line_parser.dart';
import 'aprs_ingest_worker.dart';

void _ingestWorkerMain(
  (SendPort mainPort, int maxPending, int batchSize, int flushMs) init,
) {
  final mainPort = init.$1;
  final queue = AprsIngestQueue(
    maxPending: init.$2,
    batchSize: init.$3,
  );
  final flushInterval = Duration(milliseconds: init.$4);
  final cmdPort = ReceivePort();
  mainPort.send(cmdPort.sendPort);
  Timer? timer;

  void flushNow({bool drainAll = false}) {
    timer?.cancel();
    timer = null;
    if (queue.isEmpty) return;
    final items = drainAll ? queue.drainAll() : queue.drainBatch();
    mainPort.send(('batch', items, queue.droppedCount));
    if (!drainAll && !queue.isEmpty) {
      timer = Timer(flushInterval, flushNow);
    }
  }

  cmdPort.listen((Object? message) {
    if (message is! Record) return;
    switch (message) {
      case ('line', String line, bool rf, String source, bool fromAcn):
        final parsed = parseAprsLine(
          line,
          rf: rf,
          source: source,
          fromAcn: fromAcn,
        );
        queue.enqueue(parsed);
        if (queue.shouldFlushNow) {
          flushNow();
        } else if (!queue.isEmpty && timer == null) {
          timer = Timer(flushInterval, flushNow);
        }
      case ('ignored', List<String> calls):
        queue.setIgnoredCalls(calls);
      case ('flush', int id):
        flushNow(drainAll: true);
        mainPort.send(('flushed', id));
      case ('shutdown',):
        timer?.cancel();
        timer = null;
        queue.clear();
        cmdPort.close();
    }
  });
}

class _AprsIngestWorkerIo implements AprsIngestWorker {
  _AprsIngestWorkerIo({
    required this.maxPending,
    required this.batchSize,
    required this.flushInterval,
  });

  final int maxPending;
  final int batchSize;
  final Duration flushInterval;

  final StreamController<List<ParsedAprsLine>> _batches =
      StreamController<List<ParsedAprsLine>>.broadcast();
  final Map<int, Completer<void>> _flushWaiters = {};
  final List<(String, bool, String, bool)> _preSpawnLines = [];

  Isolate? _isolate;
  ReceivePort? _receivePort;
  SendPort? _workerSend;
  Future<SendPort?>? _spawning;
  List<String> _ignored = const <String>[];
  int _nextFlushId = 0;
  int _droppedCount = 0;
  bool _disposed = false;
  String? lastError;

  @override
  Stream<List<ParsedAprsLine>> get batches => _batches.stream;

  @override
  int get droppedCount => _droppedCount;

  Future<SendPort?> _ensureWorker() {
    if (_disposed) return Future<SendPort?>.value(null);
    final existing = _workerSend;
    if (existing != null) return Future<SendPort?>.value(existing);
    final pending = _spawning;
    if (pending != null) return pending;
    final future = _spawn();
    _spawning = future;
    return future.whenComplete(() {
      if (identical(_spawning, future)) _spawning = null;
    });
  }

  Future<SendPort?> _spawn() async {
    final receivePort = ReceivePort();
    _receivePort = receivePort;
    final ready = Completer<SendPort>();
    receivePort.listen((Object? message) {
      if (!ready.isCompleted && message is SendPort) {
        ready.complete(message);
        return;
      }
      if (message is! Record) return;
      switch (message) {
        case ('batch', List<ParsedAprsLine> items, int dropped):
          _droppedCount = dropped;
          if (!_disposed && !_batches.isClosed && items.isNotEmpty) {
            _batches.add(items);
          }
        case ('flushed', int id):
          final waiter = _flushWaiters.remove(id);
          if (waiter != null && !waiter.isCompleted) waiter.complete();
      }
    });
    try {
      final spawned = await Isolate.spawn(
        _ingestWorkerMain,
        (
          receivePort.sendPort,
          maxPending,
          batchSize,
          flushInterval.inMilliseconds,
        ),
        debugName: 'aprs-ingest-worker',
      );
      if (_disposed || !identical(_receivePort, receivePort)) {
        spawned.kill(priority: Isolate.immediate);
        return null;
      }
      _isolate = spawned;
      final sendPort = await ready.future;
      if (_disposed || !identical(_receivePort, receivePort)) {
        sendPort.send(('shutdown',));
        return null;
      }
      _workerSend = sendPort;
      if (_ignored.isNotEmpty) {
        sendPort.send(('ignored', _ignored));
      }
      for (final item in _preSpawnLines) {
        sendPort.send(('line', item.$1, item.$2, item.$3, item.$4));
      }
      _preSpawnLines.clear();
      return sendPort;
    } catch (e) {
      lastError = '$e';
      if (identical(_receivePort, receivePort)) {
        receivePort.close();
        _receivePort = null;
      }
      _isolate?.kill(priority: Isolate.immediate);
      _isolate = null;
      return null;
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
    final sendPort = _workerSend;
    if (sendPort != null) {
      sendPort.send(('line', line, rf, source, fromAcn));
      return;
    }
    _preSpawnLines.add((line, rf, source, fromAcn));
    unawaited(_ensureWorker());
  }

  @override
  void setIgnoredCalls(Set<String> calls) {
    _ignored = calls.map((c) => c.trim().toUpperCase()).toList();
    _workerSend?.send(('ignored', _ignored));
  }

  @override
  Future<void> flush() async {
    if (_disposed) return;
    final sendPort = await _ensureWorker();
    if (sendPort == null || _disposed) return;
    final id = ++_nextFlushId;
    final waiter = Completer<void>();
    _flushWaiters[id] = waiter;
    sendPort.send(('flush', id));
    await waiter.future;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final waiter in _flushWaiters.values) {
      if (!waiter.isCompleted) waiter.complete();
    }
    _flushWaiters.clear();
    _preSpawnLines.clear();
    _workerSend?.send(('shutdown',));
    _workerSend = null;
    _receivePort?.close();
    _receivePort = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    await _batches.close();
  }
}

AprsIngestWorker createAprsIngestWorker({
  int maxPending = 2000,
  int batchSize = 64,
  Duration flushInterval = const Duration(milliseconds: 200),
}) =>
    _AprsIngestWorkerIo(
      maxPending: maxPending,
      batchSize: batchSize,
      flushInterval: flushInterval,
    );
