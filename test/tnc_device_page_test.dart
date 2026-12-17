import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/tnc_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/devices/tnc_device_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';
import 'support/k10_transport.dart';

class FakeTncDeviceRepository extends ChangeNotifier
    implements TncDeviceRepository {
  @override
  final TncLink tnc = TncLink(transport: K10TestTransport());

  @override
  final PkwdwplLink pkwdwpl = PkwdwplLink(transport: K10TestTransport());

  @override
  String myFullCall = 'BV2AAA';

  @override
  String txPath = '';

  @override
  bool ensureRfConsent([VoidCallback? then]) => true;

  @override
  void adoptDeviceLink(String src, bool up) {}

  @override
  Future<String?> guardDeviceConnect(String src) async => null;

  @override
  void reloadUi() {}

  @override
  String? deviceBoundBy(String? deviceId) => null;

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {}

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) => true;

  @override
  bool tncPkwdwplConflict = false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TncDevicePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeTncDeviceRepository();
    final guide = FakeGuideRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<TncDeviceRepository>.value(value: repo),
          ListenableProvider<GuideRepository>.value(value: guide),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const TncDevicePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(TncDevicePage), findsOneWidget);
    expect(find.text('TNC device & parameters'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
    guide.dispose();
  });
}
