import 'package:flutter/foundation.dart';
import '../../model/station.dart';

abstract class WidgetSyncRepository implements Listenable {
  Future<void> ensureLocationRunning();
  Future<void> refreshStrongNotice({bool force = false});
  bool get myHasFix;
  double? get myLat;
  double? get myLng;
  String get myGrid;
  String get nextBeaconIn;
  List<Station> get stations;
  Set<String> get enabledSources;
  bool isUp(String src);
  bool get icomLanOn;
  String get icomLanModelId;
  String get myFullCall;
  int get packetsRx;
  int get packetsTx;
}
