import '../../domain/services/subscription_host.dart';
import '../../l10n/app_localizations.dart';
import 'app_callbacks.dart';

class SubscriptionHostAdapter implements SubscriptionHost {
  SubscriptionHostAdapter({
    required this.fullCall,
    required this.isDisposed,
    required this.isResetting,
    required this.callbacks,
    required this.showNotification,
    required this.l10n,
  });

  final String Function() fullCall;
  final bool Function() isDisposed;
  final bool Function() isResetting;
  final AppCallbacks callbacks;
  final Future<void> Function(String title, String text, String id)
  showNotification;
  final AppLocalizations Function() l10n;

  @override
  String get myFullCall => fullCall();

  @override
  bool get disposed => isDisposed();

  @override
  bool get resetting => isResetting();

  @override
  void persist() => callbacks.persist();

  @override
  void notifyChanged() => callbacks.notify();

  @override
  void notifyRx() => callbacks.notifyRx();

  @override
  Future<void> showSubscriptionNotification(
    String title,
    String text,
    String id,
  ) => showNotification(title, text, id);

  @override
  String notifyMore(String count) => l10n().subsNotifyMore(count);

  @override
  String notifyTitle(String value) => l10n().subsNotifyTitle(value);
}
