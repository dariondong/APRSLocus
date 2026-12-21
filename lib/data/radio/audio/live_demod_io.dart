import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../../../domain/radio/afsk_codec.dart';
import '../../../model/device/afsk_params.dart';
import 'live_demod_base.dart';

LiveDemodSession? startLiveDemod(
  AfskParams params,
  LiveDemodResultHandler onResult,
  LiveDemodErrorHandler onError,
) {
  try {
    return _IoLiveDemod(params, onResult, onError);
  } catch (e) {
    onError(e);
    return null;
  }
}

class _IoLiveDemod implements LiveDemodSession {
  _IoLiveDemod(this._params, this._onResult, this._onError) {
    _start();
  }

  final AfskParams _params;
  final LiveDemodResultHandler _onResult;
  final LiveDemodErrorHandler _onError;
  final ReceivePort _rx = ReceivePort();
  final List<Uint8List> _queue = <Uint8List>[];
  Isolate? _isolate;
  SendPort? _tx;
  bool _disposed = false;
  int _gen = 0;

  Future<void> _start() async {
    _rx.listen(
      _onMessage,
      onError: (Object e) => _fail(e),
      onDone: () {
        if (!_disposed) _fail(StateError('live demod worker stopped'));
      },
    );
    try {
      final iso = await Isolate.spawn<List<Object?>>(
        _demodEntry,
        <Object?>[
          _rx.sendPort,
          <String, Object>{
            'sampleRate': _params.sampleRate,
            'baud': _params.baud,
            'markHz': _params.markHz,
            'spaceHz': _params.spaceHz,
          },
        ],
        debugName: 'aprslocus-afsk-demod',
      );
      if (_disposed) {
        iso.kill(priority: Isolate.immediate);
        return;
      }
      _isolate = iso;
    } catch (e) {
      _fail(e);
    }
  }

  void _onMessage(Object? message) {
    if (_disposed) return;
    if (message is Map) {
      final ready = message['ready'];
      if (ready is SendPort) {
        _tx = ready;
        for (final b in _queue) {
          ready.send(<Object?>['pcm', _gen, b]);
        }
        _queue.clear();
        return;
      }
      if ((message['gen'] as num?)?.toInt() != _gen) return;
      final rawFrames = message['frames'];
      if (rawFrames is List) {
        final frames = <Uint8List>[];
        for (final raw in rawFrames) {
          if (raw is List) frames.add(Uint8List.fromList(raw.cast<int>()));
        }
        _onResult(
          LiveDemodResult(
            frames: frames,
            level: (message['level'] as num?)?.toDouble() ?? 0,
            peak: (message['peak'] as num?)?.toDouble() ?? 0,
            synced: message['synced'] == true,
            badFrames: (message['bad'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    }
  }

  void _fail(Object error) {
    if (_disposed) return;
    _disposed = true;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _tx = null;
    _queue.clear();
    _rx.close();
    _onError(error);
  }

  @override
  void feed(Uint8List bytes) {
    if (_disposed) return;
    final tx = _tx;
    if (tx != null) {
      tx.send(<Object?>['pcm', _gen, bytes]);
      return;
    }
    if (_queue.length >= 32) _queue.removeAt(0);
    _queue.add(bytes);
  }

  @override
  void reset() {
    if (_disposed) return;
    _gen++;
    final tx = _tx;
    if (tx != null) {
      tx.send(<Object?>['reset']);
    } else {
      _queue.clear();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _tx = null;
    _queue.clear();
    _rx.close();
  }
}

@pragma('vm:entry-point')
void _demodEntry(List<Object?> args) {
  final reply = args[0] as SendPort;
  final p = args[1] as Map;
  final demod = AfskDemodulator(
    AfskParams(
      sampleRate: (p['sampleRate'] as num).toInt(),
      baud: (p['baud'] as num).toDouble(),
      markHz: (p['markHz'] as num).toDouble(),
      spaceHz: (p['spaceHz'] as num).toDouble(),
    ),
  );
  final rx = ReceivePort();
  reply.send(<String, Object>{'ready': rx.sendPort});
  rx.listen((Object? message) {
    if (message is! List || message.isEmpty) return;
    final cmd = message[0];
    if (cmd == 'pcm') {
      final gen = message[1] as int;
      final bytes = message[2] as Uint8List;
      final frames = demod.feedBytes(bytes);
      reply.send(<String, Object>{
        'gen': gen,
        'frames': <List<int>>[for (final f in frames) f.toList()],
        'level': demod.level,
        'peak': demod.peak,
        'synced': demod.synced,
        'bad': demod.badFrameCount,
      });
    } else if (cmd == 'reset') {
      demod.reset();
    } else if (cmd == 'dispose') {
      rx.close();
      Isolate.exit();
    }
  });
}
