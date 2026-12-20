import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/domain/radio/input_history.dart';
import 'package:aprslocus/domain/repositories/aprs_is_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/aprs_is_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeAprsIsRepository extends ChangeNotifier implements AprsIsRepository {
  @override
  final AprsConnector aprs = createAprs();

  @override
  bool aprsIsOn = false;

  @override
  bool advChannels = false;

  @override
  String connInfo = '';

  @override
  int statusIntervalSec = 30;

  @override
  void setStatusIntervalSec(int v) {
    statusIntervalSec = v;
  }

  @override
  bool connected = false;

  @override
  String dataSourceMsg = 'aprsis';

  @override
  final List<String> serverHistory = [];

  @override
  final List<String> packetSearchHistory = [];

  @override
  bool isUp(String src) => false;

  @override
  void persist() {}

  @override
  Future<void> reconnect() async {}

  @override
  void rememberInput(InputHistory which, String value) {}

  @override
  void forgetInput(InputHistory which, String value) {}

  @override
  void clearInputHistory(InputHistory which) {}

  @override
  void toggleSource(String src, bool on) {}

  @override
  void togglePosTx(String src) {}

  @override
  void setTxMsgSource(String src) {}

  @override
  bool posTxHas(String src) => false;

  @override
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('AprsIsServerPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeAprsIsRepository();
    await tester.pumpWidget(
      ListenableProvider<AprsIsRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const AprsIsServerPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(AprsIsServerPage), findsOneWidget);
    expect(find.text('APRS-IS server'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
