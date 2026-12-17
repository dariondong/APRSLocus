import 'package:aprslocus/domain/repositories/k10_tx_repository.dart';
import 'package:flutter/foundation.dart';

class FakeK10TxRepository extends ChangeNotifier implements K10TxRepository {
  @override
  bool usingRf = false;

  @override
  bool rfBeaconEnabled = false;

  @override
  bool k10GlobalTxReady = false;

  @override
  bool k10ForwardArmed = false;

  @override
  int pendingK10AckCount = 0;

  @override
  int pendingK10TxCount = 0;

  @override
  bool igateActive = false;

  void setUsingRf(bool value) {
    usingRf = value;
    notifyListeners();
  }

  void publish() => notifyListeners();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
