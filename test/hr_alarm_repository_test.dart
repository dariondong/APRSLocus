import 'package:aprslocus/domain/repositories/hr_alarm_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/devices/hr_alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeHrAlarmRepository extends ChangeNotifier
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

  @override
  List<Station> nearbyStations(double radiusKm, {int limit = 5}) => const [];

  @override
  void clearHrAlarm() => hrAlarm = null;

  @override
  void clearCrashAlarm() => crashAlarm = null;

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      null;
}

void main() {
  testWidgets('HrAlarmWatcher 通过 provider 注入仓库并响应告警', (tester) async {
    final repo = FakeHrAlarmRepository();
    await tester.pumpWidget(
      ListenableProvider<HrAlarmRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const HrAlarmWatcher(child: SizedBox()),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(HrAlarmWatcher), findsOneWidget);
    repo.hrAlarm = 180;
    repo.hrAlarmSeq = 1;
    repo.notifyListeners();
    await tester.pump();
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
