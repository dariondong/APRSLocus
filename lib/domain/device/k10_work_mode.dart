enum K10WorkMode {
  custom,
  radio,
  bluetoothTnc,
  receive,
  messages,
  appBeacon,
  offlineDigi,
  offlineAck,
  receiveGate,
  twoWayGate;

  static const guided = [
    receive,
    messages,
    radio,
    appBeacon,
    offlineDigi,
    offlineAck,
    receiveGate,
    twoWayGate,
  ];

  bool get appTransmits => const {
    bluetoothTnc,
    messages,
    appBeacon,
    offlineDigi,
    offlineAck,
    twoWayGate,
  }.contains(this);

  bool get isGate => this == receiveGate || this == twoWayGate;

  bool get requiresWizard =>
      this == receive || this == messages || this == appBeacon;

  bool get forwardsRf =>
      this == offlineDigi || this == offlineAck || this == twoWayGate;
}
