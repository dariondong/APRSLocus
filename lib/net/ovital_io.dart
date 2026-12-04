import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// 奥维 WebSocket 默认端口（官方 Web 示例里的 127.0.0.1:57699）。
const int kOvitalDefaultPort = 57699;

/// 地图类型：6 = 谷歌卫星混合图；级别 16 适合看台站周边。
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
          // 有 errmsg = 注册被拒绝（通常是奥维设置了访问密钥）。
          ready.complete(!(body is Map && body['errmsg'] != null));
        } catch (_) {
          // 忽略非 JSON 心跳/日志。
        }
      },
      onError: (_) {
        if (!ready.isCompleted) ready.complete(false);
      },
      onDone: () {
        if (!ready.isCompleted) ready.complete(false);
      },
    );

    // 无密码注册。若用户在奥维里设置了访问密钥，这里会失败并回退到复制坐标。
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

    // 先把地图跳到台站位置（WGS-84 → CoordType 0）。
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
    // 再加一个临时标签，方便在奥维里直接看到台站位置。
    socket.add(jsonEncode(<String, dynamic>{
      'cmdid': 20002,
      'ret': 0,
      'msg': <String, dynamic>{'lat': lat, 'lng': lng, 'CoordType': 0},
    }));

    // 给奥维一点处理时间；关闭得太快会让最后一条命令丢掉。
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
