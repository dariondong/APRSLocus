// SPDX-License-Identifier: GPL-2.0-or-later
// APRSdroid 配置导入的回归测试。
//
// 解析错会把别人的呼号/passcode 填进来，所以只测纯函数，不起 UI。

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/aprsdroid_import.dart';

void main() {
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
