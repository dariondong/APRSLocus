import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/domain/device/k10_work_mode.dart';
import 'package:aprslocus/domain/repositories/k10_usage_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/ui/scenes/devices/k10_usage_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeK10UsageRepository extends ChangeNotifier
    implements K10UsageRepository {
  @override
  final K10Link k10 = K10Link();

  @override
  String myFullCall = 'BV2AAA';

  @override
  String dataSourceMsg = 'aprsis';

  @override
  List<String> k10PresetBlockers(K10WorkMode mode) => const [];

  @override
  bool useK10ForMessages() => false;

  @override
  bool msgLinkUp = false;

  @override
  List<AprsMsg> messages = const [];

  @override
  bool igateEnabled = false;

  @override
  String rfRelaySource = 'tnc';

  @override
  bool igateActive = false;

  @override
  bool igateTwoWay = false;

  @override
  String? k10RadioCall;

  @override
  String k10Mode = 'radio';
}

void main() {
  testWidgets('K10TopologyPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeK10UsageRepository();
    await tester.pumpWidget(
      ListenableProvider<K10UsageRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const K10TopologyPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('K10 Pro link topology'), findsOneWidget);
    repo.dispose();
  });
}
