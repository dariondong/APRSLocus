import '../../tnc/conn_phase.dart';

abstract interface class PacketTxStatusPort {
  bool get connected;

  void setConnPhase(ConnPhase phase, {String arg = '', int seconds = 0});

  void updateNotification();
}
