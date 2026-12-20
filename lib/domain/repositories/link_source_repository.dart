import 'package:flutter/foundation.dart';

import '../../model/ssid_remote.dart';
import '../../model/station.dart';

abstract class LinkSourceRepository implements Listenable {
  bool get connected;
  bool get connecting;
  bool get usingTnc;
  bool get usingAudio;
  bool get isIcomLanTx;
  bool get txSourceUp;
  bool get readOnlyMode;
  bool get usingRf;
  bool get anyLinkUp;
  bool get rxActive;
  String get rxSourceLabel;
  bool get passcodeInvalid;
  String get dataSource;
  Set<String> get enabledSources;
  String get dataSourceMsg;
  bool get multiSource;
  bool get advChannels;
  void setAdvChannels(bool v);
  bool isUp(String src);
  bool posTxHas(String src);
  void togglePosTx(String src);
  Future<void> toggleSource(String src, bool on);
  void setTxMsgSource(String src);
  List<Station> get myOtherSsidStations;
  bool sendSsidCommand(String call, SsidCmd cmd);
  Future<void> toggleConnect();
}
