import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/aprs_telemetry.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/map/station_detail.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeStationDetailRepository extends ChangeNotifier
    implements StationDetailRepository {
  @override
  List<Packet> packets = const [];

  @override
  AprsTelemetry? telemetryFor(String call) => null;

  @override
  List<Station> stations = const [];

  @override
  List<AprsMsg> messages = const [];

  @override
  List<ChatGroup> chatGroups = const [];

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool connected = false;

  @override
  Station? myStation;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  void focusOnMap(Station s) {}

  @override
  bool isSubscribedStation(String call) => false;

  @override
  bool toggleStationSubscription(String call) => false;

  @override
  void toggleFavorite(String call) {}

  @override
  void removeContact(String call) {}

  @override
  bool sendLocation(String to, double lat, double lng, {String? asStation}) =>
      false;

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      null;
}

void main() {
  testWidgets('StationDetail 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeStationDetailRepository();
    final station = Station(
      call: 'BV2AAA',
      symbol: '>',
      lat: 25.0,
      lng: 121.5,
      lastHeard: DateTime.now(),
    );
    await tester.pumpWidget(
      ListenableProvider<StationDetailRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: StationDetail(station: station)),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(StationDetail), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
