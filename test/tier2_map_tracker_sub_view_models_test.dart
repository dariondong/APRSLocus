import 'package:aprslocus/model/custom_map_source.dart';
import 'dart:async';

import 'package:aprslocus/data/repositories/subscription_repository_impl.dart';
import 'package:aprslocus/domain/repositories/location_picker_repository.dart';
import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/domain/services/subscription_host.dart';
import 'package:aprslocus/model/offline_region.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/subscriptions.dart';
import 'package:aprslocus/model/track_log.dart';
import 'package:aprslocus/ui/scenes/map/location_picker_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/subscriptions_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/offline_map_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/track_history_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/track_overlay_view_model.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:aprslocus/utils/map_math.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeLocationPickerRepository extends ChangeNotifier
    implements LocationPickerRepository {
  @override
  String mapType = 'gaode';

  @override
  String coordDatum = 'wgs84';

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool tileCacheOn = true;

  @override
  bool offlineOnly = false;

  @override
  List<Station> stations = const [];

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;
}

class _FakeMapSettingsRepository extends ChangeNotifier
    implements MapSettingsRepository {
  @override
  CustomMapSource? customMap;

  @override
  void setCustomMap(CustomMapSource? source) {
    customMap = source;
    if (source != null) setMapType(source.mapType.name);
  }

  @override
  String mapType = 'gaode';

  @override
  void setMapType(String t) {
    mapType = t;
    notifyListeners();
  }

  @override
  bool tileCacheOn = true;

  @override
  void setTileCacheOn(bool v) {
    tileCacheOn = v;
    notifyListeners();
  }

  @override
  bool offlineOnly = false;

  @override
  void setOfflineOnly(bool v) {
    offlineOnly = v;
    notifyListeners();
  }

  @override
  bool trackLogOn = false;

  @override
  void setTrackLogOn(bool v) {
    trackLogOn = v;
    notifyListeners();
  }
}

class _FakePositionRepository implements PositionRepository {
  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  double? myAlt;

  @override
  double? mySpeed;

  @override
  double? myCourse;
}

class _FakeSubscriptionHost implements SubscriptionHost {
  @override
  String myFullCall = 'BG7LZQ-1';

  @override
  bool disposed = false;

  @override
  bool resetting = false;

  @override
  void persist() {}

  @override
  void notifyChanged() {}

  @override
  void notifyRx() {}

  @override
  Future<void> showSubscriptionNotification(
      String title, String text, String id) async {}

  @override
  String notifyMore(String count) => '+$count';

  @override
  String notifyTitle(String value) => value;
}

Station _station(String call, double lat, double lng,
        {String alias = '', int minutesAgo = 1}) =>
    Station(
      call: call,
      symbol: '>',
      alias: alias,
      lat: lat,
      lng: lng,
      lastHeard: DateTime(2026, 12, 17, 12)
          .subtract(Duration(minutes: minutesAgo)),
    );

void main() {
  group('LocationPickerViewModel & StationPickerViewModel', () {
    test('picks coordinates, my position, and station', () {
      final repo = _FakeLocationPickerRepository();
      final vm = LocationPickerViewModel(repo: repo, call: 'BG7LZQ-7');

      expect(vm.state.call, 'BG7LZQ-7');
      expect(vm.state.hasPicked, isFalse);
      expect(vm.pickMyPosition(), isFalse);

      repo.myHasFix = true;
      repo.myLat = 39.9;
      repo.myLng = 116.4;
      repo.notifyListeners();
      expect(vm.state.hasMyFix, isTrue);
      expect(vm.pickMyPosition(), isTrue);
      expect(vm.state.picked, (39.9, 116.4));
      expect(vm.state.pickedStation, isNull);

      vm.pickCoords(31.2, 121.5);
      expect(vm.state.picked, (31.2, 121.5));

      final st = _station('BA1AA-9', 40.0, 116.3);
      vm.pickStation(st);
      expect(vm.state.picked, (40.0, 116.3));
      expect(vm.state.pickedStation, 'BA1AA-9');

      vm.dispose();
      repo.mapType = 'osm';
      repo.notifyListeners();
      expect(vm.state.mapType, 'gaode');
      repo.dispose();
    });

    test('filters, sorts, and paginates stations', () {
      final repo = _FakeLocationPickerRepository()
        ..stations = [
          _station('BD1CC-1', 30.0, 120.0, minutesAgo: 10),
          _station('BA1AA-1', 39.91, 116.41, alias: 'Home', minutesAgo: 5),
          _station('BG7BB-1', 39.95, 116.45, minutesAgo: 1),
        ];
      final vm = StationPickerViewModel(repo: repo, pageSize: 2);

      expect(vm.state.totalPages, 2);
      expect(vm.state.pageItems.map((s) => s.call).toList(),
          ['BG7BB-1', 'BA1AA-1']);
      expect(vm.state.canNext, isTrue);

      vm.nextPage();
      expect(vm.state.page, 1);
      expect(vm.state.pageItems.map((s) => s.call).toList(), ['BD1CC-1']);
      expect(vm.state.canPrev, isTrue);

      vm.prevPage();
      expect(vm.state.page, 0);

      vm.setQuery('home');
      expect(vm.state.hasQuery, isTrue);
      expect(vm.state.pageItems.map((s) => s.call).toList(), ['BA1AA-1']);

      vm.clearQuery();
      expect(vm.state.hasQuery, isFalse);
      expect(vm.state.totalPages, 2);

      vm.dispose();
      repo.dispose();
    });
  });

  group('OfflineMapViewModel & OfflineRegionPickerViewModel', () {
    test('manages regions, stats, download state, and delete/clear commands',
        () async {
      final settings = _FakeMapSettingsRepository();
      final storeChanges = ChangeNotifier();
      final dlChanges = ChangeNotifier();
      final regions = <OfflineRegion>[];
      var cacheAvailable = true;
      var startAccept = true;
      String? activeId;
      var paused = false;
      var busy = false;
      var stats = (10, 2048);

      final vm = OfflineMapViewModel(
        settings: settings,
        loadRegions: () async {},
        readRegions: () => regions,
        addRegion: (r) async => regions.add(r),
        removeRegion: (id) async => regions.removeWhere((r) => r.id == id),
        deleteRegionTiles: (r, onProgress) async => onProgress(5, 10),
        clearAllRegions: () async {
          regions.clear();
          stats = (0, 0);
        },
        loadCacheStats: () async => stats,
        clearCache: () async => stats = (0, 0),
        isTileCacheAvailable: () => cacheAvailable,
        startDownload: (r) {
          if (!startAccept) return false;
          activeId = r.id;
          busy = true;
          return true;
        },
        pauseDownload: () => paused = true,
        resumeDownload: () => paused = false,
        cancelDownload: () {
          activeId = null;
          busy = false;
        },
        activeRegionId: () => activeId,
        isDownloadPaused: () => paused,
        isDownloadBusy: () => busy,
        storeChanges: storeChanges,
        downloadChanges: dlChanges,
      );

      await Future<void>.delayed(Duration.zero);
      expect(vm.state.stats, (10, 2048));
      expect(vm.state.canClearCache, isTrue);

      final region = OfflineRegion(
        id: 'r1',
        name: 'Beijing',
        mapType: 'gaode',
        bounds: const GeoBounds(south: 39.8, west: 116.3, north: 40.0, east: 116.5),
        minZoom: 8,
        maxZoom: 12,
      );

      cacheAvailable = false;
      expect(vm.startRegionDownload(region), OfflineStartResult.cacheDisabled);
      cacheAvailable = true;

      vm.setTileCacheOn(false);
      expect(vm.startRegionDownload(region), OfflineStartResult.switchOff);
      vm.setTileCacheOn(true);

      startAccept = false;
      expect(vm.startRegionDownload(region), OfflineStartResult.busy);
      startAccept = true;

      expect(await vm.addAndStartRegion(region), OfflineStartResult.started);
      expect(vm.state.regions.length, 1);
      expect(vm.state.activeRegionId, 'r1');

      vm.pauseDownload();
      expect(vm.state.downloadPaused, isTrue);
      vm.resumeDownload();
      expect(vm.state.downloadPaused, isFalse);
      vm.cancelDownload();
      expect(vm.state.activeRegionId, isNull);

      await vm.deleteWithTilesCommand.execute(region);
      expect(vm.state.deleting, isFalse);
      expect(vm.state.regions, isEmpty);

      await vm.clearCacheCommand.execute();
      expect(vm.state.stats, (0, 0));
      expect(vm.state.canClearCache, isFalse);

      vm.dispose();
      storeChanges.dispose();
      dlChanges.dispose();
      settings.dispose();
    });

    test('computes region picker readiness and builds OfflineRegion', () {
      final settings = _FakeMapSettingsRepository();
      final pos = _FakePositionRepository()
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4;
      final vm = OfflineRegionPickerViewModel(
        settings: settings,
        position: pos,
        isTileCacheAvailable: () => true,
        generateRegionId: () => 'fixed-id',
        maxOfflineTiles: 100,
      );

      expect(vm.state.canStart, isFalse);
      expect(vm.buildRegion('Test'), isNull);

      const bounds = GeoBounds(south: 39.8, west: 116.3, north: 40.0, east: 116.5);
      vm.updateViewport(bounds: bounds, tileCount: 50);
      expect(vm.state.canStart, isTrue);
      expect(vm.state.tooManyTiles, isFalse);

      vm.updateViewport(bounds: bounds, tileCount: 150);
      expect(vm.state.tooManyTiles, isTrue);
      expect(vm.state.canStart, isFalse);

      vm.updateViewport(bounds: bounds, tileCount: 50);
      vm.setSelectedMapType('osm');
      vm.setZoomRange(10, 14);

      final region = vm.buildRegion('  My Area  ');
      expect(region, isNotNull);
      expect(region!.id, 'fixed-id');
      expect(region.name, 'My Area');
      expect(region.mapType, 'osm');
      expect(region.minZoom, 10);
      expect(region.maxZoom, 14);

      vm.dispose();
      settings.dispose();
    });
  });

  group('TrackHistoryViewModel & TrackOverlayViewModel', () {
    test('loads tracks, deletes day/all, toggles recording, filters range',
        () async {
      final settings = _FakeMapSettingsRepository();
      final days = <DayTrack>[
        DayTrack('2026-12-16', [
          TrackLogPoint(lat: 39.9, lng: 116.4, time: DateTime(2026, 12, 16, 10)),
        ]),
        DayTrack('2026-12-17', [
          TrackLogPoint(lat: 39.9, lng: 116.4, time: DateTime(2026, 12, 17, 10)),
          TrackLogPoint(lat: 39.91, lng: 116.41, time: DateTime(2026, 12, 17, 11)),
        ]),
      ];
      final completer = Completer<List<DayTrack>>();
      var initialLoaded = false;
      final vm = TrackHistoryViewModel(
        settings: settings,
        loadDays: () {
          if (!initialLoaded) {
            initialLoaded = true;
            return completer.future;
          }
          return Future<List<DayTrack>>.value(List<DayTrack>.of(days));
        },
        deleteDay: (day) async => days.removeWhere((d) => d.day == day),
        clearAll: () async => days.clear(),
      );

      expect(vm.state.loading, isTrue);
      completer.complete(List<DayTrack>.of(days));
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.loading, isFalse);
      expect(vm.state.days.length, 2);
      expect(vm.state.totalPoints, 3);
      expect(vm.daysInRange('2026-12-17', '2026-12-17').length, 1);

      vm.setTrackLogOn(true);
      expect(vm.state.trackLogOn, isTrue);

      await vm.deleteDayCommand.execute('2026-12-16');
      expect(vm.state.days.length, 1);

      await vm.clearAllCommand.execute();
      expect(vm.state.isEmpty, isTrue);

      vm.dispose();
      settings.dispose();
    });

    test('toggles visible days and exports/shares overlay bytes', () async {
      final settings = _FakeMapSettingsRepository();
      final vm = TrackOverlayViewModel(
        settings: settings,
        loadDays: () async => [
          DayTrack('2026-12-16', [
            TrackLogPoint(lat: 39.9, lng: 116.4, time: DateTime(2026, 12, 16)),
          ]),
          DayTrack('2026-12-17', const []),
        ],
        saveImage: (name, bytes) async => '/tmp/$name',
        shareImage: (name, bytes) async => bytes.isNotEmpty,
      );

      await Future<void>.delayed(Duration.zero);
      expect(vm.state.loading, isFalse);
      expect(vm.state.days.length, 1);
      expect(vm.state.visibleDayCount, 1);

      vm.toggleDay('2026-12-16');
      expect(vm.state.hasHiddenDays, isTrue);
      expect(vm.state.visibleDayCount, 0);

      vm.showAllDays();
      expect(vm.state.hasHiddenDays, isFalse);
      expect(vm.state.visibleDayCount, 1);

      await vm.exportCommand.execute([1, 2, 3]);
      expect(vm.exportCommand.result, isA<Ok<String?>>());
      expect((vm.exportCommand.result as Ok<String?>).value,
          startsWith('/tmp/APRSLocus-tracks-'));

      await vm.shareCommand.execute([1, 2, 3]);
      expect((vm.shareCommand.result as Ok<bool>).value, isTrue);

      vm.dispose();
      settings.dispose();
    });
  });

  group('SubscriptionsViewModel', () {
    test('syncs rules, hits, notify flag, and mutations', () {
      final host = _FakeSubscriptionHost();
      final repo = SubscriptionRepositoryImpl(host: host);
      final vm = SubscriptionsViewModel(repo: repo);

      expect(vm.state.hasRules, isFalse);
      expect(vm.state.hasHits, isFalse);
      expect(vm.state.subsNotify, isTrue);

      vm.setSubsNotify(false);
      expect(vm.state.subsNotify, isFalse);
      vm.setSubsNotify(true);
      expect(vm.state.subsNotify, isTrue);

      expect(
        vm.addRule(
          SubKind.station,
          'BG5CCC',
          asSource: true,
          asPath: false,
          packet: SubPacket.all,
        ),
        isTrue,
      );
      expect(vm.state.rules.length, 1);
      final ruleId = vm.state.rules.first.id;

      var notifyCount = 0;
      vm.addListener(() => notifyCount++);
      vm.setRuleEnabled(ruleId, false);
      expect(vm.state.rules.first.enabled, isFalse);
      expect(notifyCount, 1);
      vm.setRuleEnabled(ruleId, true);
      expect(vm.state.rules.first.enabled, isTrue);
      expect(notifyCount, 2);

      vm.updateRule(
        ruleId,
        kind: SubKind.digi,
        value: 'BG5CCC-1',
        asSource: false,
        asPath: true,
        packet: SubPacket.beacon,
      );
      expect(vm.state.rules.first.kind, SubKind.digi);
      expect(vm.state.rules.first.value, 'BG5CCC-1');

      repo.notePacket(
        Packet(
          'BD1AAA>APRS,BG5CCC-1:!3954.00N/11624.00E>',
          'BD1AAA',
          'APRS',
          'position',
          DateTime(2026, 12, 17, 12),
        ),
      );
      expect(vm.state.hasHits, isTrue);
      expect(vm.state.ruleForHit(vm.state.hits.first)?.id, ruleId);

      vm.markRead();
      expect(repo.subUnread, 0);

      vm.clearHits();
      expect(vm.state.hasHits, isFalse);

      vm.removeRule(ruleId);
      expect(vm.state.hasRules, isFalse);

      vm.dispose();
      repo.dispose();
    });
  });
}
