import 'package:aprslocus/domain/repositories/igate_repository.dart';
import 'package:flutter/foundation.dart';

class FakeIgateRepository extends ChangeNotifier implements IgateRepository {
  int resetStatsCalls = 0;

  @override
  bool igateEnabled = false;

  @override
  bool igateAllowOwn = false;

  @override
  bool igateTwoWay = false;

  @override
  bool igateActive = false;

  @override
  String igateIdleReason = '';

  @override
  int igateBlocked = 0;

  @override
  String igateLastReject = '';

  @override
  String igateLastRfReject = '';

  @override
  int igateGated = 0;

  @override
  int igateDupDropped = 0;

  @override
  int igateOwnDropped = 0;

  @override
  int igateRfSeen = 0;

  @override
  int igateToRf = 0;

  void publish() => notifyListeners();

  @override
  void setIgateEnabled(bool v) {
    igateEnabled = v;
    if (!v) igateTwoWay = false;
    notifyListeners();
  }

  @override
  void setIgateAllowOwn(bool v) {
    igateAllowOwn = v;
    notifyListeners();
  }

  @override
  void setIgateTwoWay(bool v) {
    igateTwoWay = v;
    if (v) igateEnabled = true;
    notifyListeners();
  }

  @override
  void resetIgateStats() {
    resetStatsCalls++;
    igateBlocked = 0;
    igateLastReject = '';
    igateLastRfReject = '';
    igateGated = 0;
    igateDupDropped = 0;
    igateOwnDropped = 0;
    igateRfSeen = 0;
    igateToRf = 0;
    notifyListeners();
  }
}
