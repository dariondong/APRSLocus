import 'dart:async';
import 'dart:io';
import '../../../domain/radio/aprs/aprs_base.dart';
import '../../../model/app_info.dart';
import '../../../utils/text_decode.dart';

class AprsIo extends AprsConnector {
  @override
  bool get supportsAccountLogin => true;

  Socket? _sock;
  StreamSubscription<List<int>>? _sub;
  final List<int> _buf = [];

  static String _decodeLine(List<int> bytes) => decodeAprsBytes(bytes);

  @override
  Future<bool> connect() async {
    _silentTeardown();
    _buf.clear();
    try {
      final sock = await Socket.connect(
        server,
        port,
        timeout: const Duration(seconds: 10),
      );
      _sock = sock;
      sock.setOption(SocketOption.tcpNoDelay, true);
      sock.write('user $callsign pass $passcode vers APRSlocus ${AppInfo.version}'
          '${authSegment} filter $filter\r\n');
      _sub = sock.listen(
        (data) {
          _buf.addAll(data);
          while (true) {
            final idx = _buf.indexOf(10);
            if (idx < 0) break;
            final lineBytes = _buf.sublist(0, idx);
            _buf.removeRange(0, idx + 1);
            final line = _decodeLine(lineBytes).trimRight();
            if (line.isEmpty) continue;
            rxCount++;
            emitLine(line);
          }
        },
        onError: (_) => _handleGone(),
        onDone: () => _handleGone(),
      );
      connected = true;
      notifyStateChanged();
      return true;
    } catch (_) {
      _handleGone();
      return false;
    }
  }

  @override
  bool send(String raw) {
    final sock = _sock;
    if (!connected || sock == null) return false;
    try {
      sock.write('$raw\r\n');
      return true;
    } catch (_) {
      _handleGone();
      return false;
    }
  }

  void _silentTeardown() {
    try {
      _sub?.cancel();
    } catch (_) {}
    _sub = null;
    try {
      _sock?.destroy();
    } catch (_) {}
    _sock = null;
  }

  void _handleGone() {
    connected = false;
    try {
      _sub?.cancel();
    } catch (_) {}
    _sub = null;
    try {
      _sock?.destroy();
    } catch (_) {}
    _sock = null;
    emitDisconnected();
  }

  @override
  void disconnect() => _handleGone();

  @override
  void dispose() {
    _silentTeardown();
    super.dispose();
  }
}

AprsConnector createAprs() => AprsIo();
