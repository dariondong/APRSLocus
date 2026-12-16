import 'package:aprslocus/data/sources/agent_service.dart';
import 'package:aprslocus/domain/repositories/gate_repository.dart';
import 'package:aprslocus/domain/services/agent_host.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/agent.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/ui/scenes/agent/agent_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/fakes/fake_gate_repository.dart';

class FakeAgentHost implements AgentHost {
  int addListenerCalls = 0;
  int removeListenerCalls = 0;
  int sendMessageCalls = 0;
  int executeToolCalls = 0;
  final List<String> sent = [];
  final List<ChatGroup> groups = [];

  @override
  void addNewMessageListener(
      void Function(String src, String text, String? groupId) f) {
    addListenerCalls++;
  }

  @override
  void removeNewMessageListener(
      void Function(String src, String text, String? groupId) f) {
    removeListenerCalls++;
  }

  @override
  List<ChatGroup> get chatGroups => groups;

  @override
  String? sendMessage(String to, String text) {
    sendMessageCalls++;
    sent.add('$to:$text');
    return null;
  }

  @override
  Future<AgentToolOutcome> executeTool(
    String name,
    Map<String, dynamic> args, {
    required bool allowedSend,
    required bool allowedSettings,
    bool allowedNetwork = false,
  }) async {
    executeToolCalls++;
    return const AgentToolOutcome('ok');
  }
}

Widget _app(Widget home) {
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AgentService.instance.config.enabled = false;
  });

  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('AgentOverlay 通过 AgentHost 注册并在卸载时移除消息监听', (tester) async {
    final host = FakeAgentHost();
    await tester.pumpWidget(
      Provider<AgentHost>.value(
        value: host,
        child: _app(const Scaffold(body: AgentOverlay())),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(host.addListenerCalls, 1);
    expect(host.removeListenerCalls, 0);
    expect(host.sendMessageCalls, 0);
    expect(host.executeToolCalls, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(host.removeListenerCalls, 1);
  });

  testWidgets('AgentSettingsPage 通过 GateRepository 展示授权提示并响应状态', (tester) async {
    final repo = FakeGateRepository();
    await tester.pumpWidget(
      ListenableProvider<GateRepository>.value(
        value: repo,
        child: _app(const AgentSettingsPage()),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.agentSettings), findsOneWidget);
    expect(find.text(l10n.agentMode), findsOneWidget);
    expect(find.text(l10n.agentAuthHint), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(repo.setAgentEnabledCalls, 1);
    expect(repo.agentEnabled, isTrue);

    repo.agentAllowed = true;
    repo.notifyListeners();
    await tester.pump();
    expect(find.text(l10n.agentAuthHint), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
