import 'dart:typed_data';

import 'package:aprslocus/afsk.dart';
import 'package:aprslocus/kiss.dart';
import 'package:aprslocus/tnc_framing.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> _frame() =>
    Ax25.encodeTnc2('BG7LZQ-9>APRS,WIDE1-1,WIDE2-1:>test 123')!;

void main() {
  group('KISS framing', () {
    test('encode → feed 往返', () {
      final f = KissFraming();
      final wire = f.encode(_frame(), port: 2);
      expect(wire.first, Kiss.fend);
      expect(wire.last, Kiss.fend);
      final out = f.feed(wire);
      expect(out, hasLength(1));
      expect(Ax25.decodeToTnc2(out.first), 'BG7LZQ-9>APRS,WIDE1-1*,WIDE2-1*:>test 123');
    });

    test('控制帧回调，不混进数据帧', () {
      final f = KissFraming();
      final controls = <int>[];
      f.onControl = (cmd, payload) => controls.add(cmd);
      final out = f.feed(Kiss.paramFrame(0, Kiss.cmdTxDelay, 30));
      expect(out, isEmpty);
      expect(controls, [Kiss.cmdTxDelay]);
    });
  });

  group('AX.25 HDLC framing', () {
    test('位填充原始帧 encode → feed 往返', () {
      final f = Ax25HdlcFraming();
      final wire = f.encode(_frame());
      expect(wire.first, Hdlc.flag);
      // 位流末尾不一定落在字节边界上，最后一个字节可能包含 flag 的尾部和
      // HDLC 空闲填充（1），因此不要求 wire.last == 0x7E。
      final out = f.feed(wire);
      expect(out, hasLength(1));
      expect(Ax25.decodeToTnc2(out.first), 'BG7LZQ-9>APRS,WIDE1-1*,WIDE2-1*:>test 123');
    });

    test('分块喂入（模拟串口 read 512）', () {
      final f = Ax25HdlcFraming();
      final wire = f.encode(_frame());
      final out = <Uint8List>[];
      for (var i = 0; i < wire.length; i += 7) {
        out.addAll(f.feed(wire.sublist(i, (i + 7).clamp(0, wire.length))));
      }
      expect(out, hasLength(1));
      expect(Ax25.decodeToTnc2(out.first), isNotNull);
    });

    test('已去位填充、仅 0x7E 帧界的字节流也能解', () {
      final f = Ax25HdlcFraming();
      final body = Hdlc.appendFcs(_frame());
      final wire = <int>[Hdlc.flag, ...body, Hdlc.flag];
      final out = f.feed(wire);
      expect(out, hasLength(1));
      expect(Ax25.decodeToTnc2(out.first), 'BG7LZQ-9>APRS,WIDE1-1*,WIDE2-1*:>test 123');
    });

    test('收到已去填充帧后，发送也切到去填充格式', () {
      final f = Ax25HdlcFraming();
      final body = Hdlc.appendFcs(_frame());
      f.feed(<int>[Hdlc.flag, ...body, Hdlc.flag]);
      final out = f.encode(_frame());
      expect(out.first, Hdlc.flag);
      expect(out.sublist(3, out.length - 2), body);
    });

    test('FCS 错误被丢弃', () {
      final f = Ax25HdlcFraming();
      final wire = f.encode(_frame());
      wire[wire.length ~/ 2] ^= 0x01;
      expect(f.feed(wire), isEmpty);
    });

    test('多帧共享 flag 全部解出', () {
      final f = Ax25HdlcFraming();
      final a = f.encode(_frame());
      final b = f.encode(_frame());
      // 去掉 b 的前导 flag，模拟两帧共用一个 flag
      final wire = <int>[...a, ...b.sublist(1)];
      final out = f.feed(wire);
      expect(out.length, greaterThanOrEqualTo(2));
    });

    test('连续 7 个 1（abort）后能重新同步', () {
      final f = Ax25HdlcFraming();
      final wire = f.encode(_frame());
      final noise = <int>[0xFF, ...wire];
      final out = f.feed(noise);
      expect(out, hasLength(1));
    });
  });
}
