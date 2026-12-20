abstract interface class RfRelayPort {
  void clearRfSession();

  void rfSessionEnded(String source);

  void noteRfTx(String raw);

  void noteK10Tx(String preview, {required String kind, required String info});

  void recordRfRelay(String event);

  int get rfEpoch;

  void clearK10Acks();

  void clearIgateDedupe();
}
