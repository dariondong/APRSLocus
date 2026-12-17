import 'package:aprslocus/domain/repositories/adif_export_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/adif.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/tracker/export_adif_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeAdifExportRepository extends ChangeNotifier
    implements AdifExportRepository {
  AdifOptions _opts = const AdifOptions();
  AdifOptions? lastSet;

  @override
  AdifOptions get adifOptions => _opts;

  @override
  void setAdifOptions(AdifOptions o) {
    _opts = o;
    lastSet = o;
  }

  @override
  List<AprsMsg> get messages => [];

  @override
  List<ChatGroup> get chatGroups => [];

  @override
  List<Station> get stations => [];
}

Widget _app(AdifExportRepository repo) {
  return ListenableProvider<AdifExportRepository>.value(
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
      home: const ExportAdifPage(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ExportAdifPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeAdifExportRepository();
    await tester.pumpWidget(_app(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ExportAdifPage), findsOneWidget);
    expect(find.text('Export ADIF'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
