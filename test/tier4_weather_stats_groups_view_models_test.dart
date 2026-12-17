import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/domain/repositories/track_group_repository.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/hf_state.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/weather.dart';
import 'package:aprslocus/ui/scenes/tracker/track_groups_view_model.dart';
import 'package:aprslocus/ui/widgets/stats_panel_view_model.dart';
import 'package:aprslocus/ui/widgets/weather_view_model.dart';

class _FakePositionRepository implements PositionRepository {
  @override
  bool myHasFix;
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

  _FakePositionRepository({
    this.myHasFix = false,
  });
}

class _FakeStationStatsRepository extends ChangeNotifier
    implements StationStatsRepository {
  @override
  int stationsVersion = 0;
  @override
  int packetsRx = 0;
  @override
  int packetsTx = 0;
  @override
  int rxPerMin = 0;
  @override
  bool receiveOthers = true;
  @override
  List<String> receiveCountries = const [];
  @override
  List<Station> stations = const [];
  @override
  List<Packet> packets = const [];
  @override
  bool myHasFix = false;
  @override
  double? myLat;
  @override
  double? myLng;
  @override
  bool connected = false;
  @override
  int maxStations = 500;

  bool Function(Station s)? allowFilter;

  @override
  bool stationAllowedFor(Station s) => allowFilter?.call(s) ?? true;

  void notify() => notifyListeners();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTrackGroupRepository extends ChangeNotifier
    implements TrackGroupRepository {
  @override
  List<ChatGroup> chatGroups = const [];
  @override
  List<Station> stations = const [];
  @override
  String myFullCall = 'BG6XYZ-9';
  @override
  String myCall = 'BG6XYZ';

  bool Function(Station s)? allowFilter;

  @override
  bool stationAllowedFor(Station s) => allowFilter?.call(s) ?? true;

  void notify() => notifyListeners();
}

WeatherNow _sampleWeatherNow() => const WeatherNow(
      temp: '24',
      text: 'Clear',
      icon: '100',
      feelsLike: '25',
      humidity: '50',
      windDir: 'NE',
      windScale: '2',
      windSpeed: '8',
      pressure: '1015',
      vis: '20',
      precip: '0',
      cloud: '10',
      dew: '12',
      obsTime: '2026-01-01T12:00:00Z',
      city: 'Beijing',
    );

WeatherDaily _sampleDaily(String fxDate) => WeatherDaily(
      fxDate: fxDate,
      tempMax: '28',
      tempMin: '15',
      iconDay: '100',
      textDay: 'Clear',
      precip: '0',
      humidity: '50',
      uvIndex: '4',
      windDirDay: 'NE',
      windScaleDay: '2',
      windSpeedDay: '10',
      sunrise: '06:30',
      sunset: '18:00',
    );

HfNow _sampleHfNow() => const HfNow(
      sfi: '150',
      aIndex: '8',
      kIndex: '2',
      xray: 'C1.2',
      sunspots: '95',
      solarWind: '410',
      geomag: 'QUIET',
      noise: 'S1',
      muf: '21.5',
      bands: [],
      updated: '2026-01-01',
    );

void main() {
  group('WeatherViewModel', () {
    test('does not trigger weather load without fix and syncs updates', () async {
      final pos = _FakePositionRepository(myHasFix: false);
      final weatherVer = ValueNotifier<int>(0);
      final hfVer = ValueNotifier<int>(0);
      var snapshot = const WeatherSnapshot();
      HfNow? hf;
      final weatherCalls = <(double, double)>[];
      var daily15Calls = 0;
      var hfCalls = 0;

      final vm = WeatherViewModel(
        position: pos,
        readWeather: () => snapshot,
        loadWeather: (lat, lng) async {
          weatherCalls.add((lat, lng));
        },
        loadDaily15: () async {
          daily15Calls++;
          snapshot = WeatherSnapshot(
            hasData: true,
            now: _sampleWeatherNow(),
            daily15: [_sampleDaily('2026-01-01')],
          );
          weatherVer.value++;
        },
        readHfNow: () => hf,
        loadHf: () async {
          hfCalls++;
          hf = _sampleHfNow();
          hfVer.value++;
        },
        weatherChanges: weatherVer,
        hfChanges: hfVer,
      );

      expect(vm.state.hasPosition, isFalse);
      expect(weatherCalls, isEmpty);

      pos.myHasFix = true;
      pos.myLat = 39.9;
      pos.myLng = 116.4;
      vm.refreshPanel();
      await pumpEventQueue();

      expect(weatherCalls, [(39.9, 116.4)]);
      expect(hfCalls, 1);
      expect(vm.state.hasPosition, isTrue);
      expect(vm.state.hfNow?.sfi, '150');

      vm.loadDaily15();
      await pumpEventQueue();
      expect(daily15Calls, 1);
      expect(vm.state.daily15, hasLength(1));

      expect(vm.state.tipsExpanded, isFalse);
      vm.toggleTipsExpanded();
      expect(vm.state.tipsExpanded, isTrue);

      vm.dispose();
      weatherVer.dispose();
      hfVer.dispose();
    });

    test('simulating marks position available without network load and guards dispose',
        () async {
      final pos = _FakePositionRepository(myHasFix: false);
      final weatherVer = ValueNotifier<int>(0);
      final hfVer = ValueNotifier<int>(0);
      final completer = Completer<void>();
      var weatherCalls = 0;
      const snap = WeatherSnapshot(simulating: true, hasData: true);

      final vm = WeatherViewModel(
        position: pos,
        readWeather: () => snap,
        loadWeather: (_, _) async {
          weatherCalls++;
        },
        loadDaily15: () => completer.future,
        readHfNow: () => null,
        loadHf: () async {},
        weatherChanges: weatherVer,
        hfChanges: hfVer,
      );

      expect(vm.state.hasPosition, isTrue);
      expect(vm.state.simulating, isTrue);
      expect(weatherCalls, 0);

      vm.loadDaily15();
      vm.dispose();
      completer.complete();
      await pumpEventQueue();

      weatherVer.value++;
      hfVer.value++;
      weatherVer.dispose();
      hfVer.dispose();
    });
  });

  group('StationStatsViewModel', () {
    test('computes station metrics, distributions, filters, and unsubscribes on dispose',
        () {
      final repo = _FakeStationStatsRepository()
        ..connected = true
        ..maxStations = 800
        ..packetsRx = 42
        ..packetsTx = 7
        ..rxPerMin = 5
        ..myHasFix = true
        ..myLat = 39.9
        ..myLng = 116.4
        ..allowFilter = ((s) => s.call != 'BLOCKED');

      final now = DateTime.now();
      repo.stations = [
        Station(
          call: 'BG1AAA-9',
          symbol: '>',
          lat: 39.95,
          lng: 116.45,
          lastHeard: now.subtract(const Duration(seconds: 30)),
          status: St.moving,
          aprslocus: const {'app': 'APRSLocus'},
          toCall: 'APALOC',
        ),
        Station(
          call: 'BG2BBB',
          symbol: '-',
          lat: 31.23,
          lng: 121.47,
          lastHeard: now.subtract(const Duration(seconds: 5)),
          status: St.online,
        ),
        Station(
          call: 'BG3CCC',
          symbol: '_',
          lat: 23.13,
          lng: 113.26,
          lastHeard: now.subtract(const Duration(hours: 2)),
          status: St.offline,
        ),
        Station(
          call: 'BLOCKED',
          symbol: '>',
          lat: 0.0,
          lng: 0.0,
          lastHeard: now,
          status: St.online,
        ),
      ];

      final vm = StationStatsViewModel(
        repo: repo,
        resolveDeviceClassKey: (s) => s.call == 'BG1AAA-9' ? 'aprslocus' : null,
      );

      final s1 = vm.state;
      expect(s1.connected, isTrue);
      expect(s1.maxStations, 800);
      expect(s1.totalRx, 42);
      expect(s1.totalTx, 7);
      expect(s1.perMin, 5);
      expect(s1.total, 4);
      expect(s1.online, 2);
      expect(s1.moving, 1);
      expect(s1.offline, 1);
      expect(s1.aprslocus, 1);
      expect(s1.lastCall, 'BG2BBB');
      expect(s1.farCall, 'BG2BBB');
      expect(s1.farKm, isNotNull);
      expect(s1.myGrid, isNotNull);
      expect(s1.devs.single.name, 'aprslocus');
      expect(s1.onlineRatePct, 50);

      repo.stationsVersion = 1;
      repo.packetsRx = 99;
      repo.notify();
      expect(vm.state.totalRx, 99);

      vm.dispose();
      repo.packetsRx = 123;
      repo.notify();
      expect(vm.state.totalRx, 99);
      repo.dispose();
    });
  });

  group('TrackGroupsViewModel', () {
    test('sorts groups, computes online counts and candidates, and builds quick groups',
        () {
      final now = DateTime.now();
      final repo = _FakeTrackGroupRepository()
        ..allowFilter = ((s) => s.call != 'DENIED')
        ..stations = [
          Station(
            call: 'BG6XYZ-9',
            symbol: '>',
            lat: 30,
            lng: 120,
            lastHeard: now,
            status: St.online,
          ),
          Station(
            call: 'bg1one-1',
            symbol: '>',
            lat: 30.1,
            lng: 120.1,
            lastHeard: now,
            status: St.moving,
          ),
          Station(
            call: 'BG2TWO',
            symbol: '-',
            lat: 30.2,
            lng: 120.2,
            lastHeard: now.subtract(const Duration(hours: 2)),
            status: St.offline,
          ),
          Station(
            call: 'DENIED',
            symbol: '-',
            lat: 30.3,
            lng: 120.3,
            lastHeard: now,
            status: St.online,
          ),
        ]
        ..chatGroups = [
          ChatGroup(
            id: 'g2',
            name: 'Zulu Team',
            groupCall: 'T2',
            owner: 'BG1ONE',
            memberStatus: {
              'BG1ONE-1': GroupMemberStatus.joined,
              'BG2TWO': GroupMemberStatus.pending,
            },
          ),
          ChatGroup(
            id: 'g1',
            name: 'Alpha Team',
            groupCall: 'T1',
            owner: 'BG6XYZ',
          ),
        ];

      final vm = TrackGroupsViewModel(repo: repo);
      expect(vm.state.groups.map((g) => g.name).toList(), ['Alpha Team', 'Zulu Team']);
      expect(vm.state.onlineCountFor(vm.state.groups[1]), 1);
      expect(vm.state.candidates, ['BG1ONE-1', 'BG2TWO']);

      vm.setPicked('BG1ONE-1', true);
      vm.addManualCalls('bd4abc-7, bad@call; bg5def');
      expect(vm.state.pickedCalls, {'BG1ONE-1', 'BD4ABC-7', 'BG5DEF'});

      final built = vm.buildQuickGroup('   ', fallbackName: 'Track');
      expect(built.name, 'Track');
      expect(built.owner, 'BG6XYZ');
      expect(built.recipients, {'BG1ONE-1', 'BD4ABC-7', 'BG5DEF'});

      vm.clearPicked();
      expect(vm.state.pickedCalls, isEmpty);

      vm.dispose();
      repo.chatGroups = const [];
      repo.notify();
      expect(vm.state.groups, hasLength(2));
      repo.dispose();
    });
  });
}
