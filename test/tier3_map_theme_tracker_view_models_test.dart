import 'package:aprslocus/model/custom_map_source.dart';
import 'package:aprslocus/domain/repositories/adif_export_repository.dart';
import 'package:aprslocus/domain/repositories/app_theme_repository.dart';
import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/domain/theme/theme_controller.dart';
import 'package:aprslocus/model/adif.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/aprs_telemetry.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/theme.dart';
import 'package:aprslocus/model/track_log.dart';
import 'package:aprslocus/ui/scenes/map/station_detail_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/theme_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/export_adif_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/track_day_view_model.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStationDetailRepo extends ChangeNotifier
    implements StationDetailRepository {
  @override
  List<Packet> packets = const [];

  AprsTelemetry? telemetry;

  @override
  AprsTelemetry? telemetryFor(String call) => telemetry;

  @override
  List<Station> stations = const [];

  @override
  List<AprsMsg> messages = const [];

  @override
  List<ChatGroup> chatGroups = const [];

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool connected = true;

  @override
  Station? myStation;

  @override
  double? myLat;

  @override
  double? myLng;

  bool subscribed = false;
  int focusCalls = 0;
  int removeCalls = 0;
  final List<(String, String)> sentMessages = [];
  final List<(String, double, double, String?)> sentLocations = [];

  @override
  void focusOnMap(Station s) => focusCalls++;

  @override
  bool isSubscribedStation(String call) => subscribed;

  @override
  bool toggleStationSubscription(String call) {
    subscribed = !subscribed;
    return subscribed;
  }

  @override
  void toggleFavorite(String call) {
    for (final s in stations) {
      if (s.call == call) {
        s.favorite = !s.favorite;
      }
    }
  }

  @override
  void removeContact(String call) => removeCalls++;

  @override
  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    sentLocations.add((to, lat, lng, asStation));
    return true;
  }

  @override
  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    sentMessages.add((to, text));
    return 'id-1';
  }
}

class _FakeThemeRepo extends ChangeNotifier implements AppThemeRepository {
  @override
  bool darkMode = false;

  int applyCalls = 0;
  int persistCalls = 0;
  int notifyChangedCalls = 0;

  @override
  void applySavedTheme() => applyCalls++;

  @override
  void persist() => persistCalls++;

  @override
  void notifyChanged() => notifyChangedCalls++;
}

class _FakeMapSettingsRepo extends ChangeNotifier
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

class _FakeAdifExportRepo extends ChangeNotifier
    implements AdifExportRepository {
  AdifOptions _opts = const AdifOptions();
  AdifOptions? lastSet;

  @override
  AdifOptions get adifOptions => _opts;

  @override
  void setAdifOptions(AdifOptions o) {
    _opts = o;
    lastSet = o;
  }

  @override
  List<AprsMsg> messages = [];

  @override
  List<ChatGroup> chatGroups = [];

  @override
  List<Station> stations = [];
}

Station _station(String call, double lat, double lng) => Station(
      call: call,
      symbol: '>',
      lat: lat,
      lng: lng,
      lastHeard: DateTime(2026, 12, 17, 12),
    );

void main() {
  group('StationDetailViewModel', () {
    test('syncs packets, related stations, actions, and distance', () {
      final st = _station('BG7LZQ-1', 39.9, 116.4);
      final sibling = _station('BG7LZQ-9', 39.95, 116.45);
      final other = _station('BA1AA-1', 31.2, 121.5);
      final repo = _FakeStationDetailRepo()
        ..stations = [st, sibling, other]
        ..packets = [
          Packet('BG7LZQ-1>APRS:1', 'BG7LZQ-1', 'APRS', 'pos',
              DateTime(2026, 12, 17, 12)),
          Packet('BA1AA-1>APRS:2', 'BA1AA-1', 'APRS', 'pos',
              DateTime(2026, 12, 17, 12)),
        ]
        ..myStation = _station('MYCALL', 39.8, 116.3)
        ..myLat = 39.8
        ..myLng = 116.3
        ..messages = [
          AprsMsg(
            'BG7LZQ-1',
            'BA1AA-1',
            'hi',
            DateTime(2026, 12, 17, 11),
            sent: true,
          ),
        ];

      final vm = StationDetailViewModel(repo: repo, station: st);

      expect(vm.state.recentPackets.length, 1);
      expect(vm.state.relatedStations.map((e) => e.call), ['BG7LZQ-9']);
      expect(vm.state.distanceKm, isNotNull);
      expect(vm.state.bearingDeg, isNotNull);

      vm.setTrendRangeSec(600);
      expect(vm.state.trendRangeSec, 600);

      vm.toggleFavorite();
      expect(vm.state.favorite, isTrue);

      expect(vm.toggleSubscription(), isTrue);
      expect(vm.state.subscribed, isTrue);

      vm.sendMessage('  hello  ');
      expect(repo.sentMessages, [('BG7LZQ-1', 'hello')]);

      final partners = vm.sharePartners();
      expect(partners, contains('BA1AA-1'));
      expect(partners, isNot(contains('BG7LZQ-1')));

      expect(vm.shareLocationTo('BA1AA-1'), isTrue);
      expect(repo.sentLocations.length, 1);

      expect(vm.findStationByCall('ba1aa-1')?.call, 'BA1AA-1');

      vm.focusOnMap();
      vm.removeStation();
      expect(repo.focusCalls, 1);
      expect(repo.removeCalls, 1);

      vm.dispose();
      repo.dispose();
    });
  });

  group('ThemeViewModel', () {
    setUp(() {
      ThemeController.instance.resetToDefaults();
    });

    test('selects, duplicates, mutates, exports, and imports themes', () async {
      final repo = _FakeThemeRepo();
      String? savedName;
      String? savedContent;
      final vm = ThemeViewModel(
        repo: repo,
        saveThemeFile: (name, content) async {
          savedName = name;
          savedContent = content;
          return '/tmp/$name';
        },
      );

      expect(vm.state.activeId, 'builtin:default');
      expect(vm.state.editable, isFalse);

      vm.selectTheme('builtin:midnight');
      expect(vm.state.activeId, 'builtin:midnight');
      expect(vm.state.darkMode, isTrue);
      expect(repo.applyCalls, 1);
      expect(repo.persistCalls, 1);
      expect(repo.notifyChangedCalls, 1);

      vm.duplicateTheme(vm.state.activeTheme);
      expect(vm.state.editable, isTrue);
      final customId = vm.state.activeId;

      vm.mutateActive((t) => t.radius = 20);
      expect(vm.state.activeTheme.radius, 20);

      vm.renameActive('Custom');
      expect(vm.state.activeTheme.name, 'Custom');

      vm.setWithImages(false);
      expect(vm.state.withImages, isFalse);

      await vm.exportAllCommand.execute();
      expect(savedName, isNotNull);
      expect(savedContent, isNotNull);
      expect((vm.exportAllCommand.result as Ok<String?>).value,
          '/tmp/$savedName');

      await vm.exportOneCommand.execute(vm.state.activeTheme);
      expect(vm.exportOneCommand.result, isA<Ok<String?>>());

      vm.resetAllActive();
      expect(vm.state.activeTheme.radius, kThemeDefaultRadius);

      vm.deleteTheme(customId);
      expect(vm.state.activeId, 'builtin:default');

      await vm.applyImportedCommand.execute('not json');
      final badOutcome =
          (vm.applyImportedCommand.result as Ok<ThemeImportOutcome>).value;
      expect(badOutcome.isOk, isFalse);

      vm.dispose();
      repo.dispose();
    });
  });

  group('TrackDayViewModel', () {
    test('computes cumulative metrics, charts, and playback state', () {
      final settings = _FakeMapSettingsRepo();
      final day = DayTrack('2026-12-17', [
        TrackLogPoint(
          lat: 39.9,
          lng: 116.4,
          time: DateTime(2026, 12, 17, 10, 0),
          speedKmh: 20,
          hr: 110,
        ),
        TrackLogPoint(
          lat: 39.91,
          lng: 116.41,
          time: DateTime(2026, 12, 17, 10, 1),
          speedKmh: 30,
          hr: 130,
        ),
        TrackLogPoint(
          lat: 39.92,
          lng: 116.42,
          time: DateTime(2026, 12, 17, 10, 2),
          speedKmh: 25,
          hr: 120,
        ),
      ]);
      final vm = TrackDayViewModel(settings: settings, day: day);

      expect(vm.state.canPlay, isTrue);
      expect(vm.state.hasEnoughCharts, isTrue);
      expect(vm.state.totalDistanceKm, greaterThan(0));
      expect(vm.state.currentIndex, 0);

      vm.setPlaying(true);
      vm.setSpeed(2.0);
      vm.setProgress(0.5);
      expect(vm.state.playing, isTrue);
      expect(vm.state.speed, 2.0);
      expect(vm.state.currentIndex, 1);

      vm.setFollow(true);
      expect(vm.state.follow, isTrue);

      vm.setChartOpen(false);
      expect(vm.state.chartOpen, isFalse);

      vm.toggleSeries('hr');
      expect(vm.state.visibleSeries.contains('hr'), isFalse);

      settings.setMapType('osm');
      expect(vm.state.mapType, 'osm');

      vm.dispose();
      settings.dispose();
    });
  });

  group('ExportAdifViewModel', () {
    test('discovers exportables, validates freq, and runs exportCommand',
        () async {
      final repo = _FakeAdifExportRepo()
        ..chatGroups = [
          ChatGroup(id: 'g1', name: 'Team', groupCall: 'BG7GRP', owner: 'ME'),
        ]
        ..messages = [
          AprsMsg('ME', 'BG7GRP', 'hi', DateTime(2026, 12, 17, 10),
              groupId: 'g1'),
          AprsMsg('BA1AA-1', 'ME', 'hello', DateTime(2026, 12, 17, 11)),
        ];
      String? exportedContent;
      final vm = ExportAdifViewModel(
        repo: repo,
        saveFile: (name, content) async {
          exportedContent = content;
          return '/tmp/$name';
        },
      );

      expect(vm.state.totalCount, 2);
      expect(vm.state.selectedCount, 0);
      expect(vm.state.sampleRecord, isNotNull);

      await vm.exportCommand.execute();
      expect(
        (vm.exportCommand.result as Ok<ExportAdifOutcome>).value.status,
        ExportAdifStatus.noSelection,
      );

      vm.toggleSelectAll();
      expect(vm.state.allSelected, isTrue);
      expect(vm.state.selectedCount, 2);

      vm.setFreqText('bad');
      expect(vm.state.freqInvalid, isTrue);
      expect(vm.state.canExport, isFalse);

      vm.setFreqText('144.640');
      expect(vm.state.freqInvalid, isFalse);
      vm.commitOptions();
      expect(repo.lastSet?.freq, '144.640');

      vm.setOptions(vm.state.options.copyWith(mode: 'PKT', stripSsid: true));
      await vm.exportCommand.execute();
      final outcome = (vm.exportCommand.result as Ok<ExportAdifOutcome>).value;
      expect(outcome.status, ExportAdifStatus.saved);
      expect(outcome.count, 2);
      expect(vm.state.lastPath, startsWith('/tmp/'));
      expect(exportedContent, contains('BG7GRP'));
      expect(exportedContent, contains('BA1AA'));

      vm.dispose();
      repo.dispose();
    });
  });
}
