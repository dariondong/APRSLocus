/// TNC 传输层抽象（平台无关部分）
///
/// 与 `net/aprs_base.dart` 的设计保持一致：本文件只放**接口与数据模型**，
/// 具体实现由 `net/tnc.dart` 条件导入
/// （Android/iOS → 原生蓝牙 SPP；Windows/Linux/macOS → 串口；Web → 占位）。
library;

import 'dart:typed_data';

const k10UsbLineCodingError = 'USB_CDC_LINE_CODING';

/// 一个可绑定的 TNC 设备
///
/// - Android：`id` 为蓝牙 MAC 地址（经典 SPP / RFCOMM），`kind='bluetooth'`
/// - Android（BLE KISS）：`id` 为 BLE MAC 地址，`kind='ble'`（RT-950 Pro 等）
/// - Android（USB-OTG）：`id` 为 `vid:pid:serial`，`kind='usb'`
/// - Windows/Linux/macOS：`id` 为串口名（如 `COM5` / `/dev/ttyUSB0`）
class TncDevice {
  /// 平台标识：蓝牙 MAC / USB 设备标识 / 串口名
  final String id;

  /// 展示名（蓝牙设备别名 / 串口友好名）
  final String name;

  /// 'bluetooth' | 'ble' | 'k10-plugin-ble' | 'serial' | 'usb'
  final String kind;

  /// 是否已在系统里配对（串口恒为 true）
  final bool paired;

  /// 串口线速（bd）。仅串口类设备（`kind='usb'`/`'serial'`）有意义 ——
  /// **蓝牙 SPP 没有波特率概念**（RFCOMM 是可靠的字节流，速率由双方协商），
  /// 所以蓝牙设备上这个值被忽略。0 表示未指定，按后端默认值（9600）处理。
  ///
  /// 这个值**不随设备持久化**（见 `toJson`）：真正的设置在
  /// `TncConfig.serialBaud`，由 `TncLink.connect` 在连拍时填进来 ——
  /// 单一来源，避免「设备里存一个、配置里存一个、两边还可能不一致」。
  final int baud;

  /// **发射专用串口**（issue #14）；空 = 与 [id] 同一个口。
  ///
  /// 与 [baud] 同一套做法：真正的设置存在 `TncConfig.txSerialId`，
  /// 连拍时由 `TncLink.connect` 填进来，不随设备 JSON 持久化。
  /// 为什么需要它：Windows 的 COM 口是**独占**设备，一个口同时开读、写
  /// 两个句柄会失败（见 tnc_io.dart 里的 spawn）；把发射放到另一个口
  /// 更稳，也方便「接收监控口 + 发射数据口」分接。
  final String txSerialId;

  const TncDevice({
    required this.id,
    this.name = '',
    this.kind = 'bluetooth',
    this.paired = true,
    this.baud = 0,
    this.txSerialId = '',
  });

  String get label => name.isEmpty ? id : '$name · $id';

  static const k10PluginKind = 'k10-plugin-ble';
  static final _legacyK10Name =
      RegExp(r'^(UV[- ]?)?K10[- ]?PRO', caseSensitive: false);

  bool get isK10Plugin => kind == k10PluginKind;

  TncDevice pluginBinding(TncTransport transport) {
    if (!isK10Plugin && (isBluetooth || isBle) &&
        transport is K10PluginRoute && transport.k10Plugin != null &&
        _legacyK10Name.hasMatch(name.trim())) {
      return copyWith(kind: k10PluginKind);
    }
    return this;
  }

  bool usesK10Plugin(TncTransport transport) =>
      transport is K10PluginRoute && transport.k10Plugin != null && isK10Plugin;

  bool get isBluetooth => kind == 'bluetooth';

  /// BLE KISS TNC（低功耗蓝牙，如 RT-950 Pro 的 walkie-talkie）
  bool get isBle => kind == 'ble' || isK10Plugin;

  /// USB-OTG 转串口线 / 电台自带 USB 口（Android）
  bool get isUsb => kind == 'usb';

  /// 是不是「需要设置波特率」的串口类设备（USB 串口 / 桌面串口）
  bool get needsBaud => kind == 'usb' || kind == 'serial';

  /// 复制并覆盖若干字段。连拍时用它把用户配置的线速带上（见 [baud]）
  TncDevice copyWith(
          {String? id,
          String? name,
          String? kind,
          bool? paired,
          int? baud,
          String? txSerialId}) =>
      TncDevice(
        id: id ?? this.id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        paired: paired ?? this.paired,
        baud: baud ?? this.baud,
        txSerialId: txSerialId ?? this.txSerialId,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'kind': kind, 'paired': paired};

  static TncDevice? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    return TncDevice(
      id: id,
      name: j['name']?.toString() ?? '',
      kind: j['kind']?.toString() ?? 'bluetooth',
      paired: j['paired'] == null ? true : j['paired'] == true,
    );
  }

  @override
  bool operator ==(Object other) => other is TncDevice && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// TNC 链路传输接口
///
/// 只负责「把字节搬过去 / 搬回来」，KISS 组帧与 AX.25 编解码在 `kiss.dart`
/// 与 `TncLink` 里完成 —— 这样 Android 原生侧无需理解 APRS。
abstract class TncTransport {
  /// 当前是否已建立链路
  bool get connected;

  /// 平台能力探测（Web / 无蓝牙权限时为 false）
  Future<bool> get supported;

  /// 收到字节（KISS 原始流）
  void Function(List<int> bytes)? onBytes;

  /// 状态变化（用于日志与 UI 提示，文本为**未本地化**的调试串）
  void Function(String status)? onStatus;

  /// 链路被动断开（对端掉线 / 读循环结束）
  void Function()? onClosed;

  /// 写入失败（原生侧拒收、串口写异常等）。
  ///
  /// 为什么单独一个回调：写入是**异步**的（MethodChannel 的失败不会从
  /// 同步 try/catch 抛出），而「字节没送出去」必须能被上层看见 ——
  /// 否则发射自检会给出「已写入」的假结论（历史上就这样撒过谎）。
  void Function(String reason)? onTxFailed;

  /// 写入**已真实落到链路**（写出 N 字节）。
  ///
  /// 与 [onTxFailed] 配对：有了它，发射自检才能区分
  /// 「已写出」/「写入失败」/「还在排队」，而不是靠等一段时间猜。
  void Function(int size)? onTxAck;

  /// 列出可绑定设备
  Future<List<TncDevice>> listDevices();

  /// 请求平台权限（Android 12+ 的蓝牙运行时权限）。
  /// 返回是否已获得权限；无此概念的平台恒为 true。
  Future<bool> requestPermissions();

  /// 建立链路；返回 null 表示成功，否则返回错误描述
  Future<String?> connect(TncDevice device);

  /// 断开链路（幂等）
  Future<void> disconnect();

  /// 写入字节（调用方保证已完成 KISS 转义）。
  ///
  /// **参数类型是 `Uint8List` 而不是 `List<int>`，这是刻意的**：
  /// MethodChannel 的 `StandardMessageCodec` 只把 `Uint8List` 编成平台的
  /// `byte[]`，`List<int>` 会编成 `ArrayList`，Kotlin 侧
  /// `call.argument<ByteArray>("data")` 取到 null（表现为发送静默失败）。
  /// 用类型把这条约束钉在编译期，比「记得转换」可靠。
  void send(Uint8List bytes);
}


/// Only Android GPS and KISS transports opt into the plugin route.
abstract interface class K10PluginRoute implements TncTransport {
  TncTransport? get k10Plugin;
}

/// Write confirmations report the original send size after all fragments finish.
abstract interface class TncFrameWriteAcks {
  bool get wholeFrameWriteAcks;
}
