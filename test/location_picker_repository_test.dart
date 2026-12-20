import 'package:aprslocus/domain/repositories/location_picker_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/location_picker_page.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeLocationPickerRepository extends ChangeNotifier
    implements LocationPickerRepository {
  @override
  String mapType = 'gaode';

  @override
  String coordDatum = 'wgs84';

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool tileCacheOn = true;

  @override
  bool offlineOnly = false;

  @override
  List<Station> stations = const [];

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;
}

void main() {
  testWidgets('StationPickerSheet 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeLocationPickerRepository();
    await tester.pumpWidget(
      ListenableProvider<LocationPickerRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: StationPickerSheet()),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(StationPickerSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
