abstract interface class BeaconPort {
  bool get beaconEnabled;

  void setBeaconEnabled(bool value);

  void setBeaconArmed(bool value);

  void bumpBeaconsSent();
}
