import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/platform/link_diag.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/repositories/audio_device_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/repositories/link_test_repository.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/diag.dart';
import 'package:aprslocus/ui/scenes/devices/audio_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_guide_repository.dart';

class FakeAudioDeviceRepository extends ChangeNotifier
    implements AudioDeviceRepository {
  @override
  final AudioLink audio = AudioLink();

  @override
  String myCall = 'BV2AAA';

  @override
  String dataSource = 'aprsis';

  @override
  bool usingAudio = false;

  @override
  bool audioDeviceOn = false;

  @override
  bool isAudioDeviceTx = false;

  @override
  bool isAudioDeviceTxMsg = false;

  @override
  Future<void> toggleAudioDevice(bool on) async {}

  @override
  Future<void> setTxAudioDevice({bool forMsg = false}) async {}

  @override
  bool ensureRfConsent([VoidCallback? then]) => true;

  @override
  void adoptDeviceLink(String src, bool up) {}

  @override
  void reloadUi() {}

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {}
}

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

  @override
  String? sendTestFrame() => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AudioSettingsPage 通过 provider 注入仓库后可正常构建', (tester) async {
    final repo = FakeAudioDeviceRepository();
    final guide = FakeGuideRepository();
    final linkTest = FakeLinkTestRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<AudioDeviceRepository>.value(value: repo),
          ListenableProvider<GuideRepository>.value(value: guide),
          ListenableProvider<LinkTestRepository>.value(value: linkTest),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const AudioSettingsPage(),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(AudioSettingsPage), findsOneWidget);
    expect(find.text('Audio (soundcard TNC)'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    repo.dispose();
    guide.dispose();
    linkTest.dispose();
  });
}
