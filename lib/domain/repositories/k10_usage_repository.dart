import 'package:flutter/foundation.dart';
import '../radio/link/contracts/k10_link_contract.dart';
import '../../model/aprs_message.dart';
import '../device/k10_work_mode.dart';

abstract class K10UsageRepository implements Listenable {
  K10LinkContract get k10;
  String get myFullCall;
  String? get k10RadioCall;
  String get k10Mode;
  String get dataSourceMsg;
  List<String> k10PresetBlockers(K10WorkMode mode);
  bool useK10ForMessages();
  bool get msgLinkUp;
  List<AprsMsg> get messages;
  bool get igateEnabled;
  String get rfRelaySource;
  bool get igateActive;
  bool get igateTwoWay;
}
