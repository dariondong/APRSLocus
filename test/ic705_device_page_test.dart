import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/ic705_device_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/devices/ic705_device_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';

class FakeIc705DeviceRepository extends ChangeNotifier
    implements Ic705DeviceRepository {
  @override
  final AudioLink audio = AudioLink();

  @override
  final Set<String> enabledSources = <String>{};

  @override
  bool ensureRfConsent([VoidCallback? then]) {
    then?.call();
    return true;
  }

  @override
  bool get isIcomLanTxMsg => false;

  @override
  Future<void> toggleIcomLan(bool on) async {}

  @override
  Future<void> setTxIcomLan({bool forMsg = false}) async {}

  @override
  Future<void> toggleSource(String src, bool on) async {}

  @override
  void adoptDeviceLink(String src, bool up) {}

  @override
  Future<String?> guardDeviceConnect(String src) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Ic705DevicePage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeIc705DeviceRepository();
    final guide = FakeGuideRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<Ic705DeviceRepository>.value(value: repo),
          ListenableProvider<GuideRepository>.value(value: guide),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Ic705DevicePage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(Ic705DevicePage), findsOneWidget);
    expect(find.text('WLAN Radio Direct Link'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
    guide.dispose();
  });
}
