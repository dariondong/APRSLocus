library;

import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';


const int _genericRead = 0x80000000;
const int _genericWrite = 0x40000000;
const int _openExisting = 3;
const int _fileAttributeNormal = 0x80;
const int _invalidHandleValue = -1;
const int _infinity = 0xFFFFFFFF;

const int _setDtr = 5;
const int _setRts = 3;

const int _purgeRxClear = 0x0008;
const int _purgeTxClear = 0x0004;

const int _errorSemTimeout = 121;
const int _errorOperationAborted = 995;
const int _errorInvalidHandle = 6;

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
const int _dtrControlEnable = 1 << 4;
const int _rtsControlEnable = 1 << 12;
const int _noparity = 0;
const int _onesTOPBIT = 0;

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

String windowsComPath(String id) {
  final trimmed = id.trim();
  if (trimmed.startsWith(r'\\.\')) return trimmed;
  return r'\\.\' + trimmed;
}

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

class Win32Serial {
  Win32Serial._(this._handle);

  final int _handle;
  bool _closed = false;

  String? _openNote;
  String? get openNote => _openNote;

  int rxBytes = 0;
  int rxChunks = 0;

  void Function(Uint8List bytes)? onBytes;

  void Function(String message)? onStatus;

  void Function()? onClosed;

  static int lastError = 0;

  static Win32Serial? open(String path, {int baud = 9600}) {
    final wide = _toWide(path);
    final handle = _api.createFileW(
      wide,
      _genericRead | _genericWrite,
      0,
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
    final dtr = _api.escapeCommFunction(handle, _setDtr);
    final rts = _api.escapeCommFunction(handle, _setRts);
    if (dtr == 0 || rts == 0) {
      port._openNote = 'DTR/RTS 置位失败（DTR=${dtr == 0 ? _api.getLastError() : 0}'
          '，RTS=${rts == 0 ? _api.getLastError() : 0}）';
    }
    return port;
  }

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
    _control = await controlReady.future.timeout(const Duration(seconds: 3));
    _control?.send('start');
  }

  Isolate? _isolate;
  SendPort? _control;
  ReceivePort? _messages;
  bool _deviceClosed = false;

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

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _control?.send('stop');
    try {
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
            await Future<void>.delayed(const Duration(milliseconds: 2));
            continue;
          }
          if (err == _errorOperationAborted || err == _errorInvalidHandle) {
            break;
          }
          toMain.send('ERR:$err');
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    } catch (_) {
    } finally {
      calloc.free(buf);
      calloc.free(readPtr);
      control.close();
      toMain.send('closed');
    }
  }

  static const int kMaxReadBytes = 1024;
}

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
