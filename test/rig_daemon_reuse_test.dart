import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/domain/radio/rig/rig_daemon_base.dart';
import 'package:aprslocus/data/radio/rig/rig_daemon_io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('端口已有 rigctld 时复用，不再启动第二个进程', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final sockets = <Socket>[];
    server.listen((s) {
      sockets.add(s);
      s
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        s.write('RPRT 0\n');
      });
    });

    final daemon = RigDaemonIo();
    final ok = await daemon.start(
      RigDaemonConfig(model: 1, port: server.port),
      reuseExisting: true,
    );
    expect(ok, isTrue);
    expect(daemon.running, isTrue);
    expect(daemon.reused, isTrue);

    await daemon.stop();
    expect(daemon.running, isFalse);
    expect(sockets, isNotEmpty);

    for (final s in sockets) {
      s.destroy();
    }
    await server.close();
  });
}
