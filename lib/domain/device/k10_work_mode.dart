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
  twoWayGate,
  allFeatures;

  static const guided = [
    receive,
    messages,
    allFeatures,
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
    allFeatures,
  }.contains(this);

  bool get isGate => this == receiveGate || this == twoWayGate;

  bool get requiresWizard =>
      this == receive || sendsMessages || sendsAppBeacon;

  bool get sendsMessages => this == messages || this == allFeatures;
  bool get sendsAppBeacon => this == appBeacon || this == allFeatures;
  bool get digipeats => this == offlineDigi || this == allFeatures;
  bool get repliesToMessages => this == offlineAck || this == allFeatures;
  bool get forwardsRf => digipeats || repliesToMessages || this == twoWayGate;
}
