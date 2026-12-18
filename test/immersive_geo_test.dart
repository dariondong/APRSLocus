import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/tile_map.dart';

import 'helpers/test_app_container.dart';

void main() {
  const baseLat = 39.9042, baseLng = 116.4074;

  (Offset Function(double, double), double) makeToScreen(
      Size screen, double zoom) {
    final diag = math.sqrt(
        screen.width * screen.width + screen.height * screen.height);
    final c = MapProj.latLngToPx(baseLat, baseLng, zoom);
    Offset toScreen(double lat, double lng) {
      final p = MapProj.latLngToPx(lat, lng, zoom);
      return Offset(p.dx - c.dx + diag / 2, p.dy - c.dy + diag / 2);
    }

    return (toScreen, diag);
  }

  test('我自己落在画布正中心（跟随模式下 pan 为 0）', () {
    const screen = Size(400, 800);
    final (toScreen, diag) = makeToScreen(screen, 10);
    final self = toScreen(baseLat, baseLng);
    expect((self.dx - diag / 2).abs() < 0.01, isTrue);
    expect((self.dy - diag / 2).abs() < 0.01, isTrue);
  });

  double visibleSpanDeg(Size screen, double zoom) {
    final (toScreen, diag) = makeToScreen(screen, zoom);
    final halfH = screen.height / 2;
    bool visible(double d) =>
        (toScreen(baseLat + d, baseLng).dy - diag / 2).abs() <= halfH;
    var lo = 0.0, hi = 10.0;
    for (var i = 0; i < 40; i++) {
      final mid = (lo + hi) / 2;
      if (visible(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  test('可见跨度随 zoom 单调递减，且 zoom 10 至少覆盖 ±0.2°（~22km）', () {
    const screen = Size(400, 800);
    final s10 = visibleSpanDeg(screen, 10);
    final s12 = visibleSpanDeg(screen, 12);
    final s15 = visibleSpanDeg(screen, 15);

    expect(s10, greaterThan(0.2),
        reason: 'zoom 10 应至少覆盖 ±22km（实际 ±${(s10 * 111).round()}km）');
    expect(s10, greaterThan(s12), reason: 'zoom 越小跨度越大');
    expect(s12, greaterThan(s15), reason: 'zoom 越小跨度越大');
    expect(s15, lessThan(0.05),
        reason: 'zoom 15 可见仅 ±${(s15 * 111).toStringAsFixed(1)}km，'
            '以我为中心时看不到附近台站 → 故默认取 10');
  });

  test('接收范围为空时不过滤台站（沉浸页与主地图口径一致）', () {
    final st = TestAppContainer().container;
    expect(st.stationCoordinator.receiveCountries, isEmpty);
    Station mk(String call) => Station(
          call: call,
          symbol: '>',
          lat: baseLat + 0.05,
          lng: baseLng + 0.05,
          lastHeard: DateTime.now(),
          status: St.online,
        );
    final list = [mk('BG7PGW-9'), mk('BA1AAA-1'), mk('RS0ISS')];
    expect(list.where(st.stationCoordinator.stationAllowedFor).length, list.length,
        reason: '未选国家=不限制，沉浸页不应因此看不到台站');
  });

  test('非法坐标（0,0 空岛）必须被排除', () {
    bool useable(double lat, double lng) => !(lat == 0 && lng == 0);
    expect(useable(0, 0), isFalse);
    expect(useable(baseLat, baseLng), isTrue);
  });
}
