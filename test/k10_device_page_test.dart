import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/k10_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/devices/k10_device_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';
import 'support/k10_transport.dart';

class FakeK10DeviceRepository extends ChangeNotifier
    implements K10DeviceRepository {
  @override
  final K10Link k10 = K10Link(transport: K10TestTransport());

  @override
  String k10Mode = 'radio';

  @override
  void beginK10Connect() {}

  @override
  void adoptK10Link(bool up) {}

  @override
  Future<String?> guardDeviceConnect(String src) async => null;

  @override
  void reloadUi() {}

  @override
  String? deviceBoundBy(String? deviceId) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('K10DevicePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeK10DeviceRepository();
    final guide = FakeGuideRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<K10DeviceRepository>.value(value: repo),
          ListenableProvider<GuideRepository>.value(value: guide),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const K10DevicePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(K10DevicePage), findsOneWidget);
    expect(find.text('Quansheng UV-K10 Pro'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
    guide.dispose();
  });
}
