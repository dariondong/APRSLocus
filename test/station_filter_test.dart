import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:aprslocus/domain/station/station_filter_matcher.dart';

import 'helpers/test_app_container.dart';

Station _mk(
  String call, {
  St status = St.online,
  TypeGroup? tg,
  String? comment,
  String? toCall,
  Map<String, String>? aprslocus,
  double? speed,
  DateTime? heard,
  String? via,
}) {
  final s = Station(
    call: call,
    symbol: '>',
    lat: 39.9,
    lng: 116.4,
    speed: speed,
    comment: comment,
    toCall: toCall,
    aprslocus: aprslocus,
    lastHeard: heard ?? DateTime.now(),
    status: status,
    heardVia: via,
  );
  switch (tg) {
    case TypeGroup.mobile:
      s.symbol = '>';
      break;
    case TypeGroup.fixed:
      s.symbol = '_';
      break;
    case TypeGroup.infra:
      s.symbol = 'R';
      break;
    case TypeGroup.wx:
      s.symbol = 'W';
      break;
    default:
      break;
  }
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('接收范围（未选国家 = 不限制）', () {
    test('未选择任何国家时，所有台站可见', () {
      final st = TestAppContainer().container;
      expect(st.stationCoordinator.receiveCountries, isEmpty);
      for (final c in ['BG7PGW-9', 'RS0ISS', 'N0CALL-7', 'JA1XXX', 'VK2ABC']) {
        expect(st.stationCoordinator.stationAllowedFor(_mk(c)), isTrue,
            reason: '$c 在未选择国家时应可见');
      }
    });

    test('选择了国家时，仅匹配前缀的台站可见（+ 收藏/手动始终可见）', () {
      final st = TestAppContainer().container;
      st.stationCoordinator.receiveCountries.add('CN');
      expect(st.stationCoordinator.stationAllowedFor(_mk('BG7PGW-9')), isTrue);
      expect(st.stationCoordinator.stationAllowedFor(_mk('N0CALL-7')), isFalse);
      final fav = _mk('N0CALL-7')..favorite = true;
      expect(st.stationCoordinator.stationAllowedFor(fav), isTrue);
    });
  });

  group('StationFilter.matches', () {
    test('空筛选命中所有台站', () {
      const f = StationFilter();
      expect(f.isEmpty, isTrue);
      expect(f.matches(_mk('BG7PGW-9')), isTrue);
      expect(f.matches(_mk('RS0ISS')), isTrue);
    });

    test('ISS 筛选命中空间站呼号', () {
      const f = StationFilter(status: 'iss');
      expect(f.matches(_mk('RS0ISS')), isTrue);
      expect(f.matches(_mk('NA1SS')), isTrue);
      expect(f.matches(_mk('OR4ISS')), isTrue);
      expect(f.matches(_mk('BG7PGW-9')), isFalse);
      expect(f.matches(_mk('XX1YY', comment: 'ARISS contact')), isTrue);
    });

    test('状态筛选：离线不计入 online', () {
      const f = StationFilter(status: 'online');
      expect(f.matches(_mk('A1AAA', status: St.online)), isTrue);
      expect(
        f.matches(_mk('A1AAA',
            status: St.online,
            heard: DateTime.now().subtract(const Duration(minutes: 6)))),
        isFalse,
      );
    });

    test('类型 / 同款软件 / 型号筛选', () {
      expect(const StationFilter(type: 'wx').matches(_mk('A1AAA', tg: TypeGroup.wx)),
          isTrue);
      expect(const StationFilter(type: 'wx').matches(_mk('A1AAA')), isFalse);

      const app = StationFilter(app: 'aprslocus');
      expect(app.matches(_mk('A1AAA', comment: 'APRSlocus v1.6.61')), isTrue);
      expect(app.matches(_mk('A1AAA', comment: 'hello')), isFalse);

      expect(const StationFilter(model: 'APRSdroid').matches(_mk('A1AAA')),
          isFalse);
    });

    test('key 随条件变化', () {
      expect(const StationFilter().key, 'all|all|all|all|all|all|all|fav0');
      expect(const StationFilter(status: 'iss').key,
          'iss|all|all|all|all|all|all|fav0');
      expect(
        const StationFilter(status: 'iss').copyWith(type: 'mobile').key,
        'iss|mobile|all|all|all|all|all|fav0',
      );
      expect(
        const StationFilter(source: 'k10', range: '10m').key,
        'all|all|all|all|all|k10|10m|fav0',
      );
    });

    test('数据来源筛选按 heardVia 命中', () {
      const k10 = StationFilter(source: 'k10');
      expect(k10.matches(_mk('A1AAA', via: 'k10')), isTrue);
      expect(k10.matches(_mk('A1AAA', via: 'aprsis')), isFalse);
      expect(k10.matches(_mk('A1AAA')), isFalse);
      const aprsis = StationFilter(source: 'aprsis');
      expect(aprsis.matches(_mk('A1AAA', via: 'aprsis')), isTrue);
      expect(aprsis.matches(_mk('A1AAA', via: 'tnc')), isFalse);
      expect(const StationFilter(source: 'pkwdwpl').matches(_mk('A1AAA', via: 'pkwdwpl')),
          isTrue);
    });

    test('时间范围筛选按 lastHeard 窗口命中', () {
      final now = DateTime.now();
      const ten = StationFilter(range: '10m');
      expect(
        ten.matches(_mk('A1AAA', heard: now.subtract(const Duration(minutes: 5)))),
        isTrue,
      );
      expect(
        ten.matches(_mk('A1AAA', heard: now.subtract(const Duration(minutes: 15)))),
        isFalse,
      );
      const oneHour = StationFilter(range: '1h');
      expect(
        oneHour.matches(
            _mk('A1AAA', heard: now.subtract(const Duration(minutes: 50)))),
        isTrue,
      );
      expect(
        oneHour.matches(
            _mk('A1AAA', heard: now.subtract(const Duration(minutes: 70)))),
        isFalse,
      );
      const threeHours = StationFilter(range: '3h');
      expect(
        threeHours.matches(
            _mk('A1AAA', heard: now.subtract(const Duration(hours: 2)))),
        isTrue,
      );
      expect(
        threeHours.matches(
            _mk('A1AAA', heard: now.subtract(const Duration(hours: 4)))),
        isFalse,
      );
    });

    test('source/range 纳入 isEmpty、toJson、fromJson 与 copyWith', () {
      expect(const StationFilter(source: 'aprsis').isEmpty, isFalse);
      expect(const StationFilter(range: '10m').isEmpty, isFalse);
      final f = const StationFilter(source: 'k10', range: '30m');
      final raw = f.toJson();
      expect(raw['source'], 'k10');
      expect(raw['range'], '30m');
      final back = StationFilter.fromJson(raw);
      expect(back.source, 'k10');
      expect(back.range, '30m');
      expect(back.key, f.key);
      final dirtySource =
          StationFilter.fromJson({'source': 'bogus', 'range': 42});
      expect(dirtySource.source, 'all');
      expect(dirtySource.range, 'all');
      expect(dirtySource.isEmpty, isTrue);
      expect(const StationFilter().copyWith(source: 'tnc').source, 'tnc');
      expect(const StationFilter().copyWith(range: '3h').range, '3h');
      expect(
        const StationFilter(source: 'tnc').copyWith(source: 'all').isEmpty,
        isTrue,
      );
      expect(
        const StationFilter(range: '3h').copyWith(range: 'all').isEmpty,
        isTrue,
      );
    });
  });


  _moreTests();
}

void main2() {}

void _moreTests() {
  group('筛选空结果语义（空状态提示依据）', () {
    Station stale(String c) => Station(
          call: c,
          symbol: '>',
          lat: 39.9,
          lng: 116.4,
          lastHeard: DateTime.now().subtract(const Duration(hours: 3)),
          status: St.online,
        );

    test('过期台站的有效状态为离线 → 「在线」筛选应得空结果', () {
      final list = [stale('BG7PGW-9'), stale('BA1AAA-1')];
      const online = StationFilter(status: 'online');
      expect(list.where(online.matches), isEmpty);
      const none = StationFilter();
      expect(list.where(none.matches).length, 2);
      expect(online.isEmpty, isFalse);
      expect(none.isEmpty, isTrue);
    });

    test('类型 + 状态叠加同样只做收窄，不会凭空造出结果', () {
      final list = [stale('BG7PGW-9')];
      const f = StationFilter(status: 'online', type: 'mobile');
      expect(list.where(f.matches), isEmpty);
      expect(f.key, 'online|mobile|all|all|all|all|all|fav0');
    });
  });

  group('APRSlocus 同款软件识别', () {
    const f = StationFilter(app: 'aprslocus');

    test('toCall=APALOC 应命中（备注为空，模拟 v1.6.80 后的真实报文）', () {
      final s = _mk('BA1AAA-7', toCall: 'APALOC');
      expect(s.isAprslocusStation, isTrue);
      expect(f.matches(s), isTrue);
    });

    test('aprslocus 字段存在应命中（toCall 丢失时兜底）', () {
      final s = _mk('BA1AAA-7', aprslocus: {'软件': 'APRSlocus'});
      expect(s.isAprslocusStation, isTrue);
      expect(f.matches(s), isTrue);
    });

    test('旧版备注关键字仍兼容', () {
      final s = _mk('BA1AAA-7', comment: 'APRSlocus v1.6.57');
      expect(s.isAprslocusStation, isTrue);
    });

    test('普通台站不应被误命中', () {
      final s = _mk('BG7PGW-9', toCall: 'APRS', comment: '在路上');
      expect(s.isAprslocusStation, isFalse);
      expect(f.matches(s), isFalse);
    });

    test('筛选与 Station 判定同源（不会再各自漂移）', () {
      final ok = _mk('BA1AAA-7', toCall: 'APALOC');
      final no = _mk('BG7PGW-9', toCall: 'APRS');
      for (final s in [ok, no]) {
        expect(f.matches(s), s.isAprslocusStation,
            reason: '${s.call}: 筛选判定须与 Station 判定一致');
      }
    });
  });
}
