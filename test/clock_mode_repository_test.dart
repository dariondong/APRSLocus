import 'package:aprslocus/domain/repositories/clock_mode_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/clock_mode_config.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/settings/clock_mode_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeClockModeRepository extends ChangeNotifier
    implements ClockModeRepository {
  @override
  ClockModeConfig clockMode = const ClockModeConfig();

  @override
  void setClockMode(ClockModeConfig v) => clockMode = v;

  @override
  int packetsRx = 0;

  @override
  List<Station> stations = const [];

  @override
  String myFullCall = 'BV2AAA';

  @override
  String myGrid = 'PL05';

  @override
  bool igateActive = false;
}

void main() {
  testWidgets('ClockModePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeClockModeRepository();
    await tester.pumpWidget(
      ListenableProvider<ClockModeRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const ClockModePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(ClockModePage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
