import 'dart:async';

import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/notice.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:aprslocus/ui/widgets/common_widgets_view_model.dart';
import 'package:aprslocus/ui/widgets/guide.dart';
import 'package:aprslocus/ui/widgets/guide_view_model.dart';
import 'package:aprslocus/ui/widgets/notice_banner.dart';
import 'package:aprslocus/ui/widgets/notice_banner_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_guide_repository.dart';
import 'support/fakes/fake_notice_repository.dart';
import 'support/fakes/fake_power_save_repository.dart';

Widget _app(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(body: child),
  );
}

void main() {
  test('GuideViewModel tracks seen state and removes listener on dispose', () {
    final repo = FakeGuideRepository();
    final vm = GuideViewModel(guides: repo, guideId: 'home');
    expect(vm.state.guideId, 'home');
    expect(vm.seen, isFalse);

    vm.markSeen();
    expect(repo.isSeen('home'), isTrue);
    expect(vm.seen, isTrue);

    repo.resetSeen();
    expect(vm.seen, isFalse);

    repo.markSeen('messages');
    vm.setGuideId('messages');
    expect(vm.state.guideId, 'messages');
    expect(vm.seen, isTrue);

    vm.dispose();
    repo.resetSeen();
    expect(vm.seen, isTrue);
    repo.dispose();
  });

  testWidgets('GuideTipCard renders and dismisses via injected viewModel', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakeGuideRepository();
    final vm = GuideViewModel(guides: repo, guideId: 'home');
    await tester.pumpWidget(
      _app(GuideTipCard(guideId: 'home', viewModel: vm)),
    );
    await tester.pump();

    expect(find.byType(GuideCardView), findsOneWidget);
    await tester.tap(find.text(l10n.guideGotIt));
    await tester.pump();

    expect(repo.isSeen('home'), isTrue);
    expect(find.byType(GuideCardView), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    vm.dispose();
    repo.dispose();
  });

  test('NoticeBannerViewModel skips network when banner is off', () async {
    final repo = FakeNoticeRepository()..noticeBanner = false;
    var cachedCalls = 0;
    var networkCalls = 0;
    final vm = NoticeBannerViewModel(
      notice: repo,
      loadCached: () async {
        cachedCalls++;
        return null;
      },
      loadNetwork: (_) async {
        networkCalls++;
        return null;
      },
      summarize: (md) => md,
    );

    await vm.boot('en');
    expect(cachedCalls, 0);
    expect(networkCalls, 0);
    expect(vm.noticeBanner, isFalse);

    vm.dispose();
    repo.dispose();
  });

  test('NoticeBannerViewModel boots cached then refreshes and guards dispose', () async {
    final repo = FakeNoticeRepository()..noticeBanner = true;
    final networkCompleter = Completer<NoticeDoc?>();
    final vm = NoticeBannerViewModel(
      notice: repo,
      loadCached: () async => NoticeDoc(
        '# Cached',
        fetchedAt: DateTime(2026, 1, 1),
        fromCache: true,
      ),
      loadNetwork: (_) => networkCompleter.future,
      summarize: (md) => md.replaceFirst('# ', '').trim(),
    );

    final bootFuture = vm.boot('en');
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.doc?.body, '# Cached');
    expect(vm.state.summary, 'Cached');
    expect(vm.state.loading, isTrue);
    expect(repo.loaded, ['# Cached']);

    networkCompleter.complete(
      NoticeDoc('# Live Notice', fetchedAt: DateTime(2026, 1, 2)),
    );
    await bootFuture;
    expect(vm.state.loading, isFalse);
    expect(vm.state.tried, isTrue);
    expect(vm.state.summary, 'Live Notice');
    expect(repo.loaded, ['# Cached', '# Live Notice']);

    vm.setNoticeBanner(false);
    expect(repo.noticeBanner, isFalse);
    expect(repo.setNoticeBannerCalls, [false]);

    final slowVm = NoticeBannerViewModel(
      notice: repo..noticeBanner = true,
      loadCached: () async => null,
      loadNetwork: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const NoticeDoc('# Late');
      },
      summarize: (md) => md,
    );
    final pending = slowVm.boot('en');
    slowVm.dispose();
    await pending;
    expect(slowVm.state.doc, isNull);

    vm.dispose();
    repo.dispose();
  });

  testWidgets('NoticeBanner renders summary and dismisses via viewModel', (
    tester,
  ) async {
    final repo = FakeNoticeRepository()..noticeBanner = true;
    final vm = NoticeBannerViewModel(
      notice: repo,
      loadCached: () async => const NoticeDoc('# Hello World'),
      loadNetwork: (_) async => const NoticeDoc('# Hello World'),
      summarize: (md) => md.replaceFirst('# ', '').trim(),
    );

    await tester.pumpWidget(_app(NoticeBanner(viewModel: vm)));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Hello World'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();

    expect(repo.noticeBanner, isFalse);
    expect(find.byIcon(Icons.campaign_rounded), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    vm.dispose();
    repo.dispose();
  });

  test('ReportActionsViewModel syncs beacon state and forwards actions', () async {
    final beacon = FakeBeaconRepository()
      ..connected = true
      ..beaconEnabled = true
      ..beaconArmed = false
      ..myPositionReportable = true
      ..myGrid = 'OM89'
      ..beaconAttachedDetail = 'HR=120'
      ..toggleResult = const AutoReportResult(on: true, rfEnabled: true);
    final vm = ReportActionsViewModel(beacon: beacon);

    expect(vm.connected, isTrue);
    expect(vm.beaconEnabled, isTrue);
    expect(vm.beaconArmed, isFalse);
    expect(vm.myPositionReportable, isTrue);
    expect(vm.myGrid, 'OM89');
    expect(vm.beaconAttachedDetail, 'HR=120');

    final res = await vm.toggleAutoReport();
    expect(res?.on, isTrue);
    expect(res?.rfEnabled, isTrue);
    expect(beacon.toggleAutoReportCalls, 1);

    vm.sendBeacon();
    expect(beacon.sendBeaconCalls, 1);

    vm.beginReporting();
    expect(beacon.beginReportingCalls, 1);

    beacon.beaconArmed = true;
    beacon.setBeaconEnabled(false);
    expect(vm.beaconArmed, isTrue);
    expect(vm.beaconEnabled, isFalse);

    vm.dispose();
    beacon.setBeaconEnabled(true);
    expect(vm.beaconEnabled, isFalse);
    beacon.dispose();
  });

  testWidgets('ReportActions confirms reporting via injected viewModel', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final beacon = FakeBeaconRepository()
      ..connected = true
      ..beaconEnabled = true
      ..beaconArmed = false
      ..myPositionReportable = true;
    final vm = ReportActionsViewModel(beacon: beacon);

    await tester.pumpWidget(
      _app(ReportActions(state: beacon, viewModel: vm)),
    );
    await tester.pump();

    expect(find.text(l10n.reportStartNow), findsOneWidget);
    await tester.tap(find.text(l10n.reportStartNow));
    await tester.pump();

    expect(beacon.beginReportingCalls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    vm.dispose();
    beacon.dispose();
  });

  test('PowerSaveViewModel syncs state and updates repository', () {
    final repo = FakePowerSaveRepository()
      ..powerSave = true
      ..powerSaveNotice = true;
    final vm = PowerSaveViewModel(powerSave: repo);

    expect(vm.state.showHint, isTrue);

    vm.setPowerSaveNotice(false);
    expect(repo.setPowerSaveNoticeCalls, [false]);
    expect(vm.state.showHint, isFalse);

    vm.setPowerSaveNotice(true);
    vm.setPowerSave(false);
    expect(repo.setPowerSaveCalls, [false]);
    expect(vm.state.showHint, isFalse);

    vm.dispose();
    repo.setPowerSave(true);
    expect(vm.state.powerSave, isFalse);
    repo.dispose();
  });

  testWidgets('PowerSaveHint opens sheet and turns off power save via viewModel', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final repo = FakePowerSaveRepository()
      ..powerSave = true
      ..powerSaveNotice = true;
    final vm = PowerSaveViewModel(powerSave: repo);

    await tester.pumpWidget(_app(PowerSaveHint(viewModel: vm)));
    await tester.pump();

    expect(find.text(l10n.powerSave), findsOneWidget);
    await tester.tap(find.text(l10n.powerSave));
    await tester.pumpAndSettle();

    expect(find.text(l10n.powerSaveOn), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(repo.powerSaveNotice, isFalse);

    await tester.tap(find.text(l10n.powerSaveTurnOff));
    await tester.pumpAndSettle();
    expect(repo.powerSave, isFalse);
    expect(find.text(l10n.powerSave), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    vm.dispose();
    repo.dispose();
  });
}
