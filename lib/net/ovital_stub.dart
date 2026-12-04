/// Web / 无 dart:io 的平台没有本地奥维 WebSocket，直接不支持。
Future<bool> openInOvital(
  double lat,
  double lng, {
  int port = 57699,
}) async =>
    false;
