import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../../../domain/radio/aprs/aprs_base.dart';
import '../../../domain/radio/aprs/aprs_ingest_queue.dart';
import '../../../domain/radio/aprs/aprs_line_parser.dart';
import '../../../model/app_info.dart';
import '../../../utils/text_decode.dart';

const Duration _kFlushInterval = Duration(milliseconds: 200);

class _LineBuffer {
  Uint8List _buf = Uint8List(4096);
  int _start = 0;
  int _end = 0;

  void clear() {
    _start = 0;
    _end = 0;
  }

  void add(List<int> data) {
    final len = data.length;
    if (len == 0) return;
    if (_end + len > _buf.length) {
      final live = _end - _start;
      if (live + len <= _buf.length) {
        if (live > 0 && _start > 0) {
          _buf.setRange(0, live, _buf, _start);
        }
        _start = 0;
        _end = live;
      } else {
        var nextCap = _buf.length << 1;
        while (nextCap < live + len) {
          nextCap <<= 1;
        }
        final next = Uint8List(nextCap);
        if (live > 0) {
          next.setRange(0, live, _buf, _start);
        }
        _buf = next;
        _start = 0;
        _end = live;
      }
    }
    _buf.setRange(_end, _end + len, data);
    _end += len;
  }

  Uint8List? takeLineBytes() {
    for (var i = _start; i < _end; i++) {
      if (_buf[i] == 10) {
        final line = _buf.sublist(_start, i);
        _start = i + 1;
        if (_start == _end) {
          _start = 0;
          _end = 0;
        }
        return line;
      }
    }
    return null;
  }
}

void _aprsSocketWorkerMain(SendPort mainPort) {
  final cmdPort = ReceivePort();
  mainPort.send(cmdPort.sendPort);

  Socket? sock;
  StreamSubscription<Uint8List>? sub;
  final lineBuf = _LineBuffer();
  final queue = AprsIngestQueue();
  Timer? flushTimer;
  var activeGen = 0;
  var sourceTag = 'aprsis';
  var fromAcn = false;
  var pendingRxDelta = 0;

  void flushQueue(int gen, {bool drainAll = false}) {
    flushTimer?.cancel();
    flushTimer = null;
    if (queue.isEmpty && pendingRxDelta == 0) return;
    final items = drainAll ? queue.drainAll() : queue.drainBatch();
    final rxDelta = pendingRxDelta;
    pendingRxDelta = 0;
    mainPort.send(('batch', gen, items, rxDelta, queue.droppedCount));
    if (!drainAll && !queue.isEmpty) {
      flushTimer = Timer(_kFlushInterval, () => flushQueue(gen));
    }
  }

  void teardownSocket() {
    flushTimer?.cancel();
    flushTimer = null;
    final oldSub = sub;
    sub = null;
    if (oldSub != null) {
      unawaited(oldSub.cancel().catchError((Object e) {
        mainPort.send(('error', '$e'));
      }));
    }
    final oldSock = sock;
    sock = null;
    if (oldSock != null) {
      try {
        oldSock.destroy();
      } on SocketException catch (e) {
        mainPort.send(('error', '$e'));
      }
    }
    lineBuf.clear();
    queue.clear();
    pendingRxDelta = 0;
  }

  void handleGone(int gen) {
    if (gen != activeGen) return;
    activeGen++;
    flushQueue(gen, drainAll: true);
    teardownSocket();
    mainPort.send(('gone', gen));
  }

  cmdPort.listen((Object? message) async {
    if (message is! Record) return;
    switch (message) {
      case (
          'connect',
          int gen,
          String host,
          int port,
          String loginLine,
          String nextSource,
          bool nextFromAcn,
          List<String> ignored,
        ):
        teardownSocket();
        activeGen = gen;
        sourceTag = nextSource;
        fromAcn = nextFromAcn;
        queue.setIgnoredCalls(ignored);
        Socket? nextSock;
        try {
          nextSock = await Socket.connect(
            host,
            port,
            timeout: const Duration(seconds: 10),
          );
          if (gen != activeGen) {
            nextSock.destroy();
            return;
          }
          nextSock.setOption(SocketOption.tcpNoDelay, true);
          nextSock.write(loginLine);
        } catch (e) {
          nextSock?.destroy();
          if (gen == activeGen) {
            mainPort.send(('error', '$e'));
            mainPort.send(('connected', gen, false));
          }
          return;
        }
        sock = nextSock;
        sub = nextSock.listen(
          (Uint8List data) {
            if (gen != activeGen) return;
            lineBuf.add(data);
            while (true) {
              final lineBytes = lineBuf.takeLineBytes();
              if (lineBytes == null) break;
              final line = decodeAprsBytes(lineBytes).trimRight();
              if (line.isEmpty) continue;
              pendingRxDelta++;
              final parsed = parseAprsLine(
                line,
                rf: false,
                source: sourceTag,
                fromAcn: fromAcn,
              );
              queue.enqueue(parsed);
            }
            if (queue.shouldFlushNow) {
              flushQueue(gen);
            } else if (!queue.isEmpty && flushTimer == null) {
              flushTimer = Timer(_kFlushInterval, () => flushQueue(gen));
            }
          },
          onError: (Object _) => handleGone(gen),
          onDone: () => handleGone(gen),
          cancelOnError: true,
        );
        mainPort.send(('connected', gen, true));
      case ('send', int gen, String payload):
        final current = sock;
        if (gen != activeGen || current == null) return;
        try {
          current.write(payload);
        } on SocketException {
          handleGone(gen);
        }
      case ('ignored', List<String> calls):
        queue.setIgnoredCalls(calls);
      case ('disconnect', int gen):
        if (gen != activeGen) return;
        activeGen++;
        teardownSocket();
      case ('shutdown',):
        activeGen++;
        teardownSocket();
        cmdPort.close();
    }
  });
}

class AprsIo extends AprsConnector {
  @override
  bool get supportsAccountLogin => true;

  @override
  bool get emitsParsedBatches => true;

  Isolate? _isolate;
  ReceivePort? _receivePort;
  SendPort? _workerSend;
  Future<SendPort?>? _spawning;
  Completer<bool>? _connectCompleter;
  int _gen = 0;
  bool _disposed = false;
  List<String> _ignoredCalls = const <String>[];
  String? lastError;

  Future<SendPort?> _ensureWorker() {
    if (_disposed) return Future<SendPort?>.value(null);
    final existing = _workerSend;
    if (existing != null) return Future<SendPort?>.value(existing);
    final pending = _spawning;
    if (pending != null) return pending;
    final future = _spawnWorker();
    _spawning = future;
    return future.whenComplete(() {
      if (identical(_spawning, future)) _spawning = null;
    });
  }

  Future<SendPort?> _spawnWorker() async {
    final receivePort = ReceivePort();
    _receivePort = receivePort;
    final ready = Completer<SendPort>();
    receivePort.listen((Object? message) {
      if (!ready.isCompleted && message is SendPort) {
        ready.complete(message);
        return;
      }
      if (message == null || message is List) {
        if (!ready.isCompleted) {
          lastError = message is List && message.isNotEmpty
              ? '${message.first}'
              : 'APRS worker exited before ready';
          ready.completeError(StateError(lastError!));
        } else {
          _handleWorkerExit(receivePort);
        }
        return;
      }
      _handleWorkerMessage(message);
    });
    try {
      final spawned = await Isolate.spawn(
        _aprsSocketWorkerMain,
        receivePort.sendPort,
        debugName: 'aprs-ingest-socket',
        onExit: receivePort.sendPort,
        onError: receivePort.sendPort,
      );
      if (_disposed || !identical(_receivePort, receivePort)) {
        spawned.kill(priority: Isolate.immediate);
        return null;
      }
      _isolate = spawned;
      final workerPort = await ready.future;
      if (_disposed || !identical(_receivePort, receivePort)) {
        workerPort.send(('shutdown',));
        return null;
      }
      _workerSend = workerPort;
      return workerPort;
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

  void _handleWorkerMessage(Object? message) {
    if (message is! Record) return;
    switch (message) {
      case ('connected', int gen, bool ok):
        if (gen != _gen) return;
        connected = ok;
        final c = _connectCompleter;
        _connectCompleter = null;
        if (c != null && !c.isCompleted) c.complete(ok);
        if (ok) {
          notifyStateChanged();
        } else {
          emitDisconnected();
        }
      case (
          'batch',
          int gen,
          List<ParsedAprsLine> items,
          int rxDelta,
          int dropped,
        ):
        if (gen != _gen) return;
        rxCount += rxDelta;
        droppedCount = dropped;
        if (items.isNotEmpty) emitParsedBatch(items);
      case ('error', String err):
        lastError = err;
      case ('gone', int gen):
        if (gen != _gen) return;
        connected = false;
        final c = _connectCompleter;
        _connectCompleter = null;
        if (c != null && !c.isCompleted) c.complete(false);
        emitDisconnected();
    }
  }

  void _handleWorkerExit(ReceivePort port) {
    if (_disposed || !identical(_receivePort, port)) return;
    final pending = _connectCompleter;
    _connectCompleter = null;
    if (pending != null && !pending.isCompleted) pending.complete(false);
    final wasConnected = connected;
    connected = false;
    _workerSend = null;
    _isolate = null;
    _receivePort = null;
    port.close();
    if (wasConnected || pending != null) emitDisconnected();
  }

  void _resolvePendingConnect(bool value) {
    final c = _connectCompleter;
    _connectCompleter = null;
    if (c != null && !c.isCompleted) c.complete(value);
  }

  @override
  void setIgnoredCalls(Set<String> calls) {
    _ignoredCalls = calls.map((c) => c.trim().toUpperCase()).toList();
    _workerSend?.send(('ignored', _ignoredCalls));
  }

  @override
  Future<bool> connect() async {
    _resolvePendingConnect(false);
    final prevGen = _gen;
    final gen = ++_gen;
    connected = false;
    _workerSend?.send(('disconnect', prevGen));
    final workerPort = await _ensureWorker();
    if (gen != _gen) return false;
    if (workerPort == null) {
      emitDisconnected();
      return false;
    }
    final completer = Completer<bool>();
    _connectCompleter = completer;
    final loginLine =
        'user $callsign pass $passcode vers APRSlocus ${AppInfo.version}'
        '${authSegment} filter $filter\r\n';
    workerPort.send((
      'connect',
      gen,
      server,
      port,
      loginLine,
      sourceTag,
      fromAcn,
      _ignoredCalls,
    ));
    return completer.future;
  }

  @override
  bool send(String raw) {
    final port = _workerSend;
    if (!connected || port == null) return false;
    port.send(('send', _gen, '$raw\r\n'));
    return true;
  }

  @override
  void disconnect() {
    _resolvePendingConnect(false);
    final prevGen = _gen++;
    connected = false;
    _workerSend?.send(('disconnect', prevGen));
    emitDisconnected();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _resolvePendingConnect(false);
    _gen++;
    connected = false;
    _workerSend?.send(('shutdown',));
    _workerSend = null;
    _receivePort?.close();
    _receivePort = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    super.dispose();
  }
}

AprsConnector createAprs() => AprsIo();
