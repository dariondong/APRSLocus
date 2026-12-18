import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/model/system_widget_snapshot.dart';
import 'package:aprslocus/data/platform/system_widget_bridge.dart';

import 'helpers/test_app_container.dart';


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  AppContainer fresh() => TestAppContainer().container;

  group('系统状态快照', () {
    test('字段齐全且可 JSON 编码', () {
      final st = fresh();
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      for (final k in ['v', 'ts', 'title', 'call', 'fixState', 'grid',
        'links', 'rx', 'tx', 'beacon', 'stations', 'emptyLabel']) {
        expect(snap.containsKey(k), isTrue, reason: '快照缺 $k');
      }
      expect(() => jsonEncode(snap), returnsNormally);
    });

    test('键名与 Kotlin 侧读的一致（跨语言契约）', () {
      final snap = buildSysWidgetSnapshot(st: fresh().notificationCoordinator, s: zh);
      final links = snap['links'] as List;
      expect(links.length, kSysWidgetLinkCount);
      for (final l in links) {
        expect((l as Map).keys.toSet(), {'name', 'state', 'color'},
            reason: '链路格的键名必须与 Kotlin 读取的一致');
      }
      expect((snap['links'] as List).length, 4);
      expect(kSysWidgetLinkCount, 4, reason: '与 aw_widget_sys.xml 的格子数一致');
      for (final k in ['recentLabel', 'recentCall', 'recentAgo']) {
        expect(snap.containsKey(k), isTrue, reason: '快照缺 $k');
      }
    });

    test('最近收到：取 lastHeard 最新的那条，并给出「多久前」', () {
      final st = fresh();
      final now = DateTime(2026, 9, 18, 12, 0, 0);
      st.stationCoordinator.stations
        ..clear()
        ..addAll([
          Station(call: 'OLD-1', symbol: '', lat: 0, lng: 0,
              lastHeard: now.subtract(const Duration(hours: 3))),
          Station(call: 'NEW-9', symbol: '', lat: 0, lng: 0,
              lastHeard: now.subtract(const Duration(minutes: 45))),
          Station(call: 'MID-5', symbol: '', lat: 0, lng: 0,
              lastHeard: now.subtract(const Duration(hours: 1))),
        ]);
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh, now: now);
      expect(snap['recentCall'], 'NEW-9');
      expect(snap['recentAgo'], zh.minutesAgo(45));
      expect(snap['recentLabel'], zh.sysRecentLabel);
    });

    test('最近收到：没有台站时留下空串（Kotlin 据此整行收起）', () {
      final st = fresh();
      st.stationCoordinator.stations.clear();
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      expect(snap['recentCall'], '');
      expect(snap['recentAgo'], '');
    });

    test('四条链路顺序固定（不按状态排序）', () {
      final names = (buildSysWidgetSnapshot(st: fresh().notificationCoordinator, s: zh)['links'] as List)
          .map((e) => (e as Map)['name'])
          .toList();
      expect(names, ['APRS-IS', 'TNC', '音频', 'PKWDWPL']);
    });

    test('链路是**三态**：已连接 / 未启用 / 已启用未连上，三色不同', () {
      final snap = buildSysWidgetSnapshot(st: fresh().notificationCoordinator, s: zh);
      final colors = <int>{};
      for (final l in snap['links'] as List) {
        colors.add((l as Map)['color'] as int);
      }
      expect(colors.length, greaterThanOrEqualTo(2),
          reason: '三态必须用不同颜色，否则「未启用」与「未连上」看不出区别');
    });

    test('定位状态：未定位时用「等待定位」而不是空串', () {
      final st = fresh();
      st.locationRepository.myHasFix = false;
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      expect(snap['fixState'], zh.beaconWaitingFix);
      expect(snap['fixState'], isNotEmpty);
    });

    test('已定位时用「已定位」，且网格不是 --', () {
      final st = fresh();
      st.locationRepository.myHasFix = true;
      st.locationRepository.debugSetFreshFix();
      st.locationRepository.myLat = 22.5;
      st.locationRepository.myLng = 114.0;
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      expect(snap['fixState'], zh.sysFixOk);
      expect(snap['grid'], isNot('--'));
    });

    test('计数与台站数都带上了', () {
      final st = fresh();
      st.stationCoordinator.packetsRx = 1284;
      st.stationCoordinator.packetsTx = 37;
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      expect(snap['rx'], zh.sysRx('1284'));
      expect(snap['tx'], zh.sysTx('37'));
      expect(snap['stations'], zh.sysStations('${st.stationCoordinator.stations.length}'));
    });

    test('信标用的是状态层已本地化的倒计时（不在这里再判一次）', () {
      final st = fresh();
      final snap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      expect(snap['beacon'], zh.sysBeacon(st.beaconCoordinator.nextBeaconIn));
      expect(snap['beacon'], contains(st.beaconCoordinator.nextBeaconIn));
    });

    test('跟随语言：标题与状态文字在中英下不同', () {
      final st = fresh();
      final zhSnap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: zh);
      final enSnap = buildSysWidgetSnapshot(st: st.notificationCoordinator, s: en);
      expect(zhSnap['title'], zh.sysTitle);
      expect(enSnap['title'], en.sysTitle);
      expect(zhSnap['title'], isNot(enSnap['title']));
      expect(zhSnap['links'], isNot(enSnap['links']));
    });
  });
}
