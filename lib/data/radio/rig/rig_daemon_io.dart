import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../domain/radio/rig/rig_daemon_base.dart';
import 'rig_link_io.dart';

RigDaemon createRigDaemon() => RigDaemonIo();

class RigDaemonIo implements RigDaemon {
  Process? _p;
  String _exe = '';
  String _log = '';
  RigDaemonError _err = RigDaemonError.none;

  bool _external = false;

  final List<String> _lines = <String>[];

  static const int _maxLines = 12;

  static final RegExp _linesRe = RegExp(r'\r?\n');

  static final RegExp _portBusyRe = RegExp(
    r'Permission denied|Access is denied|Device or resource busy|'
    r'could not open|unable to open|open failed|port is busy|already in use|'
    r'cannot open (the )?(serial|COM)',
    caseSensitive: false,
  );

  @override
  bool get supported =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  bool get running => _p != null || _external;

  @override
  bool get reused => _external;

  @override
  String get exe => _exe;

  @override
  RigDaemonError get error => _err;

  @override
  String get log => _log;

  String get _exeName => Platform.isWindows ? 'rigctld.exe' : 'rigctld';

  @override
  Future<String> locate() async {
    if (_exe.isNotEmpty) return _exe;
    final here = File(Platform.resolvedExecutable).parent.path;
    final sep = Platform.pathSeparator;
    for (final dir in <String>['$here${sep}hamlib', '$here${sep}hamlib${sep}bin']) {
      final path = '$dir$sep$_exeName';
      if (await File(path).exists()) return _exe = path;
    }
    final found = await _which();
    return _exe = found;
  }

  Future<String> _which() async {
    try {
      final r = Platform.isWindows
          ? await Process.run('where', <String>['rigctld.exe'])
          : await Process.run('/bin/sh', <String>['-c', 'command -v rigctld']);
      if (r.exitCode != 0) return '';
      final lines = '${r.stdout}'.split(_linesRe);
      for (final l in lines) {
        final t = l.trim();
        if (t.isNotEmpty) return t;
      }
      return '';
    } catch (_) {
      return '';
    }
  }

  @override
  Future<bool> start(RigDaemonConfig cfg, {bool reuseExisting = false}) async {
    if (!supported) {
      _err = RigDaemonError.unsupported;
      return false;
    }
    if (cfg.model <= 0) {
      _err = RigDaemonError.noModel;
      return false;
    }
    await stop();
    _err = RigDaemonError.none;
    _lines.clear();
    _log = '';
    if (await _portOpen(cfg.host, cfg.port)) {
      if (reuseExisting) {
        final probe = RigIo();
        try {
          if (await probe.connect(cfg.host, cfg.port)) {
            final st = await probe.status();
            if (st != null) {
              _external = true;
              _err = RigDaemonError.none;
              _log = '复用已运行的 rigctld（${cfg.host}:${cfg.port}）';
              return true;
            }
          }
        } finally {
          probe.disconnect();
        }
      }
      _err = RigDaemonError.inUse;
      return false;
    }
    final path = await locate();
    if (path.isEmpty) {
      _err = RigDaemonError.noBinary;
      return false;
    }
    try {
      final p = await Process.start(
        path,
        rigctldArgs(cfg),
        workingDirectory: File(path).parent.path,
      );
      _p = p;
      const dec = Utf8Decoder(allowMalformed: true);
      p.stdout.transform(dec).listen(_push);
      p.stderr.transform(dec).listen(_push);
      unawaited(p.exitCode.then((int code) {
        if (!identical(_p, p)) return;
        _p = null;
        if (_err == RigDaemonError.none) _err = RigDaemonError.exited;
      }).catchError((Object _) {}));
    } catch (_) {
      _p = null;
      _err = RigDaemonError.startFailed;
      return false;
    }
    for (var i = 0; i < 40; i++) {
      if (await _portOpen(cfg.host, cfg.port)) return true;
      if (_p == null) {
        if (_err == RigDaemonError.none) _err = RigDaemonError.exited;
        return false;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    _err = RigDaemonError.timeout;
    await stop();
    return false;
  }

  @override
  Future<void> stop() async {
    if (_external) {
      _external = false;
      return;
    }
    final p = _p;
    _p = null;
    if (p == null) return;
    try {
      p.kill();
    } catch (_) {
    }
    try {
      await p.exitCode.timeout(const Duration(seconds: 2));
    } catch (_) {
    }
  }

  @override
  Future<List<RigModel>> listModels() async {
    final path = await locate();
    if (path.isEmpty) return const [];
    try {
      final r = await Process.run(
        path,
        <String>['-l'],
        workingDirectory: File(path).parent.path,
      );
      final text = '${r.stdout}\n${r.stderr}';
      final seen = <int>{};
      final out = <RigModel>[];
      for (final m in RegExp(r'^\s*(\d{1,5})\s+(.+?)\s*$', multiLine: true)
          .allMatches(text)) {
        final id = int.tryParse(m.group(1)!);
        final name = m.group(2)!.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (id == null || id <= 0 || name.isEmpty) continue;
        if (!seen.add(id)) continue;
        out.add(RigModel(id, name));
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<String>> listPorts() async {
    final out = <String>{};
    if (Platform.isWindows) {
      try {
        final r = await Process.run(
          'reg',
          <String>['query', r'HKLM\HARDWARE\DEVICEMAP\SERIALCOMM'],
        );
        for (final m in RegExp(r'(COM\d+)', caseSensitive: false)
            .allMatches('${r.stdout}')) {
          out.add(m.group(1)!.toUpperCase());
        }
      } catch (_) {}
    } else {
      Future<void> addDir(String dir, bool Function(String) pick) async {
        try {
          final d = Directory(dir);
          if (!await d.exists()) return;
          await for (final e in d.list()) {
            final name = e.path.split(Platform.pathSeparator).last;
            if (pick(name)) out.add(e.path);
          }
        } catch (_) {}
      }

      if (Platform.isLinux) {
        await addDir('/dev',
            (n) => n.startsWith('ttyUSB') || n.startsWith('ttyACM'));
        await addDir('/dev/serial/by-id', (_) => true);
      } else if (Platform.isMacOS) {
        await addDir('/dev',
            (n) => n.startsWith('cu.') || n.startsWith('tty.usb'));
      }
    }
    return out.toList()..sort();
  }

  Future<bool> _portOpen(String host, int port) async {
    try {
      final s = await Socket.connect(host, port,
          timeout: const Duration(milliseconds: 300));
      s.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _push(String chunk) {
    for (final raw in chunk.split(_linesRe)) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (_err == RigDaemonError.none && _portBusyRe.hasMatch(line)) {
        _err = RigDaemonError.portBusy;
      }
      _lines.add(line);
      while (_lines.length > _maxLines) {
        _lines.removeAt(0);
      }
    }
    _log = _lines.join('\n');
  }
}
