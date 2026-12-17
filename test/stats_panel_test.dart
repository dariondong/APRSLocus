import 'package:aprslocus/domain/repositories/station_stats_repository.dart';
import 'package:aprslocus/model/station_filter.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/widgets/stats_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeStationStatsRepository extends ChangeNotifier
    implements StationStatsRepository {
  @override
  int stationsVersion = 0;

  @override
  int packetsRx = 0;

  @override
  int packetsTx = 0;

  @override
  int rxPerMin = 0;

  @override
  bool receiveOthers = false;

  @override
  List<String> receiveCountries = const [];

  @override
  void setReceiveCountries(List<String> countries) {}

  @override
  void setReceiveOthers(bool v) => receiveOthers = v;

  @override
  List<Station> stations = const [];

  @override
  List<Packet> packets = const [];

  @override
  bool stationAllowedFor(Station s) => true;

  @override
  bool myHasFix = false;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  bool connected = false;

  @override
  int maxStations = 100;

  @override
  int maxPackets = 2000;

  @override
  int packetsPerMin = 0;

  @override
  Stream<int> get stationsStream => const Stream<int>.empty();

  @override
  int online = 0;

  @override
  int moving = 0;

  @override
  int stoppedCount = 0;

  @override
  StationFilter stationFilter = const StationFilter();

  @override
  void setStationFilter(StationFilter f) {
    stationFilter = f;
    notifyListeners();
  }

  @override
  String stationSort = 'call';

  @override
  void setStationSort(String v) {
    stationSort = v;
    notifyListeners();
  }

  @override
  bool addManualStation(String call) => true;

  @override
  bool isRfHeard(Station s) => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('StationStatsPanel 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeStationStatsRepository();
    await tester.pumpWidget(
      ListenableProvider<StationStatsRepository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: StationStatsPanel()),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(StationStatsPanel), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
  });
}
