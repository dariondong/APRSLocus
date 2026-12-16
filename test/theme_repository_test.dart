import 'package:aprslocus/domain/repositories/app_theme_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/theme/theme_controller.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/settings/theme_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';

class FakeThemeRepository extends ChangeNotifier implements AppThemeRepository {
  bool _dark = false;
  int darkModeReads = 0;
  int darkModeWrites = 0;
  int applySavedThemeCalls = 0;
  int persistCalls = 0;
  int notifyChangedCalls = 0;

  @override
  bool get darkMode {
    darkModeReads++;
    return _dark;
  }

  @override
  set darkMode(bool v) {
    darkModeWrites++;
    _dark = v;
  }

  @override
  void applySavedTheme() {
    applySavedThemeCalls++;
  }

  @override
  void persist() {
    persistCalls++;
  }

  @override
  void notifyChanged() {
    notifyChangedCalls++;
  }
}

Widget _themeApp(FakeThemeRepository repo, FakeGuideRepository guides) {
  return MultiProvider(
    providers: [
      ListenableProvider<AppThemeRepository>.value(value: repo),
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
      home: const ThemePage(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() {
    ThemeController.instance.setActive('builtin:default');
  });

  testWidgets('ThemePage 通过 provider 渲染并读取主题仓库', (tester) async {
    final repo = FakeThemeRepository();
    final guides = FakeGuideRepository();
    await tester.pumpWidget(_themeApp(repo, guides));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(l10n.themeTitle), findsOneWidget);
    expect(repo.darkModeReads, greaterThan(0));

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
    guides.dispose();
  });

  testWidgets('ThemePage 选择深色预设时写入深色模式并应用持久化', (tester) async {
    final repo = FakeThemeRepository();
    final guides = FakeGuideRepository();
    await tester.pumpWidget(_themeApp(repo, guides));
    await tester.pumpAndSettle();

    final item = find.text(l10n.themePresetMidnight);
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pump();

    expect(repo.darkModeWrites, 1);
    expect(repo.darkMode, isTrue);
    expect(repo.applySavedThemeCalls, 1);
    expect(repo.persistCalls, 1);
    expect(repo.notifyChangedCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
    guides.dispose();
  });
}
