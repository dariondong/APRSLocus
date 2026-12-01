// SPDX-License-Identifier: GPL-2.0-or-later
// APRS 遥测（APRS101 第 13 章）解析回归。
//
// 这里只测纯函数：报文里的模拟量/数字量、PARM/UNIT/EQNS/BITS 定义、
// 二次方程和位极性。UI 只读取这些结果。

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/aprs_telemetry.dart';

void main() {
  test('标准 T# 遥测报文：序号、5 个模拟量、8 个数字位', () {
    final t = parseTelemetryReport(
      'T#005,199,000,255,073,123,01101001',
      call: 'N0QBF-11',
    )!;
    expect(t.call, 'N0QBF-11');
    expect(t.sequence, '005');
    expect(t.analog, [199, 0, 255, 73, 123]);
    expect(t.bits.length, 8);
    expect(t.bits[0], isFalse);
    expect(t.bits[1], isTrue);
    expect(t.bits[7], isTrue);
    expect(t.hasData, isTrue);
    expect(t.hasMeta, isFalse);
  });

  test('T#MIC 没有逗号也能解析', () {
    final t = parseTelemetryReport(
      'T#MIC199,000,255,073,123,01101001',
    )!;
    expect(t.sequence, 'MIC');
    expect(t.analog.first, 199);
    expect(t.bits.length, 8);
  });

  test('PARM / UNIT / EQNS / BITS 定义与二次换算', () {
    final t = parseTelemetryReport(
      'T#005,199,100,50,0,0,01101001',
    )!;
    expect(t.applyMetadata('PARM.Battery,BTemp,AirTemp,Pres,Altude,'
        'Camra,Chute,Sun,10m,ATV'), isTrue);
    expect(t.applyMetadata('UNIT.Volts,deg.F,deg.F,Mbar,Kfeet,'
        'Click,OPEN,on,on,hi'), isTrue);
    expect(t.applyMetadata('EQNS.0,5.2,0,0,.53,-32,3,4.39,49,'
        '-32,3,18,1,2,3'), isTrue);
    expect(t.applyMetadata('BITS.10110101,Test Project'), isTrue);

    expect(t.analogName(0), 'Battery');
    expect(t.analogUnit(0), 'Volts');
    expect(t.analogValue(0), closeTo(1034.8, 0.01));
    expect(t.analogValue(1), closeTo(21.0, 0.01));
    expect(t.analogValue(2), closeTo(7768.5, 0.01));
    expect(t.project, 'Test Project');
    expect(t.bitSense, '10110101');

    // BITS 的 1 表示该位为 1 时标签成立；第 0 位是 0，标签不成立。
    expect(t.bitActive(0), isFalse);
    // 第 1 位是 1，且有效状态为 0，因此也不成立。
    expect(t.bitActive(1), isFalse);
    // 第 2 位是 1，有效状态 1，成立。
    expect(t.bitActive(2), isTrue);
    expect(t.bitName(0), 'Camra');
    expect(t.bitLabel(0), 'Click');
  });

  test('没有 EQNS 时按原始值显示', () {
    final t = parseTelemetryReport('T#001,42')!;
    expect(t.analogName(0), 'A1');
    expect(t.analogValue(0), 42);
    expect(t.analogUnit(0), '');
  });

  test('不是遥测 / 空报文返回 null', () {
    expect(parseTelemetryReport(''), isNull);
    expect(parseTelemetryReport('!4903.50N/07201.75W-'), isNull);
    expect(parseTelemetryReport('T#'), isNull);
    expect(parseTelemetryReport('T#001'), isNull);
  });
}
