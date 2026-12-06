import 'dart:convert';
import 'dart:typed_data';

import 'package:aprslocus/tnc_framing.dart';
import 'package:flutter_test/flutter_test.dart';

/// 行式文本 APRS（电台 PC / GPS 口两行输出）解析。
///
/// 样本取自实际抓包（八重洲等内置 TNC 的文本输出）：
///   头行 `SRC>DST,PATH [时间] <UI>:` + 下一行信息体。
/// 解析结果要能还原成 TNC2，后续与 KISS TNC 完全同一条路。
void main() {
  String? one(TextAprsFraming f, String text) {
    final lines = f.feedLines(utf8.encode(text));
    if (lines.length != 1) return 'lines=${lines.length}';
    return lines.first;
  }

  group('文本 APRS 行解析', () {
    test('头行 + 信息体 → TNC2（位置报文）', () {
      final f = TextAprsFraming();
      final tnc2 = one(
        f,
        'BG6KJB>DM9100,WIDE1,WIDE2 [26/12/05 17:10:02] <UI>:\r\n'
        '!3439.88N/11224.60E-439.875 -9 T88.5\r\n',
      );
      expect(
        tnc2,
        'BG6KJB>DM9100,WIDE1,WIDE2:!3439.88N/11224.60E-439.875 -9 T88.5',
      );
    });

    test('<UI R>（已中继）头行同样识别', () {
      final f = TextAprsFraming();
      final tnc2 = one(
        f,
        'BR6LY-10>APX1C5,BG6KYT-3,WIDE1* [26/12/05 17:09:27] <UI R>:\r\n'
        '!3439.35N/11223.75Er439.875 -9 T88.5 娲涢槼娆㈣繋鎮?4.5V\r\n',
      );
      expect(tnc2, startsWith('BR6LY-10>APX1C5,BG6KYT-3,WIDE1*:'));
      expect(tnc2, contains('娲涢槼'));
    });

    test('信息体里的冒号原样保留（消息报文）', () {
      final f = TextAprsFraming();
      final tnc2 = one(
        f,
        'BG7LZQ>APRS [26/12/05 17:10:02] <UI>:\r\n'
        ':BG6KJB-9 :hello: world\r\n',
      );
      expect(tnc2, 'BG7LZQ>APRS::BG6KJB-9 :hello: world');
    });

    test('没有头行的孤立信息体丢弃', () {
      final f = TextAprsFraming();
      expect(f.feedLines(utf8.encode('!3439.88N/11224.60E-439.875\r\n')),
          isEmpty);
    });

    test('分片喂入也能正确拼接', () {
      final f = TextAprsFraming();
      expect(
          f.feedLines(utf8.encode('BG6KJB>DM9100 [26/12/05 17:10:02] <UI>')),
          isEmpty);
      expect(f.feedLines(utf8.encode(':\r\n!3439.88N')), isEmpty);
      final lines = f.feedLines(utf8.encode('/11224.60E-439.875\r\n'));
      expect(lines, hasLength(1));
      expect(lines.first, startsWith('BG6KJB>DM9100:!3439.88N'));
    });

    test('只收不发、不下发 KISS 参数', () {
      final f = TextAprsFraming();
      expect(f.supportsTx, isFalse);
      expect(f.supportsKissParams, isFalse);
    });

    test('wire 名称可持久化并解析回来', () {
      expect(TncFramingMode.textAprs.wireName, 'text');
      expect(TncFramingMode.fromWire('text'), TncFramingMode.textAprs);
    });
  });
}
