import 'package:aprslocus/data/sources/min_version_store.dart';
import 'package:aprslocus/domain/repositories/gate_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/app_info.dart';
import 'package:aprslocus/model/blacklist.dart';
import 'package:aprslocus/ui/scenes/agent/agent_auth_page.dart';
import 'package:aprslocus/ui/scenes/agent/agent_notice_page.dart';
import 'package:aprslocus/ui/scenes/system/blacklist_page.dart';
import 'package:aprslocus/ui/scenes/system/consent_page.dart';
import 'package:aprslocus/ui/scenes/system/data_notice_page.dart';
import 'package:aprslocus/ui/scenes/system/min_version_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/fakes/fake_gate_repository.dart';

Widget _gateApp(FakeGateRepository repo, Widget home) {
  return ListenableProvider<GateRepository>.value(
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

  testWidgets('DataNoticePage 通过 provider 接受/拒绝数据告知', (tester) async {
    final repo = FakeGateRepository();
    await tester.pumpWidget(_gateApp(repo, const DataNoticePage()));
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, l10n.dataNoticeAccept));
    await tester.pump();
    expect(repo.acceptDataNoticeCalls, 1);

    await tester
        .tap(find.widgetWithText(OutlinedButton, l10n.dataNoticeDecline));
    await tester.pump();
    expect(repo.declineDataNoticeCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('AgentNoticePage 通过 provider 接受/拒绝智能体告知', (tester) async {
    final repo = FakeGateRepository();
    await tester.pumpWidget(_gateApp(repo, const AgentNoticePage()));
    await tester.pump();

    await tester
        .tap(find.widgetWithText(FilledButton, l10n.agentNoticeAccept));
    await tester.pump();
    expect(repo.acceptAgentNoticeCalls, 1);

    await tester
        .tap(find.widgetWithText(OutlinedButton, l10n.agentNoticeDecline));
    await tester.pump();
    expect(repo.declineAgentNoticeCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('ConsentPage 通过 provider 取消同意并回调 onFinished', (tester) async {
    final repo = FakeGateRepository();
    var finished = 0;
    await tester.pumpWidget(
      _gateApp(repo, ConsentPage(onFinished: () => finished++)),
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(OutlinedButton, l10n.consentCancel));
    await tester.pump();

    expect(repo.declineConsentCalls, 1);
    expect(finished, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('AgentAuthPage 通过 provider 展示呼号、禁用态与提交/关闭', (tester) async {
    final repo = FakeGateRepository();
    await tester.pumpWidget(_gateApp(repo, const AgentAuthPage()));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == 'BG7LZQ-1',
      ),
      findsOneWidget,
    );

    repo.agentAuthChecking = true;
    repo.notifyListeners();
    await tester.pump();
    expect(find.text(l10n.agentAuthChecking), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    repo.agentAuthChecking = false;
    repo.notifyListeners();
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(repo.submitAgentAuthCalls, 1);

    await tester.tap(find.widgetWithText(OutlinedButton, l10n.agentAuthBack));
    await tester.pump();
    expect(repo.dismissAgentAuthCalls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('BlacklistPage 通过 provider 重试并请求强制复查', (tester) async {
    final repo = FakeGateRepository();
    await tester.pumpWidget(
      _gateApp(
        repo,
        const BlacklistPage(hit: BlacklistHit('reason', 'matched')),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();

    expect(repo.recheckBlacklistCalls, 1);
    expect(repo.recheckBlacklistForce, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('MinVersionPage 通过 provider 读取版本下限并显示当前版本', (tester) async {
    final repo = FakeGateRepository()
      ..minVersionLimit = const MinVersion(minVersion: '9.9.9', reason: 'too old');
    await tester.pumpWidget(_gateApp(repo, const MinVersionPage()));
    await tester.pump();

    expect(find.text('9.9.9'), findsOneWidget);
    expect(find.text(AppInfo.version), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
