import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/platform/link_diag.dart';
import 'package:aprslocus/domain/repositories/link_test_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/diag.dart';
import 'package:aprslocus/ui/widgets/link_test_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeLinkTestRepository extends ChangeNotifier
    implements LinkTestRepository {
  final AudioLink audio = AudioLink();

  final TncLink tnc = TncLink();

  @override
  int get audioSampleRate => audio.config.afsk.sampleRate;

  @override
  Future<bool> tncSupported() => tnc.supported();

  @override
  Future<DiagItem> checkAudioPlatform(AppLocalizations l) =>
      LinkDiag.audioPlatform(l, audio);

  @override
  Future<DiagItem> checkAudioPermission(AppLocalizations l) =>
      LinkDiag.audioPermission(l, audio);

  @override
  Future<DiagItem> checkAudioCapture(AppLocalizations l) =>
      LinkDiag.audioCapture(l, audio);

  @override
  Future<DiagItem> checkAudioSpeaker(AppLocalizations l) =>
      LinkDiag.audioSpeaker(l, audio);

  @override
  bool connected = false;

  int sendCalls = 0;

  @override
  String? sendTestFrame() {
    sendCalls++;
    return null;
  }
}

Widget _app(LinkTestRepository repo, Widget home) {
  return ListenableProvider<LinkTestRepository>.value(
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
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('LinkTestCard 通过 provider 注入仓库后正常构建', (tester) async {
    final repo = FakeLinkTestRepository();
    await tester.pumpWidget(
      _app(
        repo,
        const Scaffold(
          body: SingleChildScrollView(
            child: LinkTestCard(source: LinkTestSource.tnc),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(LinkTestCard), findsOneWidget);
    expect(repo.sendCalls, 0);
    final button = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.byIcon(Icons.wifi_tethering_rounded),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(button.onPressed, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    repo.dispose();
  });
}
