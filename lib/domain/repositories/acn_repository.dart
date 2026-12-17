import 'package:flutter/foundation.dart';
import '../../model/acn.dart';

abstract class AcnRepository implements Listenable {
  bool get acnOn;
  bool get acnConnected;
  bool get acnSyncing;
  bool get advChannels;
  int get acnRx;
  String get acnServer;
  set acnServer(String v);
  int get acnPort;
  set acnPort(int v);
  int get acnHttpPort;
  set acnHttpPort(int v);
  String get acnPasscode;
  set acnPasscode(String v);
  String get acnAccount;
  set acnAccount(String v);
  String get acnPassword;
  set acnPassword(String v);
  String? get acnLogin;
  AcnInfo? get acnInfo;
  AcnSyncResult? get acnLast;
  String get dataSourceMsg;
  bool get cloudSyncOn;
  Future<void> fetchAcnInfo();
  Future<void> reconnectAcn();
  void setAcnOn(bool v);
  void persist();
  void notifyChanged();
  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]);
  bool posTxHas(String src);
  void togglePosTx(String src);
  void setTxMsgSource(String src);
  Future<AcnSyncResult> syncAcnStations();
  void applyAcnServerConfig({
    required String server,
    required int port,
    required String passcode,
  });
}
