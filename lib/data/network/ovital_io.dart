import 'dart:async';
import 'dart:convert';
import 'dart:io';

const int kOvitalDefaultPort = 57699;

const int _mapId = 6;
const int _mapLevel = 16;

Future<bool> openInOvital(
  double lat,
  double lng, {
  int port = kOvitalDefaultPort,
}) async {
  WebSocket? socket;
  StreamSubscription<dynamic>? sub;
  try {
    socket = await WebSocket.connect(
      'ws://127.0.0.1:$port',
      protocols: const ['ws'],
    ).timeout(const Duration(seconds: 2));

    final ready = Completer<bool>();
    sub = socket.listen(
      (data) {
        if (ready.isCompleted || data is! String) return;
        try {
          final msg = jsonDecode(data);
          if (msg is! Map || msg['cmdid'] != 20000) return;
          final body = msg['msg'];
          ready.complete(!(body is Map && body['errmsg'] != null));
        } catch (_) {
        }
      },
      onError: (_) {
        if (!ready.isCompleted) ready.complete(false);
      },
      onDone: () {
        if (!ready.isCompleted) ready.complete(false);
      },
    );

    socket.add(jsonEncode(<String, dynamic>{
      'cmdid': 20000,
      'ret': 0,
      'msg': <String, dynamic>{'md5psk': ''},
    }));

    if (!await ready.future.timeout(const Duration(seconds: 2))) {
      return false;
    }
    await sub.cancel();
    sub = null;

    socket.add(jsonEncode(<String, dynamic>{
      'cmdid': 20011,
      'ret': 0,
      'msg': <String, dynamic>{
        'Location': <String, dynamic>{
          'MapID': _mapId,
          'MapLevel': _mapLevel,
          'lat': lat,
          'lng': lng,
          'CoordType': 0,
          'Active': 1,
        },
      },
    }));
    socket.add(jsonEncode(<String, dynamic>{
      'cmdid': 20002,
      'ret': 0,
      'msg': <String, dynamic>{'lat': lat, 'lng': lng, 'CoordType': 0},
    }));

    await Future<void>.delayed(const Duration(milliseconds: 180));
    return true;
  } catch (_) {
    return false;
  } finally {
    try {
      await sub?.cancel();
    } catch (_) {}
    try {
      await socket?.close();
    } catch (_) {}
  }
}
