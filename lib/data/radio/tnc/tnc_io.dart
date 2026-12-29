import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import '../../platform/serial_win32.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

import '../../../domain/radio/tnc/tnc_base.dart';
import 'tnc_stub.dart' show TncStub;

TncTransport createTncTransport() {
  if (kIsWeb) return TncDesktopSerial();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return TncAutoTransport(
        bluetooth: TncNativeBluetooth(),
        ble: TncNativeBle(),
        k10Plugin: defaultTargetPlatform == TargetPlatform.android
            ? TncNativeBle(channel: 'com.aprslocus/kissk10ble')
            : null,
        usb: TncNativeUsb(),
      );
    default:
      return TncDesktopSerial();
  }
}

TncTransport createPkwdwplTransport() {
  if (kIsWeb) return TncDesktopSerial();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return TncNativeBluetooth(
        methodChannel: 'com.aprslocus/pkwdwpl',
        eventChannel: 'com.aprslocus/pkwdwpl_events',
      );
    default:
      return TncDesktopSerial();
  }
}

TncTransport createBoxTransport() {
  if (kIsWeb) return TncDesktopSerial();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return TncAutoTransport(
        bluetooth: TncNativeBluetooth(
          methodChannel: 'com.aprslocus/box',
          eventChannel: 'com.aprslocus/box_events',
        ),
        ble: TncNativeBle(channel: 'com.aprslocus/blebox'),
        usb: TncNativeUsb(),
      );
    default:
      return TncDesktopSerial();
  }
}

TncTransport createK10Transport() {
  if (kIsWeb) return TncStub();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return TncAutoTransport(
        ble: TncNativeBle(
          channel: 'com.aprslocus/k10ble',
          wholeFrameWriteAcks: true,
        ),
        usb: TncNativeUsb(channel: 'com.aprslocus/k10usb'),
      );
    case TargetPlatform.linux:
    case TargetPlatform.windows:
      return TncDesktopSerial(k10Only: true);
    default:
      return TncStub();
  }
}

Future<void> holdK10TransportForReconnect(
  TncTransport transport,
  bool hold,
) async {
  if (transport case TncAutoTransport(ble: final TncNativeBle ble)) {
    await ble.holdForReconnect(hold);
  }
}

Future<List<TncDevice>> listK10Devices(
  TncTransport transport, {
  bool usbOnly = false,
}) async {
  if (usbOnly && transport is TncAutoTransport)
    return transport.usb.listDevices();
  final devices = await transport.listDevices();
  return usbOnly
      ? devices.where((device) => device.needsBaud).toList()
      : devices;
}

TncTransport createGpsTransport() {
  if (kIsWeb) return TncDesktopSerial();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return TncAutoTransport(
        bluetooth: TncNativeBluetooth(
          methodChannel: 'com.aprslocus/gps',
          eventChannel: 'com.aprslocus/gps_events',
        ),
        k10Plugin: TncNativeBle(channel: 'com.aprslocus/gpsble'),
        usb: TncStub(),
      );
    case TargetPlatform.iOS:
      return TncNativeBluetooth(
        methodChannel: 'com.aprslocus/gps',
        eventChannel: 'com.aprslocus/gps_events',
      );
    default:
      return TncDesktopSerial();
  }
}

class TncNativeBluetooth implements TncTransport {
  final MethodChannel _ch;
  final EventChannel _ev;

  TncNativeBluetooth({
    String methodChannel = 'com.aprslocus/tnc',
    String eventChannel = 'com.aprslocus/tnc_events',
  }) : _ch = MethodChannel(methodChannel),
       _ev = EventChannel(eventChannel);

  StreamSubscription<dynamic>? _sub;

  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  bool _probed = false;
  bool _supported = false;

  @override
  Future<bool> get supported async {
    if (_probed) return _supported;
    _probed = true;
    try {
      _supported = await _ch.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      _supported = false;
    } catch (_) {
      _supported = false;
    }
    return _supported;
  }

  static StreamSubscription<dynamic> wireEvents(
    Stream<dynamic> stream, {
    required void Function(List<int> bytes) onBytes,
    required void Function() onClosed,
    required void Function(String status) onStatus,
    required void Function(int size) onTxAck,
    required void Function(String reason) onTxFailed,
  }) {
    return stream.listen(
      (event) {
        if (event is! Map) return;
        final type = event['type']?.toString();
        if (type == 'bytes') {
          final raw = event['data'];
          if (raw is Uint8List) {
            onBytes(raw);
          } else if (raw is List) {
            onBytes(raw.whereType<num>().map((n) => n.toInt()).toList());
          }
          return;
        }
        if (type == 'txok') {
          final n = (event['size'] as num?)?.toInt() ?? 0;
          onTxAck(n);
          return;
        }
        if (type == 'txfail') {
          onTxFailed(event['message']?.toString() ?? 'tx-failed');
          return;
        }
        if (type == 'state') {
          final s = event['state']?.toString() ?? '';
          if (s == 'closed') {
            final detail = event['detail'];
            if (detail is String && detail.isNotEmpty) onStatus(detail);
            onClosed();
          } else if (s.isNotEmpty) {
            onStatus(s);
          }
        }
      },
      onError: (Object e) {
        onStatus('$e');
        onClosed();
      },
    );
  }

  void _listen() {
    _sub ??= TncNativeBluetooth.wireEvents(
      _ev.receiveBroadcastStream(),
      onBytes: (b) => onBytes?.call(b),
      onClosed: () {
        connected = false;
        onClosed?.call();
      },
      onStatus: (s) => onStatus?.call(s),
      onTxAck: (n) => onTxAck?.call(n),
      onTxFailed: (r) => onTxFailed?.call(r),
    );
  }

  @override
  Future<List<TncDevice>> listDevices() async {
    if (!await supported) return const [];
    try {
      final raw = await _ch.invokeMethod<List<dynamic>>('listBondedDevices');
      final out = <TncDevice>[];
      for (final it in raw ?? const []) {
        final d = TncDevice.fromJson(it);
        if (d != null) out.add(d);
      }
      return out;
    } catch (e) {
      onStatus?.call('$e');
      return const [];
    }
  }

  @override
  Future<String?> connect(TncDevice device) async {
    if (!await supported) return 'unsupported';
    try {
      _listen();
      await _ch
          .invokeMethod<bool>('connect', {'address': device.id})
          .timeout(const Duration(seconds: 20));
      connected = true;
      return null;
    } on TimeoutException {
      connected = false;
      unawaited(disconnect());
      return 'connect-timeout';
    } on PlatformException catch (e) {
      connected = false;
      return e.message ?? e.code;
    } catch (e) {
      connected = false;
      return '$e';
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _ch.invokeMethod<bool>('disconnect');
    } catch (_) {}
    connected = false;
  }

  @override
  void send(Uint8List bytes) {
    if (!connected) return;
    _ch.invokeMethod<bool>('send', {'data': bytes}).catchError((Object e) {
      onStatus?.call('$e');
      onTxFailed?.call('$e');
      return false;
    });
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      return await _ch.invokeMethod<bool>('requestPermissions') ?? false;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}

class TncNativeBle implements TncTransport, TncFrameWriteAcks {
  TncNativeBle({
    String channel = 'com.aprslocus/bletnc',
    this.wholeFrameWriteAcks = false,
  }) : _ch = MethodChannel(channel),
       _ev = EventChannel('${channel}_events');

  final MethodChannel _ch;
  final EventChannel _ev;
  @override
  final bool wholeFrameWriteAcks;

  Future<void> holdForReconnect(bool hold) async {
    try {
      await _ch.invokeMethod<void>('holdForReconnect', hold);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  StreamSubscription<dynamic>? _sub;
  String? _connectedAddress;

  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  bool _probed = false;
  bool _supported = false;

  @override
  Future<bool> get supported async {
    if (_probed) return _supported;
    _probed = true;
    try {
      _supported = await _ch.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      _supported = false;
    } catch (_) {
      _supported = false;
    }
    return _supported;
  }

  void _listen() {
    _sub ??= TncNativeBluetooth.wireEvents(
      _ev.receiveBroadcastStream(),
      onBytes: (b) => onBytes?.call(b),
      onClosed: () {
        connected = false;
        _connectedAddress = null;
        onClosed?.call();
      },
      onStatus: (s) => onStatus?.call(s),
      onTxAck: (n) => onTxAck?.call(n),
      onTxFailed: (r) => onTxFailed?.call(r),
    );
  }

  @override
  Future<List<TncDevice>> listDevices() async {
    if (!await supported) return const [];
    try {
      final raw = await _ch.invokeMethod<List<dynamic>>('scanDevices');
      final out = <TncDevice>[];
      for (final it in raw ?? const []) {
        final d = TncDevice.fromJson(it);
        if (d != null) out.add(d);
      }
      return out;
    } catch (e) {
      onStatus?.call('$e');
      return const [];
    }
  }

  @override
  Future<String?> connect(TncDevice device) async {
    if (!await supported) return 'unsupported';
    try {
      _listen();
      await _ch
          .invokeMethod<bool>('connect', {'address': device.id})
          .timeout(const Duration(seconds: 25));
      _connectedAddress = device.id;
      connected = true;
      return null;
    } on TimeoutException {
      connected = false;
      unawaited(disconnect());
      return 'connect-timeout';
    } on PlatformException catch (e) {
      connected = false;
      return e.message ?? e.code;
    } catch (e) {
      connected = false;
      return '$e';
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _ch.invokeMethod<bool>('disconnect');
    } catch (_) {}
    connected = false;
    _connectedAddress = null;
  }

  @override
  void send(Uint8List bytes) {
    if (!connected || _connectedAddress == null) return;
    _ch
        .invokeMethod<bool>('send', {
          'data': bytes,
          'expectedAddress': _connectedAddress,
        })
        .catchError((Object e) {
          onStatus?.call('$e');
          onTxFailed?.call('$e');
          return false;
        });
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      return await _ch.invokeMethod<bool>('requestPermissions') ?? false;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}

class TncDesktopSerial implements TncTransport {
  TncDesktopSerial({this.k10Only = false});

  final bool k10Only;
  RandomAccessFile? _read;
  RandomAccessFile? _write;

  Win32Serial? _win;
  Win32Serial? _winTx;
  bool _closing = false;

  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  @override
  Future<bool> get supported async => !kIsWeb;

  @override
  Future<bool> requestPermissions() async => true;

  static const List<String> _ttyGlobs = [
    '/dev/ttyUSB',
    '/dev/ttyACM',
    '/dev/tty.usbserial',
    '/dev/tty.SLAB_USBtoUART',
    '/dev/tty.wchusbserial',
    '/dev/tty.usbmodem',
    '/dev/ttyAMA',
  ];

  @override
  Future<List<TncDevice>> listDevices() async {
    final out = <TncDevice>[];
    if (defaultTargetPlatform == TargetPlatform.windows) {
      out.addAll(await _listWindowsComPorts());
      return out;
    }
    if (Platform.isLinux && k10Only) {
      try {
        await for (final entry in Directory(
          '/sys/class/tty',
        ).list(followLinks: false)) {
          final name = entry.path.split('/').last;
          if (!name.startsWith('ttyACM')) continue;
          final port = '/dev/$name';
          if (await File(port).exists() && await _isK10LinuxPort(port)) {
            out.add(
              TncDevice(id: port, name: 'UV-K10 Pro USB', kind: 'serial'),
            );
          }
        }
      } on FileSystemException catch (error) {
        onStatus?.call('$error');
      }
      return out;
    }
    for (final prefix in _ttyGlobs) {
      for (var i = 0; i < 8; i++) {
        final path = '$prefix$i';
        try {
          if (await File(path).exists() &&
              (!Platform.isLinux || !await _isK10LinuxPort(path))) {
            out.add(
              TncDevice(id: path, name: path.split('/').last, kind: 'serial'),
            );
          }
        } catch (_) {}
      }
    }
    return out;
  }

  static Future<bool> _isK10LinuxPort(String port) async {
    if (!RegExp(r'^/dev/ttyACM\d+$').hasMatch(port)) return false;
    try {
      final tty = port.split('/').last;
      var directory = Directory(
        await Link('/sys/class/tty/$tty/device').resolveSymbolicLinks(),
      );
      while (directory.path.startsWith('/sys/devices/')) {
        final vendor = File('${directory.path}/idVendor');
        if (await vendor.exists()) {
          final product = await File(
            '${directory.path}/idProduct',
          ).readAsString();
          return (await vendor.readAsString()).trim() == '36b7' &&
              product.trim() == '0001';
        }
        directory = directory.parent;
      }
    } on FileSystemException {
      return false;
    }
    return false;
  }

  Future<List<TncDevice>> _listWindowsComPorts() async {
    final k10Ports = <String>{};
    try {
      final r = await Process.run('powershell', [
        '-NoProfile',
        '-Command',
        r'''
Get-CimInstance Win32_PnPEntity | ForEach-Object {
  if ($_.PNPDeviceID -match '^USB\\VID_36B7&PID_0001(?:&|\\)') {
    $port = if ($_.Name -match '\((COM\d+)\)') { $Matches[1] } else {
      $key = 'HKLM:\SYSTEM\CurrentControlSet\Enum\' + $_.PNPDeviceID + '\Device Parameters'
      (Get-ItemProperty -LiteralPath $key -Name PortName -ErrorAction SilentlyContinue).PortName
    }
    if ($port -match '^COM\d+$') { "K10:$port" }
  } elseif ($_.Name -match '\(COM\d+\)') {
    $_.Name
  }
}
''',
      ]);
      if (r.exitCode == 0) {
        final out = <TncDevice>[];
        final re = RegExp(r'\((COM\d+)\)');
        for (final rawLine in '${r.stdout}'.split('\n')) {
          final line = rawLine.trim();
          if (line.startsWith('K10:')) {
            k10Ports.add(line.substring(4).toUpperCase());
            continue;
          }
          final m = re.firstMatch(line);
          if (m == null) continue;
          final id = m.group(1)!;
          final name = line.replaceAll(re, '').trim();
          out.add(TncDevice(id: id, name: name, kind: 'serial'));
        }
        if (k10Only) {
          return [
            for (final id in k10Ports)
              TncDevice(id: id, name: 'UV-K10 Pro USB', kind: 'serial'),
          ];
        }
        if (out.isNotEmpty) return out;
      }
    } catch (_) {}
    if (k10Only) return const [];
    try {
      final r = await Process.run('mode', const []);
      final re = RegExp(r'\b(COM\d+):', caseSensitive: false);
      final out = <TncDevice>[];
      final seen = <String>{};
      for (final m in re.allMatches('${r.stdout}')) {
        final id = m.group(1)!.toUpperCase();
        if (k10Ports.contains(id) || !seen.add(id)) continue;
        out.add(TncDevice(id: id, kind: 'serial'));
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static String _portPath(String id) {
    if (defaultTargetPlatform != TargetPlatform.windows) return id;
    if (id.startsWith(r'\\.\')) return id;
    return r'\\.\' + id;
  }

  @override
  Future<String?> connect(TncDevice device) async {
    await disconnect();
    if (k10Only) {
      final present = Platform.isLinux
          ? await _isK10LinuxPort(device.id)
          : (await listDevices()).any((candidate) => candidate.id == device.id);
      if (!present) return 'open-k10-usb-not-found';
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return _connectWindows(device);
    }
    final berr = await _applySerialParams(device);
    if (berr != null) {
      onStatus?.call('串口参数未设置：$berr');
      if (k10Only) return 'open-serial-config-failed: $berr';
    }
    final path =
        defaultTargetPlatform == TargetPlatform.windows &&
            !device.id.startsWith(r'\\.\')
        ? r'\\.\' + device.id
        : device.id;
    try {
      _read = await File(path).open(mode: FileMode.read);
    } catch (e) {
      return 'open-read-failed: $e';
    }
    final txId = k10Only ? '' : device.txSerialId;
    final separateTx = txId.isNotEmpty && txId != device.id;
    if (separateTx) {
      final terr = await _applySerialParams(
        TncDevice(id: txId, name: txId, kind: device.kind, baud: device.baud),
      );
      if (terr != null) onStatus?.call('发射串口参数未设置：$terr');
    }
    final txPath = separateTx ? _portPath(txId) : path;
    try {
      _write = await File(txPath).open(
        mode: k10Only && Platform.isLinux
            ? FileMode.writeOnly
            : FileMode.append,
      );
    } catch (e) {
      try {
        await _read?.close();
      } catch (_) {}
      _read = null;
      return 'open-write-failed: $e';
    }
    _closing = false;
    connected = true;
    unawaited(_readLoop());
    return null;
  }

  Future<String?> _connectWindows(TncDevice device) async {
    final port = openWin32Serial(
      device.id,
      baud: device.baud > 0 ? device.baud : 9600,
      onBytes: (b) => onBytes?.call(b),
      onStatus: (m) => onStatus?.call(m),
      onClosed: () {
        if (_closing) return;
        connected = false;
        onClosed?.call();
      },
    );
    if (port == null) {
      return 'open-read-failed: ${win32ErrorText(Win32Serial.lastError)}';
    }
    _win = port;
    onStatus?.call('Windows 串口已打开：${device.id}（等待数据…）');
    final note = port.openNote;
    if (note != null) onStatus?.call(note);
    final txId = device.txSerialId;
    if (txId.isNotEmpty && txId != device.id) {
      final tx = openWin32Serial(
        txId,
        baud: device.baud > 0 ? device.baud : 9600,
        onBytes: (_) {},
        onStatus: (m) => onStatus?.call('发射串口：$m'),
        onClosed: () {},
        read: false,
      );
      if (tx == null) {
        onStatus?.call('发射串口打开失败：${win32ErrorText(Win32Serial.lastError)}');
      } else {
        _winTx = tx;
      }
    }
    _closing = false;
    connected = true;
    return null;
  }

  Future<void> _readLoop() async {
    final raf = _read;
    if (raf == null) return;
    try {
      while (identical(_read, raf) && !_closing) {
        final chunk = await raf.read(512);
        if (!identical(_read, raf) || _closing) break;
        if (chunk.isEmpty) {
          if (k10Only && !await File(raf.path).exists()) break;
          await Future.delayed(const Duration(milliseconds: 20));
          continue;
        }
        onBytes?.call(chunk);
      }
    } catch (e) {
      if (identical(_read, raf) && !_closing) onStatus?.call('read-loop: $e');
    } finally {
      if (identical(_read, raf) && !_closing) {
        final closing = disconnect();
        onClosed?.call();
        await closing;
      }
    }
  }

  @override
  Future<void> disconnect() async {
    _closing = true;
    connected = false;
    final win = _win;
    final winTx = _winTx;
    _win = null;
    _winTx = null;
    if (win != null) {
      try {
        await win.close();
      } catch (_) {}
    }
    if (winTx != null) {
      try {
        await winTx.close();
      } catch (_) {}
    }
    final r = _read;
    final w = _write;
    _read = null;
    _write = null;
    try {
      await r?.close();
    } catch (_) {}
    try {
      await w?.close();
    } catch (_) {}
  }

  @override
  void send(Uint8List bytes) {
    final win = _winTx ?? _win;
    if (win != null) {
      if (win.write(bytes)) {
        onTxAck?.call(bytes.length);
      } else {
        onTxFailed?.call('serial-write-incomplete');
      }
      return;
    }
    final w = _write;
    if (w == null) {
      onStatus?.call('串口未打开，丢弃 ${bytes.length} 字节');
      onTxFailed?.call('serial-not-open');
      return;
    }
    unawaited(
      w
          .writeFrom(bytes)
          .then<void>(
            (_) {
              if (identical(_write, w)) onTxAck?.call(bytes.length);
            },
            onError: (Object error) {
              if (!identical(_write, w)) return;
              onStatus?.call('串口写入失败：$error');
              onTxFailed?.call('$error');
            },
          ),
    );
  }

  Future<String?> _applySerialParams(TncDevice device) async {
    final baud = device.baud > 0 ? device.baud : 9600;
    try {
      if (defaultTargetPlatform == TargetPlatform.windows) {
        final port = device.id.replaceAll(r'\\.\', '');
        final r = await Process.run('cmd', [
          '/c',
          'mode',
          '$port:',
          'BAUD=$baud',
          'PARITY=N',
          'DATA=8',
          'STOP=1',
        ]);
        return r.exitCode == 0 ? null : 'mode 退出码 ${r.exitCode}：${r.stderr}';
      }
      final flag = defaultTargetPlatform == TargetPlatform.macOS ? '-f' : '-F';
      final r = await Process.run('stty', [
        flag,
        device.id,
        '$baud',
        'cs8',
        '-cstopb',
        '-parenb',
        'raw',
        '-echo',
        if (k10Only) ...['min', '0', 'time', '2'],
      ]);
      return r.exitCode == 0 ? null : 'stty 退出码 ${r.exitCode}：${r.stderr}';
    } catch (e) {
      return '$e';
    }
  }
}

class TncNativeUsb implements TncTransport {
  TncNativeUsb({String channel = 'com.aprslocus/usbserial'})
    : _ch = MethodChannel(channel),
      _ev = EventChannel('${channel}_events');

  final MethodChannel _ch;
  final EventChannel _ev;

  StreamSubscription<dynamic>? _sub;

  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  bool _probed = false;
  bool _supported = false;

  @override
  Future<bool> get supported async {
    if (_probed) return _supported;
    _probed = true;
    try {
      _supported = await _ch.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      _supported = false;
    } catch (_) {
      _supported = false;
    }
    return _supported;
  }

  void _listen() {
    _sub ??= TncNativeBluetooth.wireEvents(
      _ev.receiveBroadcastStream(),
      onBytes: (b) => onBytes?.call(b),
      onClosed: () {
        connected = false;
        onClosed?.call();
      },
      onStatus: (s) => onStatus?.call(s),
      onTxAck: (n) => onTxAck?.call(n),
      onTxFailed: (r) => onTxFailed?.call(r),
    );
  }

  @override
  Future<List<TncDevice>> listDevices() async {
    if (!await supported) return const [];
    try {
      final raw = await _ch.invokeMethod<List<dynamic>>('listDevices');
      final out = <TncDevice>[];
      for (final it in raw ?? const []) {
        final d = TncDevice.fromJson(it);
        if (d != null) out.add(d.copyWith(kind: 'usb'));
      }
      return out;
    } catch (e) {
      onStatus?.call('$e');
      return const [];
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      return await _ch.invokeMethod<bool>('requestPermissions') ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<String?> connect(TncDevice device) async {
    if (!await supported) return 'unsupported';
    try {
      _listen();
      final ok = await _ch.invokeMethod<bool>('connect', {
        'id': device.id,
        'baudRate': device.baud > 0 ? device.baud : 9600,
      });
      connected = ok ?? false;
      return connected ? null : 'open-failed';
    } on PlatformException catch (e) {
      connected = false;
      if (e.code == k10UsbLineCodingError) return e.code;
      return e.message ?? e.code;
    } catch (e) {
      connected = false;
      return '$e';
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _ch.invokeMethod<bool>('disconnect');
    } catch (_) {}
    connected = false;
  }

  @override
  void send(Uint8List bytes) {
    if (!connected) return;
    _ch.invokeMethod<bool>('send', {'data': bytes}).catchError((Object e) {
      onStatus?.call('$e');
      onTxFailed?.call('$e');
      return false;
    });
  }

  Future<Map<String, dynamic>> info() async {
    try {
      final r = await _ch.invokeMapMethod<String, dynamic>('info');
      return r ?? const {};
    } catch (_) {
      return const {};
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}

class TncAutoTransport implements K10PluginRoute, TncFrameWriteAcks {
  TncAutoTransport({
    this.bluetooth,
    this.ble,
    this.k10Plugin,
    required this.usb,
  });

  final TncTransport? bluetooth;
  final TncTransport? ble;
  @override
  final TncTransport? k10Plugin;
  final TncTransport usb;

  TncTransport? _active;

  @override
  bool get wholeFrameWriteAcks => switch (_active) {
    TncFrameWriteAcks transport => transport.wholeFrameWriteAcks,
    _ => false,
  };

  List<TncTransport> get _all => [?bluetooth, ?ble, ?k10Plugin, usb];

  @override
  bool get connected => _active?.connected ?? false;

  @override
  Future<bool> get supported async =>
      (bluetooth != null && await bluetooth!.supported) ||
      await usb.supported ||
      (ble != null && await ble!.supported) ||
      (k10Plugin != null && await k10Plugin!.supported);

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  void _wire() {
    for (final t in _all) {
      t.onBytes = (bytes) {
        if (t == _active) onBytes?.call(bytes);
      };
      t.onStatus = (s) {
        if (_active == null || t == _active) onStatus?.call(s);
      };
      t.onTxAck = (size) {
        if (t == _active) onTxAck?.call(size);
      };
      t.onTxFailed = (reason) {
        if (t == _active) onTxFailed?.call(reason);
      };
      t.onClosed = () {
        if (t == _active) onClosed?.call();
      };
    }
  }

  bool _wired = false;

  @override
  Future<List<TncDevice>> listDevices() async {
    if (!_wired) {
      _wire();
      _wired = true;
    }
    final merged = <String, TncDevice>{};
    if (bluetooth != null) {
      for (final d in await bluetooth!.listDevices()) merged[d.id] = d;
    }
    if (ble != null) {
      for (final d in await ble!.listDevices()) merged[d.id] = d;
    }
    if (k10Plugin != null) {
      for (final d in await k10Plugin!.listDevices()) {
        final binding = d.pluginBinding(this);
        if (binding.isK10Plugin) merged[d.id] = binding;
      }
      merged.updateAll((_, d) => d.pluginBinding(this));
    }
    for (final d in await usb.listDevices()) merged[d.id] = d;
    return merged.values.toList();
  }

  @override
  Future<bool> requestPermissions() async {
    if (!_wired) {
      _wire();
      _wired = true;
    }
    if (bluetooth != null) {
      if (!await bluetooth!.requestPermissions()) return false;
      await k10Plugin?.requestPermissions();
      return true;
    }
    return (k10Plugin ?? ble ?? usb).requestPermissions();
  }

  @override
  Future<String?> connect(TncDevice device) async {
    if (!_wired) {
      _wire();
      _wired = true;
    }
    final binding = device.pluginBinding(this);
    final TncTransport target;
    if (binding.isK10Plugin) {
      final plugin = k10Plugin;
      if (plugin == null) return 'unsupported';
      target = plugin;
    } else if (device.isBle && ble != null) {
      target = ble!;
    } else if (device.isUsb) {
      target = usb;
    } else {
      if (bluetooth == null) return 'unsupported';
      target = bluetooth!;
    }
    _active = null;
    for (final t in _all) {
      if (t != target && t.connected) {
        try {
          await t.disconnect();
        } catch (_) {}
      }
    }
    _active = target;
    return target.connect(binding);
  }

  @override
  Future<void> disconnect() async {
    final a = _active;
    _active = null;
    try {
      await a?.disconnect();
    } catch (_) {}
    for (final t in _all) {
      if (t != a && t.connected) {
        try {
          await t.disconnect();
        } catch (_) {}
      }
    }
  }

  @override
  void send(Uint8List bytes) {
    final a = _active;
    if (a == null) {
      onTxFailed?.call('no-active-link');
      return;
    }
    a.send(bytes);
  }
}
