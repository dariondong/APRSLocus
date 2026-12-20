import 'package:aprslocus/domain/repositories/feature_settings_repository.dart';
import 'package:aprslocus/domain/settings/app_mode.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/settings/feature_page.dart';
import 'package:aprslocus/utils/features.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeFeatureSettingsRepository extends ChangeNotifier
    implements FeatureSettingsRepository {
  @override
  AppMode appMode = AppMode.sheet;

  @override
  void setAppMode(AppMode m) => appMode = m;

  @override
  List<String> miniItems = <String>[];

  @override
  bool miniHas(String id) => false;

  @override
  void toggleMiniItem(String id) {}

  @override
  String miniStyle = 'standard';

  @override
  void setMiniStyle(String v) => miniStyle = v;

  @override
  bool liteMode = false;

  @override
  bool lightMode = false;

  @override
  final Set<String> featuresOff = <String>{};

  @override
  bool featureEnabled(AppFeature f) => true;

  @override
  void setFeature(String id, bool v) {}

  @override
  bool weatherEnabled = true;

  @override
  void setWeatherEnabled(bool v) => weatherEnabled = v;
}

void main() {
  testWidgets('FeaturePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeFeatureSettingsRepository();
    await tester.pumpWidget(
      ListenableProvider<FeatureSettingsRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const FeaturePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(FeaturePage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
