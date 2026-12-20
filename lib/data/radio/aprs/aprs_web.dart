import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../domain/radio/aprs/aprs_base.dart';
import '../../../model/app_info.dart';

class AprsWeb extends AprsConnector {
  WebSocketChannel? _ch;

  String get targetUrl {
    if (wsUrl != null && wsUrl!.trim().isNotEmpty) return wsUrl!.trim();
    return 'wss://$server:$port';
  }

  @override
  Future<bool> connect() async {
    try {
      final url = Uri.parse(targetUrl);
      final ch = WebSocketChannel.connect(url);
      await ch.ready;
      _ch = ch;
      ch.sink.add('user $callsign pass $passcode vers APRSlocus ${AppInfo.version}'
          ' filter $filter');
      ch.stream.listen(
        (d) {
          rxCount++;
          emitLine(d.toString());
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
    if (!connected || _ch == null) return false;
    try {
      _ch!.sink.add(raw);
      return true;
    } catch (_) {
      return false;
    }
  }

  void _handleGone() {
    connected = false;
    try {
      _ch?.sink.close();
    } catch (_) {}
    _ch = null;
    emitDisconnected();
  }

  @override
  void disconnect() {
    connected = false;
    try {
      _ch?.sink.close();
    } catch (_) {}
    _ch = null;
    notifyStateChanged();
  }

  @override
  void dispose() {
    connected = false;
    try {
      _ch?.sink.close();
    } catch (_) {}
    _ch = null;
    super.dispose();
  }
}

AprsConnector createAprs() => AprsWeb();
