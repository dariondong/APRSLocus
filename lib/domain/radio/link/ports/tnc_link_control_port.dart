import '../../tnc/conn_phase.dart';
import 'link_controller_port.dart';

abstract interface class TncLinkControlPort implements LinkControllerPort {
  bool get usingTnc;

  bool get multiSource;

  bool get tncPkwdwplConflict;

  bool get beaconEnabled;

  int get reconnectAttempt;

  Future<void> preemptPkwdwpl();

  void emitSessionEnded(String src);

  void setConnStatus(ConnPhase phase, {String arg, int seconds});

  void noteConnected();

  void flushPendingTx();

  void scheduleReconnect();
}
