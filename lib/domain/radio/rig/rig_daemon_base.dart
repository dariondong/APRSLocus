library;

const int rigDefaultPort = 4532;

class RigDaemonConfig {
  final int model;

  final String device;

  final int baud;

  final int port;

  final String host;

  final String pttType;

  const RigDaemonConfig({
    required this.model,
    this.device = '',
    this.baud = 0,
    required this.port,
    this.host = '127.0.0.1',
    this.pttType = 'RIG',
  });
}

List<String> rigctldArgs(RigDaemonConfig c) {
  final args = <String>['-m', '${c.model}'];
  final dev = c.device.trim();
  if (dev.isNotEmpty) args.addAll(['-r', dev]);
  if (c.baud > 0) args.addAll(['-s', '${c.baud}']);
  final ptt = c.pttType.trim().toUpperCase();
  if (ptt.isNotEmpty && ptt != 'RIG') args.addAll(['-P', ptt]);
  args.addAll(['-t', '${c.port}', '-T', c.host]);
  args.add('-v');
  return args;
}

enum RigDaemonError {
  none,

  unsupported,

  noBinary,

  noModel,

  inUse,

  portBusy,

  exited,

  timeout,

  startFailed,
}

class RigModel {
  final int id;
  final String name;
  const RigModel(this.id, this.name);
}

abstract class RigDaemon {
  bool get supported;

  bool get running;

  bool get reused;

  String get exe;

  RigDaemonError get error;

  String get log;

  Future<String> locate();

  Future<bool> start(RigDaemonConfig cfg, {bool reuseExisting = false});

  Future<void> stop();

  Future<List<RigModel>> listModels();

  Future<List<String>> listPorts();
}
