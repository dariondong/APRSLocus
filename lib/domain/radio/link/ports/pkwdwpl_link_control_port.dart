import '../../../../model/device/pkwdwpl_config.dart';
import '../../tnc/conn_phase.dart';
import 'link_controller_port.dart';

abstract interface class PkwdwplLinkControlPort implements LinkControllerPort {
  bool get tncPkwdwplConflict;

  String? get tncDeviceLabel;

  void setConnStatus(ConnPhase phase, {String arg});

  void noteConnected();
}

abstract interface class WaypointSinkPort {
  void add(PkwdwplFix fix);
}
