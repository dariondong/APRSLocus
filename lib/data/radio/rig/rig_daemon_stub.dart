import '../../../domain/radio/rig/rig_daemon_base.dart';

RigDaemon createRigDaemon() => RigDaemonStub();

class RigDaemonStub implements RigDaemon {
  @override
  bool get supported => false;

  @override
  bool get running => false;

  @override
  String get exe => '';

  @override
  RigDaemonError get error => RigDaemonError.unsupported;

  @override
  String get log => '';

  @override
  Future<String> locate() async => '';

  @override
  Future<bool> start(RigDaemonConfig cfg, {bool reuseExisting = false}) async =>
      false;

  @override
  bool get reused => false;

  @override
  Future<void> stop() async {}

  @override
  Future<List<RigModel>> listModels() async => const [];

  @override
  Future<List<String>> listPorts() async => const [];
}
