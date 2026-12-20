import '../../../../l10n/app_localizations.dart';
import '../../../../model/log_entry.dart';

class LinkEnvironment {
  const LinkEnvironment({
    required this.l10n,
    required this.log,
    required this.persist,
    required this.notify,
    required this.notifyRx,
    required this.reloadUi,
  });

  final AppLocalizations Function() l10n;

  final void Function(LogLevel level, String source, String message) log;

  final void Function() persist;

  final void Function() notify;

  final void Function() notifyRx;

  final void Function() reloadUi;
}
