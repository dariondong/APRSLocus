import 'package:aprslocus/domain/repositories/link_source_repository.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter/foundation.dart';

class FakeLinkSourceRepository extends ChangeNotifier
    implements LinkSourceRepository {
  int toggleCalls = 0;
  final Set<String> upSources = <String>{};
  final Set<String> posTxSources = <String>{};
  final List<String> toggledPosTx = <String>[];
  final List<({String src, bool on})> toggleSourceCalls =
      <({String src, bool on})>[];
  final List<String> setTxMsgSourceCalls = <String>[];
  final List<({String call, SsidCmd cmd})> ssidCommands =
      <({String call, SsidCmd cmd})>[];
  bool ssidCommandResult = true;

  void publish() => notifyListeners();

  @override
  bool connected = false;

  @override
  bool connecting = false;

  @override
  bool usingTnc = false;

  @override
  bool usingAudio = false;

  @override
  bool isIcomLanTx = false;

  @override
  bool txSourceUp = false;

  @override
  bool readOnlyMode = false;

  @override
  bool usingRf = false;

  @override
  bool anyLinkUp = false;

  @override
  bool rxActive = false;

  @override
  String rxSourceLabel = '—';

  @override
  bool passcodeInvalid = false;

  @override
  String dataSource = 'aprsis';

  @override
  final Set<String> enabledSources = <String>{};

  @override
  String dataSourceMsg = 'aprsis';

  @override
  bool get multiSource => enabledSources.length > 1;

  @override
  bool advChannels = false;

  @override
  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    notifyListeners();
  }

  @override
  bool isUp(String src) => upSources.contains(src);

  @override
  bool posTxHas(String src) => posTxSources.contains(src);

  @override
  void togglePosTx(String src) {
    toggledPosTx.add(src);
    if (!posTxSources.remove(src)) posTxSources.add(src);
    notifyListeners();
  }

  @override
  Future<void> toggleSource(String src, bool on) async {
    toggleSourceCalls.add((src: src, on: on));
    if (on) {
      enabledSources.add(src);
    } else {
      enabledSources.remove(src);
    }
    notifyListeners();
  }

  @override
  void setTxMsgSource(String src) {
    setTxMsgSourceCalls.add(src);
    dataSourceMsg = src;
    notifyListeners();
  }

  @override
  List<Station> myOtherSsidStations = <Station>[];

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) {
    ssidCommands.add((call: call, cmd: cmd));
    return ssidCommandResult;
  }

  @override
  Future<void> toggleConnect() async {
    toggleCalls++;
    connected = !connected;
    notifyListeners();
  }
}
