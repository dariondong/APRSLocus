import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/domain/repositories/box_device_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/devices/box_device_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';
import 'support/k10_transport.dart';

class FakeBoxDeviceRepository extends ChangeNotifier
    implements BoxDeviceRepository {
  @override
  final BoxLink box = BoxLink(transport: K10TestTransport());

  @override
  bool myPositionReportable = false;

  @override
  double? myLat, myLng, myAlt, mySpeed, myCourse;

  @override
  void adoptBoxLink(bool up) {}

  @override
  Future<String?> guardDeviceConnect(String src) async => null;

  @override
  void reloadUi() {}

  @override
  String? deviceBoundBy(String? deviceId) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('BoxDevicePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeBoxDeviceRepository();
    final guide = FakeGuideRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<BoxDeviceRepository>.value(value: repo),
          ListenableProvider<GuideRepository>.value(value: guide),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const BoxDevicePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(BoxDevicePage), findsOneWidget);
    expect(find.text('APRSlocusBOX'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
    guide.dispose();
  });
}
