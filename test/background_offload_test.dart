import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aprslocus/data/network/cloud_sync_api.dart';
import 'package:aprslocus/data/sources/backup_store.dart';
import 'package:aprslocus/domain/export/adif_codec.dart';
import 'package:aprslocus/domain/station/station_density.dart';
import 'package:aprslocus/model/adif.dart';
import 'package:aprslocus/model/backup.dart';
import 'package:aprslocus/model/cloud_sync.dart';
import 'package:aprslocus/ui/scenes/map/station_heat_worker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('backup async', () {
    test('buildBackupJsonAsync and parseBackupJsonAsync match sync', () async {
      final now = DateTime.utc(2026, 12, 23, 8, 30, 0);
      final snapshot = <String, Object?>{
        'myCall': 'BG7LZG',
        'mySsid': 9,
        'beacon': true,
        'myLat': 23.1234,
        'receiveCountries': <String>['CN', 'JP'],
      };
      final categories = <BackupCategory>{BackupCategory.settings};
      final syncJson = buildBackupJson(
        snapshot: snapshot,
        categories: categories,
        appVersion: '2.1.0',
        platform: 'windows',
        now: now,
      );
      final asyncJson = await buildBackupJsonAsync(
        snapshot: snapshot,
        categories: categories,
        appVersion: '2.1.0',
        platform: 'windows',
        now: now,
      );
      expect(asyncJson, syncJson);

      final syncParsed = parseBackupJson(syncJson);
      final asyncParsed = await parseBackupJsonAsync(asyncJson);
      expect(asyncParsed.schema, syncParsed.schema);
      expect(asyncParsed.appVersion, syncParsed.appVersion);
      expect(asyncParsed.platform, syncParsed.platform);
      expect(asyncParsed.groups, syncParsed.groups);
    });

    test('parseBackupJsonAsync propagates BackupException codes', () async {
      await expectLater(
        parseBackupJsonAsync('not-json'),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.notJson,
          ),
        ),
      );
      await expectLater(
        parseBackupJsonAsync(jsonEncode({'kind': 'other'})),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.notBackup,
          ),
        ),
      );
      await expectLater(
        parseBackupJsonAsync(
          jsonEncode({
            'kind': kBackupKind,
            'schema': kBackupSchema + 1,
            'groups': <String, Object?>{},
          }),
        ),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.schemaNewer,
          ),
        ),
      );
      await expectLater(
        parseBackupJsonAsync(
          jsonEncode({
            'kind': kBackupKind,
            'schema': kBackupSchema,
            'groups': <String, Object?>{},
          }),
        ),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.empty,
          ),
        ),
      );
    });
  });

  group('adif async', () {
    test('encodeAsync matches encode below and above threshold', () async {
      final created = DateTime.utc(2026, 12, 23, 9, 0, 0);
      const opts = AdifOptions(mode: 'PKT', band: '2m', freq: '144.640');

      final small = List<AdifRecord>.generate(
        5,
        (i) => AdifRecord(
          call: 'BG7AA$i',
          timeOn: DateTime.utc(2026, 12, 23, 8, 0, i),
        ),
      );
      expect(
        await Adif.encodeAsync(
          small,
          options: opts,
          programVersion: '2.1.0',
          created: created,
        ),
        Adif.encode(
          small,
          options: opts,
          programVersion: '2.1.0',
          created: created,
        ),
      );

      final large = List<AdifRecord>.generate(
        Adif.asyncThreshold + 50,
        (i) => AdifRecord(
          call: 'BG7B${i.toString().padLeft(3, '0')}',
          timeOn: DateTime.utc(2026, 12, 23, 7, i ~/ 60, i % 60),
        ),
      );
      expect(
        await Adif.encodeAsync(
          large,
          options: opts,
          programVersion: '2.1.0',
          created: created,
        ),
        Adif.encode(
          large,
          options: opts,
          programVersion: '2.1.0',
          created: created,
        ),
      );
    });
  });

  group('cloud sync api offload', () {
    test('pushBackup validates and sends raw body unchanged', () async {
      var hits = 0;
      String? receivedBody;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((req) async {
        hits++;
        receivedBody = await utf8.decoder.bind(req).join();
        req.response.headers.contentType = ContentType.json;
        req.response.write(
          jsonEncode({
            'backup': {'id': 'bk-1'},
          }),
        );
        await req.response.close();
      });

      final api = SyncApi(
        base: 'http://127.0.0.1:${server.port}',
        token: 'tok',
      );
      await expectLater(
        api.pushBackup('{bad', 'win'),
        throwsA(
          isA<SyncException>().having((e) => e.code, 'code', 'bad-backup'),
        ),
      );
      expect(hits, 0);

      const raw = '{\n  "kind": "aprslocus-backup",\n  "groups": {}\n}';
      final id = await api.pushBackup(raw, 'win');
      expect(id, 'bk-1');
      expect(hits, 1);
      expect(receivedBody, raw);
    });

    test('pullBackupJson returns raw valid object JSON and rejects bad data',
        () async {
      var mode = 'valid';
      const validRaw = '{\n  "kind": "aprslocus-backup",\n  "schema": 2\n}';
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((req) async {
        req.response.headers.contentType = ContentType.json;
        if (mode == 'valid') {
          req.response.write(validRaw);
        } else if (mode == 'array') {
          req.response.write('[1,2,3]');
        } else {
          req.response.write('{invalid');
        }
        await req.response.close();
      });

      final api = SyncApi(
        base: 'http://127.0.0.1:${server.port}',
        token: 'tok',
      );
      expect(await api.pullBackupJson('bk-1'), validRaw);

      mode = 'array';
      await expectLater(
        api.pullBackupJson('bk-1'),
        throwsA(
          isA<SyncException>().having((e) => e.code, 'code', 'bad-response'),
        ),
      );

      mode = 'invalid';
      await expectLater(
        api.pullBackupJson('bk-1'),
        throwsA(
          isA<SyncException>().having((e) => e.code, 'code', 'bad-response'),
        ),
      );
    });

    test('pushMessages and pullMessages handle offloaded payloads', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final pad = 'x' * 120;
      final rows = List<Map<String, dynamic>>.generate(
        320,
        (i) => {'mid': 'm$i', 'text': pad},
      );
      final pullPayload = jsonEncode({'messages': rows});
      expect(pullPayload.length, greaterThan(kSyncJsonOffloadBytes));
      server.listen((req) async {
        try {
          req.response.headers.contentType = ContentType.json;
          if (req.method == 'POST') {
            final body = jsonDecode(await utf8.decoder.bind(req).join())
                as Map<String, dynamic>;
            final items = body['items'] as List;
            req.response.write(jsonEncode({'added': items.length}));
          } else {
            req.response.write(pullPayload);
          }
        } finally {
          await req.response.close();
        }
      });

      final api = SyncApi(
        base: 'http://127.0.0.1:${server.port}',
        token: 'tok',
      );
      final items = List<Map<String, dynamic>>.generate(
        80,
        (i) => {'mid': 'm$i', 'ts': i, 'text': 'hi'},
      );
      expect(await api.pushMessages(items), 80);

      final pulled = await api.pullMessages(0);
      expect(pulled.length, 320);
      expect(pulled.last['mid'], 'm319');
    });
  });

  group('heatmap worker', () {
    test('buildDensityRgbaAsync matches StationDensity.buildRgba', () async {
      const grid = DensityGridSpec(
        cols: 32,
        rows: 24,
        originX: 0,
        originY: 0,
        cell: 8,
      );
      final pts = Float32List.fromList([
        10, 12,
        12, 14,
        250, 20,
        4, 180,
        120, 96,
      ]);
      final expected = StationDensity.buildRgba(pts, grid, 3);
      final actual = await buildDensityRgbaAsync(pts, grid, 3);
      expect(actual, expected);

      final padded = Float32List.fromList([
        10, 12,
        12, 14,
        250, 20,
        999, 999,
      ]);
      final view = Float32List.sublistView(padded, 0, 6);
      final expectedView = StationDensity.buildRgba(
        view,
        grid,
        4,
        worldWidth: 256,
      );
      final actualView = await buildDensityRgbaAsync(
        view,
        grid,
        4,
        worldWidth: 256,
      );
      expect(actualView, expectedView);
    });
  });
}
