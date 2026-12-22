import 'dart:typed_data';

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/model/device/pkwdwpl_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('NMEA XOR 校验和', () {
    test(r'业界权威示例 $GPGGA 能算对', () {
      const body =
          'GPGGA,123519,4807.038,N,01131.000,E,1,08,0.9,545.4,M,46.9,M,,';
      expect(PkwdwplChecksum.format(PkwdwplChecksum.compute(body)), '47');
    });

    test('真实 PKWDWPL 语句（校验和正确）', () {
      const line = r'$PKWDWPL,102339,V,3958.55,N,11625.70,E,,,290625,,BI4PGN-11,/i*22';
      final r = PkwdwplParser.parse(line);
      expect(r.isOk, isTrue);
      expect(r.fix!.checksumValid, isTrue, reason: 'BI7NOR 采集的真机语句');
      expect(r.fix!.checksumComputed, '22');
    });
  });

  group(r'Yaesu / NMEA 标准 $GPWPL（用户实际抓包）', () {
    const line = r'$GPWPL,3440.81,N,11225.98,E,BD6JQR-7*26';

    test('能被识别并解析出坐标与呼号', () {
      expect(PkwdwplParser.isWaypointLine(line), isTrue);
      final r = PkwdwplParser.parse(line);
      expect(r.isOk, isTrue);
      final fix = r.fix!;
      expect(fix.format, WplFormat.nmea);
      expect(fix.callsign, 'BD6JQR-7');
      expect(fix.latitude, closeTo(34 + 40.81 / 60, 1e-9));
      expect(fix.longitude, closeTo(112 + 25.98 / 60, 1e-9));
      expect(fix.checksumValid, isTrue);
      expect(fix.symbolTable, '/');
      expect(fix.comment, contains('WPL'));
    });

    test('另一条真实语句（BR6LY-10）', () {
      final r = PkwdwplParser.parse(
          r'$GPWPL,3439.35,N,11223.75,E,BR6LY-10*5E');
      expect(r.isOk, isTrue);
      expect(r.fix!.callsign, 'BR6LY-10');
    });

    test('前导 NUL 填充不影响识别', () {
      final r = PkwdwplParser.parse('\x00\x00\$GPWPL,3439.88,N,11224.60,E,'
          'BG6KJB*34');
      expect(r.isOk, isTrue);
      expect(r.fix!.callsign, 'BG6KJB');
    });

    test('缺呼号 / 坐标损坏分别报对应错误', () {
      final noCall =
          PkwdwplParser.parse(r'$GPWPL,3440.81,N,11225.98,E,*26');
      expect(noCall.isOk, isFalse);
      expect(noCall.error, PkwdwplErrorCode.noCallsign);
      final badCoord =
          PkwdwplParser.parse(r'$GPWPL,3460.81,N,11225.98,E,BD6JQR-7*26');
      expect(badCoord.isOk, isFalse);
      expect(badCoord.error, PkwdwplErrorCode.badCoordinate);
    });

    test(r'$GPGGA 等其它语句仍被拒绝', () {
      expect(PkwdwplParser.isWaypointLine(r'$GPGGA,123519,4807.038,N'),
          isFalse);
      expect(PkwdwplParser.parse(r'$GPGGA,123519,4807.038,N').error,
          PkwdwplErrorCode.notPkwdwpl);
    });
  });

  group('度分 → 十进制', () {
    test('3954.98 → 39.9163（纬度）', () {
      final v = PkwdwplParser.dmToDecimal('3954.98', 'N')!;
      expect(v, closeTo(39 + 54.98 / 60, 1e-9));
    });

    test('11616.63 → 116.2771…（经度）；西经取负', () {
      expect(PkwdwplParser.dmToDecimal('11616.63', 'E')!,
          closeTo(116 + 16.63 / 60, 1e-9));
      expect(PkwdwplParser.dmToDecimal('11616.63', 'W')!,
          closeTo(-(116 + 16.63 / 60), 1e-9));
      expect(PkwdwplParser.dmToDecimal('3958.55', 'S')!, lessThan(0));
    });

    test('分 ≥ 60 视为语句损坏', () {
      expect(PkwdwplParser.dmToDecimal('3960.00', 'N'), isNull);
      expect(PkwdwplParser.dmToDecimal('', 'N'), isNull);
      expect(PkwdwplParser.dmToDecimal('12.34', 'N'), isNull);
    });

    test('decimalToDm 与 dmToDecimal 互逆，且「分」补足两位', () {
      expect(PkwdwplParser.decimalToDm(39.9163, isLatitude: true),
          startsWith('3954.9'));
      expect(PkwdwplParser.decimalToDm(39.13, isLatitude: true), '3907.80');
      final round = PkwdwplParser.dmToDecimal('3907.80', 'N')!;
      expect(round, closeTo(39.13, 1e-6));
    });
  });

  group('字段容错（真实报文里有 10/11/12 三种字段数）', () {
    test('标准 12 字段：全字段都出来', () {
      const line = r'$PKWDWPL,102202,M,3954.98,N,11616.63,E,7,83,290625,000052,BG1UBU-9,/j*2E';
      final f = PkwdwplParser.parse(line).fix!;
      expect(f.callsign, 'BG1UBU-9');
      expect(f.statusRaw, 'M');
      expect(f.altitudeMeters, 7);
      expect(f.courseDegrees, 83);
      expect(f.utcDate, '290625');
      expect(f.distanceRaw, '000052', reason: '前导零必须保留，详情页要显示原文');
      expect(f.icon, '/j');
      expect(f.symbolTable, '/');
      expect(f.symbolCode, 'j');
      expect(f.latitude, closeTo(39 + 54.98 / 60, 1e-9));
      expect(f.longitude, closeTo(116 + 16.63 / 60, 1e-9));
      expect(f.utcTime, '102202');
      expect(f.fieldCountAnomaly, isFalse);
      expect(f.parsedFieldCount, 12);
    });

    test('10 字段（高度/航向/距离全空）仍能解析出坐标与呼号', () {
      const line = r'$PKWDWPL,102537,V,3958.46,N,11618.95,E,290625,,BI1AR-1,/&*1C';
      final f = PkwdwplParser.parse(line).fix!;
      expect(f.callsign, 'BI1AR-1');
      expect(f.checksumValid, isTrue);
      expect(f.latitude, closeTo(39 + 58.46 / 60, 1e-9));
      expect(f.altitudeMeters, isNull, reason: '第 8 字段为空');
      expect(f.courseDegrees, isNull);
      expect(f.utcDate, '290625');
      expect(f.fieldCountAnomaly, isTrue, reason: '字段数少于标准，打标记但不丢');
    });

    test('高度/航向为空但是 12 个字段（`E,,,290625`）', () {
      const line = r'$PKWDWPL,102339,V,3958.55,N,11625.70,E,,,290625,,BI4PGN-11,/i*22';
      final f = PkwdwplParser.parse(line).fix!;
      expect(f.altitudeMeters, isNull);
      expect(f.courseDegrees, isNull);
      expect(f.utcDate, '290625');
      expect(f.callsign, 'BI4PGN-11');
    });
  });

  group('三层兜底（XOR 查不出字符换位）', () {
    test('呼号格式可疑会被标记（BG1UB9 这种数字跑到字母后的写法）', () {
      const bad = r'$PKWDWPL,102353,V,3955.09,N,11616.91,E,4,103,290625,000050,BG1UB9,/j*0C';
      final f = PkwdwplParser.parse(bad).fix!;
      expect(f.callsign, 'BG1UB9');
      expect(f.callsignSuspicious, isTrue);
    });

    test('正常呼号不误报', () {
      for (final c in ['BG7LZQ', 'BG1UBU-9', 'BI4PGN-11', 'BH3BBJ-1']) {
        final line = '\$PKWDWPL,102202,M,3954.98,N,11616.63,E,7,83,290625,'
            '000052,$c,/j*00';
        final f = PkwdwplParser.parse(line).fix!;
        expect(f.callsignSuspicious, isFalse, reason: c);
      }
    });

    test('校验和不符：宽松模式保留（标注）、严格模式丢弃', () {
      const typo = r'$PKWDWPL,102353,V,3955.09,N,11616.91,E,4,103,290625,000050,BG1UB9,/j*C0';
      final loose = PkwdwplParser.parse(typo);
      expect(loose.isOk, isTrue, reason: '默认宽松：不丢句子，只标注');
      expect(loose.fix!.checksumValid, isFalse);
      expect(loose.fix!.checksumClaimed, 'C0');
      expect(loose.fix!.checksumComputed.isNotEmpty, isTrue);

      final strict = PkwdwplParser.parse(typo, strictChecksum: true);
      expect(strict.isOk, isFalse);
      expect(strict.error, PkwdwplErrorCode.checksumMismatch);
      expect(strict.detail, contains('C0'));
    });

    test('非 PKWDWPL 语句被识别为 notPkwdwpl（电台还会吐 GGA/RMC）', () {
      final r = PkwdwplParser.parse(r'$GPGGA,123519,4807.038,N,01131.000,E*47');
      expect(r.isOk, isFalse);
      expect(r.error, PkwdwplErrorCode.notPkwdwpl);
    });

    test('坐标非法 → badCoordinate（分值 ≥ 60）', () {
      final r = PkwdwplParser.parse(
          r'$PKWDWPL,102202,M,3960.00,N,11616.63,E,7,83,290625,000052,BG7LZQ,/j*00');
      expect(r.isOk, isFalse);
      expect(r.error, PkwdwplErrorCode.badCoordinate);
    });
  });

  group('UTC 时间组合', () {
    test('ddmmyy + hhmmss → UTC（两位年份 <= 79 归 20xx）', () {
      final dt = combineUtc('290625', '102202');
      expect(dt, isNotNull);
      expect(dt!.year, 2025);
      expect(dt.month, 6);
      expect(dt.day, 29);
      expect(dt.hour, 10);
      expect(dt.minute, 22);
      expect(dt.second, 2);
      expect(dt.isUtc, isTrue);
    });

    test('非法日期/时间返回 null（而不是猜一个）', () {
      expect(combineUtc('', '102202'), isNull);
      expect(combineUtc('321325', '102202'), isNull);
      expect(combineUtc('290625', '999999'), isNull);
    });
  });

  group('NMEA 分帧（蓝牙回调不按行对齐）', () {
    test('一条语句被切成三块也能拼回', () {
      final sp = NmeaLineSplitter();
      expect(sp.feed(r'$PKWDWPL,102202,M,3954'.codeUnits), isEmpty);
      expect(sp.feed('.98,N,11616.63,E,7,83'.codeUnits), isEmpty);
      final out = sp.feed(',290625,,BG7LZQ,/j*00\r\n'.codeUnits);
      expect(out.length, 1);
      expect(out.first.startsWith(r'$PKWDWPL'), isTrue);
      expect(out.first.endsWith('*00'), isTrue);
    });

    test('一次回调里挤进多条语句能全部切出', () {
      final sp = NmeaLineSplitter();
      final out = sp.feed(
          'A1\r\nA2\nA3\r\n\r\nA4\r'.codeUnits);
      expect(out, ['A1', 'A2', 'A3', 'A4']);
    });

    test('超长行被丢弃并计数（线路噪声不能吃光内存）', () {
      final sp = NmeaLineSplitter(maxBuffer: 32);
      final out = sp.feed(List<int>.filled(100, 0x41));
      expect(out, isEmpty);
      expect(sp.overflows, greaterThan(0));
      expect(sp.feed('\$PKWDWPL,X\r'.codeUnits), [r'$PKWDWPL,X']);
    });

    test('reset 丢弃半条语句（重连时避免跨链路拼出乱码）', () {
      final sp = NmeaLineSplitter();
      sp.feed(r'$PKWDWPL,102'.codeUnits);
      sp.reset();
      expect(sp.feed(r'202,M'.codeUnits), isEmpty);
    });
  });

  group('链路：只读 + 计数', () {
    test('send 一律返回 read-only（电台只单向输出航点）', () {
      final link = PkwdwplLink(transport: _FakeTransport());
      expect(link.send(r'BG7LZQ>APALOC:>test'), 'read-only');
    });

    test('分帧 + 解析 + 校验计数（真实语句逐条喂入）', () {
      final t = _FakeTransport();
      final link = PkwdwplLink(transport: t);
      final got = <PkwdwplFix>[];
      link.onFix = got.add;
      t.onBytes!((
        r'$PKWDWPL,102339,V,3958.55,N,11625.70,E,,,290625,,BI4PGN-11,/i*22' '\r\n'
        r'$GPGGA,123519,4807.038,N,01131.000,E*47' '\r\n'
        r'$PKWDWPL,102537,V,3958.46,N,11618.95,E,290625,,BI1AR-1,/&*1C' '\r\n'
      ).codeUnits);
      expect(got.length, 2, reason: 'GGA 那句要被忽略');
      expect(got[0].callsign, 'BI4PGN-11');
      expect(got[1].callsign, 'BI1AR-1');
      expect(link.rxFrames, 2);
      expect(link.ignoredLines, 1, reason: '非 PKWDWPL 的 NMEA 语句计数但不报错');
      expect(link.checksumMismatches, 0);
      expect(link.lastRxAt, isNotNull);
    });

    test('校验不符的句子在宽松模式下仍然入库，但计数可见', () {
      final t = _FakeTransport();
      final link = PkwdwplLink(transport: t);
      final got = <PkwdwplFix>[];
      link.onFix = got.add;
      t.onBytes!((
        r'$PKWDWPL,102353,V,3955.09,N,11616.91,E,4,103,290625,000050,BG1UB9,/j*C0'
        '\r\n'
      ).codeUnits);
      expect(got.length, 1);
      expect(link.checksumMismatches, 1);
      expect(link.rxFrames, 1);
    });

    test('严格模式打开后同样的句子被丢弃并计入 rejected', () {
      final t = _FakeTransport();
      final link = PkwdwplLink(transport: t);
      link.config.strictChecksum = true;
      final got = <PkwdwplFix>[];
      link.onFix = got.add;
      t.onBytes!((
        r'$PKWDWPL,102353,V,3955.09,N,11616.91,E,4,103,290625,000050,BG1UB9,/j*C0'
        '\r\n'
      ).codeUnits);
      expect(got, isEmpty);
      expect(link.rejected, 1);
      expect(link.rxFrames, 0);
    });

    test('配置可持久化（严格校验 / 自动重连）', () async {
      SharedPreferences.setMockInitialValues({});
      final link = PkwdwplLink(transport: _FakeTransport());
      link.config
        ..strictChecksum = true
        ..autoReconnect = false;
      await link.persistConfig();

      final link2 = PkwdwplLink(transport: _FakeTransport());
      await link2.load();
      expect(link2.config.strictChecksum, isTrue);
      expect(link2.config.autoReconnect, isFalse);
    });
  });

  group('AppContainer 集成（与 TNC 并列的第四条来源）', () {
    Future<AppContainer> fresh([FakeKeyValueStore? store]) async {
      final harness = TestAppContainer(store: store);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      addTearDown(harness.dispose);
      return harness.container;
    }

    test('默认不启用；可以与 TNC 一起启用（并列）', () async {
      final st = await fresh();
      expect(st.linkOrchestrator.pkwdwplOn, isFalse);
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      expect(st.linkOrchestrator.pkwdwplOn, isTrue);
      expect(st.linkOrchestrator.tncOn, isFalse);
      await st.linkOrchestrator.toggleSource(AppContainer.srcTnc, true);
      expect(st.linkOrchestrator.pkwdwplOn && st.linkOrchestrator.tncOn, isTrue, reason: '两条链路可同时开');
      expect(st.linkOrchestrator.multiSource, isTrue);
    });

    test('永远不会成为发射来源（只读）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      st.linkOrchestrator.setTxSource(AppContainer.srcPkwdwpl);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs,
          reason: '只读链路不能当发射来源');
      expect(DeviceSources.canTransmit(AppContainer.srcPkwdwpl), isFalse);
      expect(st.linkOrchestrator.usingRf, isFalse, reason: '射频判断不该把只读链路算进去');
    });

    test('可以只启用只读链路（离线记台账是合理用法）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.linkOrchestrator.enabledSources, {AppContainer.srcPkwdwpl});
      expect(st.linkOrchestrator.pkwdwplOn, isTrue);
    });

    test('只读模式下 connected=false 但 rxActive=true（关键区分）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcPkwdwpl, true);

      expect(st.linkOrchestrator.readOnlyMode, isTrue);
      expect(st.linkOrchestrator.connected, isFalse, reason: '只读模式绝不能声称能发射');
      expect(st.linkOrchestrator.txSourceUp, isFalse);
      expect(st.linkOrchestrator.rxActive, isTrue);
      expect(st.linkOrchestrator.isUp(AppContainer.srcPkwdwpl), isTrue);
    });

    test('只读模式下依然拒绝发射（三道防线都不需要界面配合）', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcPkwdwpl, true);
      final before = st.stationCoordinator.packetsTx;
      st.linkTestRepository.sendTestFrame();
      st.beaconCoordinator.sendBeacon();
      expect(st.stationCoordinator.packetsTx, before, reason: '只读模式下不应产生任何发射');
    });

    test('只读模式：重新启用可发射来源后正常恢复', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.linkOrchestrator.readOnlyMode, isTrue);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, true);
      expect(st.linkOrchestrator.readOnlyMode, isFalse, reason: '有可发射来源就退出只读模式');
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      expect(st.linkOrchestrator.connected, isTrue);
      expect(st.linkOrchestrator.txSourceUp, isTrue);
    });

    test('允许关闭最后一条来源进入全离线', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      expect(st.linkOrchestrator.aprsIsOn, isFalse);
      expect(st.linkOrchestrator.enabledSources, isEmpty);
      expect(st.linkOrchestrator.readOnlyMode, isTrue);
    });


    test('设备占用检测：同一设备被两条链路绑定 → 识别为冲突', () async {
      final st = await fresh();
      const dev = TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'Shared');
      st.linkOrchestrator.tnc.bind(dev);
      st.linkOrchestrator.pkwdwpl.bind(dev);
      expect(st.linkOrchestrator.tncPkwdwplConflict, isTrue);
      expect(st.linkOrchestrator.deviceBoundBy(dev.id), AppContainer.srcTnc);
    });

    test('设备占用检测：不同设备不算冲突', () async {
      final st = await fresh();
      st.linkOrchestrator.tnc.bind(const TncDevice(id: 'AAA'));
      st.linkOrchestrator.pkwdwpl.bind(const TncDevice(id: 'BBB'));
      expect(st.linkOrchestrator.tncPkwdwplConflict, isFalse);
      expect(st.linkOrchestrator.deviceBoundBy('AAA'), AppContainer.srcTnc);
      expect(st.linkOrchestrator.deviceBoundBy('BBB'), AppContainer.srcPkwdwpl);
      expect(st.linkOrchestrator.deviceBoundBy('CCC'), isNull);
      expect(st.linkOrchestrator.deviceBoundBy(null), isNull);
    });

    test('冲突时 PKWDWPL 拒绝连接（否则会瓜分 TNC 的接收字节流）', () async {
      final st = await fresh();
      st.gateRepository.debugGrantConsent();
      st.gateRepository.acceptDataNotice();
      const dev = TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'Shared');
      st.linkOrchestrator.tnc.bind(dev);
      st.linkOrchestrator.pkwdwpl.bind(dev);
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcAprsIs, false);
      await st.linkOrchestrator.toggleConnect();
      expect(st.linkOrchestrator.pkwdwpl.lastError, 'device-in-use');
      expect(st.linkOrchestrator.isUp(AppContainer.srcPkwdwpl), isFalse);
    });


    test('设备页连上后自动启用来源（否则一直显示未连接）', () async {
      final st = await fresh();
      expect(st.linkOrchestrator.pkwdwplOn, isFalse, reason: '默认不启用');
      st.linkOrchestrator.ensureSourceEnabled(AppContainer.srcPkwdwpl);
      expect(st.linkOrchestrator.pkwdwplOn, isTrue);
      expect(st.linkOrchestrator.enabledSources, contains(AppContainer.srcPkwdwpl));
    });

    test('ensureSourceEnabled 幂等，且不改发射来源', () async {
      final st = await fresh();
      st.linkOrchestrator.ensureSourceEnabled(AppContainer.srcPkwdwpl);
      st.linkOrchestrator.ensureSourceEnabled(AppContainer.srcPkwdwpl);
      expect(st.linkOrchestrator.enabledSources.where((s) => s == AppContainer.srcPkwdwpl).length, 1);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs, reason: '只读链路不能变成发射来源');
      expect(st.linkOrchestrator.readOnlyMode, isFalse, reason: 'APRS-IS 还在，不是只读模式');
    });


    test('冲突链路被重连逻辑跳过（否则会无限重连）', () async {
      final st = await fresh();
      const dev = TncDevice(id: 'AA:BB:CC:DD:EE:FF', name: 'Shared');
      st.linkOrchestrator.tnc.bind(dev);
      st.linkOrchestrator.pkwdwpl.bind(dev);
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      expect(st.linkOrchestrator.blockedByConflict(AppContainer.srcPkwdwpl), isTrue);
      expect(st.linkOrchestrator.blockedByConflict(AppContainer.srcTnc), isFalse);
    });

    test('关掉不发射的 pkwdwpl 不影响发射来源', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, false);
      expect(st.linkOrchestrator.pkwdwplOn, isFalse);
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs);
    });

    test('只读链路同步状态：不改变「发射来源是否可用」', () async {
      final st = await fresh();
      await st.linkOrchestrator.toggleSource(AppContainer.srcPkwdwpl, true);
      st.linkOrchestrator.adoptDeviceLink(AppContainer.srcPkwdwpl, st.linkOrchestrator.isUp(AppContainer.srcPkwdwpl));
      expect(st.linkOrchestrator.isUp(AppContainer.srcPkwdwpl), isFalse);
      expect(st.linkOrchestrator.connected, isFalse, reason: 'connected 仍只表达发射来源');
      st.linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      expect(st.linkOrchestrator.connected, isTrue);
      expect(st.linkOrchestrator.isUp(AppContainer.srcPkwdwpl), isFalse);
    });

    test('旧配置里若把 dataSource 存成 pkwdwpl，加载时回落 APRS-IS', () async {
      final st = await fresh(FakeKeyValueStore({
        'dataSource': 'pkwdwpl',
        'enabledSources': ['pkwdwpl', 'aprsis'],
      }));
      expect(DeviceSources.canTransmit(st.linkOrchestrator.dataSource), isTrue,
          reason: '只读来源不能成为发射来源');
      expect(st.linkOrchestrator.enabledSources, contains(AppContainer.srcPkwdwpl));
    });
  });
}

class _FakeTransport implements TncTransport {
  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  @override
  Future<bool> get supported async => true;

  @override
  Future<List<TncDevice>> listDevices() async => const [];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async {
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  void send(Uint8List bytes) {}
}
