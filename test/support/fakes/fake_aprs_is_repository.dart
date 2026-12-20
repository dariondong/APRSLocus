import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/domain/radio/input_history.dart';
import 'package:aprslocus/domain/repositories/aprs_is_repository.dart';
import 'package:flutter/foundation.dart';

class FakeAprsIsRepository extends ChangeNotifier implements AprsIsRepository {
  final List<String> remembered = [];
  final List<String> forgotten = [];
  int cleared = 0;

  void publish() => notifyListeners();

  @override
  final AprsConnector aprs = createAprs();

  @override
  bool aprsIsOn = false;

  @override
  bool advChannels = false;

  @override
  String connInfo = '';

  @override
  String aprsStatusText = '';

  int setAprsStatusTextCalls = 0;
  int sendStatusCalls = 0;

  @override
  int statusIntervalSec = 30;

  int setStatusIntervalSecCalls = 0;

  @override
  void setAprsStatusText(String v) {
    setAprsStatusTextCalls++;
    aprsStatusText = v;
    notifyListeners();
  }

  @override
  void setStatusIntervalSec(int v) {
    setStatusIntervalSecCalls++;
    statusIntervalSec = v;
    notifyListeners();
  }

  @override
  String sendStatus() {
    sendStatusCalls++;
    return '';
  }

  @override
  bool connected = false;

  @override
  String dataSourceMsg = 'aprsis';

  @override
  final List<String> serverHistory = [];

  @override
  final List<String> packetSearchHistory = [];

  @override
  bool isUp(String src) => false;

  @override
  Future<void> reconnect() async {}

  @override
  void rememberInput(InputHistory which, String value) {
    remembered.add(value);
    final v = value.trim();
    if (v.isEmpty) return;
    packetSearchHistory.remove(v);
    packetSearchHistory.insert(0, v);
    notifyListeners();
  }

  @override
  void forgetInput(InputHistory which, String value) {
    forgotten.add(value);
    if (packetSearchHistory.remove(value)) notifyListeners();
  }

  @override
  void clearInputHistory(InputHistory which) {
    cleared++;
    if (packetSearchHistory.isEmpty) return;
    packetSearchHistory.clear();
    notifyListeners();
  }

  @override
  void toggleSource(String src, bool on) {}

  @override
  void togglePosTx(String src) {}

  @override
  void setTxMsgSource(String src) {}

  @override
  bool posTxHas(String src) => false;

  @override
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    savedServerConfigs.add((server: server, port: port, passcode: passcode));
    aprs.server = server;
    aprs.port = port;
    aprs.passcode = passcode;
    persistCalls++;
    notifyListeners();
  }

  @override
  void persist() {
    persistCalls++;
  }

  final List<({String server, int port, String passcode})> savedServerConfigs =
      [];
  int persistCalls = 0;
}
