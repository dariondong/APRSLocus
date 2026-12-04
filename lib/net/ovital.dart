/// 调用本机奥维互动地图（OvitalMap）的 WebSocket 第三方接口。
///
/// 奥维在「设置 → 高级 → Web 第三方接口」里开启后，会在
/// `ws://127.0.0.1:57699` 监听（默认端口见官方 Web 示例）。
/// 协议是纯 JSON：
///   1. `cmdid=20000` 注册（无密码时 md5psk 为空）；
///   2. `cmdid=20011` 设置地图位置；
///   3. `cmdid=20002` 加一个临时标签。
///
/// Web / 非桌面平台没有本地 WebSocket，直接返回 false，由 UI 回退到
/// 「复制坐标 + 提示用户粘贴」。
library;

import 'ovital_stub.dart' if (dart.library.io) 'ovital_io.dart' as impl;

/// 打开奥维并把地图定位到 [lat]/[lng]（WGS-84）。
///
/// 返回 false 表示没有连上奥维、注册失败或平台不支持；调用方应给出
/// 可操作的提示（通常是「先开启 Web 第三方接口」）。
Future<bool> openInOvital(
  double lat,
  double lng, {
  int port = 57699,
}) =>
    impl.openInOvital(lat, lng, port: port);
