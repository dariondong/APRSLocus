/// Windows 串口：`dart:ffi` 直调 kernel32 的通信 API。
///
/// ─── 为什么不用 `dart:io` 的 `File`（旧实现）───
///
/// 旧实现用 `File(r'\\.\COM3').open(mode: FileMode.read)` 开读句柄、
/// `.open(mode: FileMode.append)` 开写句柄。问题在于 `CreateFile` 打开
/// **通信资源**必须用 `OPEN_EXISTING`、`dwShareMode = 0`；而 `dart:io` 的
/// `FileMode.append / write` 分别用 `OPEN_ALWAYS / CREATE_ALWAYS` ——
/// 写句柄**必然打不开**，连接在「写句柄」这一步就失败了（读句柄虽已打开，
/// 也会被一起关掉）。用户看到的就是「Windows 上 COM 口明明列出来了，
/// 但一点连接就失败」。
///
/// 这里按 MSDN 对通信资源的要求自己 `CreateFileW`：
///   * `GENERIC_READ | GENERIC_WRITE`（**单句柄**同时收发）；
///   * `dwShareMode = 0`（串口是独占设备，这也是 MSDN 的要求）；
///   * `OPEN_EXISTING`（通信资源不允许创建/覆盖）。
///
/// 读用**独立 isolate** 里的阻塞 `ReadFile`（带 COMMTIMEOUTS，没数据时
/// ~60ms 返回一次，便于响应关闭），写留在主 isolate（一次几百字节，很快）。
/// 这样既不阻塞 UI，也不需要轮询。
///
/// 与 winmm 音频同一套取舍：不引入第三方串口插件，只用 SDK 自带的 FFI。
library;

import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

// ─── Win32 常量 ───

const int _genericRead = 0x80000000;
const int _genericWrite = 0x40000000;
const int _openExisting = 3;
const int _fileAttributeNormal = 0x80;
const int _invalidHandleValue = -1;
const int _infinity = 0xFFFFFFFF;

/// EscapeCommFunction 的扩展功能码：DTR / RTS 置位
const int _setDtr = 5;
const int _setRts = 3;

/// PurgeComm 标志：清空收发缓冲（打开后先清一次，避免读到上一次的残留）
const int _purgeRxClear = 0x0008;
const int _purgeTxClear = 0x0004;

/// 没有数据时 ReadFile 返回的「超时」错误不属于故障。
const int _errorSemTimeout = 121;
const int _errorOperationAborted = 995;
const int _errorInvalidHandle = 6;

/// DCB（winbase.h）。**位域**在 FFI 里没法直接声明，按 MSDN 的位序手工打包
/// 到 flags 这一个 DWORD 里（顺序：DCBlength / BaudRate / flags / …）。
final class _Dcb extends Struct {
  @Uint32()
  external int dcBLength;
  @Uint32()
  external int baudRate;
  @Uint32()
  external int flags;
  @Uint16()
  external int wReserved;
  @Uint16()
  external int xonLim;
  @Uint16()
  external int xoffLim;
  @Uint8()
  external int byteSize;
  @Uint8()
  external int parity;
  @Uint8()
  external int stopBits;
  @Uint8()
  external int xonChar;
  @Uint8()
  external int xoffChar;
  @Uint8()
  external int errorChar;
  @Uint8()
  external int eofChar;
  @Uint8()
  external int evtChar;
  @Uint16()
  external int wReserved1;
}

// DCB.flags 的位序（MSDN）
const int _fBinary = 1 << 0;
const int _fParity = 1 << 1;
const int _fOutxCtsFlow = 1 << 2;
const int _fOutxDsrFlow = 1 << 3;
const int _fDsrSensitivity = 1 << 6;
const int _fTxContinueOnXoff = 1 << 7;
const int _fOutX = 1 << 8;
const int _fInX = 1 << 9;
const int _fErrorChar = 1 << 10;
const int _fNull = 1 << 11;
const int _fAbortOnError = 1 << 14;
const int _dtrControlEnable = 1 << 4; // fDtrControl 位 4-5 = 01
const int _rtsControlEnable = 1 << 12; // fRtsControl 位 12-13 = 01
const int _noparity = 0;
const int _onesTOPBIT = 0;

/// COMMTIMEOUTS（winbase.h）
final class _CommTimeouts extends Struct {
  @Uint32()
  external int readIntervalTimeout;
  @Uint32()
  external int readTotalTimeoutMultiplier;
  @Uint32()
  external int readTotalTimeoutConstant;
  @Uint32()
  external int writeTotalTimeoutMultiplier;
  @Uint32()
  external int writeTotalTimeoutConstant;
}

/// kernel32 的函数指针集合。**懒加载**：只有真正用到时才 dlopen，
/// 这样非 Windows 平台 import 本文件（或跑纯函数单测）不会去找 kernel32.dll。
class _K32 {
  _K32() {
    final lib = DynamicLibrary.open('kernel32.dll');
    createFileW = lib.lookupFunction<
        IntPtr Function(Pointer<Uint16>, Uint32, Uint32, Pointer<Void>, Uint32,
            Uint32, IntPtr),
        int Function(Pointer<Uint16>, int, int, Pointer<Void>, int, int,
            int)>('CreateFileW');
    readFile = lib.lookupFunction<
        Int32 Function(IntPtr, Pointer<Uint8>, Uint32, Pointer<Uint32>, IntPtr),
        int Function(
            int, Pointer<Uint8>, int, Pointer<Uint32>, int)>('ReadFile');
    writeFile = lib.lookupFunction<
        Int32 Function(IntPtr, Pointer<Uint8>, Uint32, Pointer<Uint32>, IntPtr),
        int Function(
            int, Pointer<Uint8>, int, Pointer<Uint32>, int)>('WriteFile');
    closeHandle =
        lib.lookupFunction<Int32 Function(IntPtr), int Function(int)>(
            'CloseHandle');
    getLastError =
        lib.lookupFunction<Uint32 Function(), int Function()>('GetLastError');
    setCommTimeouts = lib.lookupFunction<
        Int32 Function(IntPtr, Pointer<_CommTimeouts>),
        int Function(int, Pointer<_CommTimeouts>)>('SetCommTimeouts');
    purgeComm =
        lib.lookupFunction<Int32 Function(IntPtr, Uint32), int Function(int, int)>(
            'PurgeComm');
    escapeCommFunction =
        lib.lookupFunction<Int32 Function(IntPtr, Uint32), int Function(int, int)>(
            'EscapeCommFunction');
    getCommState = lib.lookupFunction<
        Int32 Function(IntPtr, Pointer<_Dcb>),
        int Function(int, Pointer<_Dcb>)>('GetCommState');
    setCommState = lib.lookupFunction<
        Int32 Function(IntPtr, Pointer<_Dcb>),
        int Function(int, Pointer<_Dcb>)>('SetCommState');
    setupComm = lib.lookupFunction<Int32 Function(IntPtr, Uint32, Uint32),
        int Function(int, int, int)>('SetupComm');
  }

  late final int Function(Pointer<Uint16>, int, int, Pointer<Void>, int, int, int)
      createFileW;
  late final int Function(int, Pointer<Uint8>, int, Pointer<Uint32>, int)
      readFile;
  late final int Function(int, Pointer<Uint8>, int, Pointer<Uint32>, int)
      writeFile;
  late final int Function(int) closeHandle;
  late final int Function() getLastError;
  late final int Function(int, Pointer<_CommTimeouts>) setCommTimeouts;
  late final int Function(int, int) purgeComm;
  late final int Function(int, int) escapeCommFunction;
  late final int Function(int, Pointer<_Dcb>) getCommState;
  late final int Function(int, Pointer<_Dcb>) setCommState;
  late final int Function(int, int, int) setupComm;
}

_K32? _apiCache;
_K32 get _api => _apiCache ??= _K32();

/// COM 名的规范写法：CreateFileW 需要 `\\.\COM7`（设备命名空间路径），
/// 这样 COM10 及以上也能正常打开（裸 `COM10` 会被当成相对路径）。
///
/// 已经是 `\\.\` 前缀的原样返回。纯函数，方便单测。
String windowsComPath(String id) {
  final trimmed = id.trim();
  if (trimmed.startsWith(r'\\.\')) return trimmed;
  return r'\\.\' + trimmed;
}

/// 把错误的 Win32 错误码翻译成人话（界面/日志都直接显示）。
String win32ErrorText(int code) {
  switch (code) {
    case 2:
      return 'ERROR_FILE_NOT_FOUND（2）：系统里没有这个串口，确认设备还插着';
    case 5:
      return 'ERROR_ACCESS_DENIED（5）：串口被其它程序占用，或需要管理员权限';
    case 6:
      return 'ERROR_INVALID_HANDLE（6）：句柄已失效（设备被拔出）';
    case 87:
      return 'ERROR_INVALID_PARAMETER（87）：串口参数/设备名不对';
    case 1167:
      return 'ERROR_DEVICE_NOT_CONNECTED（1167）：设备未连接';
    case 121:
      return 'ERROR_SEM_TIMEOUT（121）：读超时（正常：暂时没有数据）';
    case 995:
      return 'ERROR_OPERATION_ABORTED（995）：操作被取消（正在关闭）';
  }
  return 'Win32 错误码 $code';
}

/// 一个已打开的 Windows 串口（单句柄，读写共用）。
class Win32Serial {
  Win32Serial._(this._handle);

  final int _handle;
  bool _closed = false;

  /// 打开时的小提示（DTR/RTS/超时设置失败等），由调用方写进链路日志。
  String? _openNote;
  String? get openNote => _openNote;

  /// 累计收到的字节数 / 次数（诊断「连上了但没数据」用）
  int rxBytes = 0;
  int rxChunks = 0;

  /// 读到数据（在 Dart 主 isolate 回调）
  void Function(Uint8List bytes)? onBytes;

  /// 链路状态/错误文字
  void Function(String message)? onStatus;

  /// 读循环意外结束（设备拔出 / 关闭）时回调
  void Function()? onClosed;

  /// 最近一次失败的 Win32 错误码（[open] 失败时给界面看）
  static int lastError = 0;

  /// 打开串口。失败返回 null，错误码在 [lastError]。
  ///
  /// [path] 用 [windowsComPath] 规范化过。
  static Win32Serial? open(String path, {int baud = 9600}) {
    final wide = _toWide(path);
    final handle = _api.createFileW(
      wide,
      _genericRead | _genericWrite,
      0, // dwShareMode = 0：通信资源独占（MSDN 要求）
      nullptr,
      _openExisting,
      _fileAttributeNormal,
      0,
    );
    calloc.free(wide);
    if (handle == _invalidHandleValue) {
      lastError = _api.getLastError();
      return null;
    }
    final port = Win32Serial._(handle);
    // ① 显式配置 DCB：蓝牙 SPP 的虚拟 COM 口在不同驱动上默认 DCB 可能是
    // 「未配置」，此时 ReadFile 直接返回 ERROR_INVALID_PARAMETER(87)，
    // 表现就是「打开成功、一个字节都读不到」（mode 命令在 SPP 口上又经常失败）。
    final dcb = calloc<_Dcb>();
    final got = _api.getCommState(handle, dcb);
    if (got == 0) {
      dcb.ref
        ..dcBLength = sizeOf<_Dcb>()
        ..wReserved = 0
        ..xonLim = 0
        ..xoffLim = 0
        ..xonChar = 0
        ..xoffChar = 0
        ..errorChar = 0
        ..eofChar = 0
        ..evtChar = 0
        ..wReserved1 = 0;
    }
    final baudValue = baud > 0 ? baud : 9600;
    dcb.ref
      ..dcBLength = sizeOf<_Dcb>()
      ..baudRate = baudValue
      ..byteSize = 8
      ..parity = _noparity
      ..stopBits = _onesTOPBIT
      ..flags = (dcb.ref.flags &
              ~(_fParity |
                  _fOutxCtsFlow |
                  _fOutxDsrFlow |
                  _fDsrSensitivity |
                  _fTxContinueOnXoff |
                  _fOutX |
                  _fInX |
                  _fErrorChar |
                  _fNull |
                  _fAbortOnError)) |
          _fBinary |
          _dtrControlEnable |
          _rtsControlEnable;
    final applied = _api.setCommState(handle, dcb);
    final dcbErr = applied == 0 ? _api.getLastError() : 0;
    calloc.free(dcb);
    if (applied == 0) {
      _api.closeHandle(handle);
      lastError = dcbErr;
      return null;
    }
    _api.setupComm(handle, 4096, 4096);
    // 读超时：没数据时 ~60ms 返回一次，好让读 isolate 有机会响应关闭。
    final t = calloc<_CommTimeouts>();
    t.ref
      ..readIntervalTimeout = 50
      ..readTotalTimeoutMultiplier = 0
      ..readTotalTimeoutConstant = 60
      ..writeTotalTimeoutMultiplier = 0
      ..writeTotalTimeoutConstant = 500;
    final ok = _api.setCommTimeouts(handle, t);
    calloc.free(t);
    if (ok == 0) {
      port.onStatus?.call('SetCommTimeouts 失败：${win32ErrorText(_api.getLastError())}');
    }
    _api.purgeComm(handle, _purgeRxClear | _purgeTxClear);
    // 置位 DTR / RTS：不少 USB 串口 TNC（CH340/CP2102/FTDI）不置 DTR 就不开始
    // 输出数据 —— 表现为「端口打开成功、但一个字节都收不到」。蓝牙 SPP 端口
    // 忽略这两个信号，失败也不影响；错误只记进链路日志，不阻断连接。
    final dtr = _api.escapeCommFunction(handle, _setDtr);
    final rts = _api.escapeCommFunction(handle, _setRts);
    if (dtr == 0 || rts == 0) {
      port._openNote = 'DTR/RTS 置位失败（DTR=${dtr == 0 ? _api.getLastError() : 0}'
          '，RTS=${rts == 0 ? _api.getLastError() : 0}）';
    }
    return port;
  }

  /// 启动读循环（独立 isolate）。
  ///
  /// 读 isolate 通过一个 [ReceivePort] 把「控制 SendPort / 数据 / 错误 /
  /// 关闭」发回来；主 isolate 只在收到数据时回调 [onBytes]，不轮询。
  Future<void> startReading() async {
    final messages = ReceivePort();
    _messages = messages;
    final controlReady = Completer<SendPort>();
    final closed = Completer<void>();
    _closedCompleter = closed;
    messages.listen((message) {
      if (message is SendPort) {
        if (!controlReady.isCompleted) controlReady.complete(message);
        return;
      }
      if (message is Uint8List) {
        rxBytes += message.length;
        rxChunks++;
        if (rxChunks == 1) {
          onStatus?.call('串口收到首批数据（${message.length} 字节）');
        }
        onBytes?.call(message);
        return;
      }
      if (message is String) {
        if (message == 'closed') {
          if (!closed.isCompleted) closed.complete();
          if (!_closed && !_deviceClosed) {
            _deviceClosed = true;
            onStatus?.call('串口读循环已结束（设备拔出或端口被关闭）');
            onClosed?.call();
          }
          return;
        }
        if (message.startsWith('ERR:')) {
          final code = int.tryParse(message.substring(4)) ?? 0;
          onStatus?.call('读串口失败：${win32ErrorText(code)}');
        }
      }
    });
    final isolate = await Isolate.spawn(_readLoopEntry, <Object?>[
      _handle,
      messages.sendPort,
    ]);
    _isolate = isolate;
    // 读 isolate 若启动即崩（极少见），别让连接流程永远等下去
    _control = await controlReady.future.timeout(const Duration(seconds: 3));
    _control?.send('start');
  }

  Isolate? _isolate;
  SendPort? _control;
  ReceivePort? _messages;
  bool _deviceClosed = false;

  /// 写一段字节（主 isolate 直接 WriteFile）。
  bool write(Uint8List bytes) {
    if (_closed || _deviceClosed) return false;
    final buf = calloc<Uint8>(bytes.length == 0 ? 1 : bytes.length);
    buf.asTypedList(bytes.length).setAll(0, bytes);
    final written = calloc<Uint32>();
    final ok = _api.writeFile(_handle, buf, bytes.length, written, 0);
    final err = ok == 0 ? _api.getLastError() : 0;
    final complete = ok != 0 && written.value == bytes.length;
    calloc.free(buf);
    calloc.free(written);
    if (ok == 0) {
      onStatus?.call('串口写入失败：${win32ErrorText(err)}');
    }
    return complete;
  }

  /// 关闭：先让读 isolate 退出，再关句柄。
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _control?.send('stop');
    try {
      // 读 isolate 的 ReadFile 有 60ms 超时，给它一点时间收尾
      await _closedCompleter?.future
          .timeout(const Duration(milliseconds: 500));
    } catch (_) {}
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _control = null;
    _messages?.close();
    _messages = null;
    _api.closeHandle(_handle);
  }

  Completer<void>? _closedCompleter;

  // ─── 读 isolate ───

  static Future<void> _readLoopEntry(List<Object?> args) async {
    final handle = args[0] as int;
    final toMain = args[1] as SendPort;
    final k32 = _K32();
    final control = ReceivePort();
    var running = true;
    control.listen((message) {
      if (message == 'stop') running = false;
    });
    toMain.send(control.sendPort);

    final buf = calloc<Uint8>(kMaxReadBytes);
    final readPtr = calloc<Uint32>();
    try {
      while (running) {
        readPtr.value = 0;
        final ok = k32.readFile(handle, buf, kMaxReadBytes, readPtr, 0);
        final n = readPtr.value;
        if (ok != 0 && n > 0) {
          toMain.send(Uint8List.fromList(buf.asTypedList(n)));
          continue;
        }
        if (ok == 0) {
          final err = k32.getLastError();
          if (err == _errorSemTimeout) {
            // 没数据：正常。让出事件循环，好让控制消息（stop）被处理
            await Future<void>.delayed(const Duration(milliseconds: 2));
            continue;
          }
          if (err == _errorOperationAborted || err == _errorInvalidHandle) {
            break;
          }
          toMain.send('ERR:$err');
          break;
        }
        // ok != 0 且 n == 0：超时（正常）
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    } catch (_) {
      // isolate 退出路径：错误已尽量通过 toMain 上报
    } finally {
      calloc.free(buf);
      calloc.free(readPtr);
      control.close();
      toMain.send('closed');
    }
  }

  static const int kMaxReadBytes = 1024;
}

/// 开串口并开始读，把数据/状态/关闭事件接出来。
///
/// 返回 null 表示打开失败（错误码在 [Win32Serial.lastError]）。
Win32Serial? openWin32Serial(
  String comName, {
  required void Function(Uint8List) onBytes,
  required void Function(String) onStatus,
  required void Function() onClosed,
  bool read = true,
  int baud = 9600,
}) {
  final port = Win32Serial.open(windowsComPath(comName), baud: baud);
  if (port == null) return null;
  port.onBytes = onBytes;
  port.onStatus = onStatus;
  port.onClosed = () {
    if (read) onClosed();
  };
  if (read) {
    // 读循环启动失败不能变成未处理的 Future 异常（会静默、难查），
    // 通过 onStatus 如实报出来。
    unawaited(port.startReading().catchError((Object e) {
      onStatus('串口读循环启动失败：$e');
    }));
  }
  return port;
}

Pointer<Uint16> _toWide(String text) {
  final units = text.codeUnits;
  final p = calloc<Uint16>(units.length + 1);
  for (var i = 0; i < units.length; i++) {
    p[i] = units[i];
  }
  p[units.length] = 0;
  return p;
}
