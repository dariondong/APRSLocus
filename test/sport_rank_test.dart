library;

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/station.dart';

import 'helpers/test_app_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<AppContainer> fresh() async {
    final st = TestAppContainer().container;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    st.identityRepository.myCall = 'BG7LZQ';
    st.identityRepository.mySsid = '9';
    return st;
  }

  Station mk(String call, String comment, {Duration ago = Duration.zero}) =>
      Station(
        call: call,
        symbol: '>',
        lat: 22.5,
        lng: 113.5,
        comment: comment,
        toCall: AppContainer.apalocToCall,
        lastHeard: DateTime.now().subtract(ago),
      );

  test('只统计今天：三天前的步数不进「今日」榜', () async {
    final st = await fresh();
    st.stationCoordinator.stations
      ..clear()
      ..addAll([
        mk('BH7GZB-7', 'STEPS=8000'),
        mk('BH7NOR-9', 'STEPS=30000', ago: const Duration(days: 3)),
      ]);
    final r = st.healthCoordinator.sportRank();
    expect(r.map((e) => e.$1.call).toList(), ['BH7GZB-7'],
        reason: '过期条目不该排在今天的数字前面');
    expect(r.single.$2, 8000);
    st.dispose();
  });

  test('自己在榜里，并按步数排在正确的位置（用户要求）', () async {
    final st = await fresh();
    st.stationCoordinator.stations
      ..clear()
      ..addAll([
        mk('BG7LZQ-9', 'STEPS=12000'),
        mk('BH7GZB-7', 'STEPS=8000'),
      ]);
    expect(st.healthCoordinator.sportRank().map((e) => e.$1.call).toList(),
        ['BG7LZQ-9', 'BH7GZB-7']);
    st.dispose();
  });

  test('按步数降序；没带步数、非 APRSlocus、步数为 0 的都不进榜', () async {
    final st = await fresh();
    st.stationCoordinator.stations
      ..clear()
      ..addAll([
        mk('BH7GZB-7', 'STEPS=8000'),
        mk('BH7NOR-9', 'STEPS=15000'),
        mk('BI7KZM-13', 'no steps here'),
        mk('BD7QWE-3', 'STEPS=0'),
        Station(
          call: 'VR2ABC-7',
          symbol: '>',
          lat: 22.4,
          lng: 113.4,
          comment: 'STEPS=99999',
          toCall: 'APDW16',
          lastHeard: DateTime.now(),
        ),
      ]);
    expect(st.healthCoordinator.sportRank().map((e) => e.$1.call).toList(),
        ['BH7NOR-9', 'BH7GZB-7']);
    st.dispose();
  });
}
