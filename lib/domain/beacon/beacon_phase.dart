const int beaconTurnGateSpeedKmh = 5;

class AutoReportResult {
  final bool on;
  final bool rfEnabled;

  const AutoReportResult({required this.on, required this.rfEnabled});
}

enum BeaconPhase {
  off,
  disconnected,
  rfDisabled,
  needConfirm,
  coarseFix,
  coarseForced,
  garmin,
  spp,
  waitingFix,
  counting,
  imminent,
}
