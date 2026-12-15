import 'rig_link_base.dart';
export 'rig_link_base.dart';
import 'rig_link_stub.dart'
    if (dart.library.io) 'rig_link_io.dart' as impl;

RigLink createRigLink() => impl.createRigLink();
