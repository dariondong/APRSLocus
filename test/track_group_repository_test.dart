import 'package:aprslocus/domain/repositories/track_group_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/tracker/track_groups_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeTrackGroupRepository extends ChangeNotifier
    implements TrackGroupRepository {
  @override
  List<ChatGroup> get chatGroups => [];

  @override
  List<Station> get stations => [];

  @override
  bool stationAllowedFor(Station s) => false;

  @override
  String get myFullCall => 'BV2AAA';

  @override
  String get myCall => 'BV2AAA';
}

Widget _app(TrackGroupRepository repo) {
  return ListenableProvider<TrackGroupRepository>.value(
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
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showTrackGroupPicker(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('showTrackGroupPicker 通过 provider 注入仓库后打开跟踪组面板', (tester) async {
    final repo = FakeTrackGroupRepository();
    await tester.pumpWidget(_app(repo));
    await tester.pump();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
