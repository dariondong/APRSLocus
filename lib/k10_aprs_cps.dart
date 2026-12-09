import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'k10_aprs_settings.dart';
import 'k10_aprs_tx.dart';
import 'afsk.dart' show Hdlc;
import 'tnc_framing.dart';

enum K10AprsFailure implements Exception {
  disconnected,
  busy,
  timeout,
  transport,
  unsupported,
  protected,
  empty,
  conflict,
  uncertain,
  txRejected,
  txUncertain,
  txCancelled,
  txInvalid,
}

class K10AprsSnapshot {
  const K10AprsSnapshot._(
    this._peer,
    this._generation,
    this.version,
    this.config,
  );

  final String _peer;
  final int _generation;
  final String version;
  final K10AprsConfig config;

  bool get writable => version == '8.01.49' || version == 'K10V7';
  bool get supportsReboot => version == '8.01.49';
  bool get supportsTx => version == '8.01.49';
}

typedef _Session = ({String peer, int generation, int nonce});

/// 官方 Android CPS 的普通写频协议，地址限定在 APRS 的两个配置块。
class K10AprsCps {
  K10AprsCps({required this._peer, required this._send});

  static const _blockSize = 128;
  static const _replyTimeout = Duration(seconds: 4);
  static const _spacing = Duration(milliseconds: 120);
  static const _rebootDelay = Duration(seconds: 1);
  static final _rebootFrame = UvK10Framing.encodeCps(
    Uint8List.fromList([0xDD, 0x05, 0, 0]),
  );
  final String? Function() _peer;
  final void Function(Uint8List) _send;
  final _sendClock = Stopwatch();
  int _generation = 0;
  bool _busy = false;
  bool _txUncertain = false;
  ({int command, int? address, Completer<Uint8List> result})? _pending;
  Completer<void>? _rebootWrite;

  bool get busy => _busy;
  K10AprsSnapshot? _lastSnapshot;

  /// 最近一次 read()/save() 拿到的电台配置；自动喂位置/主页卡片复用，
  /// 不必每 30 秒重读一遍配置。
  K10AprsSnapshot? get lastSnapshot => _lastSnapshot;
  bool get txUncertain => _txUncertain;

  bool isCurrent(K10AprsSnapshot snapshot) =>
      snapshot._peer == _peer() && snapshot._generation == _generation;

  void linkClosed() {
    _generation++;
    _lastSnapshot = null;
    _txUncertain = false;
    _reject(K10AprsFailure.disconnected);
  }

  void writeFailed() => _reject(K10AprsFailure.transport);

  void acceptWriteAck(int size) {
    final write = _rebootWrite;
    if (size == _rebootFrame.length && write != null && !write.isCompleted) {
      write.complete();
    }
  }

  void _reject(K10AprsFailure error) {
    final pending = _pending;
    if (pending != null && !pending.result.isCompleted) {
      pending.result.completeError(error);
    }
    final write = _rebootWrite;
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

  Future<K10AprsSnapshot> read() => _run((session) async {
    _lastSnapshot = null;
    final version = await _hello(session);
    final raw = await _readConfig(session);
    return _lastSnapshot = K10AprsSnapshot._(
      session.peer,
      session.generation,
      version,
      K10AprsConfig(raw),
    );
  });

  Future<K10AprsSnapshot> save(
    K10AprsSnapshot snapshot,
    Map<K10AprsField, String> changes,
  ) async {
    final original = snapshot.config.copyBytes();
    final edited = snapshot.config.edit(changes).copyBytes();
    if (_sameBytes(original, edited)) return snapshot;
    return _run((session) async {
      _lastSnapshot = null;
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

      // 先更新预设及长文本后半，再更新信标格式和来源所在的块。
      // 逐块 ACK 再逐块读回。ACK 本身无法表明原厂是否执行了写入。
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
      return _lastSnapshot = K10AprsSnapshot._(
        session.peer,
        session.generation,
        snapshot.version,
        K10AprsConfig(desired),
      );
    });
  }

  Future<void> rebootAfterSave(K10AprsSnapshot snapshot) => _run((session) async {
    if (!snapshot.supportsReboot) throw K10AprsFailure.unsupported;
    if (!isCurrent(snapshot) || !identical(snapshot, _lastSnapshot)) {
      throw K10AprsFailure.conflict;
    }
    await Future<void>.delayed(_rebootDelay);
    _ensureSession(session);
    final written = Completer<void>();
    _rebootWrite = written;
    final acknowledgement = written.future.timeout(
      _replyTimeout,
      onTimeout: () => throw K10AprsFailure.timeout,
    );
    try {
      try {
        _send(_rebootFrame);
      } catch (_) {
        writeFailed();
      }
      await acknowledgement;
    } finally {
      _rebootWrite = null;
    }
  });

  Future<void> syncPosition(K10AprsSnapshot snapshot, K10AprsPhoneFix fix) =>
      _run((session) async {
        await _checkSnapshot(session, snapshot);
        await _hello(session, fix: fix);
      });

  Future<void> transmit(
    K10AprsSnapshot snapshot,
    List<int> frame, {
    required bool Function() allowed,
  }) async {
    if (!snapshot.supportsTx) throw K10AprsFailure.unsupported;
    if (_txUncertain) throw K10AprsFailure.txUncertain;
    // 原厂 APRS 组帧在 finish() 里把 FCS 追加到帧尾再进调制器；0x02DD
    // 下游是同一射频发送路径，所以这里必须补 FCS，否则对端 CRC 校验不过。
    if (frame.length < 16 || frame.length > K10AprsTx.maxFrameLength ||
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
          allowed: allowed,
        );
      } on K10AprsFailure catch (error) {
        if (error == K10AprsFailure.timeout ||
            error == K10AprsFailure.transport) {
          if (session.generation == _generation) _txUncertain = true;
          throw K10AprsFailure.txUncertain;
        }
        rethrow;
      }
      if (reply[4] != 0) throw K10AprsFailure.txRejected;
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
    bool Function()? allowed,
  }) async {
    final wait = _spacing - _sendClock.elapsed;
    if (_sendClock.isRunning && wait > Duration.zero) {
      await Future<void>.delayed(wait);
    }
    _ensureSession(session);
    if (allowed != null && !allowed()) throw K10AprsFailure.txCancelled;
    final result = Completer<Uint8List>();
    _pending = (command: response, address: address, result: result);
    final reply = result.future.timeout(
      timeout,
      onTimeout: () => throw K10AprsFailure.timeout,
    );
    try {
      _sendClock
        ..reset()
        ..start();
      try {
        _send(UvK10Framing.encodeCps(body));
      } catch (_) {
        writeFailed();
      }
      return await reply;
    } finally {
      _pending = null;
    }
  }

  Future<String> _hello(_Session session, {K10AprsPhoneFix? fix}) async {
    final body = Uint8List(28);
    final view = ByteData.sublistView(body)
      ..setUint16(0, 0x02BC, Endian.little)
      ..setUint16(2, 24, Endian.little)
      ..setUint32(4, session.nonce, Endian.little)
      ..setUint32(
        8,
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        Endian.little,
      );
    fix?.writeToHello(view);
    final reply = await _exchange(session, body, 0x02BD);
    final version = String.fromCharCodes(
      reply
          .sublist(4, 20)
          .takeWhile((byte) => byte >= 0x20 && byte <= 0x7E && byte != 0x40),
    ).trim();
    if (reply[22] != 0 ||
        !const ['8.01.49', '8.02.16', 'K10V7'].contains(version)) {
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

  Uint8List _block(_Session session, int address, {Uint8List? write}) {
    final body = Uint8List(16 + (write?.length ?? 0));
    final view = ByteData.sublistView(body)
      ..setUint16(0, write == null ? 0x02C3 : 0x02C5, Endian.little)
      ..setUint16(2, body.length - 4, Endian.little)
      ..setUint32(4, address, Endian.little)
      ..setUint16(8, _blockSize, Endian.little)
      ..setUint32(12, session.nonce, Endian.little);
    if (write != null) {
      view.setUint8(10, 1);
      body.setRange(16, body.length, write);
    }
    return body;
  }

  Future<Uint8List> _readBlock(_Session session, int address) async {
    final reply = await _exchange(
      session,
      _block(session, address),
      0x02C4,
      address: address,
    );
    if (reply.length != 12 + _blockSize ||
        ByteData.sublistView(reply).getUint16(8, Endian.little) != _blockSize) {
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
      _block(session, address, write: data),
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
