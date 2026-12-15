import 'dart:convert';


import 'package:aprslocus/utils/text_decode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gbk_codec/gbk_codec.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';

void main() {
  group('decodeAprsBytes', () {
    test('纯 ASCII 原样返回', () {
      expect(decodeAprsBytes(ascii.encode('BG1ABC>APRS:!3010.00N/12010.00E>hi')),
          'BG1ABC>APRS:!3010.00N/12010.00E>hi');
    });

    test('UTF-8 中文', () {
      final b = utf8.encode('BG1ABC>APRS:>你好 world');
      expect(decodeAprsBytes(b), 'BG1ABC>APRS:>你好 world');
    });

    test('GBK 中文', () {
      final b = [...ascii.encode('BG1ABC>APRS:>'), ...gbk_bytes.encode('你好，业余无线电')];
      expect(decodeAprsBytes(b), 'BG1ABC>APRS:>你好，业余无线电');
    });

    test('GBK 字节确实不是合法 UTF-8（前提成立，测试才有意义）', () {
      expect(() => utf8.decode(gbk_bytes.encode('中文')), throwsFormatException);
    });

    test('同一行混了 UTF-8 与 GBK：各认各的', () {
      final b = [...utf8.encode('甲'), 0x20, ...gbk_bytes.encode('乙')];
      expect(decodeAprsBytes(b), '甲 乙');
    });

    test('认不出的字节按 Latin-1 保留，不丢信息、不抛异常', () {
      final s = decodeAprsBytes([0x41, 0xFF]);
      expect(s, 'Aÿ');
    });

    test('末尾截断的多字节序列不抛异常', () {
      expect(() => decodeAprsBytes([0x41, 0xE4, 0xB8]), returnsNormally);
    });
  });

  group('AX.25 UI 帧信息字段', () {
    List<int> frameWithInfo(List<int> info) {
      final head = Ax25.encodeTnc2('BG1ABC>APRS:x')!;
      return [...head.sublist(0, head.length - 1), ...info];
    }

    test('GBK 备注在 TNC / 声卡链路上也能还原成中文', () {
      final f = frameWithInfo([...ascii.encode('>'), ...gbk_bytes.encode('移动台')]);
      expect(Ax25.decodeToTnc2(f), 'BG1ABC>APRS:>移动台');
    });

    test('UTF-8 备注仍然正常', () {
      final f = frameWithInfo([...ascii.encode('>'), ...utf8.encode('移动台')]);
      expect(Ax25.decodeToTnc2(f), 'BG1ABC>APRS:>移动台');
    });
  });
}
