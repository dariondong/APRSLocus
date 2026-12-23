enum BeaconSendStatus {
  waitingFix,
  consentRequired,
  rejected,
  recordedLocally,
  submitted,
  queued,
}

class BeaconSendResult {
  const BeaconSendResult(this.status, {this.grid = '', this.heartRate});

  final BeaconSendStatus status;
  final String grid;
  final int? heartRate;
}
