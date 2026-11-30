// SPDX-License-Identifier: GPL-2.0-or-later
// APRS-IS passcode 与 APRSdroid 配置导入的回归测试。
//
// 这两块都在首次引导里跑：算法算错会让用户登录后被服务器踢成只读，
// 解析错会把别人的呼号/passcode 填进来，所以只测纯函数，不起 UI。

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/aprs_passcode.dart';
import 'package:aprslocus/aprsdroid_import.dart';

void main() {
  group('APRS-IS passcode', () {
    test('N0CALL 是公开示例 13023', () {
      expect(aprsIsPasscode('N0CALL'), '13023');
    });

    test('呼号大小写、SSID、首尾空格都不影响结果', () {
      expect(aprsIsPasscode('n0call'), '13023');
      expect(aprsIsPasscode('N0CALL-9'), '13023');
      expect(aprsIsPasscode('  N0CALL  '), '13023');
    });

    test('不像呼号的输入返回空串，而不是 0', () {
      expect(aprsIsPasscode(''), '');
      expect(aprsIsPasscode(' '), '');
      expect(aprsIsPasscode('BG7LZQ_9'), '');
      expect(aprsIsPasscode('呼号'), '');
    });

    test('常见中国呼号能算出一个 0–32767 的数', () {
      final code = aprsIsPasscode('BG7LZQ');
      expect(int.parse(code), inInclusiveRange(0, 32767));
      // 同一呼号必须稳定；换 SSID 不能变。
      expect(aprsIsPasscode('BG7LZQ-7'), code);
    });
  });

  group('APRSdroid 配置导入', () {
    String profile(Map<String, Object?> extra) => jsonEncode({
      'callsign': 'BG7LZQ',
      'ssid': '9',
      'passcode': '12345',
      'symbol': '/>',
      'proto': 'aprsis',
      'tcp.server': 'rotate.aprs2.net:14580',
      ...extra,
    });

    test('呼号、后缀、passcode、符号、服务器一次读全', () {
      final p = parseAprsdroidProfile(profile({}))!;
      expect(p.callsign, 'BG7LZQ');
      expect(p.ssid, '9');
      expect(p.passcode, '12345');
      expect(p.symbol, '>');
      expect(p.server, 'rotate.aprs2.net');
      expect(p.port, 14580);
      expect(p.fullCall, 'BG7LZQ-9');
    });

    test('服务器没写端口时用 APRS-IS 常用的 14580', () {
      final p = parseAprsdroidProfile(
        profile({'tcp.server': 'euro.aprs2.net'}),
      )!;
      expect(p.server, 'euro.aprs2.net');
      expect(p.port, 14580);
    });

    test('端口写法转成 int；非法端口退回 14580', () {
      expect(
        parseAprsdroidProfile(profile({'tcp.server': 'a.example:14501'}))!.port,
        14501,
      );
      expect(
        parseAprsdroidProfile(profile({'tcp.server': 'a.example:99999'}))!.port,
        14580,
      );
    });

    test('非 APRS-IS 配置不搬 tcp.server（避免连到用户没选过的地方）', () {
      final p = parseAprsdroidProfile(
        profile({'proto': 'kiss', 'tcp.server': 'stale.example:1234'}),
      )!;
      expect(p.server, '');
      expect(p.port, 14580);
    });

    test('呼号里带 SSID 时拆开；数字 passcode 也能读', () {
      final p = parseAprsdroidProfile(
        jsonEncode({'callsign': 'bg7lzq-7', 'passcode': 13023}),
      )!;
      expect(p.callsign, 'BG7LZQ');
      expect(p.ssid, '7');
      expect(p.passcode, '13023');
      expect(p.fullCall, 'BG7LZQ-7');
    });

    test('SSID 超出 0–15 视为没写，不擅自改成别的值', () {
      final p = parseAprsdroidProfile(profile({'ssid': '16'}))!;
      expect(p.ssid, '');
      expect(p.fullCall, 'BG7LZQ');
    });

    test('不支持的符号表不硬搬', () {
      expect(parseAprsdroidProfile(profile({'symbol': r'\>'}))!.symbol, '');
      expect(parseAprsdroidProfile(profile({'symbol': '/'}))!.symbol, '');
    });

    test('不是 JSON / 不是对象 / 没有呼号都返回 null', () {
      expect(parseAprsdroidProfile(''), isNull);
      expect(parseAprsdroidProfile('not json'), isNull);
      expect(parseAprsdroidProfile('[1,2,3]'), isNull);
      expect(parseAprsdroidProfile(jsonEncode({'ssid': '9'})), isNull);
    });
  });
}
