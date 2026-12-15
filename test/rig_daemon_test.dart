import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/radio/rig/rig_daemon_base.dart';

void main() {
  group('本机 rigctld 的命令行', () {
    test('型号、串口、波特率、端口全进参数', () {
      expect(
        rigctldArgs(const RigDaemonConfig(
          model: 3085,
          device: 'COM3',
          baud: 38400,
          port: 4532,
        )),
        <String>[
          '-m', '3085',
          '-r', 'COM3',
          '-s', '38400',
          '-t', '4532',
          '-T', '127.0.0.1',
          '-v',
        ],
      );
    });

    test('PTT 方式不是 RIG 时写 -P', () {
      expect(
        rigctldArgs(const RigDaemonConfig(
          model: 1036,
          device: 'COM4',
          baud: 9600,
          port: 4532,
          pttType: 'RTS',
        )),
        <String>[
          '-m', '1036',
          '-r', 'COM4',
          '-s', '9600',
          '-P', 'RTS',
          '-t', '4532',
          '-T', '127.0.0.1',
          '-v',
        ],
      );
    });

    test('虚拟电台：没有串口就不带 -r', () {
      expect(
        rigctldArgs(const RigDaemonConfig(model: 1, port: 4533)),
        <String>['-m', '1', '-t', '4533', '-T', '127.0.0.1', '-v'],
      );
    });

    test('波特率 0 就是不指定，交给 hamlib 自己的默认值', () {
      expect(
        rigctldArgs(const RigDaemonConfig(
          model: 3073,
          device: ' /dev/ttyUSB0 ',
          baud: 0,
          port: 4532,
        )),
        <String>[
          '-m', '3073',
          '-r', '/dev/ttyUSB0',
          '-t', '4532',
          '-T', '127.0.0.1',
          '-v',
        ],
      );
    });
  });
}
