import 'package:aprslocus/domain/repositories/acn_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/acn.dart';
import 'package:aprslocus/ui/scenes/devices/acn_link_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeAcnRepository extends ChangeNotifier implements AcnRepository {
  @override
  bool acnOn = false;

  @override
  bool acnConnected = false;

  @override
  bool acnSyncing = false;

  @override
  bool advChannels = false;

  @override
  int acnRx = 0;

  @override
  String acnServer = '';

  @override
  int acnPort = 0;

  @override
  int acnHttpPort = 0;

  @override
  String acnPasscode = '';

  @override
  String acnAccount = '';

  @override
  String acnPassword = '';

  @override
  String? acnLogin;

  @override
  AcnInfo? acnInfo;

  @override
  AcnSyncResult? acnLast;

  @override
  String dataSourceMsg = 'aprsis';

  @override
  bool cloudSyncOn = false;

  @override
  Future<void> fetchAcnInfo() async {}

  @override
  Future<void> reconnectAcn() async {}

  @override
  void setAcnOn(bool v) => acnOn = v;

  @override
  void applyAcnServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    acnServer = server;
    acnPort = port;
    acnPasscode = passcode;
  }

  @override
  void persist() {}

  @override
  void notifyChanged() {}

  @override
  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) {}

  @override
  bool posTxHas(String src) => false;

  @override
  void togglePosTx(String src) {}

  @override
  void setTxMsgSource(String src) {}

  @override
  Future<AcnSyncResult> syncAcnStations() async =>
      const AcnSyncResult(added: 0, total: 0);
}

void main() {
  testWidgets('AcnLinkPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeAcnRepository();
    await tester.pumpWidget(
      ListenableProvider<AcnRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const AcnLinkPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(AcnLinkPage), findsOneWidget);
    expect(find.text('APRSNETCN SERVER'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
