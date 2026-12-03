import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'rig_daemon_base.dart';
import 'rig_link_io.dart';

RigDaemon createRigDaemon() => RigDaemonIo();

/// 真起进程：本机一份 rigctld，TCP 那一头由 `RigIo` 连。
///
/// 找程序的顺序：安装包自带 → 系统 PATH。Windows 安装包里带的是官方 w64 包
/// 里的 `rigctld.exe` 与它要的两个 DLL（CI 取、按官方 SHA256 校验，见
/// `.github/workflows/build-release.yml` 的「Bundle Hamlib rigctld」）。
/// Linux / macOS 没有官方二进制，退回系统的 `rigctld`。
///
/// 一处刻意的取舍：**端口已被占用就直接报错**，不硬起。上一次的 rigctld 还
/// 活着时，新进程会 bind 失败并立刻退出，而我们这边一看端口能连上就会以为
/// 「起好了」——那其实是连到了旧的那个，型号和串口都是旧的。
class RigDaemonIo implements RigDaemon {
  Process? _p;
  String _exe = '';
  String _log = '';
  RigDaemonError _err = RigDaemonError.none;

  /// true = 端口上已经有一份 rigctld，我们只是连过去，不拥有它。
  bool _external = false;

  /// rigctld 输出的最后几行，界面与日志里都用它。
  final List<String> _lines = <String>[];

  static const int _maxLines = 12;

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

  /// 可执行文件名：Windows 要带 `.exe`，否则 `Process.start` 报找不到文件。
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

  /// PATH 里那一个。找不到返回空串（`which` 的退出码非 0 也算找不到）。
  Future<String> _which() async {
    try {
      final r = Platform.isWindows
          ? await Process.run('where', <String>['rigctld.exe'])
          : await Process.run('/bin/sh', <String>['-c', 'command -v rigctld']);
      if (r.exitCode != 0) return '';
      final lines = '${r.stdout}'.split(RegExp(r'\r?\n'));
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
        // 端口上已经有服务：先确认它真的是 rigctld，能回一条状态。
        // 直接复用比再起一个去抢同一个 COM 口可靠得多。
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
    // 起好之后端口还得能连上：rigctld 打开串口要几百毫秒，有的型号更久。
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
      // 已经自己退了：kill 会抛，这里不必管。
    }
    try {
      await p.exitCode.timeout(const Duration(seconds: 2));
    } catch (_) {
      // 两秒还没退就别等了：进程句柄已经交给系统回收。
    }
  }

  /// `rigctld -l`：让 hamlib 自己报型号表，避免手抄编号。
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
      // 大致是 `1  Hamlib  Dummy  0.0  Beta`；只认「行首数字 + 名字」。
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

  /// 本机串口：Windows 查注册表，Linux / macOS 列 /dev。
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

  /// 端口能不能连上（只开一下就走，不往电台发任何命令）。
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
    for (final raw in chunk.split(RegExp(r'\r?\n'))) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      // 串口被别的程序占着时，rigctld 通常只会打印一行 "Permission denied"
      // 或 "Device or resource busy"。单靠 exited 看不出根因，单独标出来。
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
