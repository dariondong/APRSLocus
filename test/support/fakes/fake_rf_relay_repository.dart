import 'package:aprslocus/domain/radio/rf_relay_controller.dart';
import 'package:aprslocus/domain/repositories/rf_relay_repository.dart';
import 'package:flutter/foundation.dart';

class FakeRfRelayRepository extends ChangeNotifier
    implements RfRelayRepository {
  final List<
      ({
        bool? digi,
        bool? ack,
        bool? feedback,
        Set<String>? calls,
        int? wideLimit,
      })> setRfOptionsCalls = [];

  @override
  String rfRelaySource = '';

  @override
  bool rfDigipeater = false;

  @override
  int rfWideLimit = 1;

  @override
  Set<String> rfForwardCalls = <String>{};

  @override
  bool rfAutoAck = false;

  @override
  bool rfFeedbackEnabled = false;

  @override
  RfStatus rfFeedback = RfStatus.idle;

  @override
  RfStatus rfMessageFeedback = RfStatus.idle;

  @override
  RfStatus rfRelayStatus = RfStatus.idle;

  @override
  String? rfFeedbackPeer;

  @override
  String? rfAckPeer;

  @override
  Map<String, int> rfRelayCounts = <String, int>{};

  @override
  String rfRelayLastDecision = '';

  @override
  bool rfRelayReady = false;

  void publish() => notifyListeners();

  @override
  void setRfRelaySource(String source) {
    rfRelaySource = source;
    notifyListeners();
  }

  @override
  void setRfOptions({
    bool? digi,
    bool? ack,
    bool? feedback,
    Set<String>? calls,
    int? wideLimit,
  }) {
    setRfOptionsCalls.add((
      digi: digi,
      ack: ack,
      feedback: feedback,
      calls: calls,
      wideLimit: wideLimit,
    ));
    if (digi != null) rfDigipeater = digi;
    if (ack != null) rfAutoAck = ack;
    if (feedback != null) rfFeedbackEnabled = feedback;
    if (calls != null) rfForwardCalls = calls;
    if (wideLimit != null) rfWideLimit = wideLimit;
    notifyListeners();
  }
}
