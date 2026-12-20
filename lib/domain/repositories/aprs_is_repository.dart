import 'package:flutter/foundation.dart';
import '../radio/aprs/aprs_base.dart';
import '../radio/input_history.dart';

abstract class AprsIsRepository implements Listenable {
  AprsConnector get aprs;
  bool get aprsIsOn;
  bool get advChannels;
  String get connInfo;
  String get aprsStatusText;
  void setAprsStatusText(String v);
  int get statusIntervalSec;
  void setStatusIntervalSec(int v);
  String sendStatus();
  bool get connected;
  String get dataSourceMsg;
  List<String> get serverHistory;
  List<String> get packetSearchHistory;
  bool isUp(String src);
  void persist();
  Future<void> reconnect();
  void rememberInput(InputHistory which, String value);
  void forgetInput(InputHistory which, String value);
  void clearInputHistory(InputHistory which);
  void toggleSource(String src, bool on);
  void togglePosTx(String src);
  void setTxMsgSource(String src);
  bool posTxHas(String src);
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  });
}
