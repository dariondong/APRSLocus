import 'package:flutter/foundation.dart';
import '../radio/link/contracts/k10_link_contract.dart';

abstract class K10DeviceRepository implements Listenable {
  K10LinkContract get k10;
  String get k10Mode;
  void beginK10Connect();
  void adoptK10Link(bool up);
  Future<String?> guardDeviceConnect(String src);
  void reloadUi();
  String? deviceBoundBy(String? deviceId);
}
