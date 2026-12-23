import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/map_viewport.dart';
import 'package:aprslocus/ui/scenes/map/station_marker_index.dart';
import 'package:aprslocus/ui/scenes/map/vector_map.dart';
import 'package:aprslocus/utils/coord.dart';
import 'package:aprslocus/utils/map_math.dart';

Station _station(
  String call,
  double lat,
  double lng, {
  required DateTime lastHeard,
  bool favorite = false,
}) {
  return Station(
    call: call,
    symbol: '>',
    lat: lat,
    lng: lng,
    lastHeard: lastHeard,
    favorite: favorite,
  );
}

void main() {
  test('projectWorld0 scaled by 2^z matches WebMercator, Baidu and custom projections', () {
    const coords = [
      (39.9042, 116.4074),
      (31.2304, 121.4737),
      (0.0, 0.0),
      (-33.8688, 151.2093),
    ];
    const zooms = [3.0, 9.0, 11.5, 16.0];
    for (final mapType in [
      MapType.osm,
      MapType.gaode,
      MapType.baidu,
      MapType.customMercator,
      MapType.customGcj,
      MapType.customGeographic,
    ]) {
      final proj = projectionFor(mapType);
      final isGcj = isGcjMapType(mapType);
      for (final (lat, lng) in coords) {
        final w0 = MapTransform.projectWorld0(lat, lng, mapType);
        final g = isGcj ? Gcj.wgsToGcj(lat, lng) : (lat, lng);
        for (final z in zooms) {
          final expected = proj.latLngToPx(g.$1, g.$2, z);
          final actual = w0 * math.pow(2, z).toDouble();
          expect(actual.dx, closeTo(expected.dx, 1e-6));
          expect(actual.dy, closeTo(expected.dy, 1e-6));
        }
      }
    }
  });

  test('queryViewport culls before capping at limit', () {
    final now = DateTime(2026, 12, 22, 12);
    final stations = <Station>[
      for (var i = 0; i < 20; i++)
        _station(
          'OFF$i',
          10.0 + i * 0.1,
          20.0 + i * 0.1,
          lastHeard: now.subtract(Duration(seconds: i)),
        ),
      for (var i = 0; i < 5; i++)
        _station(
          'IN$i',
          MapTransform.baseLat + i * 0.005,
          MapTransform.baseLng + i * 0.005,
          lastHeard: now.subtract(Duration(hours: 2 + i)),
        ),
    ];
    final index = StationMarkerIndex()..sync(stations, MapType.osm);
    final transform = MapTransform(
      viewport: MapViewport(zoom: 11, pan: Offset.zero),
      mapType: MapType.osm,
      size: const Size(1200, 700),
    );
    final placed = index.queryViewport(transform, limit: 10);
    expect(placed.map((p) => p.station.call).toSet(), {
      'IN0',
      'IN1',
      'IN2',
      'IN3',
      'IN4',
    });
  });

  test('queryViewport keeps selected last and prioritizes favorites', () {
    final now = DateTime(2026, 12, 22, 12);
    final stations = <Station>[
      for (var i = 0; i < 5; i++)
        _station(
          'NEW$i',
          MapTransform.baseLat + i * 0.001,
          MapTransform.baseLng,
          lastHeard: now.subtract(Duration(seconds: i)),
        ),
      _station(
        'FAV',
        MapTransform.baseLat,
        MapTransform.baseLng + 0.002,
        lastHeard: now.subtract(const Duration(hours: 5)),
        favorite: true,
      ),
      _station(
        'SEL',
        MapTransform.baseLat,
        MapTransform.baseLng - 0.002,
        lastHeard: now.subtract(const Duration(hours: 10)),
      ),
    ];
    final index = StationMarkerIndex()..sync(stations, MapType.osm);
    final transform = MapTransform(
      viewport: MapViewport(zoom: 11, pan: Offset.zero),
      mapType: MapType.osm,
      size: const Size(1200, 700),
    );
    final placed = index.queryViewport(
      transform,
      selectedCall: 'SEL',
      limit: 3,
    );
    expect(placed.length, 3);
    expect(placed.map((p) => p.station.call).toSet(), {'FAV', 'NEW0', 'SEL'});
    expect(placed.last.station.call, 'SEL');
  });

  test('queryViewport produces wrapped copies across the antimeridian seam', () {
    final now = DateTime(2026, 12, 22, 12);
    final pan = MapTransform.panFor(0.0, 180.0, 2.0, MapType.osm);
    final stations = [
      _station('EAST', 0.0, 179.0, lastHeard: now),
      _station('WEST', 0.0, -179.0, lastHeard: now),
    ];
    final index = StationMarkerIndex()..sync(stations, MapType.osm);
    final transform = MapTransform(
      viewport: MapViewport(zoom: 2.0, pan: pan),
      mapType: MapType.osm,
      size: const Size(800, 600),
    );
    final placed = index.queryViewport(transform);
    final eastCopies = placed.where((p) => p.station.call == 'EAST').toList();
    final westCopies = placed.where((p) => p.station.call == 'WEST').toList();
    expect(eastCopies.length, greaterThanOrEqualTo(1));
    expect(westCopies.length, greaterThanOrEqualTo(1));
    expect(westCopies.any((p) => p.copy == 1), isTrue);
    for (final p in placed) {
      expect(p.position.dx, inInclusiveRange(-60, 860));
    }
  });

  test('in-place lastHeard update refreshes limit ordering', () {
    final now = DateTime(2026, 12, 22, 12);
    final stations = [
      _station(
        'S1',
        MapTransform.baseLat,
        MapTransform.baseLng,
        lastHeard: now.subtract(const Duration(minutes: 1)),
      ),
      _station(
        'S2',
        MapTransform.baseLat + 0.001,
        MapTransform.baseLng,
        lastHeard: now.subtract(const Duration(minutes: 2)),
      ),
      _station(
        'OLD',
        MapTransform.baseLat + 0.002,
        MapTransform.baseLng,
        lastHeard: now.subtract(const Duration(hours: 3)),
      ),
    ];
    final index = StationMarkerIndex()..sync(stations, MapType.osm);
    final transform = MapTransform(
      viewport: MapViewport(zoom: 11, pan: Offset.zero),
      mapType: MapType.osm,
      size: const Size(1200, 700),
    );
    expect(
      index.queryViewport(transform, limit: 2).map((p) => p.station.call).toSet(),
      {'S1', 'S2'},
    );

    stations[2].lastHeard = now.add(const Duration(seconds: 10));
    expect(index.needsSync(stations, MapType.osm), isTrue);
    index.sync(stations, MapType.osm);
    expect(index.needsSync(stations, MapType.osm), isFalse);
    expect(
      index.queryViewport(transform, limit: 2).map((p) => p.station.call).toSet(),
      {'OLD', 'S1'},
    );
  });

  test('shouldShowVectorHeatmap tracks vector camera zoom', () {
    expect(
      shouldShowVectorHeatmap(
        heatEnabled: true,
        cameraZoom: 9.0,
        heatZoom: 9.0,
        stationCount: 10,
      ),
      isTrue,
    );
    expect(
      shouldShowVectorHeatmap(
        heatEnabled: true,
        cameraZoom: 10.0,
        heatZoom: 9.0,
        stationCount: 100,
      ),
      isFalse,
    );
    expect(
      shouldShowVectorHeatmap(
        heatEnabled: false,
        cameraZoom: 8.0,
        heatZoom: 9.0,
        stationCount: 100,
      ),
      isFalse,
    );
  });
}
