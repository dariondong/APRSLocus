import 'package:flutter/foundation.dart';

import '../radio/rf_relay_controller.dart';

abstract class RfRelayRepository implements Listenable {
  String get rfRelaySource;
  void setRfRelaySource(String source);
  bool get rfDigipeater;
  int get rfWideLimit;
  Set<String> get rfForwardCalls;
  bool get rfAutoAck;
  bool get rfFeedbackEnabled;
  RfStatus get rfFeedback;
  RfStatus get rfMessageFeedback;
  RfStatus get rfRelayStatus;
  String? get rfFeedbackPeer;
  String? get rfAckPeer;
  Map<String, int> get rfRelayCounts;
  String get rfRelayLastDecision;
  bool get rfRelayReady;
  void setRfOptions({
    bool? digi,
    bool? ack,
    bool? feedback,
    Set<String>? calls,
    int? wideLimit,
  });
}
