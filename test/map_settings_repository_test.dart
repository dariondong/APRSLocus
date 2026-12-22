import 'package:aprslocus/model/custom_map_source.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/map_settings_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/tracker/track_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_guide_repository.dart';

class FakeMapSettingsRepository extends ChangeNotifier
    implements MapSettingsRepository {
  @override
  CustomMapSource? customMap;

  @override
  void setCustomMap(CustomMapSource? source) {
    customMap = source;
    if (source != null) setMapType(source.mapType.name);
  }

  int setTrackLogOnCalls = 0;
  bool? lastTrackLogOn;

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
    setTrackLogOnCalls++;
    lastTrackLogOn = v;
    trackLogOn = v;
    notifyListeners();
  }
}

Widget _mapSettingsApp(
  FakeMapSettingsRepository repo,
  FakeGuideRepository guides,
  Widget home,
) {
  return MultiProvider(
    providers: [
      ListenableProvider<MapSettingsRepository>.value(value: repo),
      ListenableProvider<GuideRepository>.value(value: guides),
    ],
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

  testWidgets('TrackHistoryPage 通过 provider 展示空状态并切换记录开关', (tester) async {
    final repo = FakeMapSettingsRepository();
    final guides = FakeGuideRepository();
    await tester.pumpWidget(
      _mapSettingsApp(repo, guides, const TrackHistoryPage()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.historyEmptyOff), findsOneWidget);

    final sw = find.byType(Switch);
    expect(sw, findsOneWidget);
    expect(tester.widget<Switch>(sw).value, isFalse);

    await tester.ensureVisible(sw);
    await tester.tap(sw);
    await tester.pump();

    expect(repo.setTrackLogOnCalls, 1);
    expect(repo.lastTrackLogOn, isTrue);
    expect(repo.trackLogOn, isTrue);
    expect(tester.widget<Switch>(sw).value, isTrue);
    expect(find.text(l10n.historyEmpty), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
    guides.dispose();
  });
}
