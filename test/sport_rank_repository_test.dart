import 'package:aprslocus/domain/health/steps_status.dart';
import 'package:aprslocus/domain/repositories/sport_rank_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/tracker/sport_rank_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeSportRankRepository extends ChangeNotifier
    implements SportRankRepository {
  @override
  bool beaconIncludeSteps = false;

  @override
  void setBeaconIncludeSteps(bool v) => beaconIncludeSteps = v;

  @override
  bool hasStepSensor = false;

  @override
  int stepsRaw = -1;

  @override
  int stepsToday = 0;

  @override
  StepsStatus stepsStatus = StepsStatus.unsupported;

  @override
  Future<bool> requestStepsPermission() async => false;

  @override
  List<(Station, int)> sportRank({int limit = 50}) => const [];

  @override
  String myFullCall = 'BV2AAA';

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  List<Station> stations = const [];
}

void main() {
  testWidgets('SportRankPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeSportRankRepository();
    await tester.pumpWidget(
      ListenableProvider<SportRankRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const SportRankPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SportRankPage), findsOneWidget);
    expect(find.text('Activity leaderboard'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
