import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import '../../../domain/radio/k10/k10_aprs_cps_contract.dart';
import '../../../domain/radio/k10/k10_aprs_tx.dart';
import '../../../domain/radio/k10/k10_aprs_types.dart';
import '../../../model/device/k10_aprs_config.dart';
import '../../../model/device/k10_history.dart';
import '../../../domain/radio/afsk_codec.dart';
import '../../../domain/radio/tnc_framing.dart';

export '../../../domain/radio/k10/k10_aprs_types.dart';

enum _K10TxDeferred implements Exception { recentReceive }

class _K10TxJob {
  _K10TxJob(
    this.snapshot,
    this.frame,
    this.allowed,
    this.priority,
    this.deadline,
    this.key,
  );
  final K10AprsSnapshot snapshot;
  final List<int> frame;
  final bool Function() allowed;
  final K10TxPriority priority;
  final DateTime deadline;
  final String? key;
  final result = Completer<void>();

  bool get waitsForTurnaround => switch (priority) {
    K10TxPriority.ack ||
    K10TxPriority.digipeat ||
    K10TxPriority.gateMessage ||
    K10TxPriority.gatePosition => true,
    _ => false,
  };
}

typedef _Session = ({String peer, int generation, int nonce, bool usb});

class K10AprsCps implements K10AprsCpsContract {
  K10AprsCps({
    required this._peer,
    required this._send,
    this.usb,
    this.wholeFrameWriteAcks,
  });

  static const _blockSize = 128;
  static const _replyTimeout = Duration(seconds: 4);
  static const _writeTimeout = Duration(seconds: 20);
  static const _spacing = Duration(milliseconds: 120);
  static const _rebootDelay = Duration(seconds: 1);
  static const _rxTurnaround = Duration(seconds: 2);
  static final _rebootBody = Uint8List.fromList([0xDD, 0x05, 0, 0]);
  final String? Function() _peer;
  final void Function(Uint8List) _send;
  final bool Function()? usb;
  final bool Function()? wholeFrameWriteAcks;
  final _sendClock = Stopwatch();
  int _generation = 0;
  bool _busy = false;
  bool _txUncertain = false;
  ({int command, int? address, Completer<Uint8List> result})? _pending;
  ({int size, Completer<void> result})? _pendingWrite;

  bool get busy => _busy;
  K10AprsSnapshot? _lastSnapshot;

  K10AprsSnapshot? get lastSnapshot => _lastSnapshot;
  bool get txUncertain => _txUncertain;

  final List<_K10TxJob> _txQueue = [];
  Timer? _txTimer;
  _K10TxJob? _activeTx;
  DateTime? _lastRfAttempt;
  final _rfReceiveClock = Stopwatch();
  int _txEpoch = 0;
  void Function()? onSnapshotInvalidated;
  static const maxQueuedTx = 16;
  static const maxQueuedAcks = 8;

  int get pendingTxCount => _txQueue.length;
  bool get transmitting => _activeTx != null;
  int _txAcceptedCount = 0;
  int get txAcceptedCount => _txAcceptedCount;
  int get pendingAckCount =>
      _txQueue.where((job) => job.priority == K10TxPriority.ack).length;
  bool get scheduledTxBusy => _activeTx != null || _txQueue.isNotEmpty;

  int _gapSeconds(K10AprsSnapshot snapshot) {
    final gap = int.tryParse(snapshot.config.value(K10AprsField.gap)) ?? 60;
    return gap.clamp(15, 60).toInt();
  }

  void noteRfReceived() {
    _rfReceiveClock
      ..reset()
      ..start();
  }

  Duration get _receiveWait => _rfReceiveClock.isRunning
      ? _rxTurnaround - _rfReceiveClock.elapsed
      : Duration.zero;

  Future<void> scheduleTransmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
    required K10TxPriority priority,
    Duration lifetime = const Duration(seconds: 65),
    String? key,
  }) {
    if (!snapshot.supportsTx) throw K10AprsFailure.unsupported;
    if (_txUncertain) throw K10AprsFailure.txUncertain;
    if (!isCurrent(snapshot) || !identical(snapshot, _lastSnapshot)) {
      throw K10AprsFailure.conflict;
    }
    if (!allowed()) throw K10AprsFailure.txCancelled;
    if (frame.length < 16 ||
        frame.length > K10AprsTx.maxFrameLength ||
        !K10AprsTx.validPreamble(snapshot.config)) {
      throw K10AprsFailure.txInvalid;
    }
    if (key != null &&
        (_activeTx?.key == key || _txQueue.any((job) => job.key == key))) {
      throw K10AprsFailure.busy;
    }
    if (priority == K10TxPriority.ack && pendingAckCount >= maxQueuedAcks) {
      throw K10AprsFailure.busy;
    }
    if (_txQueue.length >= maxQueuedTx) {
      var victim = -1;
      for (var i = 0; i < _txQueue.length; i++) {
        if (_txQueue[i].priority.index > priority.index &&
            (victim < 0 ||
                _txQueue[i].priority.index > _txQueue[victim].priority.index))
          victim = i;
      }
      if (victim < 0) throw K10AprsFailure.busy;
      _txQueue
          .removeAt(victim)
          .result
          .completeError(K10AprsFailure.txCancelled);
    }
    final job = _K10TxJob(
      snapshot,
      List<int>.of(frame),
      allowed,
      priority,
      DateTime.now().add(lifetime),
      key,
    );
    _txQueue.add(job);
    _scheduleTxPump(Duration.zero);
    return job.result.future;
  }

  void _scheduleTxPump(Duration delay) {
    if (_txQueue.isEmpty || _activeTx != null) return;
    _txTimer?.cancel();
    _txTimer = Timer(delay, _pumpTx);
  }

  bool _jobValid(_K10TxJob job) {
    try {
      return !_txUncertain &&
          isCurrent(job.snapshot) &&
          identical(job.snapshot, _lastSnapshot) &&
          DateTime.now().isBefore(job.deadline) &&
          job.allowed();
    } catch (_) {
      return false;
    }
  }

  void _pumpTx() {
    _txTimer = null;
    if (_activeTx != null) return;
    for (final job in List<_K10TxJob>.of(_txQueue)) {
      if (!_jobValid(job)) {
        _txQueue.remove(job);
        job.result.completeError(
          _txUncertain
              ? K10AprsFailure.txUncertain
              : K10AprsFailure.txCancelled,
        );
      }
    }
    if (_txQueue.isEmpty) return;
    if (_busy) {
      _scheduleTxPump(const Duration(milliseconds: 250));
      return;
    }
    final last = _lastRfAttempt;
    if (last != null &&
        DateTime.now().difference(last).inMilliseconds <
            _gapSeconds(_txQueue.first.snapshot) * 1000) {
      _scheduleTxPump(const Duration(milliseconds: 250));
      return;
    }

    final wait = _receiveWait;
    _K10TxJob? best;
    for (final candidate in _txQueue) {
      if (candidate.waitsForTurnaround && wait > Duration.zero) continue;
      if (best == null || candidate.priority.index < best.priority.index) {
        best = candidate;
      }
    }
    final job = best;
    if (job == null) {
      _scheduleTxPump(wait);
      return;
    }

    _activeTx = job;
    final epoch = _txEpoch;
    final generation = _generation;
    unawaited(() async {
      var submitted = false;
      try {
        await _transmit(
          job.snapshot,
          job.frame,
          allowed: () =>
              _txEpoch == epoch && _txQueue.contains(job) && _jobValid(job),
          beforeSend: () {
            if (job.waitsForTurnaround && _receiveWait > Duration.zero) {
              throw _K10TxDeferred.recentReceive;
            }
            _txQueue.remove(job);
            submitted = true;
          },
        );
        job.result.complete();
      } on _K10TxDeferred {
      } catch (error, stack) {
        _txQueue.remove(job);
        if (!job.result.isCompleted) job.result.completeError(error, stack);
      } finally {
        if (submitted && generation == _generation) {
          _lastRfAttempt = DateTime.now();
        }
        _activeTx = null;
        _scheduleTxPump(Duration.zero);
      }
    }());
  }

  void cancelScheduled() {
    _txEpoch++;
    _txTimer?.cancel();
    _txTimer = null;
    final jobs = List<_K10TxJob>.of(_txQueue);
    _txQueue.clear();
    for (final job in jobs) {
      job.result.completeError(K10AprsFailure.txCancelled);
    }
  }

  bool isCurrent(K10AprsSnapshot snapshot) =>
      snapshot.matchesSession(_peer(), _generation);

  void linkClosed() {
    cancelScheduled();
    _lastRfAttempt = null;
    _rfReceiveClock
      ..stop()
      ..reset();
    _generation++;
    _lastSnapshot = null;
    _txUncertain = false;
    _reject(K10AprsFailure.disconnected);
  }

  void writeFailed() => _reject(K10AprsFailure.transport);

  void acceptWriteAck(int size) {
    final write = _pendingWrite;
    if (write != null && size == write.size && !write.result.isCompleted) {
      write.result.complete();
    }
  }

  Future<void> _expectWriteAck(int size, {required bool wholeFrame}) {
    final result = Completer<void>();
    _pendingWrite = (size: size, result: result);
    return result.future.timeout(
      wholeFrame ? _writeTimeout : _replyTimeout,
      onTimeout: () => throw (wholeFrame
          ? K10AprsFailure.transport
          : K10AprsFailure.timeout),
    );
  }

  void _reject(K10AprsFailure error) {
    final pending = _pending;
    if (pending != null && !pending.result.isCompleted) {
      pending.result.completeError(error);
    }
    final write = _pendingWrite?.result;
    if (write != null && !write.isCompleted) write.completeError(error);
  }

  void acceptReply(Uint8List body) {
    final pending = _pending;
    if (pending == null || pending.result.isCompleted) return;
    final view = ByteData.sublistView(body);
    if (view.getUint16(0, Endian.little) != pending.command ||
        (pending.address != null &&
            view.getUint32(4, Endian.little) != pending.address)) {
      return;
    }
    pending.result.complete(body);
  }

  void _invalidateSnapshot() {
    cancelScheduled();
    if (_lastSnapshot != null) onSnapshotInvalidated?.call();
    _lastSnapshot = null;
  }

  Future<K10AprsSnapshot> read({bool reuseUnchanged = false}) =>
      _run((session) async {
        final previous = _lastSnapshot;
        if (!reuseUnchanged) _invalidateSnapshot();
        try {
          final version = await _hello(session);
          final raw = await _readConfig(session);
          _ensureSession(session);
          if (reuseUnchanged &&
              previous != null &&
              identical(_lastSnapshot, previous) &&
              isCurrent(previous) &&
              version == previous.version &&
              _sameBytes(raw, previous.config.copyBytes())) {
            return previous;
          }
          if (reuseUnchanged) _invalidateSnapshot();
          _txUncertain = false;
          return _lastSnapshot = K10AprsSnapshot(
            peer: session.peer,
            generation: session.generation,
            version: version,
            config: K10AprsConfig(raw),
            usb: session.usb,
          );
        } on K10AprsFailure {
          if (reuseUnchanged && identical(_lastSnapshot, previous)) {
            _invalidateSnapshot();
          }
          rethrow;
        }
      });

  Future<K10AprsSnapshot> save(
    K10AprsSnapshot snapshot,
    Map<K10AprsField, String> changes,
  ) async {
    final original = snapshot.config.copyBytes();
    final edited = snapshot.config.edit(changes).copyBytes();
    if (_sameBytes(original, edited)) return snapshot;
    return _run((session) async {
      _invalidateSnapshot();
      await _checkSnapshot(session, snapshot);
      final current = await _readConfig(session);
      final desired = Uint8List.fromList(current);
      for (final field in changes.keys) {
        final offsets = field.offsets;
        if (offsets.every((i) => edited[i] == original[i])) continue;
        if (offsets.any((i) => current[i] != original[i]) &&
            offsets.any((i) => current[i] != edited[i])) {
          throw K10AprsFailure.conflict;
        }
        for (final i in offsets) {
          desired[i] = edited[i];
        }
      }

      var writeAttempted = false;
      try {
        for (final offset in [_blockSize, 0]) {
          final page = desired.sublist(offset, offset + _blockSize);
          if (_sameBytes(page, current.sublist(offset, offset + _blockSize))) {
            continue;
          }
          writeAttempted = true;
          final address = K10AprsConfig.address + offset;
          await _writeBlock(session, address, page);
          if (!_sameBytes(page, await _readBlock(session, address))) {
            throw K10AprsFailure.uncertain;
          }
        }
      } on K10AprsFailure {
        if (writeAttempted) throw K10AprsFailure.uncertain;
        rethrow;
      }
      return _lastSnapshot = K10AprsSnapshot(
        peer: session.peer,
        generation: session.generation,
        version: snapshot.version,
        config: K10AprsConfig(desired),
        usb: session.usb,
      );
    });
  }

  Future<void> rebootAfterSave(K10AprsSnapshot snapshot) =>
      _run((session) async {
        if (!snapshot.supportsReboot) throw K10AprsFailure.unsupported;
        if (!isCurrent(snapshot) || !identical(snapshot, _lastSnapshot)) {
          throw K10AprsFailure.conflict;
        }
        await Future<void>.delayed(_rebootDelay);
        _ensureSession(session);
        final frame = UvK10Framing.encodeCps(_rebootBody, usb: session.usb);
        final acknowledgement = _expectWriteAck(
          frame.length,
          wholeFrame: wholeFrameWriteAcks?.call() == true,
        );
        try {
          try {
            _send(frame);
          } catch (_) {
            writeFailed();
          }
          await acknowledgement;
        } finally {
          _pendingWrite = null;
        }
      });

  Future<void> syncPosition(K10AprsSnapshot snapshot, K10AprsPhoneFix fix) =>
      _run((session) async {
        await _checkSnapshot(session, snapshot);
        await _hello(session, fix: fix);
      });

  Future<void> readHistory(
    Iterable<K10HistoryRing> rings, {
    required void Function(K10HistoryEntry) onEntry,
    DateTime? since,
    DateTime? through,
  }) => _run((session) async {
    void yieldToTransmit() {
      if (scheduledTxBusy) throw K10AprsFailure.busy;
    }

    Future<Uint8List> read(int address) async {
      Future<Uint8List> request() =>
          _readBlock(session, address, beforeSend: yieldToTransmit);

      try {
        return await request();
      } on K10AprsFailure catch (failure) {
        if (failure != K10AprsFailure.timeout) rethrow;
        return request();
      }
    }

    await _hello(session, beforeSend: yieldToTransmit);
    for (final ring in rings) {
      for (var slot = 0; slot < K10HistoryRing.slots; slot++) {
        final address = ring.address + slot * K10HistoryRing.slotSize;
        final first = await read(address);
        final header = ByteData.sublistView(first);
        if (header.getUint32(0, Endian.little) > K10HistoryRing.sequenceMask ||
            first[20] >= 8) {
          continue;
        }
        final seconds = header.getUint32(4, Endian.little);
        if ((since != null && seconds < since.millisecondsSinceEpoch ~/ 1000) ||
            (through != null &&
                seconds > through.millisecondsSinceEpoch ~/ 1000)) {
          continue;
        }
        var page = first;
        if (first.indexOf(0, K10HistoryRing.frameOffset) < 0) {
          final tail = await read(address + _blockSize);
          final current = await read(address);
          if (!_sameBytes(current, first)) continue;
          page = Uint8List(K10HistoryRing.slotSize)
            ..setAll(0, first)
            ..setAll(_blockSize, tail);
        }
        final record = decodeK10HistoryEntry(ring, page);
        if (record != null) onEntry(record);
      }
    }
  });

  Future<K10AprsChannel> readUsbChannel(K10AprsSnapshot snapshot, int number) =>
      _run((session) async {
        await _checkUsbChannel(session, snapshot, number);
        return _readUsbChannel(session, number);
      });

  Future<bool> saveUsbChannel(
    K10AprsSnapshot snapshot,
    K10AprsChannel channel, {
    required bool receive,
    required int ptt,
    required int preset,
  }) => _run((session) async {
    await _checkUsbChannel(session, snapshot, channel.number);
    final current = await _readUsbChannel(session, channel.number);
    if (!_sameBytes(current.copyBytes(), channel.copyBytes())) {
      throw K10AprsFailure.conflict;
    }
    final supportsChannelAB = snapshot.supportsAprsTxChannelAB;
    if (!supportsChannelAB &&
        preset != channel.preset &&
        (preset == K10AprsChannel.txChannelA ||
            preset == K10AprsChannel.txChannelB)) {
      throw K10AprsFailure.unsupported;
    }
    final desired = channel.edit(
      receive: receive,
      ptt: ptt,
      preset: preset,
      supportsChannelAB: supportsChannelAB,
    );
    if (_sameBytes(desired, current.copyBytes())) return false;
    final address = (channel.number - 1) * 64;
    try {
      await _writeBlock(session, address, desired);
      if (!_sameBytes(desired, await _readBlock(session, address, count: 64))) {
        throw K10AprsFailure.uncertain;
      }
    } on K10AprsFailure {
      throw K10AprsFailure.uncertain;
    }
    return true;
  });

  Future<void> _checkUsbChannel(
    _Session session,
    K10AprsSnapshot snapshot,
    int number,
  ) async {
    RangeError.checkValueInInterval(number, 1, 999, 'number');
    if (!session.usb || !snapshot.supportsUsbChannels) {
      throw K10AprsFailure.unsupported;
    }
    if (!identical(snapshot, _lastSnapshot)) throw K10AprsFailure.conflict;
    await _checkSnapshot(session, snapshot);
  }

  Future<K10AprsChannel> _readUsbChannel(_Session session, int number) async {
    final index = number - 1;
    final attrPage = index ~/ _blockSize * _blockSize;
    final attrCount = min(_blockSize, 999 - attrPage);
    final attributes = await _readBlock(
      session,
      0x11000 + attrPage,
      count: attrCount,
    );
    if (attributes[index - attrPage] >= 7) {
      throw K10AprsFailure.emptyChannel;
    }
    final data = await _readBlock(session, index * 64, count: 64);
    final channel = K10AprsChannel(number, data);
    if (channel.frequency <= 0 || channel.frequency > 1000) {
      throw K10AprsFailure.emptyChannel;
    }
    return channel;
  }

  Future<void> transmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
  }) => _transmit(snapshot, frame, allowed: allowed);

  Future<void> _transmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
    void Function()? beforeSend,
  }) async {
    if (!snapshot.supportsTx) throw K10AprsFailure.unsupported;
    if (_txUncertain) throw K10AprsFailure.txUncertain;
    if (frame.length < 16 ||
        frame.length > K10AprsTx.maxFrameLength ||
        !K10AprsTx.validPreamble(snapshot.config)) {
      throw K10AprsFailure.txInvalid;
    }
    final wire = Hdlc.appendFcs(frame);
    final body = Uint8List(8 + K10AprsTx.maxWireFrameLength);
    ByteData.sublistView(body)
      ..setUint16(0, 0x02DD, Endian.little)
      ..setUint16(2, body.length - 4, Endian.little)
      ..setUint16(4, wire.length, Endian.little);
    body.setRange(8, 8 + wire.length, wire);
    await _run((session) async {
      if (!allowed()) throw K10AprsFailure.txCancelled;
      if (!isCurrent(snapshot) || !identical(snapshot, _lastSnapshot)) {
        throw K10AprsFailure.conflict;
      }
      if (await _hello(session) != snapshot.version) {
        throw K10AprsFailure.unsupported;
      }
      Uint8List reply;
      try {
        reply = await _exchange(
          session,
          body,
          0x02DE,
          timeout: const Duration(seconds: 10),
          beforeSend: () {
            if (!allowed()) throw K10AprsFailure.txCancelled;
            beforeSend?.call();
          },
        );
      } on K10AprsFailure catch (error) {
        if (error == K10AprsFailure.timeout ||
            error == K10AprsFailure.transport) {
          if (isCurrent(snapshot)) {
            _txUncertain = true;
            try {
              final version = await _hello(session);
              if (version == snapshot.version && isCurrent(snapshot)) {
                _txUncertain = false;
              }
            } on K10AprsFailure {
              _txUncertain = isCurrent(snapshot);
            }
          }
          throw K10AprsFailure.txUncertain;
        }
        rethrow;
      }
      if (reply[4] != 0) throw K10AprsFailure.txRejected;
      _txAcceptedCount++;
    });
  }

  Future<void> _checkSnapshot(
    _Session session,
    K10AprsSnapshot snapshot,
  ) async {
    if (!isCurrent(snapshot)) throw K10AprsFailure.conflict;
    if (!snapshot.writable || await _hello(session) != snapshot.version) {
      throw K10AprsFailure.unsupported;
    }
  }

  Future<T> _run<T>(Future<T> Function(_Session) operation) async {
    if (_busy) throw K10AprsFailure.busy;
    final peer = _peer();
    if (peer == null) throw K10AprsFailure.disconnected;
    _busy = true;
    try {
      return await operation((
        peer: peer,
        generation: _generation,
        nonce: Random.secure().nextInt(0xFFFFFFFE) + 1,
        usb: usb?.call() ?? false,
      ));
    } finally {
      _busy = false;
    }
  }

  void _ensureSession(_Session session) {
    if (session.generation != _generation || session.peer != _peer()) {
      throw K10AprsFailure.disconnected;
    }
  }

  Future<Uint8List> _exchange(
    _Session session,
    Uint8List body,
    int response, {
    int? address,
    Duration timeout = _replyTimeout,
    void Function()? beforeSend,
  }) async {
    final wait = _spacing - _sendClock.elapsed;
    if (_sendClock.isRunning && wait > Duration.zero) {
      await Future<void>.delayed(wait);
    }
    _ensureSession(session);
    beforeSend?.call();
    final frame = UvK10Framing.encodeCps(body, usb: session.usb);
    final result = Completer<Uint8List>();
    _pending = (command: response, address: address, result: result);
    Future<Uint8List> awaitReply() => result.future.timeout(
      timeout,
      onTimeout: () => throw K10AprsFailure.timeout,
    );
    var reply = wholeFrameWriteAcks?.call() == true
        ? Future.wait<Uint8List>([
            result.future,
            _expectWriteAck(frame.length, wholeFrame: true).then((_) {
              _sendClock
                ..reset()
                ..start();
              return awaitReply();
            }),
          ], eagerError: true).then((results) => results.first)
        : awaitReply();
    if (response == 0x02DE) {
      reply = reply.onError<K10AprsFailure>((error, stack) {
        if (result.isCompleted) return result.future;
        Error.throwWithStackTrace(error, stack);
      });
    }
    try {
      _sendClock
        ..reset()
        ..start();
      try {
        _send(frame);
      } catch (_) {
        writeFailed();
      }
      return await reply;
    } finally {
      _pending = null;
      _pendingWrite = null;
    }
  }

  Future<String> _hello(
    _Session session, {
    K10AprsPhoneFix? fix,
    void Function()? beforeSend,
  }) async {
    final body = Uint8List(28);
    final view = ByteData.sublistView(body)
      ..setUint16(0, 0x02BC, Endian.little)
      ..setUint16(2, session.usb ? 4 : 24, Endian.little)
      ..setUint32(4, session.nonce, Endian.little)
      ..setUint32(
        8,
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        Endian.little,
      );
    fix?.writeToHello(view);
    final reply = await _exchange(
      session,
      body,
      0x02BD,
      beforeSend: beforeSend,
    );
    final version = String.fromCharCodes(
      reply
          .sublist(4, 20)
          .takeWhile((byte) => byte >= 0x20 && byte <= 0x7E && byte != 0x40),
    ).trim();
    if (reply[22] != 0 || !k10FirmwareSupported(version)) {
      throw K10AprsFailure.unsupported;
    }
    if (reply[20] != 0) throw K10AprsFailure.protected;
    return version;
  }

  Future<Uint8List> _readConfig(_Session session) async {
    final first = await _readBlock(session, K10AprsConfig.address);
    final second = await _readBlock(
      session,
      K10AprsConfig.address + _blockSize,
    );
    final raw = Uint8List.fromList([...first, ...second]);
    if (raw.every((value) => value == 0) ||
        raw.every((value) => value == 0xFF)) {
      throw K10AprsFailure.empty;
    }
    return raw;
  }

  Uint8List _block(
    _Session session,
    int address,
    int count, {
    Uint8List? write,
  }) {
    final body = Uint8List(write == null ? 16 : 16 + _blockSize);
    final view = ByteData.sublistView(body)
      ..setUint16(0, write == null ? 0x02C3 : 0x02C5, Endian.little)
      ..setUint16(2, session.usb ? 12 : body.length - 4, Endian.little)
      ..setUint32(4, address, Endian.little)
      ..setUint16(8, count, Endian.little)
      ..setUint32(12, session.nonce, Endian.little);
    if (write != null) {
      if (!session.usb) view.setUint8(10, 1);
      body.setRange(16, 16 + write.length, write);
    }
    return body;
  }

  Future<Uint8List> _readBlock(
    _Session session,
    int address, {
    int count = _blockSize,
    void Function()? beforeSend,
  }) async {
    final reply = await _exchange(
      session,
      _block(session, address, count),
      0x02C4,
      address: address,
      beforeSend: beforeSend,
    );
    if (reply.length != 12 + count ||
        ByteData.sublistView(reply).getUint16(8, Endian.little) != count) {
      throw K10AprsFailure.transport;
    }
    return Uint8List.sublistView(reply, 12);
  }

  Future<void> _writeBlock(
    _Session session,
    int address,
    Uint8List data,
  ) async {
    await _exchange(
      session,
      _block(session, address, data.length, write: data),
      0x02C6,
      address: address,
    );
  }
}

bool _sameBytes(Uint8List left, Uint8List right) {
  if (left.length != right.length) return false;
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }
  return true;
}
