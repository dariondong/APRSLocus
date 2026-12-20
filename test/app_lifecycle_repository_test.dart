import 'package:aprslocus/domain/repositories/app_lifecycle_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/settings/guide_center_page.dart';
import 'package:aprslocus/ui/scenes/system/desktop_tray.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLifecycleRepository extends ChangeNotifier
    implements AppLifecycleRepository {
  int restartOobeCalls = 0;
  int shutdownForExitCalls = 0;

  @override
  bool closeToTray = true;

  @override
  bool isDisposed = false;

  @override
  void setCloseToTray(bool v) {
    closeToTray = v;
    notifyListeners();
  }

  @override
  Future<void> shutdownForExit() async {
    shutdownForExitCalls++;
  }

  @override
  void restartOobe() {
    restartOobeCalls++;
  }

  @override
  void addShutdownHook(VoidCallback hook) {}

  @override
  void removeShutdownHook(VoidCallback hook) {}
}

Widget _lifecycleApp(FakeLifecycleRepository repo, Widget home) {
  return ListenableProvider<AppLifecycleRepository>.value(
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

  testWidgets('GuideCenterPage 通过 provider 触发重启向导', (tester) async {
    final repo = FakeLifecycleRepository();
    await tester.pumpWidget(_lifecycleApp(repo, const GuideCenterPage()));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.widgetWithText(OutlinedButton, l10n.restartWizard),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, l10n.restartWizard));
    await tester.pump();
    expect(repo.restartOobeCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('DesktopTrayHost 通过 provider 构建子 widget', (tester) async {
    final repo = FakeLifecycleRepository();
    await tester.pumpWidget(
      _lifecycleApp(
        repo,
        const DesktopTrayHost(child: Text('tray-child')),
      ),
    );
    await tester.pump();
    expect(find.text('tray-child'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
