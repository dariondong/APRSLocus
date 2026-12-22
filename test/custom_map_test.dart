import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aprslocus/data/repositories/map_settings_repository_impl.dart';
import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/custom_map_source.dart';
import 'package:aprslocus/model/ovital_map_import.dart';
import 'package:aprslocus/ui/scenes/map/tile_map.dart';
import 'package:aprslocus/ui/scenes/settings/custom_map_library_page.dart';
import 'package:aprslocus/ui/scenes/settings/custom_map_source_editor.dart';
import 'package:aprslocus/ui/scenes/settings/map_qr_camera.dart';
import 'package:aprslocus/ui/scenes/settings/map_qr_image.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:zxing_lib/qrcode.dart';
import 'package:zxing_lib/zxing.dart';

import 'support/fakes/fake_key_value_store.dart';

String _qr({
  String name = '示例图层',
  String host = 'tiles.example.org',
  String url = r'/arcgis/tile/{$z}/{$y}/{$x}',
  String extra = '',
  bool ovitalAlphabet = false,
}) {
  String field(String value) {
    final encoded = base64.encode(utf8.encode(value));
    return ovitalAlphabet
        ? encoded.replaceAll('/', '-').replaceAll('+', '_').replaceAll('=', '')
        : encoded;
  }

  return 'ovobj?t=37&id=493&mt=1&na=${field(name)}'
      '&hn=${field(host)}&ul=${field(url)}$extra';
}

Future<Uint8List> _qrPng(String text) async {
  final matrix = QRCodeWriter().encode(text, BarcodeFormat.qrCode, 384, 384);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
  final paint = Paint()..color = Colors.black;
  for (var y = 0; y < matrix.height; y++) {
    for (var x = 0; x < matrix.width; x++) {
      if (matrix.get(x, y)) {
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
      }
    }
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(matrix.width, matrix.height);
  try {
    final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

class _TileRequests extends HttpOverrides {
  final client = _TileClient();

  @override
  HttpClient createHttpClient(SecurityContext? context) => client;
}

class _TileClient extends Fake implements HttpClient {
  final requests = <Uri>[];

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = Duration.zero;

  @override
  int? maxConnectionsPerHost;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requests.add(url);
    throw const HttpException('Tile unavailable');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Ovital WEB relative tile path and port', () {
    final source = CustomMapSource(
      name: 'Local tile service',
      service: 'http://tiles.example.org:9999/',
      template: r'/getomap_200_{$z}_{$x}_{$y}_1_0.jpg',
    );
    expect(
      source.tileUri(9, 4, 6).toString(),
      'http://tiles.example.org:9999/getomap_200_6_9_4_1_0.jpg',
    );
    expect(source.tileUri(64, 4, 6), isNull);
  });

  test('ArcGIS-style share preserves a UTF-8 name and tile metadata', () {
    final source = importOvitalMap(
      _qr(name: '等高线图', extra: '&po=0&ml=23&oy=1', ovitalAlphabet: true),
    );
    expect(source.name, '等高线图');
    expect(source.maxZoom, 23);
    expect(
      source.tileUri(1, 2, 4).toString(),
      'http://tiles.example.org/arcgis/tile/4/2/1',
    );
  });

  test('a nested URL in a tile query does not replace the map server', () {
    final source = importOvitalMap(
      _qr(url: r'/tile/{$z}/{$x}/{$y}?style=https://styles.example.org/topo'),
    );
    final uri = source.tileUri(1, 2, 4);
    expect(uri?.host, 'tiles.example.org');
    expect(uri?.path, '/tile/4/1/2');
    expect(uri?.queryParameters['style'], 'https://styles.example.org/topo');
  });

  test('numeric CDN slots, HTTPS and GCJ projection', () {
    final source = importOvitalMap(
      _qr(
        host: r'tile{$serverpart}.example.org',
        url: r'/tiles/{$x/16}/{$y/16}/{$z}/{$x}/{$y}.jpg',
        extra: '&hs=1&he=4&pt=443&pn=1',
      ),
    );
    expect(source.serverParts, ['1', '2', '3', '4']);
    expect(source.mapType, MapType.customGcj);
    expect(datumOf(source.mapType), MapDatum.gcj02);
    expect(
      source.tileUri(19, 32, 6).toString(),
      'https://tile4.example.org/tiles/1/2/6/19/32.jpg',
    );
  });

  test('letter CDN slots and raw base64 plus sign', () {
    final source = importOvitalMap(
      _qr(
        name: '😀',
        host: r'{$serverpart}.example.org',
        extra: '&hs=97&he=99',
      ),
    );
    expect(source.name, '😀');
    expect(source.serverParts, ['a', 'b', 'c']);
    expect(source.tileUri(1, 1, 3)?.host, 'c.example.org');
  });

  test('online share codes can omit the map type field', () {
    final source = importOvitalMap(
      _qr(url: r'/DataServer?T=vec_c&l={$z}&x={$x}&y={$y}')
          .replaceFirst('&mt=1', ''),
    );
    expect(source.mapType, MapType.customGeographic);
  });

  test('Tencent satellite share inverts both row references', () {
    final source = importOvitalMap(
      _qr(
        host: r'p{$serverpart}.map.gtimg.com',
        url: r'/sateTiles/{$z}/{$x/16}/{$y/16}/{$x}_{$y}.jpg',
        extra: '&po=0&pn=1&he=3&oy=1',
      ),
    );
    expect(source.tileUri(19, 20, 6)?.path, '/sateTiles/6/1/2/19_43.jpg');
  });

  test('512 pixel Ovital arithmetic applies once and respects max zoom', () {
    final source = importOvitalMap(
      _qr(url: r'/tile/{$z-1}/{$y/2}/{$x/2}', extra: '&po=1&ms=512&ml=16'),
    );
    expect(source.tileLevel(8), 7);
    expect(source.tileLevel(18), 16);
    expect(source.tileUri(12, 34, 7)?.path, '/tile/7/34/12');
    expect(source.tileUri(12, 34, 17), isNull);
  });

  test('geographic WMTS uses a 2:1 world and matching tile rows', () {
    final source = importOvitalMap(
      _qr(
        url: r'/vec_c/wmts?TILEMATRIXSET=c&z={$z}&x={$x}&y={$y}',
        extra: '&po=2',
      ),
    );
    expect(source.mapType, MapType.customGeographic);
    final projection = projectionFor(source.mapType);
    expect(projection.latLngToPx(0, 0, 3), const Offset(1024, 512));
    expect(projection.pxToLatLng(const Offset(1024, 512), 3), (0.0, 0.0));
    expect(source.tileUri(7, 3, 3)?.queryParameters['y'], '3');
    expect(source.tileUri(7, 4, 3), isNull);
    expect(source.tileUri(0, 0, 0), isNull);
  });

  test('an inverted row template supports TMS tile numbering', () {
    final source = CustomMapSource(
      name: 'TMS',
      template: 'https://tiles.example.org/{z}/{x}/{-y}',
    );
    expect(source.tileUri(2, 3, 4)?.path, '/4/2/12');
  });

  test('rejects unrelated, malformed and unsupported map descriptions', () {
    for (final payload in [
      'https://example.org',
      'ovobj?t=36',
      'ovobj?t=37&mt=2',
      'ovobj?t=37&mt=1&na=%QF',
      _qr(extra: '&po=99'),
      _qr(extra: '&ml=19&ml=18'),
      _qr(url: r'file:///tiles/{$z}/{$x}/{$y}'),
      _qr(host: 'user:secret@tiles.example.org'),
      _qr(url: r'/{$z}/{$x}/{$y}/{$unsupported}'),
    ]) {
      expect(() => importOvitalMap(payload), throwsA(isA<CustomMapError>()));
    }
  });

  test(
    'repository persists custom selection and resets invalid data',
    () async {
      final first = MapSettingsRepositoryImpl();
      final saved = FakeKeyValueStore();
      final source = importOvitalMap(_qr());
      first.saveCustomMaps([source]);
      await first.save(saved);
      first.dispose();

      final restored = MapSettingsRepositoryImpl();
      addTearDown(restored.dispose);
      await restored.load(saved);
      expect(restored.mapType, MapType.customMercator.name);
      expect(restored.customMap?.cacheSource, source.cacheSource);
      expect(restored.customMap?.template, source.template);

      restored.setMapType(MapType.gaode.name);
      expect(restored.customMap?.name, source.name);
      restored.setMapType(MapType.customGcj.name);
      expect(restored.mapType, MapType.gaode.name);
      restored.setMapType(source.mapType.name);
      restored.removeCustomMap(source.cacheId);
      expect(restored.mapType, MapType.gaode.name);
      await restored.save(saved);
      expect(saved.containsKey('customMapJson'), isFalse);

      await saved.setString('customMapJson', '{"name":42}');
      await saved.setString('mapType', MapType.customMercator.name);
      await restored.load(saved);
      expect(restored.customMap, isNull);
      expect(restored.mapType, MapType.gaode.name);
    },
  );

  test('migrates the previous source and saves and switches a batch', () async {
    final old = importOvitalMap(_qr(name: 'Original'));
    final saved = FakeKeyValueStore({
      'mapType': old.mapType.name,
      'customMapJson': jsonEncode(old.toJson()),
    });
    final repo = MapSettingsRepositoryImpl();
    addTearDown(repo.dispose);
    await repo.load(saved);
    expect(repo.customMap?.cacheId, old.cacheId);
    expect(repo.customMaps.map((source) => source.name), ['Original']);

    final other = importOvitalMap(
      _qr(name: 'Second', host: 'tiles2.example.org'),
    );
    final third = importOvitalMap(_qr(name: 'Third'));
    repo.saveCustomMaps([other, third, importOvitalMap(_qr(name: 'Original'))]);
    expect(repo.customMaps.map((source) => source.name), [
      'Original',
      'Second',
      'Third',
    ]);
    expect(repo.customMap?.cacheId, old.cacheId);
    repo.selectCustomMap(other.cacheId);
    expect(repo.mapType, old.mapType.name);
    expect(repo.customMap?.cacheId, other.cacheId);

    final edited = importOvitalMap(_qr(name: 'Edited', extra: '&pn=1'));
    repo.saveCustomMaps([edited], replaceId: other.cacheId);
    expect(repo.mapType, MapType.customGcj.name);
    expect(repo.customMap?.cacheId, edited.cacheId);
    repo.removeCustomMap(third.cacheId);
    await repo.save(saved);

    final restored = MapSettingsRepositoryImpl();
    addTearDown(restored.dispose);
    await restored.load(saved);
    expect(restored.customMaps.map((source) => source.name), [
      'Original',
      'Edited',
    ]);
    expect(restored.customMap?.cacheId, edited.cacheId);
    restored.removeCustomMap(edited.cacheId);
    expect(restored.mapType, MapType.gaode.name);
    expect(restored.customMaps.single.cacheId, old.cacheId);
  });

  test(
    'camera luminance frames use the same QR decoder with padded rows',
    () async {
      final payload = _qr();
      final matrix = QRCodeWriter().encode(
        payload,
        BarcodeFormat.qrCode,
        384,
        384,
      );
      final stride = matrix.width + 16;
      final gray = Uint8List(stride * matrix.height);
      for (var y = 0; y < matrix.height; y++) {
        for (var x = 0; x < matrix.width; x++) {
          gray[y * stride + x] = matrix.get(x, y) ? 0 : 255;
        }
      }
      expect(
        await readMapQrFrame(
          gray,
          matrix.width,
          matrix.height,
          rowStride: stride,
          pixelStride: 1,
        ),
        payload,
      );
    },
  );

  testWidgets('the library switches between sources with the same projection', (
    tester,
  ) async {
    final first = importOvitalMap(_qr(name: 'First map'));
    final second = importOvitalMap(_qr(name: 'Second map'));
    final repo = MapSettingsRepositoryImpl()..saveCustomMaps([first, second]);
    addTearDown(repo.dispose);
    await tester.pumpWidget(
      ListenableProvider<MapSettingsRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const CustomMapLibraryPage(),
        ),
      ),
    );
    expect(find.text('First map'), findsOneWidget);
    expect(find.text('Second map'), findsOneWidget);
    await tester.tap(find.text('Second map'));
    await tester.pumpAndSettle();
    expect(repo.customMap?.cacheId, second.cacheId);
    expect(repo.mapType, first.mapType.name);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('decodes a PNG into the same QR import flow', () async {
    final qr = _qr(extra: '&po=0&ml=23&oy=1');
    final text = await readMapQrImage(await _qrPng(qr));
    expect(text, qr);
    expect(importOvitalMap(text).name, '示例图层');
  });

  testWidgets(
    'batch import previews valid maps, skips invalid images and keeps the selection',
    (tester) async {
      final dir = Directory.systemTemp.createTempSync('aprslocus-map-batch-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final paths = (await tester.runAsync(() async {
        final first = File('${dir.path}/first.png');
        final second = File('${dir.path}/second.png');
        final invalid = File('${dir.path}/invalid.png');
        await first.writeAsBytes(await _qrPng(_qr(name: 'Imported first')));
        await second.writeAsBytes(await _qrPng(_qr(name: 'Imported second')));
        await invalid.writeAsString('This file contains no QR image.');
        return [first.path, invalid.path, second.path];
      }))!;
      const picker = MethodChannel('plugins.flutter.io/file_selector');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(picker, (call) async {
        expect(call.method, 'openFile');
        expect(call.arguments['multiple'], true);
        return paths;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
      final original = importOvitalMap(_qr(name: 'Existing source'));
      final repo = MapSettingsRepositoryImpl()..saveCustomMaps([original]);
      addTearDown(repo.dispose);
      await tester.pumpWidget(
        ListenableProvider<MapSettingsRepository>.value(
          value: repo,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const CustomMapLibraryPage(),
          ),
        ),
      );
      final strings = AppLocalizations.of(
        tester.element(find.byType(CustomMapLibraryPage)),
      );
      await tester.tap(find.text(strings.customMapImportImages));
      final confirmation = find.byType(AlertDialog);
      for (var i = 0; i < 60 && confirmation.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(confirmation, findsOneWidget);
      expect(find.text('Imported first'), findsOneWidget);
      expect(find.text('Imported second'), findsOneWidget);
      expect(find.text(strings.customMapSkippedImages(1)), findsOneWidget);
      expect(repo.customMaps, [original]);
      await tester.tap(find.text(strings.save));
      await tester.pumpAndSettle();
      expect(repo.customMaps.map((source) => source.name), [
        'Existing source',
        'Imported first',
        'Imported second',
      ]);
      expect(repo.customMap?.cacheId, original.cacheId);
    },
  );

  testWidgets('closing the macOS scanner during startup releases the camera', (
    tester,
  ) async {
    const channel = MethodChannel('camera_macos');
    final messenger = tester.binding.defaultBinaryMessenger;
    final opening = Completer<Map<String, Object?>>();
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'initialize') return opening.future;
      if (call.method == 'destroy') return true;
      throw UnimplementedError(call.method);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const MapQrCamera(),
        ),
      );
      await tester.pump();
      expect(calls, ['initialize']);
      await tester.pumpWidget(const SizedBox.shrink());
      opening.complete({
        'textureId': 42,
        'size': {'width': 640.0, 'height': 480.0},
      });
      await tester.pumpAndSettle();
      expect(calls, ['initialize', 'destroy']);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('paste fills the editor, and saving activates the source', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 940);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': _qr()};
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final repo = MapSettingsRepositoryImpl();
    addTearDown(repo.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => CustomMapSourceEditor(
                  source: null,
                  onSave: (source) {
                    if (source != null) repo.saveCustomMaps([source]);
                  },
                ),
              ),
              child: const Text('Configure map'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Configure map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paste QR code text'));
    await tester.pumpAndSettle();
    expect(find.text('示例图层'), findsOneWidget);
    expect(repo.customMap, isNull);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.customMap?.name, '示例图层');
    expect(repo.mapType, MapType.customMercator.name);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'raster map requests the selected custom tile using its native level',
    (tester) async {
      final http = _TileRequests();
      final repo = MapSettingsRepositoryImpl();
      addTearDown(repo.dispose);
      final source = CustomMapSource(
        name: 'Test map',
        service: 'http://tiles.example.org:9999',
        template: r'/tile/{$z-1}/{$x/2}/{$y/2}.png',
        tileSize: 512,
      );
      repo.saveCustomMaps([source]);
      await HttpOverrides.runWithHttpOverrides(
        () => tester.pumpWidget(
          ListenableProvider<MapSettingsRepository>.value(
            value: repo,
            child: MaterialApp(
              home: Center(
                child: SizedBox(
                  width: 128,
                  height: 128,
                  child: TileMapView(
                    centerLat: 0,
                    centerLng: 0,
                    zoom: 4,
                    pan: Offset.zero,
                    onPan: (_) {},
                    onViewChanged: (_, _) {},
                    onZoomRequest: (_, _) {},
                    onTap: (_) {},
                    mapType: source.mapType,
                  ),
                ),
              ),
            ),
          ),
        ),
        http,
      );
      expect(http.client.requests.map((uri) => uri.path).toSet(), {
        '/tile/3/3/3.png',
        '/tile/3/3/4.png',
        '/tile/3/4/3.png',
        '/tile/3/4/4.png',
      });
      final second = importOvitalMap(
        _qr(name: 'Second host', host: 'other.example.org'),
      );
      repo.saveCustomMaps([second]);
      http.client.requests.clear();
      repo.selectCustomMap(second.cacheId);
      await tester.pump();
      expect(repo.mapType, source.mapType.name);
      expect(http.client.requests.map((uri) => uri.host).toSet(), {
        'other.example.org',
      });
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
