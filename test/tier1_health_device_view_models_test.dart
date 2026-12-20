import 'dart:convert';

import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/network/garmin_track_service.dart';
import 'package:aprslocus/data/platform/ble_hr_service.dart';
import 'package:aprslocus/domain/health/steps_status.dart';
import 'package:aprslocus/domain/radio/rf_to_call.dart';
import 'package:aprslocus/domain/repositories/health_repository.dart';
import 'package:aprslocus/domain/repositories/hr_alarm_repository.dart';
import 'package:aprslocus/domain/repositories/k10_repository.dart';
import 'package:aprslocus/domain/repositories/sport_rank_repository.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/device/k10_history.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/devices/garmin_page.dart';
import 'package:aprslocus/ui/scenes/devices/garmin_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/hr_alarm.dart';
import 'package:aprslocus/ui/scenes/devices/hr_alarm_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/k10_history_page.dart';
import 'package:aprslocus/ui/scenes/devices/k10_history_view_model.dart';
import 'package:aprslocus/ui/scenes/devices/life_guard_page.dart';
import 'package:aprslocus/ui/scenes/devices/life_guard_view_model.dart';
import 'package:aprslocus/ui/scenes/tracker/sport_rank_page.dart';
import 'package:aprslocus/ui/scenes/tracker/sport_rank_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/k10_transport.dart';

class _FakeHealthRepository extends ChangeNotifier
    implements HealthRepository {
  int setGarminOnCalls = 0;
  bool nextGarminResult = true;

  @override
  final BleHrService bleHr = BleHrService.instance;

  final GarminTrackService garmin = GarminTrackService.instance;

  @override
  bool get garminFresh => garmin.fresh;

  @override
  bool get garminServiceOn => garmin.on;

  @override
  int get garminForwarded => garmin.forwarded;

  @override
  DateTime? get garminLastFetchAt => garmin.lastFetchAt;

  @override
  String get garminLastError => garmin.lastError;

  @override
  String bleHrId = '';

  @override
  String bleHrName = '';

  @override
  bool beaconIncludeHr = true;

  @override
  bool garminOn = false;

  @override
  String garminUrl = '';

  @override
  void Function(String url)? onGarminShared;

  @override
  void Function()? onGarminShareNoLink;

  @override
  ({String? url, bool noLink})? consumeShareNotice() => null;

  @override
  int? myHr;

  @override
  int hrAlarmHigh = 150;

  @override
  int hrAlarmLow = 40;

  @override
  bool hrAlarmEnabled = true;

  @override
  String emergencyTel = '120';

  @override
  bool crashDetectEnabled = true;

  @override
  String crashSensitivity = 'standard';

  @override
  bool hasCrashSensor = false;

  @override
  bool impactPending = false;

  @override
  void setBleHrDevice(String id, String name) {
    bleHrId = id;
    bleHrName = name;
    notifyListeners();
  }

  @override
  void clearBleHrDevice() {
    bleHrId = '';
    bleHrName = '';
    notifyListeners();
  }

  @override
  void setBeaconIncludeHr(bool v) {
    beaconIncludeHr = v;
    notifyListeners();
  }

  @override
  void setHrAlarmEnabled(bool v) {
    hrAlarmEnabled = v;
    notifyListeners();
  }

  @override
  void setHrAlarmThresholds({int? high, int? low}) {
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    notifyListeners();
  }

  @override
  void setEmergencyTel(String v) {
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    notifyListeners();
  }

  @override
  void setCrashDetectEnabled(bool v) {
    crashDetectEnabled = v;
    notifyListeners();
  }

  @override
  void setCrashSensitivity(String v) {
    crashSensitivity = v;
    notifyListeners();
  }

  @override
  Future<bool> setGarminOn(bool v) async {
    setGarminOnCalls++;
    garminOn = nextGarminResult && v;
    garmin.on = garminOn;
    notifyListeners();
    return nextGarminResult;
  }

  void publish() => notifyListeners();
}

class _FakeHrAlarmRepository extends ChangeNotifier
    implements HrAlarmRepository {
  @override
  int hrAlarmSeq = 0;

  @override
  int crashAlarmSeq = 0;

  @override
  int? hrAlarm;

  @override
  int hrAlarmLow = 40;

  @override
  int hrAlarmHigh = 150;

  @override
  String? crashAlarm;

  @override
  String crashAlarmKind = 'crash';

  @override
  String emergencyTel = '120';

  @override
  int? myHr;

  @override
  bool myPositionReportable = false;

  @override
  double? myLat;

  @override
  double? myLng;

  List<Station> stationsToReturn = const <Station>[];
  final List<(String, String)> sentMessages = <(String, String)>[];
  int clearHrCalls = 0;
  int clearCrashCalls = 0;

  @override
  List<Station> nearbyStations(double radiusKm, {int limit = 5}) =>
      stationsToReturn.take(limit).toList();

  @override
  void clearHrAlarm() {
    clearHrCalls++;
    hrAlarm = null;
    notifyListeners();
  }

  @override
  void clearCrashAlarm() {
    clearCrashCalls++;
    crashAlarm = null;
    notifyListeners();
  }

  @override
  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    sentMessages.add((to, text));
    return null;
  }

  void publish() => notifyListeners();
}

class _FakeSportRankRepository extends ChangeNotifier
    implements SportRankRepository {
  @override
  bool beaconIncludeSteps = false;

  @override
  bool hasStepSensor = true;

  @override
  int stepsRaw = -1;

  @override
  int stepsToday = 0;

  @override
  StepsStatus stepsStatus = StepsStatus.needPermission;

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  double? myLat = 22.5;

  @override
  double? myLng = 114.0;

  @override
  List<Station> stations = <Station>[];

  List<(Station, int)> rankedStations = <(Station, int)>[];
  bool permissionResult = true;
  int requestPermissionCalls = 0;

  @override
  void setBeaconIncludeSteps(bool v) {
    beaconIncludeSteps = v;
  }

  @override
  Future<bool> requestStepsPermission() async {
    requestPermissionCalls++;
    if (permissionResult) {
      stepsRaw = 1234;
      stepsToday = 1234;
      stepsStatus = StepsStatus.ok;
    }
    return permissionResult;
  }

  @override
  List<(Station, int)> sportRank({int limit = 50}) =>
      rankedStations.take(limit).toList();

  void publish() => notifyListeners();
}

class _FakeK10Repository extends ChangeNotifier implements K10Repository {
  _FakeK10Repository(this.k10);

  @override
  final K10Link k10;
}

Widget _app(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

Station _station(String call, {String? comment, String? toCall}) {
  return Station(
    call: call,
    symbol: '>',
    lat: 22.51,
    lng: 114.01,
    comment: comment,
    toCall: toCall,
    lastHeard: DateTime.now(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    GarminTrackService.instance.on = false;
  });

  test('GarminTrackViewModel 管理启停、空链接拦截与监听清理', () async {
    final repo = _FakeHealthRepository();
    repo.garminUrl = 'https://livetrack.garmin.com/session/abc/token/xyz';
    final vm = GarminTrackViewModel(health: repo);

    expect(vm.state.garminUrl, repo.garminUrl);
    expect(vm.state.on, isFalse);

    await vm.startCommand.execute('   ');
    expect(repo.setGarminOnCalls, 0);
    expect(vm.startCommand.result, isA<Ok<bool>>());
    expect((vm.startCommand.result as Ok<bool>).value, isFalse);

    await vm.startCommand.execute(
      'https://livetrack.garmin.com/session/abc/token/xyz',
    );
    expect(repo.setGarminOnCalls, 1);
    expect(vm.state.on, isTrue);

    await vm.stopCommand.execute();
    expect(repo.setGarminOnCalls, 2);
    expect(vm.state.on, isFalse);

    vm.dispose();
    repo.garminUrl = 'https://gar.mn/later';
    repo.publish();
    expect(
      vm.state.garminUrl,
      'https://livetrack.garmin.com/session/abc/token/xyz',
    );

    repo.dispose();
  });

  testWidgets('GarminTrackPage 通过 viewModel 接收状态链接自动填充', (tester) async {
    final repo = _FakeHealthRepository();
    final vm = GarminTrackViewModel(health: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(_app(GarminTrackPage(viewModel: vm)));
    await tester.pump();

    const sharedUrl = 'https://gar.mn/AbCd123';
    repo.garminUrl = sharedUrl;
    repo.publish();
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, sharedUrl);
    expect(find.text(l10n.garminAutoFilled), findsOneWidget);
  });

  test('HrAlarmViewModel 汇总状态、发送附近求助并清理告警', () {
    final repo = _FakeHrAlarmRepository();
    repo.myPositionReportable = true;
    repo.myLat = 22.5432;
    repo.myLng = 114.0123;
    repo.myHr = 178;
    repo.hrAlarm = 178;
    repo.hrAlarmSeq = 1;
    final vm = HrAlarmViewModel(repo: repo);

    expect(vm.state.hrAlarm, 178);
    expect(vm.state.nearbySosText, 'SOS HR=178 22.5432,114.0123');

    final targets = <Station>[_station('BG7AAA-1'), _station('BG7BBB-2')];
    final sent = vm.sendNearby(targets);
    expect(sent, 2);
    expect(repo.sentMessages.length, 2);
    expect(repo.clearHrCalls, 1);
    expect(repo.clearCrashCalls, 1);
    expect(vm.state.hrAlarm, isNull);

    repo.crashAlarm = 'impact';
    repo.crashAlarmKind = 'fall';
    repo.crashAlarmSeq = 1;
    repo.publish();
    expect(vm.state.isFall, isTrue);
    expect(vm.state.nearbySosText, 'SOS CRASH HR=178 22.5432,114.0123');

    vm.clearCrashAlarm();
    expect(vm.state.crashAlarm, isNull);

    vm.dispose();
    repo.hrAlarm = 190;
    repo.publish();
    expect(vm.state.hrAlarm, isNull);

    repo.dispose();
  });

  testWidgets('HrAlarmWatcher 通过 viewModel 弹窗并在忽略后清除告警', (tester) async {
    final repo = _FakeHrAlarmRepository();
    final vm = HrAlarmViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      _app(HrAlarmWatcher(viewModel: vm, child: const SizedBox())),
    );
    await tester.pump();

    repo.hrAlarm = 185;
    repo.hrAlarmSeq = 1;
    repo.publish();
    await tester.pump();
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text(l10n.hrAlarmDismiss));
    await tester.pumpAndSettle();

    expect(repo.clearHrCalls, 1);
    expect(vm.state.hrAlarm, isNull);
  });

  test('LifeGuardViewModel 读写阈值、灵敏度与紧急电话', () {
    final repo = _FakeHealthRepository();
    final vm = LifeGuardViewModel(health: repo);

    expect(vm.state.hrAlarmHigh, 150);
    expect(vm.state.crashSensitivity, 'standard');

    vm.setHrAlarmEnabled(false);
    vm.setHrAlarmThresholds(high: 165, low: 45);
    vm.setEmergencyTel('110');
    vm.setCrashDetectEnabled(false);
    vm.setCrashSensitivity('firm');

    expect(vm.state.hrAlarmEnabled, isFalse);
    expect(vm.state.hrAlarmHigh, 165);
    expect(vm.state.hrAlarmLow, 45);
    expect(vm.state.emergencyTel, '110');
    expect(vm.state.crashDetectEnabled, isFalse);
    expect(vm.state.crashSensitivity, 'firm');

    vm.dispose();
    repo.setEmergencyTel('119');
    expect(vm.state.emergencyTel, '110');

    repo.dispose();
  });

  testWidgets('LifeGuardPage 接收 viewModel 并可切换开关', (tester) async {
    final repo = _FakeHealthRepository();
    final vm = LifeGuardViewModel(health: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_app(LifeGuardPage(viewModel: vm)));
    await tester.pump();

    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));
    await tester.ensureVisible(switches.at(0));
    await tester.tap(switches.at(0));
    await tester.pump();

    expect(vm.state.crashDetectEnabled, isFalse);
  });

  test('SportRankViewModel 计算排行榜、未计步台站并执行权限命令', () async {
    final repo = _FakeSportRankRepository();
    repo.stepsToday = 2500;
    repo.rankedStations = <(Station, int)>[
      (_station('BG7TOP-1'), 5000),
      (_station('BG7SEC-2'), 1500),
    ];
    repo.stations = <Station>[
      _station('BG7NO-3', comment: 'hiking', toCall: RfToCall.apaloc),
      _station('BG7LZG-9', comment: 'self', toCall: RfToCall.apaloc),
    ];
    final vm = SportRankViewModel(repo: repo);

    expect(vm.state.beaconIncludeSteps, isFalse);
    expect(vm.state.myRank, -1);

    vm.setBeaconIncludeSteps(true);
    expect(vm.state.beaconIncludeSteps, isTrue);
    expect(vm.state.ranked.length, 2);
    expect(vm.state.myRank, 2);
    expect(vm.state.noSteps.map((s) => s.call).toList(), <String>['BG7NO-3']);

    await vm.requestStepsPermissionCommand.execute();
    expect(repo.requestPermissionCalls, 1);
    expect(vm.state.stepsStatus, StepsStatus.ok);
    expect(vm.state.stepsToday, 1234);

    vm.dispose();
    repo.stepsToday = 9999;
    repo.publish();
    expect(vm.state.stepsToday, 1234);

    repo.dispose();
  });

  testWidgets('SportRankPage 使用 viewModel 从门禁切到排行榜', (tester) async {
    final repo = _FakeSportRankRepository();
    repo.rankedStations = <(Station, int)>[(_station('BG7TOP-1'), 3200)];
    final vm = SportRankViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(_app(SportRankPage(viewModel: vm)));
    await tester.pump();

    expect(find.text(l10n.sportRankGateTitle), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.sportRankGateEnable));
    await tester.tap(find.text(l10n.sportRankGateEnable));
    await tester.pump();

    expect(find.text(l10n.sportRankToday), findsOneWidget);
    expect(find.text('1. BG7TOP-1'), findsOneWidget);
  });

  test('K10HistoryViewModel 加载历史、切环与更新自动读取窗口', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'k10AprsHistoryJson': jsonEncode(<Object>[
        <Object>[
          K10HistoryRing.inbox.index,
          0,
          1700000000,
          2,
          'N1ABC>APRS::N0CALL   :inbox msg{01',
        ],
        <Object>[
          K10HistoryRing.outbox.index,
          1,
          1700000100,
          2,
          'N0CALL>APRS::N2DEF    :outbox msg{02',
        ],
      ]),
    });
    final link = K10Link(transport: K10TestTransport());
    addTearDown(link.dispose);
    final repo = _FakeK10Repository(link);
    final vm = K10HistoryViewModel(repo: repo);

    await Future<void>.delayed(Duration.zero);
    await link.loadHistory();
    await Future<void>.delayed(Duration.zero);

    expect(vm.state.ring, K10HistoryRing.inbox);
    expect(vm.state.ringEntries.length, 1);
    expect(vm.state.ringEntries.first.message, 'inbox msg');

    vm.selectRing(K10HistoryRing.outbox);
    expect(vm.state.ring, K10HistoryRing.outbox);
    expect(vm.state.ringEntries.length, 1);
    expect(vm.state.ringEntries.first.message, 'outbox msg');

    vm.selectEntry(vm.state.ringEntries.first.key);
    expect(vm.state.selectedKey, vm.state.ringEntries.first.key);

    vm.setHistoryWindow(K10HistoryWindow.hour);
    expect(vm.state.historyWindow, K10HistoryWindow.hour);
    expect(link.config.historyWindow, K10HistoryWindow.hour);

    vm.dispose();
    repo.dispose();
  });

  testWidgets('K10HistoryPage 通过 viewModel 展示并切换历史列表', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'k10AprsHistoryJson': jsonEncode(<Object>[
        <Object>[
          K10HistoryRing.inbox.index,
          0,
          1700000000,
          2,
          'N1ABC>APRS::N0CALL   :hello vm{01',
        ],
        <Object>[
          K10HistoryRing.reports.index,
          0,
          1700000000,
          0,
          'N2ABC>APRS:!4512.00N/12015.00E>beacon',
        ],
      ]),
    });
    final link = K10Link(transport: K10TestTransport());
    addTearDown(link.dispose);
    final repo = _FakeK10Repository(link);
    final vm = K10HistoryViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(_app(K10HistoryPage(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('N1ABC'), findsOneWidget);

    await tester.tap(find.text(l10n.k10HistoryReports));
    await tester.pumpAndSettle();

    expect(find.text('N2ABC'), findsOneWidget);
  });
}
