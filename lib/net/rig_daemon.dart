import 'rig_daemon_base.dart';
export 'rig_daemon_base.dart';
import 'rig_daemon_stub.dart'
    if (dart.library.io) 'rig_daemon_io.dart' as impl;

RigDaemon createRigDaemon() => impl.createRigDaemon();
