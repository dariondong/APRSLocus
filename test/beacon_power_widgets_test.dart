import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/domain/repositories/beacon_repository.dart';
import 'package:aprslocus/domain/repositories/power_save_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeBeaconRepository extends ChangeNotifier
    implements BeaconRepository {
  @override
  Future<AutoReportResult> toggleAutoReport() async =>
      const AutoReportResult(on: false, rfEnabled: false);

  @override
  bool myPositionReportable = false;

  @override
  bool connected = false;

  @override
  BeaconSendResult sendBeacon() =>
      const BeaconSendResult(BeaconSendStatus.submitted);

  @override
  void beginReporting() {}

  @override
  String myGrid = '--';

  @override
  String beaconAttachedDetail = '';

  @override
  bool beaconEnabled = false;

  @override
  bool beaconArmed = false;

  @override
  BeaconPhase beaconPhase = BeaconPhase.off;

  @override
  String nextBeaconIn = '--';

  @override
  int? myHr;

  @override
  int beaconsSent = 0;

  @override
  bool smartBeaconEnabled = false;

  @override
  int beaconIntervalNow = 60;

  @override
  bool beaconNeedsRfEnable = false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePowerSaveRepository extends ChangeNotifier
    implements PowerSaveRepository {
  @override
  bool powerSave = true;

  @override
  bool powerSaveNotice = true;

  @override
  void setPowerSaveNotice(bool v) => powerSaveNotice = v;

  @override
  void setPowerSave(bool v) => powerSave = v;
}

void main() {
  testWidgets('ReportActions 与 PowerSaveHint 接收窄接口即可构建', (tester) async {
    final beacon = FakeBeaconRepository();
    final power = FakePowerSaveRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Row(
            children: [
              ReportActions(state: beacon),
              ListenableProvider<PowerSaveRepository>.value(
                value: power,
                child: const PowerSaveHint(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(ReportActions), findsOneWidget);
    expect(find.byType(PowerSaveHint), findsOneWidget);
    beacon.dispose();
    power.dispose();
  });
}
