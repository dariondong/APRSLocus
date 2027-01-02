import 'dart:async';
import 'dart:ui' show Offset, Size;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/model/aprs_symbol_meta.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/theme/symbol_images.dart';
import 'package:aprslocus/ui/scenes/map/map_viewport.dart';
import 'package:aprslocus/ui/scenes/map/station_marker_index.dart';
import 'package:aprslocus/ui/scenes/map/station_marker_layer.dart';
import 'package:aprslocus/utils/map_math.dart';

Station _station(String call, double lat, double lng) => Station(
  call: call,
  symbol: '>',
  lat: lat,
  lng: lng,
  lastHeard: DateTime.now(),
);

void main() {
  test('hitTestPlacedStations hits within radius and misses outside', () {
    final a = _station('A', 39.9, 116.4);
    final placed = [PlacedStation(a, const Offset(100, 100), 0)];
    expect(hitTestPlacedStations(placed, const Offset(100, 100)), a);
    expect(hitTestPlacedStations(placed, const Offset(127, 100)), a);
    expect(hitTestPlacedStations(placed, const Offset(129, 100)), isNull);
  });

  test('hitTestPlacedStations returns topmost overlapping station', () {
    final bottom = _station('BOTTOM', 39.9, 116.4);
    final top = _station('TOP', 39.9, 116.4);
    final placed = [
      PlacedStation(bottom, const Offset(100, 100), 0),
      PlacedStation(top, const Offset(105, 100), 0),
    ];
    expect(hitTestPlacedStations(placed, const Offset(102, 100)), top);
  });

  test('hitTestPlacedStations hits wrapped world copy', () {
    final s = _station('WRAP', 0.0, -179.0);
    final placed = [PlacedStation(s, const Offset(405, 300), 1)];
    expect(hitTestPlacedStations(placed, const Offset(405, 300)), s);
  });

  testWidgets(
    'StationMarkerLayer handles tap, double tap, long press, and passes empty taps through',
    (tester) async {
      final viewport = MapViewportController(
        MapViewport(zoom: 11, pan: Offset.zero),
      );
      final pulse = AlwaysStoppedAnimation<double>(0);
      final station = _station('BG1ABC', MapTransform.baseLat, MapTransform.baseLng);
      Station? tapped;
      Station? doubleTapped;
      Station? longPressed;
      var backgroundTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                height: 400,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => backgroundTaps++,
                      child: const SizedBox.expand(),
                    ),
                    StationMarkerLayer(
                      viewport: viewport,
                      mapType: MapType.osm,
                      stations: [station],
                      selectedCall: null,
                      showLabelsAlways: false,
                      isSatellite: false,
                      pulse: pulse,
                      onTap: (s) => tapped = s,
                      onDoubleTap: (s) => doubleTapped = s,
                      onLongPress: (s) => longPressed = s,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final box = tester.getRect(find.byType(StationMarkerLayer));
      final stationPos = box.center;
      final emptyPos = box.topLeft + const Offset(20, 20);

      await tester.tapAt(emptyPos);
      await tester.pump(const Duration(milliseconds: 400));
      expect(backgroundTaps, 1);
      expect(tapped, isNull);

      await tester.tapAt(stationPos);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tapped?.call, 'BG1ABC');
      expect(backgroundTaps, 1);

      await tester.tapAt(stationPos);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(stationPos);
      await tester.pump(const Duration(milliseconds: 400));
      expect(doubleTapped?.call, 'BG1ABC');

      await tester.longPressAt(stationPos);
      await tester.pump(const Duration(milliseconds: 400));
      expect(longPressed?.call, 'BG1ABC');

      viewport.dispose();
    },
  );

  testWidgets(
    'tapping two stations 34px apart within 60ms does not trigger double tap',
    (tester) async {
      final viewport = MapViewportController(
        MapViewport(zoom: 11, pan: Offset.zero),
      );
      final pulse = AlwaysStoppedAnimation<double>(0);
      final transform = MapTransform(
        viewport: viewport.value,
        mapType: MapType.osm,
        size: const Size(400, 400),
      );
      final (latB, lngB) = transform.screenToLatLng(
        const Offset(234, 200),
        preferGcjDatum: false,
      );
      final a = _station('STA', MapTransform.baseLat, MapTransform.baseLng);
      final b = _station('STB', latB, lngB);
      final taps = <String>[];
      final doubleTaps = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                height: 400,
                child: StationMarkerLayer(
                  viewport: viewport,
                  mapType: MapType.osm,
                  stations: [a, b],
                  selectedCall: null,
                  showLabelsAlways: false,
                  isSatellite: false,
                  pulse: pulse,
                  onTap: (s) => taps.add(s.call),
                  onDoubleTap: (s) => doubleTaps.add(s.call),
                  onLongPress: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final box = tester.getRect(find.byType(StationMarkerLayer));
      final posA = box.center;
      final posB = box.center + const Offset(34, 0);

      await tester.tapAt(posA);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(posB);
      await tester.pump(const Duration(milliseconds: 400));

      expect(taps, ['STA', 'STB']);
      expect(doubleTaps, isEmpty);

      viewport.dispose();
    },
  );

  testWidgets(
    'frozen layer ignores station updates, follows pan, and refreshes on unfreeze',
    (tester) async {
      final viewport = MapViewportController(
        MapViewport(zoom: 11, pan: Offset.zero),
      );
      final pulse = AlwaysStoppedAnimation<double>(0);
      final oldStation = _station(
        'OLD',
        MapTransform.baseLat,
        MapTransform.baseLng,
      );
      final newStation = _station(
        'NEW',
        MapTransform.baseLat,
        MapTransform.baseLng,
      );
      final taps = <String>[];

      Widget buildLayer({
        required List<Station> stations,
        required bool frozen,
      }) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: StationMarkerLayer(
                viewport: viewport,
                mapType: MapType.osm,
                stations: stations,
                selectedCall: null,
                showLabelsAlways: false,
                isSatellite: false,
                frozen: frozen,
                pulse: pulse,
                onTap: (s) => taps.add(s.call),
                onDoubleTap: (_) {},
                onLongPress: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildLayer(stations: [oldStation], frozen: true));
      await tester.pump();

      await tester.pumpWidget(buildLayer(stations: [newStation], frozen: true));
      await tester.pump();

      final box = tester.getRect(find.byType(StationMarkerLayer));
      await tester.tapAt(box.center);
      await tester.pump(const Duration(milliseconds: 400));
      expect(taps, ['OLD']);

      viewport.panBy(const Offset(60, 0));
      await tester.pump();
      await tester.tapAt(box.center + const Offset(60, 0));
      await tester.pump(const Duration(milliseconds: 400));
      expect(taps, ['OLD', 'OLD']);

      await tester.pumpWidget(buildLayer(stations: [newStation], frozen: false));
      await tester.pump();
      await tester.tapAt(box.center + const Offset(60, 0));
      await tester.pump(const Duration(milliseconds: 400));
      expect(taps, ['OLD', 'OLD', 'NEW']);

      viewport.dispose();
    },
  );

  test('AprsSymbolImages decodes aprs_syms.webp atlas', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final ready = Completer<void>();
    final initial = AprsSymbolImages.atlas(
      onReady: () {
        if (!ready.isCompleted) ready.complete();
      },
    );
    if (initial == null) {
      await ready.future.timeout(const Duration(seconds: 5));
    }
    final atlas = AprsSymbolImages.peekAtlas();
    expect(atlas, isNotNull);
    expect(atlas!.width, AprsSym.atlasWidth);
    expect(atlas.height, AprsSym.atlasHeight);
  });
}
