import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/log_repository.dart';
import 'package:aprslocus/domain/system/log_store.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/ui/scenes/system/log_page.dart';
import 'package:aprslocus/ui/scenes/system/log_view_model.dart';
import 'package:aprslocus/ui/theme/theme.dart';
import 'package:aprslocus/ui/widgets/guide.dart';
import 'package:aprslocus/ui/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';

class FakeLogRepository extends ChangeNotifier implements LogRepository {
  FakeLogRepository(this.logStore);

  @override
  final LogStore logStore;

  @override
  List<LogEntry> get logs => logStore.logs;

  @override
  void logLine(LogLevel level, String source, String message) {
    logStore.logLine(level, source, message);
  }

  @override
  void clearLogs() {
    logStore.clear();
  }
}

Widget _localizedApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

Widget _guideApp(GuideRepository repo, Widget home) {
  return ListenableProvider<GuideRepository>.value(
    value: repo,
    child: _localizedApp(home),
  );
}

void main() {
  test('LogStore notifies listeners on add and non-empty clear', () {
    final store = LogStore();
    var notifications = 0;
    void listener() => notifications++;

    store.addListener(listener);
    store.add(LogLevel.info, 'A', 'first');
    expect(notifications, 1);
    store.add(LogLevel.warn, 'B', 'second');
    expect(notifications, 2);
    store.clear();
    expect(notifications, 3);
    store.clear();
    expect(notifications, 3);
    store.removeListener(listener);
    store.dispose();
  });

  test('LogViewModel listens to LogStore by default', () {
    final store = LogStore();
    final vm = LogViewModel(store: store);
    expect(vm.state.isEmpty, isTrue);

    store.add(LogLevel.info, 'A', 'hello');
    expect(vm.state.count, 1);
    expect(vm.state.logs.first.message, 'hello');

    vm.clearLogs();
    expect(vm.state.isEmpty, isTrue);
    vm.dispose();
    store.dispose();
  });

  testWidgets('GuideTipCard reads and updates GuideRepository provider', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakeGuideRepository();
    await tester.pumpWidget(
      _guideApp(
        repo,
        const Scaffold(body: GuideTipCard(guideId: 'home')),
      ),
    );

    expect(find.byType(GuideCardView), findsOneWidget);
    expect(find.text(l10n.guideHomeTitle), findsOneWidget);
    await tester.tap(find.text(l10n.guideGotIt));
    await tester.pump();

    expect(repo.isSeen('home'), isTrue);
    expect(find.byType(GuideCardView), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('GuideTipCard hides when seen and returns after resetSeen', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakeGuideRepository()..markSeen('home');
    await tester.pumpWidget(
      _guideApp(
        repo,
        const Scaffold(body: GuideTipCard(guideId: 'home')),
      ),
    );

    expect(find.byType(GuideCardView), findsNothing);
    repo.resetSeen();
    await tester.pump();
    expect(find.byType(GuideCardView), findsOneWidget);
    expect(find.text(l10n.guideHomeTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('GuideSheetOnce reads and marks GuideRepository provider', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakeGuideRepository();
    await tester.pumpWidget(
      _guideApp(
        repo,
        const Scaffold(body: GuideSheetOnce(guideId: 'home')),
      ),
    );
    await tester.pumpAndSettle();

    expect(repo.isSeen('home'), isTrue);
    expect(find.text(l10n.guideHomeTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('GuideSheetOnce does not fire when disabled or already seen', (
    tester,
  ) async {
    final repo = FakeGuideRepository();
    await tester.pumpWidget(
      _guideApp(
        repo,
        const Scaffold(body: GuideSheetOnce(guideId: 'home', enabled: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.isSeen('home'), isFalse);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());

    repo.markSeen('home');
    await tester.pumpWidget(
      _guideApp(
        repo,
        const Scaffold(body: GuideSheetOnce(guideId: 'home')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('SettingsPageShell renders guide card through provider', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakeGuideRepository();
    await tester.pumpWidget(
      _guideApp(
        repo,
        SettingsPageShell(
          guideId: 'home',
          title: 'Settings',
          icon: Icons.settings_rounded,
          color: C.blue,
          body: const SizedBox(height: 400),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(GuideCardView), findsOneWidget);
    expect(find.text(l10n.guideHomeTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('LogPage reads LogRepository provider and clears logs', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final store = LogStore();
    final logRepo = FakeLogRepository(store);
    final guideRepo = FakeGuideRepository()..markSeen('log');
    store.add(LogLevel.info, 'A', 'hello');
    await tester.pumpWidget(
      ListenableProvider<LogRepository>.value(
        value: logRepo,
        child: _guideApp(guideRepo, const LogPage()),
      ),
    );
    await tester.pump();

    expect(find.text('hello'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.clearLogs));
    await tester.pump();

    expect(store.logs, isEmpty);
    expect(find.text(l10n.noLogs), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    guideRepo.dispose();
    store.dispose();
  });
}
