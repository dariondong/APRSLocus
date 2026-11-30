// SPDX-License-Identifier: GPL-2.0-or-later
/// APRS-IS passcode 的公开算法。
///
/// passcode 不是服务器发的密码，而是按呼号算出来的一个 15 位整数
/// （N0CALL → 13023）。APRS-IS 用它确认登录的人至少知道自己的呼号，
/// 所以客户端本地算即可，不需要向谁申请。
///
/// 输入只取**去掉 SSID 的呼号**并转大写：`bg7lzq-9` 与 `BG7LZQ` 结果相同。
/// 传进来的东西不像呼号时返回空串，调用方据此决定「不填」而不是填个 0。
library;

/// 按呼号算 APRS-IS passcode；不像呼号时返回空串。
String aprsIsPasscode(String callsign) {
  var call = callsign.trim().toUpperCase();
  final dash = call.indexOf('-');
  if (dash >= 0) call = call.substring(0, dash);
  if (call.isEmpty) return '';
  // 只接受 ASCII 字母/数字：中文、空格、下划线算出来的值对服务器没有意义。
  if (!RegExp(r'^[A-Z0-9]+$').hasMatch(call)) return '';

  var hash = 0x73e2;
  for (var i = 0; i < call.length; i += 2) {
    hash ^= call.codeUnitAt(i) << 8;
    if (i + 1 < call.length) {
      hash ^= call.codeUnitAt(i + 1);
    }
  }
  return (hash & 0x7fff).toString();
}
