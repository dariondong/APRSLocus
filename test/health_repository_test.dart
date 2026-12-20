import 'package:aprslocus/data/network/garmin_track_service.dart';
import 'package:aprslocus/data/platform/ble_hr_service.dart';
import 'package:aprslocus/domain/repositories/health_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/devices/garmin_page.dart';
import 'package:aprslocus/ui/scenes/devices/hr_page.dart';
import 'package:aprslocus/ui/scenes/devices/life_guard_page.dart';
import 'package:aprslocus/ui/widgets/hr_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeHealthRepository extends ChangeNotifier
    implements HealthRepository {
  int setBleHrDeviceCalls = 0;
  int clearBleHrDeviceCalls = 0;
  int setBeaconIncludeHrCalls = 0;
  int setHrAlarmEnabledCalls = 0;
  int setHrAlarmThresholdsCalls = 0;
  int setEmergencyTelCalls = 0;
  int setCrashDetectEnabledCalls = 0;
  int setCrashSensitivityCalls = 0;
  int setGarminOnCalls = 0;
  bool? lastGarminOn;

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
    setBleHrDeviceCalls++;
    bleHrId = id;
    bleHrName = name;
    notifyListeners();
  }

  @override
  void clearBleHrDevice() {
    clearBleHrDeviceCalls++;
    bleHrId = '';
    bleHrName = '';
    notifyListeners();
  }

  @override
  void setBeaconIncludeHr(bool v) {
    setBeaconIncludeHrCalls++;
    beaconIncludeHr = v;
    notifyListeners();
  }

  @override
  void setHrAlarmEnabled(bool v) {
    setHrAlarmEnabledCalls++;
    hrAlarmEnabled = v;
    notifyListeners();
  }

  @override
  void setHrAlarmThresholds({int? high, int? low}) {
    setHrAlarmThresholdsCalls++;
    if (high != null) hrAlarmHigh = high.clamp(80, 240);
    if (low != null) hrAlarmLow = low.clamp(20, 100);
    notifyListeners();
  }

  @override
  void setEmergencyTel(String v) {
    setEmergencyTelCalls++;
    emergencyTel = v.trim().isEmpty ? '120' : v.trim();
    notifyListeners();
  }

  @override
  void setCrashDetectEnabled(bool v) {
    setCrashDetectEnabledCalls++;
    crashDetectEnabled = v;
    notifyListeners();
  }

  @override
  void setCrashSensitivity(String v) {
    setCrashSensitivityCalls++;
    crashSensitivity = v;
    notifyListeners();
  }

  @override
  Future<bool> setGarminOn(bool v) async {
    setGarminOnCalls++;
    lastGarminOn = v;
    garminOn = v;
    garmin.on = v;
    notifyListeners();
    return true;
  }
}

Widget _healthApp(FakeHealthRepository repo, Widget home) {
  return ListenableProvider<HealthRepository>.value(
    value: repo,
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('LifeGuardPage 通过 provider 切换碰撞与心率告警开关', (tester) async {
    final repo = FakeHealthRepository();
    await tester.pumpWidget(_healthApp(repo, const LifeGuardPage()));
    await tester.pump();

    expect(find.text(l10n.crashNoSensor), findsOneWidget);

    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));

    await tester.ensureVisible(switches.at(0));
    await tester.tap(switches.at(0));
    await tester.pump();
    expect(repo.setCrashDetectEnabledCalls, 1);
    expect(repo.crashDetectEnabled, isFalse);
    expect(find.text(l10n.crashNoSensor), findsNothing);

    await tester.ensureVisible(switches.at(1));
    await tester.tap(switches.at(1));
    await tester.pump();
    expect(repo.setHrAlarmEnabledCalls, 1);
    expect(repo.hrAlarmEnabled, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('HrDevicePage 通过 provider 构建心率卡', (tester) async {
    final repo = FakeHealthRepository();
    await tester.pumpWidget(_healthApp(repo, const HrDevicePage()));
    await tester.pump();

    expect(find.byType(HrSettingsCard), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('GarminTrackPage 通过 provider 读写 garminUrl 与启停', (tester) async {
    final repo = FakeHealthRepository();
    const url = 'https://livetrack.garmin.com/session/abc/token/xyz';
    repo.garminUrl = url;
    await tester.pumpWidget(_healthApp(repo, const GarminTrackPage()));
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, url);
    expect(find.text(l10n.garminStart), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.garminStart));
    await tester.tap(find.text(l10n.garminStart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.setGarminOnCalls, 1);
    expect(repo.lastGarminOn, isTrue);
    expect(repo.garminUrl, url);
    expect(find.text(l10n.garminStop), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.garminStop));
    await tester.tap(find.text(l10n.garminStop));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.setGarminOnCalls, 2);
    expect(repo.lastGarminOn, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.garmin.on = false;
    repo.dispose();
  });
}
