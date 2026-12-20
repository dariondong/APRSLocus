import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/domain/repositories/device_links_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/scenes/map/map_rail.dart';
import 'package:aprslocus/ui/widgets/device_quick_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeDeviceLinksRepository extends ChangeNotifier
    implements DeviceLinksRepository {
  @override
  bool icomLanOn = false;

  @override
  bool audioOn = false;

  @override
  bool tncOn = false;

  @override
  bool k10On = false;

  @override
  bool pkwdwplOn = false;

  @override
  bool nmeaGpsOn = false;

  @override
  final AudioLink audio = AudioLink();

  @override
  final TncLink tnc = TncLink();

  @override
  final K10Link k10 = K10Link();

  @override
  final PkwdwplLink pkwdwpl = PkwdwplLink();

  @override
  final NmeaGpsLink nmeaGps = NmeaGpsLink();

  @override
  final BoxLink box = BoxLink();
}

Widget _app(DeviceLinksRepository repo) {
  return ListenableProvider<DeviceLinksRepository>.value(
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
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: deviceQuickChips(context),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('deviceQuickChips 通过 provider 注入仓库后正常构建', (tester) async {
    final repo = FakeDeviceLinksRepository();
    await tester.pumpWidget(_app(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MapRailItem), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });

  testWidgets('deviceQuickChips 在音频链路开启时生成快捷胶囊', (tester) async {
    final repo = FakeDeviceLinksRepository()
      ..audioOn = true
      ..audio.connected = true;
    await tester.pumpWidget(_app(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MapRailItem), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
