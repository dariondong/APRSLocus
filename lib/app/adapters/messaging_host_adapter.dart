import 'dart:async';

import '../../domain/services/messaging_host.dart';
import '../../domain/station/station_coordinator.dart';
import '../../l10n/app_localizations.dart';

class MessagingHostAdapter implements MessagingHost {
  MessagingHostAdapter({
    required this.isAcnOn,
    required this.isAcnConnected,
    required this.isDisposed,
    required this.isResetting,
    required this.l10n,
    required this.ensureLocationRunning,
    required this.sendBeacon,
    required this.setBeaconEnabled,
  });

  final bool Function() isAcnOn;
  final bool Function() isAcnConnected;
  final bool Function() isDisposed;
  final bool Function() isResetting;
  final AppLocalizations Function() l10n;
  final Future<void> Function() ensureLocationRunning;
  final void Function() sendBeacon;
  final void Function(bool enabled) setBeaconEnabled;

  @override
  bool get acnConnected => isAcnOn() && isAcnConnected();

  @override
  bool get canSaveMessages => !isDisposed() && !isResetting();

  @override
  String get msgLocation => l10n().msgLocation;

  @override
  bool isValidCallsign(String call) => StationCoordinator.isValidCallsign(call);

  @override
  void onSsidActivate() {
    unawaited(ensureLocationRunning());
    sendBeacon();
  }

  @override
  void onSsidBeacon() => sendBeacon();

  @override
  void onSsidStop() => setBeaconEnabled(false);
}
