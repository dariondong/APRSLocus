import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../../model/diag.dart';

abstract class LinkTestRepository implements Listenable {
  int get audioSampleRate;
  Future<bool> tncSupported();
  Future<DiagItem> checkAudioPlatform(AppLocalizations l);
  Future<DiagItem> checkAudioPermission(AppLocalizations l);
  Future<DiagItem> checkAudioCapture(AppLocalizations l);
  Future<DiagItem> checkAudioSpeaker(AppLocalizations l);
  String? sendTestFrame();
  bool get connected;
}
