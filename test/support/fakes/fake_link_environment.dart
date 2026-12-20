import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/l10n/app_localizations_zh.dart';
import 'package:aprslocus/model/log_entry.dart';

class FakeLinkEnvironment {
  int persistCalls = 0;
  int notifyCalls = 0;
  int notifyRxCalls = 0;
  int reloadUiCalls = 0;
  final List<(LogLevel, String, String)> logs = [];

  AppLocalizations l10n() => AppLocalizationsZh();

  void log(LogLevel level, String source, String message) {
    logs.add((level, source, message));
  }

  void persist() => persistCalls++;

  void notify() => notifyCalls++;

  void notifyRx() => notifyRxCalls++;

  void reloadUi() => reloadUiCalls++;
}
