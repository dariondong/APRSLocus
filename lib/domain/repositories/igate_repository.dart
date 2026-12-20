import 'package:flutter/foundation.dart';

abstract class IgateRepository implements Listenable {
  bool get igateEnabled;
  void setIgateEnabled(bool v);
  bool get igateAllowOwn;
  void setIgateAllowOwn(bool v);
  bool get igateTwoWay;
  void setIgateTwoWay(bool v);
  bool get igateActive;
  String get igateIdleReason;
  int get igateBlocked;
  String get igateLastReject;
  String get igateLastRfReject;
  int get igateGated;
  int get igateDupDropped;
  int get igateOwnDropped;
  int get igateRfSeen;
  int get igateToRf;
  void resetIgateStats();
}
