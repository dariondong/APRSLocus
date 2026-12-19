import '../../tnc/conn_phase.dart';
import 'link_controller_port.dart';

abstract interface class AudioLinkControlPort implements LinkControllerPort {
  bool get usingAudio;

  bool get multiSource;

  bool get beaconEnabled;

  int get reconnectAttempt;

  void emitSessionEnded(String src);

  void setConnStatus(ConnPhase phase, {String arg, int seconds});

  void noteConnected();

  void flushPendingTx();

  void scheduleReconnect();
}
