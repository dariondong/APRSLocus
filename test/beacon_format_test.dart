import 'package:flutter_test/flutter_test.dart';



import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/platform/motion_service.dart';
import 'package:aprslocus/model/motion_sample.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aprslocus/domain/radio/aprs_position_parser.dart';
import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:aprslocus/utils/aprs_format.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  AppContainer located(AppContainer st) {
    st.locationRepository.myHasFix = true;
    st.locationRepository.myLat = 39.9075;
    st.locationRepository.myLng = 116.3972;
    st.locationRepository.debugSetFreshFix();
    st.gateRepository.debugGrantConsent();
    return st;
  }

  test('手动信标区分本地记录与链路拒绝', () {
    final st = TestAppContainer().container
      ..identityRepository.myCall = 'N0CALL'
      ..locationRepository.setMyPosition(1.25, -2.5);
    addTearDown(st.dispose);
    st.gateRepository.debugGrantConsent();
    st.linkOrchestrator.connected = false;

    final offline = st.beaconCoordinator.sendBeacon();
    expect(offline.status, BeaconSendStatus.recordedLocally);
    expect(st.beaconCoordinator.beaconAttachedDetail, isEmpty);
    expect(st.stationCoordinator.packets.single.raw, isNot(contains('HR=')));

    st.linkOrchestrator.connected = true;
    final rejected = st.beaconCoordinator.sendBeacon();
    expect(rejected.status, BeaconSendStatus.rejected);
    expect(st.beaconCoordinator.beaconsSent, 1);
  });

  group('信标报文格式（第三方兼容性）', () {
    test('注释必须紧跟符号，中间不得有空格', () {
      final raw = AprsFmt.position(
        'BG7LZG-9',
        39.070833,
        116.407333,
        '>',
        comment: '123/045/A=000100 Bat:88% APRSlocus v1.6.67',
        path: 'APALOC,TCPIP*',
      );

      expect(
        raw,
        'BG7LZG-9>APALOC,TCPIP*:!3904.25N/11624.44E>'
        '123/045/A=000100 Bat:88% APRSlocus v1.6.67',
      );

      final info = raw.substring(raw.indexOf(':') + 1);
      final symIdx = info.indexOf('>');
      expect(symIdx, greaterThan(0));
      expect(info[symIdx + 1], isNot(' '),
          reason: '符号后出现空格会让第三方把 CsT 当备注文字（本 bug 曾出现）');
    });

    test('无注释时不应残留尾部空格', () {
      final raw = AprsFmt.position('BG7LZG-9', 39.070833, 116.407333, '>');
      expect(raw, 'BG7LZG-9>APALOC,TCPIP*:!3904.25N/11624.44E>');
      expect(raw.endsWith(' '), isFalse);
    });

    test('空/纯空白注释不产生多余分隔', () {
      final a = AprsFmt.position('BG7LZG-9', 39.070833, 116.407333, '>',
          comment: '');
      final b = AprsFmt.position('BG7LZG-9', 39.070833, 116.407333, '>',
          comment: '   ');
      expect(a, 'BG7LZG-9>APALOC,TCPIP*:!3904.25N/11624.44E>');
      expect(b, 'BG7LZG-9>APALOC,TCPIP*:!3904.25N/11624.44E>');
    });

    test('自产报文能被自家解析器正确解出速度/方位角，且备注不残留 CsT', () {
      final raw = AprsFmt.position(
        'BG7LZG-9',
        39.070833,
        116.407333,
        '>',
        comment: '123/045/A=000100 Bat:88% APRSlocus v1.6.67',
        path: 'APALOC,TCPIP*',
      );
      final body = raw.substring(raw.indexOf(':') + 1);
      final p = parseAprsPosition(body, dest: 'APALOC');
      expect(p, isNotNull, reason: '自产报文应可被解析');
      expect(p!.course, closeTo(123, 0.5));
      expect(p.speed, closeTo(83.34, 0.5));
      expect(p.alt, closeTo(30.48, 0.5));
      expect(p.comment, 'Bat:88% APRSlocus v1.6.67');
      expect(RegExp(r'\d{3}/\d{3}').hasMatch(p.comment ?? ''), isFalse,
          reason: '备注中不应残留 ddd/sss');
    });
  });

  group('发射路径的目的呼号（必须始终是 APALOC）', () {
    test('APRS-IS 模式：APALOC,TCPIP*', () {
      final st = TestAppContainer().container;
      expect(st.linkOrchestrator.dataSource, AppContainer.srcAprsIs, reason: '默认数据来源应为 APRS-IS');
      expect(st.linkOrchestrator.usingTnc, isFalse);
      expect(st.linkOrchestrator.txPath, 'APALOC,TCPIP*',
          reason: 'APRS-IS 的报头目的呼号必须是 APALOC，不能是通用的 APRS');
    });

    test('TNC（射频）模式：目的呼号同样是 APALOC，且不带 TCPIP*', () {
      final st = TestAppContainer().container..linkOrchestrator.dataSource = AppContainer.srcTnc;
      expect(st.linkOrchestrator.usingTnc, isTrue);
      expect(st.linkOrchestrator.txPath, startsWith('APALOC'));
      expect(st.linkOrchestrator.txPath, isNot(contains('APRS')));
      expect(st.linkOrchestrator.txPath, isNot(contains('TCPIP*')),
          reason: '射频路径不能带 IP 网关才有的 TCPIP*');
    });

    test('音频/WLAN 来源：txPath 跟随 audio.config.path（中继路径可改）', () {
      final st = TestAppContainer().container..linkOrchestrator.dataSource = AppContainer.srcAudio;
      st.linkOrchestrator.audio.config.path = 'WIDE1-1,WIDE2-1';
      expect(st.linkOrchestrator.txPath, 'APALOC,WIDE1-1,WIDE2-1');
      st.linkOrchestrator.audio.config.path = 'WIDE2-2';
      expect(st.linkOrchestrator.txPath, 'APALOC,WIDE2-2',
          reason: 'WLAN 直连与声卡音频同源，改 audio.config.path 必须改变发射路径');
      st.linkOrchestrator.audio.config.path = '';
      expect(st.linkOrchestrator.txPath, 'APALOC',
          reason: '留空 = 不指定中继（不应出现 APALOC, 或 APALOC,,）');
    });

    test('射频信标未开启时：不得报告倒计时（必须报 rfDisabled）', () {
      final st = located(TestAppContainer().container..linkOrchestrator.dataSource = AppContainer.srcAudio);
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.connected = true;
      st.linkOrchestrator.audio.config.rfBeacon = false;
      st.beaconCoordinator.beaconSecondsLeft;
      expect(st.beaconCoordinator.rfBeaconEnabled, isFalse);
      expect(st.beaconCoordinator.beaconNeedsRfEnable, isTrue);
      expect(st.beaconCoordinator.canAutoBeacon, isFalse, reason: '未开射频信标就不能自动发射');
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.rfDisabled,
          reason: '不能发射时不得显示倒计时，否则用户会以为马上要发');
    });

    test('打开射频信标后：同一状态才开始倒计时', () async {
      final st = located(TestAppContainer().container..linkOrchestrator.dataSource = AppContainer.srcAudio);
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.connected = true;
      st.beaconCoordinator.beaconArmed = true;
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.rfDisabled);
      await st.beaconCoordinator.enableRfBeacon();
      expect(st.linkOrchestrator.audio.config.rfBeacon, isTrue, reason: '一键开启要落到当前来源的配置');
      expect(st.beaconCoordinator.rfBeaconEnabled, isTrue);
      expect(st.beaconCoordinator.beaconNeedsRfEnable, isFalse);
      expect(st.beaconCoordinator.canAutoBeacon, isTrue);
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.rfDisabled));
    });

    test('TNC 与音频的射频信标开关互相独立', () async {
      final st = located(TestAppContainer().container..linkOrchestrator.dataSource = AppContainer.srcTnc);
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.connected = true;
      await st.beaconCoordinator.enableRfBeacon();
      expect(st.linkOrchestrator.tnc.config.rfBeacon, isTrue);
      expect(st.linkOrchestrator.audio.config.rfBeacon, isFalse,
          reason: '两种射频链路的中继/许可不同，开关不能互相影响');
      st.linkOrchestrator.dataSource = AppContainer.srcAudio;
      expect(st.beaconCoordinator.beaconNeedsRfEnable, isTrue);
      expect(st.beaconCoordinator.beaconPhase, BeaconPhase.rfDisabled);
    });

    test('APRS-IS 不受射频信标开关影响（无此概念）', () {
      final st = TestAppContainer().container;
      st.beaconCoordinator.beaconEnabled = true;
      st.linkOrchestrator.connected = true;
      expect(st.linkOrchestrator.usingRf, isFalse);
      expect(st.beaconCoordinator.rfBeaconEnabled, isTrue);
      expect(st.beaconCoordinator.beaconNeedsRfEnable, isFalse);
      expect(st.beaconCoordinator.beaconPhase, isNot(BeaconPhase.rfDisabled));
    });

    test('位置信标报头用 APALOC（不得出现通用的 APRS）', () {
      final st = TestAppContainer().container;
      final raw = AprsFmt.position('BG7LZG-9', 39.070833, 116.407333, '>',
          comment: 'Bat:88% APRSlocus v1.6.104', path: st.linkOrchestrator.txPath);
      expect(raw, startsWith('BG7LZG-9>APALOC,TCPIP*:'));
      expect(raw.contains('>APRS,'), isFalse,
          reason: '出现 >APRS, 说明目的呼号退回了通用的 APRS');
    });

    test('消息报头也用 APALOC', () {
      final st = TestAppContainer().container;
      expect(AprsFmt.message('BG7LZG-9', 'BG7LZQ', 'hello', '1234',
              path: st.linkOrchestrator.txPath),
          startsWith('BG7LZG-9>APALOC,TCPIP*::BG7LZQ   :'));
    });

    test('默认 path 也是 APALOC（防止漏传 path 又退回通用 APRS）', () {
      expect(AprsFmt.position('BG7LZG-9', 39.070833, 116.407333, '>'),
          startsWith('BG7LZG-9>APALOC,TCPIP*:'));
      expect(AprsFmt.message('BG7LZG-9', 'BG7LZQ', 'hi', '1'),
          startsWith('BG7LZG-9>APALOC,TCPIP*:'));
      expect(AprsFmt.messageNoAck('BG7LZG-9', 'BG7LZQ', 'hi', '1'),
          startsWith('BG7LZG-9>APALOC,TCPIP*:'));
    });
  });

  group('PHG 数据扩展格式（对齐标准报文）', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('码位量化：25 W / 5120 ft / 5 dB / 全向 → PHG5950', () {
      expect(AprsPhg.encode(watts: 25, heightFeet: 5120, gainDb: 5), 'PHG5950');
    });

    test('功率取「不超过实际值的最大档」（30 W 只能报 25 W）', () {
      expect(AprsPhg.encode(watts: 30, heightFeet: 5120, gainDb: 5),
          startsWith('PHG5'));
      expect(AprsPhg.encode(watts: 36, heightFeet: 5120, gainDb: 5),
          startsWith('PHG6'));
    });

    test('标准报文逐字节一致（PHG 紧贴符号，中间无空格）', () {
      final raw = AprsFmt.position(
        'BI7KZM-13',
        22 + 16.45 / 60,
        111 + 13.90 / 60,
        'r',
        comment: AprsPhg.encode(watts: 25, heightFeet: 5120, gainDb: 5),
        path: 'APAVT7,WIDE1-1,qAS,BI7KZM-10',
      );
      expect(raw,
          'BI7KZM-13>APAVT7,WIDE1-1,qAS,BI7KZM-10:!2216.45N/11113.90ErPHG5950');
    });

    test('只填功率 / 天线高度 / 增益里的任一项，都要带 PHG', () {
      final st = TestAppContainer().container;
      expect(st.beaconCoordinator.hasPhg, isFalse);
      st.beaconCoordinator.beaconAntennaHeightFt = 5120;
      expect(st.beaconCoordinator.hasPhg, isTrue,
          reason: '说明里写的是「填任一项即附上固定 7 字节的 PHGphgd」');
      expect(st.beaconCoordinator.phgPreview, startsWith('PHG'));

      st.dispose();
    });

    test('实际发出的位置报文：PHG 紧跟符号，且排在 /A= 之前', () {
      final st = TestAppContainer().container
        ..beaconCoordinator.smartBeaconEnabled = false
        ..identityRepository.myCall = 'BI7KZM'
        ..identityRepository.mySsid = '13'
        ..identityRepository.mySymbol = 'r'
        ..locationRepository.myLat = 22 + 16.45 / 60
        ..locationRepository.myLng = 111 + 13.90 / 60
        ..locationRepository.myHasFix = true
        ..locationRepository.debugSetFreshFix()
        ..beaconCoordinator.beaconPowerW = 25
        ..beaconCoordinator.beaconAntennaHeightFt = 5120
        ..beaconCoordinator.beaconGainDb = 5
        ..beaconCoordinator.beaconAltOverrideM = 12
        ..gateRepository.debugGrantConsent();
      st.beaconCoordinator.sendBeacon();
      final raw = st.stationCoordinator.packets.map((p) => p.raw).firstWhere(
            (r) => r.contains('PHG'),
            orElse: () => '',
          );
      expect(raw, isNotEmpty, reason: '填了 PHG 却没带 PHG');
      expect(
        raw,
        'BI7KZM-13>APALOC,TCPIP*:!2216.45N/11113.90ErPHG5950/A=000039',
        reason: 'PHG 必须在符号之后、/A= 之前（标准报文就是这样）',
      );

      st.dispose();
    });
  });

  group('发射回执：状态帧不能写成「位置已上报」', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('发状态报文 → 文案说「状态报文」，不再说「位置已上报」', () {
      final st = TestAppContainer().container
        ..uiSettingsRepository.setLocale('zh')
        ..identityRepository.myCall = 'BG7LZG'
        ..linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      st.linkOrchestrator.sendStatus();
      expect(st.linkOrchestrator.connInfo, contains('状态报文'));
      expect(st.linkOrchestrator.connInfo, isNot(contains('位置已上报')),
          reason: '状态帧不含坐标，不能显示成位置已上报');

      st.dispose();
    });

    test('只把连接标志设为在线时，位置发射失败不报成功', () {
      final st = TestAppContainer().container
        ..uiSettingsRepository.setLocale('zh')
        ..identityRepository.myCall = 'BG7LZG'
        ..identityRepository.mySymbol = '>'
        ..locationRepository.myLat = 39.1
        ..locationRepository.myLng = 116.4
        ..locationRepository.myHasFix = true
        ..locationRepository.debugSetFreshFix()
        ..gateRepository.debugGrantConsent()
        ..linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, true);
      expect(
        st.beaconCoordinator.sendBeacon().status,
        BeaconSendStatus.rejected,
      );
      expect(st.linkOrchestrator.connInfo, isNot(contains('位置已上报')));

      st.dispose();
    });

    test('TNC 发射时状态文案也分档（TNC + 状态报文）', () {
      final st = TestAppContainer().container
        ..uiSettingsRepository.setLocale('zh')
        ..identityRepository.myCall = 'BG7LZG'
        ..linkOrchestrator.debugSetLinkUp(AppContainer.srcAprsIs, false)
        ..linkOrchestrator.dataSource = AppContainer.srcTnc
        ..linkOrchestrator.debugSetLinkUp(AppContainer.srcTnc, true);
      st.linkOrchestrator.sendStatus();
      expect(st.linkOrchestrator.connInfo, contains('TNC'));
      expect(st.linkOrchestrator.connInfo, contains('状态报文'));

      st.dispose();
    });

    test('填了 PHG 但没定位：位置包不发，状态帧照发（这就是界面要提示的情形）', () {
      final st = TestAppContainer().container
        ..identityRepository.myCall = 'BG7LZG'
        ..beaconCoordinator.beaconPowerW = 25;
      st.beaconCoordinator.sendBeacon();
      st.linkOrchestrator.sendStatus();
      expect(st.stationCoordinator.packets.where((p) => p.type == 'position'), isEmpty,
          reason: '没有定位不能发位置包');
      expect(st.stationCoordinator.packets.where((p) => p.type == 'status'), isNotEmpty,
          reason: '状态帧不含坐标，无定位也能发');

      st.dispose();
    });
  });

  group('数据扩展必须整块紧贴（否则第三方读不出 PHG）', () {
    AppContainer userSetup() => TestAppContainer().container
      ..identityRepository.myCall = 'BG7LZQ'
      ..identityRepository.mySsid = '2'
      ..identityRepository.mySymbol = 'b'
      ..locationRepository.myLat = 21 + 55.17 / 60
      ..locationRepository.myLng = 110 + 52.40 / 60
      ..locationRepository.myHasFix = true
      ..locationRepository.debugSetFreshFix()
      ..beaconCoordinator.beaconPowerW = 4
      ..beaconCoordinator.beaconAntennaHeightFt = 20
      ..beaconCoordinator.beaconGainDb = 3
      ..beaconCoordinator.beaconAltOverrideM = 10.0584
      ..beaconCoordinator.beaconIncludeBattery = false
      ..identityRepository.myComment = 'E4[中国人能飞]'
      ..gateRepository.debugGrantConsent();

    String sentRaw(AppContainer st) => st.stationCoordinator.packets
        .map((p) => p.raw)
        .firstWhere((r) => r.contains('PHG'), orElse: () => '');

    String posRaw(AppContainer st) {
      final hits = st.stationCoordinator.packets.where((p) => p.type == 'position');
      return hits.isEmpty ? '' : hits.first.raw;
    }

    test('速度/方位角开着 + 有 PHG：PHG 仍占首位，CsT 让位', () {
      final st = userSetup()
        ..beaconCoordinator.beaconIncludeSpeed = true
        ..beaconCoordinator.beaconIncludeCourse = true
        ..locationRepository.myCourse = 0
        ..locationRepository.mySpeed = 0;
      st.beaconCoordinator.sendBeacon();
      final raw = sentRaw(st);
      expect(
        raw,
        'BG7LZQ-2>APALOC,TCPIP*:!2155.17N/11052.40EbPHG2130/A=000033 '
        'E4[中国人能飞]',
        reason: 'CsT 排在 PHG 前面时第三方读不出 PHG（两个都要求「最前」）',
      );
      expect(raw.contains('000/000'), isFalse,
          reason: 'PHG 在场时 CsT 必须整段不发，而不是挪到后面当备注文字');
      expect(raw.contains(' PHG'), isFalse, reason: '扩展之间不能有空格');
      expect(raw.contains('/A=000033 '), isTrue, reason: '空格应在扩展块与备注之间');

      st.dispose();
    });

    test('没有 PHG 时：CsT 照旧占首位（既有行为不变）', () {
      final st = userSetup()
        ..beaconCoordinator.beaconPowerW = null
        ..beaconCoordinator.beaconAntennaHeightFt = null
        ..beaconCoordinator.beaconGainDb = null
        ..beaconCoordinator.beaconIncludeSpeed = true
        ..beaconCoordinator.beaconIncludeCourse = true
        ..locationRepository.myCourse = 0
        ..locationRepository.mySpeed = 0;
      st.beaconCoordinator.sendBeacon();
      final raw = st.stationCoordinator.packets
          .map((p) => p.raw)
          .firstWhere((r) => r.contains('/A='), orElse: () => '');
      expect(
        raw,
        'BG7LZQ-2>APALOC,TCPIP*:!2155.17N/11052.40Eb000/000/A=000033 '
        'E4[中国人能飞]',
        reason: '没开 PHG 的台站，CsT//A= 的紧贴顺序与 v2.0.4 之前完全一致',
      );

      st.dispose();
    });

    test('关掉速度/方位角时：PHG 紧跟符号（= 标准报文形状）', () {
      final st = userSetup()
        ..beaconCoordinator.beaconIncludeSpeed = false
        ..beaconCoordinator.beaconIncludeCourse = false;
      st.beaconCoordinator.sendBeacon();
      final raw = sentRaw(st);
      expect(
        raw,
        'BG7LZQ-2>APALOC,TCPIP*:!2155.17N/11052.40EbPHG2130/A=000033 '
        'E4[中国人能飞]',
        reason: '这是标准报文的形状（PHG 紧贴符号、/A= 紧贴 PHG）',
      );

      st.dispose();
    });

    test('不变量：扩展整块紧贴，且不得漏进备注', () {
      final posExt = RegExp(r'^![0-9]{4}\.[0-9]{2}[NS]/[0-9]{5}\.[0-9]{2}[EW].'
          r'(?:\d{3}/\d{3})?(?:PHG\d{4})?(?:/A=\d{6})?$');
      final leaked = RegExp(r'^(?:PHG\d{4}|/A=\d{6}|\d{3}/\d{3})$');

      for (final (cse, phg, alt) in [
        (true, true, true),
        (false, true, true),
        (true, false, true),
        (false, false, true),
        (true, false, false),
      ]) {
        final st = userSetup()
          ..beaconCoordinator.beaconIncludeSpeed = cse
          ..beaconCoordinator.beaconIncludeCourse = cse
          ..locationRepository.myCourse = cse ? 123.0 : null
          ..locationRepository.mySpeed = cse ? 20.0 : null
          ..beaconCoordinator.beaconPowerW = phg ? 25 : null
          ..beaconCoordinator.beaconAntennaHeightFt = phg ? 5120 : null
          ..beaconCoordinator.beaconGainDb = phg ? 5 : null
          ..beaconCoordinator.beaconAltOverrideM = alt ? 10.0584 : null;
        st.beaconCoordinator.sendBeacon();
        final raw = posRaw(st);
        final body = raw.substring(raw.indexOf(':') + 1);
        final head = body.split(' ').first;
        expect(posExt.hasMatch(head), isTrue,
            reason: 'cse=$cse phg=$phg alt=$alt：首段是「$head」，'
                '只能是「!坐标+符号」紧贴 CsT/PHG//A=（中间不得有空格）');
        for (final tok in body.split(' ').skip(1)) {
          expect(leaked.hasMatch(tok), isFalse,
              reason: 'cse=$cse phg=$phg alt=$alt：数据扩展「$tok」跑进了备注 —— '
                  '说明扩展之间被空格拆开了（这正是 v2.0.4 的 bug）');
        }
        st.dispose();
      }
    });
  });

  group('信标带上卫星数（SAT=nn）', () {
    AppContainer base() => TestAppContainer().container
      ..identityRepository.myCall = 'BG7LZQ'
      ..identityRepository.mySsid = '2'
      ..identityRepository.mySymbol = 'b'
      ..locationRepository.myLat = 39.9075
      ..locationRepository.myLng = 116.3972
      ..locationRepository.myHasFix = true
      ..locationRepository.debugSetFreshFix()
      ..beaconCoordinator.beaconIncludeBattery = false
      ..beaconCoordinator.beaconIncludeSpeed = false
      ..beaconCoordinator.beaconIncludeCourse = false
      ..identityRepository.myComment = ''
      ..gateRepository.debugGrantConsent();

    String posRaw(AppContainer st) {
      final hits = st.stationCoordinator.packets.where((p) => p.type == 'position');
      return hits.isEmpty ? '' : hits.first.raw;
    }

    test('开着 + 有颗数：SAT=nn 拼在注释里，且紧贴符号', () {
      final st = base()
        ..beaconCoordinator.beaconIncludeSats = true
        ..locationRepository.mySats = 9;
      st.beaconCoordinator.sendBeacon();
      final raw = posRaw(st);
      expect(raw, endsWith('SAT=9'),
          reason: '卫星数是非标准备注字段，拼在注释里');
      expect(raw.contains(' SAT='), isFalse,
          reason: '注释与符号之间被插了空格：第三方会把整段当普通备注文字');
      st.dispose();
    });

    test('带数据扩展时：SAT=nn 排在扩展块之后，不挤进扩展块', () {
      final st = base()
        ..beaconCoordinator.beaconIncludeSats = true
        ..locationRepository.mySats = 12
        ..beaconCoordinator.beaconAltOverrideM = 10.0584;
      st.beaconCoordinator.sendBeacon();
      final info = posRaw(st);
      final toks = info.substring(info.indexOf(':') + 1).split(' ');
      expect(toks.first, endsWith('/A=000033'),
          reason: '数据扩展必须整块紧贴符号（中间不能有空格）');
      expect(toks.last, 'SAT=12',
          reason: 'SAT= 是备注字段，排在扩展块之后；挤进去会让第三方把 /A= 也当文字');
      st.dispose();
    });

    test('开关关着：即使有颗数也不发', () {
      final st = base()
        ..beaconCoordinator.beaconIncludeSats = false
        ..locationRepository.mySats = 12;
      st.beaconCoordinator.sendBeacon();
      expect(posRaw(st).contains('SAT='), isFalse);
      st.dispose();
    });

    test('来源不说（null）与真没星（0）：都不发，不能写成 SAT=0', () {
      for (final int? v in [null, 0]) {
        final st = base()
          ..beaconCoordinator.beaconIncludeSats = true
          ..locationRepository.mySats = v;
        st.beaconCoordinator.sendBeacon();
        expect(posRaw(st).contains('SAT='), isFalse,
            reason: 'mySats=$v 时发 SAT=0，收端会读成「一颗星都没有」');
        st.dispose();
      }
    });
  });

  group('信标带上安卓气压计（BARO=...hPa）', () {
    AppContainer base() => TestAppContainer().container
      ..identityRepository.myCall = 'BG7LZQ'
      ..identityRepository.mySsid = '2'
      ..identityRepository.mySymbol = 'b'
      ..locationRepository.myLat = 39.9075
      ..locationRepository.myLng = 116.3972
      ..locationRepository.myHasFix = true
      ..locationRepository.debugSetFreshFix()
      ..beaconCoordinator.beaconIncludeBattery = false
      ..beaconCoordinator.beaconIncludeSpeed = false
      ..beaconCoordinator.beaconIncludeCourse = false
      ..identityRepository.myComment = ''
      ..gateRepository.debugGrantConsent();

    String posRaw(AppContainer st) {
      final hits = st.stationCoordinator.packets.where((p) => p.type == 'position');
      return hits.isEmpty ? '' : hits.first.raw;
    }

    test('默认关闭；开着 + 有读数：BARO=1013.2hPa 拼在备注里', () {
      MotionService.instance.sample = const MotionSample(
        available: false,
        moving: false,
        hasCompass: false,
        heading: -1,
        accel: 0,
        pressure: 1013.2,
        hasPressure: true,
      );
      final st = base();
      expect(st.beaconCoordinator.beaconIncludePressure, isFalse);
      st.beaconCoordinator.beaconIncludePressure = true;
      st.beaconCoordinator.sendBeacon();
      expect(posRaw(st), endsWith('BARO=1013.2hPa'));
      st.dispose();
      MotionService.instance.sample = MotionSample.unknown;
    });

    test('开关关着不发；没有读数（-1）也不发', () {
      MotionService.instance.sample = const MotionSample(
        available: false,
        moving: false,
        hasCompass: false,
        heading: -1,
        accel: 0,
        pressure: 1013.2,
        hasPressure: true,
      );
      final off = base();
      expect(off.beaconCoordinator.beaconIncludePressure, isFalse);
      off.beaconCoordinator.sendBeacon();
      expect(posRaw(off).contains('BARO='), isFalse);
      off.dispose();

      MotionService.instance.sample = const MotionSample(
        available: false,
        moving: false,
        hasCompass: false,
        heading: -1,
        accel: 0,
        pressure: -1,
        hasPressure: false,
      );
      final none = base()..beaconCoordinator.beaconIncludePressure = true;
      none.beaconCoordinator.sendBeacon();
      expect(posRaw(none).contains('BARO='), isFalse);
      none.dispose();
      MotionService.instance.sample = MotionSample.unknown;
    });
  });

  group('定位模糊', () {
    AppContainer base() => TestAppContainer().container
      ..identityRepository.myCall = 'BG7LZQ'
      ..identityRepository.mySsid = '2'
      ..identityRepository.mySymbol = 'b'
      ..locationRepository.myLat = 39.9075
      ..locationRepository.myLng = 116.3972
      ..locationRepository.myHasFix = true
      ..locationRepository.debugSetFreshFix()
      ..beaconCoordinator.beaconIncludeBattery = false
      ..beaconCoordinator.beaconIncludeSpeed = false
      ..beaconCoordinator.beaconIncludeCourse = false
      ..identityRepository.myComment = ''
      ..gateRepository.debugGrantConsent();

    String posRaw(AppContainer st) {
      final hits = st.stationCoordinator.packets.where((p) => p.type == 'position');
      return hits.isEmpty ? '' : hits.first.raw;
    }

    test('0 位模糊：与不带这个参数逐字节相同', () {
      final a = AprsFmt.position('BG7LZQ-9', 39.070833, 116.407333, '>');
      final b = AprsFmt.position('BG7LZQ-9', 39.070833, 116.407333, '>',
          ambiguity: 0);
      expect(b, a);
      expect(a.endsWith(':!3904.25N/11624.44E>'), isTrue, reason: a);
    });

    test('逐位模糊：小数点与方向字母都留着，空位只落在数字上', () {
      String at(int n) => AprsFmt.position(
          'BG7LZQ-9', 39.070833, 116.407333, '>',
          ambiguity: n);
      expect(at(1), endsWith(':!3904.2 N/11624.4 E>'));
      expect(at(2), endsWith(':!3904.  N/11624.  E>'));
      expect(at(3), endsWith(':!390 .  N/1162 .  E>'));
    });

    test('发报时按档位模糊，本机坐标不动', () {
      final st = base()..beaconCoordinator.beaconAmbiguity = 2;
      st.beaconCoordinator.sendBeacon();
      final raw = posRaw(st);
      expect(raw, 'BG7LZQ-2>APALOC,TCPIP*:!3954.  N/11623.  Eb');
      expect(st.locationRepository.myLat, 39.9075, reason: '模糊只作用于报文，本机仍按真实坐标画');
      expect(st.locationRepository.myLng, 116.3972);
      final p = parseAprsPosition(raw.substring(raw.indexOf(':') + 1));
      expect(p, isNotNull);
      expect(p!.posAmbiguity, 2);
      expect((p.lat - 39.9075).abs() <= 1 / 60, isTrue, reason: 'lat=${p.lat}');
      expect((p.lng - 116.3972).abs() <= 1 / 60, isTrue,
          reason: 'lng=${p.lng}');
      st.dispose();
    });

    test('档位夹在 0..3：越界不会把整个分钟位擦空', () {
      final st = base();
      st.beaconCoordinator.setBeaconAmbiguity(9);
      expect(st.beaconCoordinator.beaconAmbiguity, 3);
      st.beaconCoordinator.setBeaconAmbiguity(-2);
      expect(st.beaconCoordinator.beaconAmbiguity, 0);
      st.dispose();
    });
  });

  group('每条链路用自己的报头路径', () {
    AppContainer base() => TestAppContainer().container
      ..identityRepository.myCall = 'BG7LZQ'
      ..identityRepository.mySsid = '2'
      ..identityRepository.mySymbol = 'b';

    test('位置同发射频与互联网：两边路径不同，且互不串味', () {
      final st = base()..linkOrchestrator.dataSource = AppContainer.srcAprsIs;
      st.linkOrchestrator.audio.config.path = 'WIDE1-1';
      st.linkOrchestrator.posTxExtra = [AppContainer.srcAudio];
      final raw = AprsFmt.position(
          st.identityRepository.myFullCall, 39.070833, 116.407333, 'b', path: st.linkOrchestrator.txPath);
      final isLine = st.linkOrchestrator.lineForLink(AppContainer.srcAprsIs, raw);
      final rfLine = st.linkOrchestrator.lineForLink(AppContainer.srcAudio, raw);
      expect(isLine, startsWith('${st.identityRepository.myFullCall}>APALOC,TCPIP*:'));
      expect(rfLine, startsWith('${st.identityRepository.myFullCall}>APALOC,WIDE1-1:'));
      expect(rfLine.toUpperCase(), isNot(contains('TCPIP')),
          reason: '射频上不能带 APRS-IS 专有的 TCPIP*');
      st.dispose();
    });

    test('主链路是射频时，另发的互联网那一份回到 APALOC,TCPIP*', () {
      final st = base()..linkOrchestrator.dataSource = AppContainer.srcTnc;
      st.linkOrchestrator.tnc.config.path = 'WIDE2-1';
      final raw = AprsFmt.position(
          st.identityRepository.myFullCall, 39.070833, 116.407333, 'b', path: st.linkOrchestrator.txPath);
      expect(st.linkOrchestrator.lineForLink(AppContainer.srcTnc, raw),
          startsWith('${st.identityRepository.myFullCall}>APALOC,WIDE2-1:'));
      expect(st.linkOrchestrator.lineForLink(AppContainer.srcAprsIs, raw),
          startsWith('${st.identityRepository.myFullCall}>APALOC,TCPIP*:'));
      st.dispose();
    });

    test('消息走消息链路自己的路径', () {
      final st = base();
      st.linkOrchestrator.dataSourceMsg = AppContainer.srcAudio;
      st.linkOrchestrator.audio.config.path = '';
      expect(st.linkOrchestrator.txPath, 'APALOC,TCPIP*');
      expect(st.linkOrchestrator.txPathMsg, 'APALOC', reason: '中继留空 = 只写目的呼号');
      final raw = AprsFmt.message(st.identityRepository.myFullCall, 'BG7LZZ-9', 'hi', '01',
          path: st.linkOrchestrator.txPathMsg);
      expect(st.linkOrchestrator.lineForLink(AppContainer.srcAudio, raw),
          startsWith('${st.identityRepository.myFullCall}>APALOC:'));
      st.dispose();
    });

    test('不是自己组的报文，路径原样保留', () {
      final st = base()..linkOrchestrator.dataSource = AppContainer.srcAudio;
      const foreign = 'BG7LZZ-9>APRS,WIDE1-1,qAR,BG7LZQ-2:>hello';
      expect(st.linkOrchestrator.lineForLink(AppContainer.srcAudio, foreign), foreign);
      expect(st.linkOrchestrator.lineForLink(AppContainer.srcAprsIs, foreign), foreign);
      st.dispose();
    });
  });
}
