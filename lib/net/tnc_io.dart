import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'serial_win32.dart';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

import 'tnc_base.dart';
import 'tnc_stub.dart' show TncStub;

/// 平台实现（io 平台）：
///   - Android / iOS：原生蓝牙 SPP（RFCOMM）**与 USB-OTG 串口**
///     （TncAutoTransport 按绑定设备自动选路）
///   - Windows：串口 TNC（用 `mode` / PowerShell 枚举 COM 口）
///   - Linux / macOS：串口 TNC（/dev/ttyUSB* 等，读写各持一个句柄）
TncTransport createTncTransport() {
  if (kIsWeb) return TncDesktopSerial();
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      // Android 现在有两条射频硬件通路：蓝牙 SPP 与 USB-OTG 串口。
      // 由 TncAutoTransport 按用户绑定的设备自动选路 —— 上层（TncLink /
      // 设备页）完全不用改，扫描列表里两种设备并列出现。
      //
      // 为什么不在上层判断：绑定的设备是**持久化**的，用户下次启动
      // 直接点「连接」，那时没人会再问「这是蓝牙还是 USB」——
      // 选路必须由传输层自己按 device.kind 完成。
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

/// PKWDWPL 链路（Kenwood `$PKWDWPL` 航点语句）的平台实现。
///
/// 与 TNC **同一套字节搬运**（蓝牙 SPP / 串口），差别只在协议层：
/// TNC 收到的是 KISS 帧，PKWDWPL 收到的是明文的 NMEA 行。
///
/// ⚠️ 通道名必须与 TNC 不同：原生 `TncManager` 只维护**一条** socket，
/// 两个链路共用一个通道会互相拆掉对方的连接（表现为「开了 TNC 之后
/// PKWDWPL 就断，来回争抢」）。所以这里用独立通道 → 原生侧是独立实例。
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

/// APRSlocusBOX（小盒子）的传输层。
///
/// 与 TNC 一样**同时支持蓝牙 SPP、BLE 串口与 USB-OTG 串口**，由
/// [TncAutoTransport] 按绑定设备的 `kind` 自动选路。差别只在通道名 ——
/// 原生侧是**独立实例**（独立 socket），所以「管盒子」不会打断正在收发的 TNC。
///
/// BLE 走 APRSlocusBOX 固件的 NUS 串口（广播名 `APRSlocusBOX`）：ESP32-C3
/// 只有 BLE、没有经典蓝牙 SPP，这条是它不用 USB 线的无线通路。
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
        ble: TncNativeBle(channel: 'com.aprslocus/k10ble', wholeFrameWriteAcks: true),
        usb: TncNativeUsb(channel: 'com.aprslocus/k10usb'),
      );
    case TargetPlatform.linux:
    case TargetPlatform.windows:
      return TncDesktopSerial(k10Only: true);
    default:
      return TncStub();
  }
}

Future<List<TncDevice>> listK10Devices(TncTransport transport, {bool usbOnly = false}) async {
  if (usbOnly && transport is TncAutoTransport) return transport.usb.listDevices();
  final devices = await transport.listDevices();
  return usbOnly ? devices.where((device) => device.needsBaud).toList() : devices;
}

/// 外接 GPS（NMEA 0183）的传输层。
///
/// Android 保留经典蓝牙 GPS，另用独立的 GATT 连接接收 K10 插件的 NMEA。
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

/// ─── Android / iOS：原生蓝牙 SPP ───
///
/// Dart 侧不做任何协议处理，只搬运字节；KISS 组帧在 `kiss.dart`。
class TncNativeBluetooth implements TncTransport {
  final MethodChannel _ch;
  final EventChannel _ev;

  TncNativeBluetooth({
    String methodChannel = 'com.aprslocus/tnc',
    String eventChannel = 'com.aprslocus/tnc_events',
  })  : _ch = MethodChannel(methodChannel),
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
          // 平台通道里 byte[] 会映射为 Uint8List；这里两种都容错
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
    // 事件协议（bytes / state / txok / txfail）与 USB 串口完全一致，
    // 所以共用一份解析：分成两份必然漏掉其中一个修复（见 wireEvents 注释）。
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
      // 原生侧现在是**异步**的（阻塞的 RFCOMM 连接挪到了工作线程）。这里的超时
      // 是为了界面别卡在「连接中」：原生万一因为系统原因不回调，20 秒后如实报错，
      // 而不是让上层以为"还在连"，重连逻辑也跟着卡住。
      await _ch
          .invokeMethod<bool>('connect', {'address': device.id})
          .timeout(const Duration(seconds: 20));
      connected = true;
      return null;
    } on TimeoutException {
      connected = false;
      // 把可能已经建立的连接拆掉：否则原生连上了、这边以为失败，
      // 就会出现「界面说没连上、实际占着电台」的鬼状态。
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
    // 两个要点，都是「蓝牙 TNC 能收不能发」事故的直接教训：
    //   ① 传的必须是 Uint8List：StandardMessageCodec 只把它编成平台的
    //      byte[]；List<int> 会编成 ArrayList，Kotlin 侧
    //      `call.argument<ByteArray>("data")` 得到 null → NO_DATA。
    //   ② invokeMethod 的失败是**异步**的，同步 try/catch 抓不到 ——
    //      必须 catchError，否则发送失败完全静默（用户只会看到
    //      「倒计时走完没反应」）。
    _ch.invokeMethod<bool>('send', {'data': bytes}).catchError((Object e) {
      onStatus?.call('$e');
      onTxFailed?.call('$e');
      return false;
    });
  }

  /// 请求系统蓝牙权限（Android 12+ 需要 BLUETOOTH_CONNECT）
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

/// ─── Android / iOS：BLE KISS TNC（低功耗蓝牙）───
///
/// 给 RT-950 Pro 这类**只有 BLE、没有经典 SPP** 的电台用（广播名
/// `walkie-talkie`，串口服务 FFE0 / 特征 FFE1）。原生侧 BleTncManager
/// 完成 GATT 连接与订阅，这里同样只搬字节；事件协议与 SPP 完全一致，
/// 因此直接复用 [TncNativeBluetooth.wireEvents]，避免两份解析各自走样。
class TncNativeBle implements TncTransport, TncFrameWriteAcks {
  TncNativeBle({
    String channel = 'com.aprslocus/bletnc',
    this.wholeFrameWriteAcks = false,
  })
    : _ch = MethodChannel(channel), _ev = EventChannel('${channel}_events');

  final MethodChannel _ch;
  final EventChannel _ev;
  @override
  final bool wholeFrameWriteAcks;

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

  /// BLE 设备通常**不在系统配对列表**里，必须主动扫描广播，
  /// 所以这里调用原生 `scanDevices`（内部扫描 6 秒后一次性返回列表），
  /// 与 SPP 的 `listBondedDevices` 不同。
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
    _ch.invokeMethod<bool>('send', {'data': bytes, 'expectedAddress': _connectedAddress}).catchError((Object e) {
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

/// ─── Windows / Linux / macOS：串口 TNC ───
///
/// 说明：APRS 的串口 TNC（如 Kenwood、Yaesu 内置 TNC、Direwolf 直连）走
/// 标准 KISS-over-serial。
///
/// * **Windows**：`dart:io` 的 `FileMode.append/write` 对 COM 口用
///   `OPEN_ALWAYS/CREATE_ALWAYS`，写句柄必打不开（表现为「COM 口列出来了，
///   但一点连接就失败」）。所以 Windows 走 [serial_win32.dart] 的
///   `dart:ffi` 实现：按 MSDN 对通信资源的要求 `OPEN_EXISTING` + 共享模式 0，
///   **单句柄**同时收发。
/// * **Linux / macOS**：tty 设备支持重复打开，继续用 `dart:io` 读写各持一个句柄。
///
/// 波特率由操作系统/驱动决定（蓝牙 SPP 无波特率概念；USB 串口通常沿用
/// 驱动默认值），如需精确控制请在系统设备管理器里设置。
class TncDesktopSerial implements TncTransport {
  TncDesktopSerial({this.k10Only = false});

  final bool k10Only;
  RandomAccessFile? _read;
  RandomAccessFile? _write;

  /// Windows 用 FFI 单句柄串口（见 serial_win32.dart）；Linux/macOS 为 null。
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

  /// Linux/macOS 常见串口前缀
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
        await for (final entry in Directory('/sys/class/tty').list(followLinks: false)) {
          final name = entry.path.split('/').last;
          if (!name.startsWith('ttyACM')) continue;
          final port = '/dev/$name';
          if (await File(port).exists() && await _isK10LinuxPort(port)) {
            out.add(TncDevice(id: port, name: 'UV-K10 Pro USB', kind: 'serial'));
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
            out.add(TncDevice(id: path, name: path.split('/').last, kind: 'serial'));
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
          final product = await File('${directory.path}/idProduct').readAsString();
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

  /// Windows：优先 PowerShell 取友好名，回退 `mode` 命令的纯 COM 列表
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
      // `mode`（不带参数）的输出形如「Status for device COM3:」，COM 名**不在
      // 行首**；只匹配行首会得到空列表 —— PowerShell 一失败就表现为「枚举不到
      // 任何串口」。两种形状都认。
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

  /// Windows 的 COM 口要写成 `\\.\COM3`（设备命名空间路径）才能被 dart:io
  /// 打开；其它平台原样返回。
  ///
  /// 单独抽出来是因为「发射专用串口」（issue #14）也要拼同一个前缀 ——
  /// 两处各写一遍就迟早会有一处写错。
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
    // Windows：COM 口是独占通信资源，必须 OPEN_EXISTING + 共享模式 0，
    // dart:io 的 FileMode 满足不了（写句柄必失败）—— 走 dart:ffi。
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return _connectWindows(device);
    }
    // 串口参数（波特率 / 8N1 / raw）：dart:io 没有串口 API，但**系统有工具** ——
    // Linux `stty -F`、macOS `stty -f`、Windows `mode COMx: BAUD=...`。
    // 先设好再开句柄：这些工具自己开一次设备、设参数、关闭，而 tty 参数
    // 留在设备节点上，随后打开的两个句柄就继承它。
    // 失败不阻断（原本就能用的设备不该被拦下），但要如实写进链路日志 ——
    // 「没设上却以为设上了」比报错难查得多。
    final berr = await _applySerialParams(device);
    if (berr != null) {
      onStatus?.call('串口参数未设置：$berr');
      if (k10Only) return 'open-serial-config-failed: $berr';
    }
    final path =
        defaultTargetPlatform == TargetPlatform.windows && !device.id.startsWith(r'\\.\')
            ? r'\\.\' + device.id
            : device.id;
    try {
      _read = await File(path).open(mode: FileMode.read);
    } catch (e) {
      return 'open-read-failed: $e';
    }
    // 发射口（issue #14）：配了「发射专用串口」就写到那个口，否则读写同一个。
    // 两个口的串口参数各设各的（Windows 的 `mode COMx: BAUD=` 是写在设备上的）。
    final txId = k10Only ? '' : device.txSerialId;
    final separateTx = txId.isNotEmpty && txId != device.id;
    if (separateTx) {
      final terr = await _applySerialParams(
          TncDevice(id: txId, name: txId, kind: device.kind, baud: device.baud));
      if (terr != null) onStatus?.call('发射串口参数未设置：$terr');
    }
    final txPath = separateTx ? _portPath(txId) : path;
    try {
      _write = await File(txPath).open(
        mode: k10Only && Platform.isLinux ? FileMode.writeOnly : FileMode.append,
      );
    } catch (e) {
      try {
        await _read?.close();
      } catch (_) {}
      _read = null;
      // Windows COM 口独占：读句柄已占用导致写句柄打不开。
      // 解法：在设备页把「发射串口」改成另一个 COM 口（issue #14）。
      return 'open-write-failed: $e';
    }
    _closing = false;
    connected = true;
    unawaited(_readLoop());
    return null;
  }

  /// Windows 串口连接：先设串口参数（mode），再用 FFI 打开单句柄读写口。
  Future<String?> _connectWindows(TncDevice device) async {
    // 串口参数（波特率 / 8N1 / 无流控 / DTR+RTS）由 FFI 侧 SetCommState 一次配好，
    // 不再调 `mode`：mode 会自己打开/关闭一次端口，蓝牙 SPP 上还经常失败。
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
      // 用 open-read-failed 这个错误码：界面已有对应文案；具体 Win32 原因
      // 跟在冒号后面，会进链路详情与调试日志。
      return 'open-read-failed: ${win32ErrorText(Win32Serial.lastError)}';
    }
    _win = port;
    onStatus?.call('Windows 串口已打开：${device.id}（等待数据…）');
    final note = port.openNote;
    if (note != null) onStatus?.call(note);
    // 发射专用串口（issue #14）：另配了 COM 口时单独打开一个只发句柄。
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
        onStatus?.call(
          '发射串口打开失败：${win32ErrorText(Win32Serial.lastError)}',
        );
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
    unawaited(w.writeFrom(bytes).then<void>((_) {
      if (identical(_write, w)) onTxAck?.call(bytes.length);
    }, onError: (Object error) {
      if (!identical(_write, w)) return;
      onStatus?.call('串口写入失败：$error');
      onTxFailed?.call('$error');
    }));
  }

  /// 用系统工具设串口参数。返回 null 表示成功/无需设置，否则是错误描述。
  ///
  /// [TncDevice.baud] 为 0 时用 9600（APRS 串口 TNC 最常见）。
  Future<String?> _applySerialParams(TncDevice device) async {
    final baud = device.baud > 0 ? device.baud : 9600;
    try {
      if (defaultTargetPlatform == TargetPlatform.windows) {
        // mode 的口令形式：mode COM3: BAUD=9600 PARITY=N DATA=8 STOP=1
        final port = device.id.replaceAll(r'\\.\', '');
        final r = await Process.run('cmd', [
          '/c',
          'mode', '$port:', 'BAUD=$baud', 'PARITY=N', 'DATA=8', 'STOP=1',
        ]);
        return r.exitCode == 0 ? null : 'mode 退出码 ${r.exitCode}：${r.stderr}';
      }
      // Linux 用 -F，macOS 用 -f（没有 -F）
      final flag = defaultTargetPlatform == TargetPlatform.macOS ? '-f' : '-F';
      final r = await Process.run('stty', [
        flag, device.id, '$baud', 'cs8', '-cstopb', '-parenb', 'raw', '-echo',
        if (k10Only) ...['min', '0', 'time', '2'],
      ]);
      return r.exitCode == 0
          ? null
          : 'stty 退出码 ${r.exitCode}：${r.stderr}';
    } catch (e) {
      return '$e';
    }
  }
}

/// ─── Android：USB 串口（USB-OTG 硬件串口）───
///
/// 为什么需要它：Android 上此前只有经典蓝牙 SPP。USB-OTG 转串口线
/// （CH340 / CP2102 / FTDI / PL2303）与电台自带 USB 口是**最便宜、
/// 延迟最低、最不容易被系统限流**的接法，却没有入口。
///
/// 与蓝牙侧**共用同一套事件协议**（bytes / state / txok / txfail），
/// 因此 `wireEvents` 只有一份 —— 分成两份必然漏掉其中某个修复。
///
/// 设备标识是 `vid:pid:serial`（由原生侧生成）：序列号使同一根线重插后
/// 标识稳定，而绑定的设备是要持久化的（下次启动直接连）。
class TncNativeUsb implements TncTransport {
  TncNativeUsb({String channel = 'com.aprslocus/usbserial'})
    : _ch = MethodChannel(channel), _ev = EventChannel('${channel}_events');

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
    // USB 的授权是**按设备**、由系统弹窗完成的（见原生 connect），
    // 没有可预先申请的运行时权限。恒为 true —— 否则会把「还没插线」
    // 误报成「没有权限」。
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
      // 错误码 → 可读原因：授权被拒 / 设备不在 / 被占用 三者对用户的意义
      // 完全不同（后两个要动手插拔或关掉别的串口应用）。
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
    // 与蓝牙侧同一条教训：必须传 Uint8List（StandardMessageCodec 只把它
    // 编成 byte[]，List<int> 会编成 ArrayList → Kotlin 侧取到 null），
    // 且 invokeMethod 的失败是**异步**的，必须 catchError 才不会静默。
    _ch.invokeMethod<bool>('send', {'data': bytes}).catchError((Object e) {
      onStatus?.call('$e');
      onTxFailed?.call('$e');
      return false;
    });
  }

  /// 当前链路的芯片与波特率（日志/界面提示用）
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

/// ─── Android：蓝牙 SPP 与 USB 串口之间的自动选路 ───
///
/// 为什么必须自动：绑定的设备是**持久化**的，用户下次启动直接点「连接」——
/// 那一刻没有人会问「这件设备是蓝牙还是 USB」。选路只能由传输层按
/// [TncDevice.kind] 自己完成。
///
/// 同一时刻只保持**一条**链路（与 `TncLink` 的单连接模型一致）：
/// 连 USB 前先断蓝牙，反之亦然。两条同时开着只会把接收字节流瓜分掉
/// （串口两个句柄各读一部分 / 蓝牙第二条 RFCOMM 顶掉第一条），
/// 症状正是「能发不能收」。
class TncAutoTransport implements K10PluginRoute, TncFrameWriteAcks {
  TncAutoTransport({this.bluetooth, this.ble, this.k10Plugin, required this.usb});

  final TncTransport? bluetooth;
  /// 通用 BLE 串口。K10 插件使用独立的 GATT 连接。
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

  /// 所有后端（用于遍历接线 / 断开）。BLE 为可选。
  List<TncTransport> get _all => [?bluetooth, ?ble, ?k10Plugin, usb];

  @override
  bool get connected => _active?.connected ?? false;

  @override
  Future<bool> get supported async =>
      (bluetooth != null && await bluetooth!.supported) || await usb.supported ||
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

  /// Only the selected transport can deliver data or write completions.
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
        // 只有活跃后端断开才算链路断开：切换时的关闭是预期行为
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
    // 按 id 去重，且 **BLE 覆盖同 id 的经典 SPP**。
    // RT-950 Pro 双模：既在「已配对经典蓝牙」里出现（kind=bluetooth），
    // 又被 BLE 扫描到（kind=ble），两者 MAC 相同、名字相同。不去重时界面上
    // 是两个一模一样的 walkie-talkie，用户点到 SPP 那份就必然 read failed -1。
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
    // 只问蓝牙要运行时权限：USB 那边是按设备授权的系统弹窗，
    // 没有可预先申请的东西。两个都问会让纯 USB 用户莫名多吃一个蓝牙授权框。
    // Android 11 及以前，BLE 扫描需要定位权限。拒绝后仍允许已配对的 SPP 设备。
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
    // 按绑定设备的 kind 选路：BLE / USB / 经典 SPP 三选一。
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
    // 切路：先把其它后端断干净（单连接模型，避免两条链路瓜分字节流）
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
    // 其它后端也顺手断掉：用户点的是「断开」，不该留下一条没人认领的链路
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
