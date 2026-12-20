import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/data/network/ovital_io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('奥维 WebSocket：注册后发送地图位置和临时标签', () async {
    final cmds = <int>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final ws = await WebSocketTransformer.upgrade(
        req,
        protocolSelector: (protocols) => protocols.contains('ws') ? 'ws' : null,
      );
      ws.listen((data) {
        final msg = jsonDecode(data as String) as Map;
        final cmd = msg['cmdid'] as int;
        cmds.add(cmd);
        if (cmd == 20000) {
          ws.add(jsonEncode(<String, dynamic>{
            'cmdid': 20000,
            'ret': 0,
            'msg': <String, dynamic>{},
          }));
        }
      });
    });

    final ok = await openInOvital(39.9075, 116.3972, port: server.port);
    expect(ok, isTrue);
    expect(cmds, containsAll(<int>[20000, 20011, 20002]));
    await server.close(force: true);
  });
}
