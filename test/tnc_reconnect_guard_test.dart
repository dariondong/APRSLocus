import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TNC onClosed 不得在安排重连之前 return（会静默失去重连）', () {
    final src = File('lib/app/app_container.dart').readAsStringSync();

    final start = src.indexOf('void _wireTnc()');
    expect(start, greaterThan(0), reason: '找不不到 _wireTnc —— 结构变了，本护栏需要更新');
    final rest = src.substring(start);
    final endMatch = RegExp(r'\n  (?:void|Future|bool|String|int) ').firstMatch(rest.substring(1));
    final body = endMatch == null ? rest : rest.substring(0, endMatch.start + 1);

    expect(body.contains('onClosed'), isTrue, reason: '_wireTnc 应当设置 onClosed');
    expect(
      body.contains('_scheduleReconnect'),
      isTrue,
      reason: 'TNC 断开后必须安排重连 —— 否则链路断了就永不恢复',
    );
    final codeLines = body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => !l.startsWith('//'))
        .toList();
    expect(
      codeLines.any((l) => l.contains('usingTnc && !multiSource') && l.contains('return')),
      isFalse,
      reason: '这句 `return` 会连带跳过 _scheduleReconnect()，'
          '而默认配置（只启用 APRS-IS）正好命中 → TNC 静默永不重连',
    );
  });

  test('APRS-IS 已连接时不得被重建（否则累积孤儿 socket → 越用越卡）', () {
    final io = File('lib/data/radio/aprs/aprs_io.dart').readAsStringSync();
    final orch = File('lib/app/services/link_orchestrator.dart').readAsStringSync();

    final ci = io.indexOf('Future<bool> connect() async {');
    expect(ci, greaterThan(0));
    final connBody = io.substring(ci, ci + 900);
    expect(
      connBody.contains('_silentTeardown()'),
      isTrue,
      reason: 'connect() 必须先静默收掉旧连接，否则每次重复连接都会漏一个孤儿 socket',
    );
    final teardownAt = connBody.indexOf('_silentTeardown()');
    final assignAt = connBody.indexOf('_sock = sock;');
    expect(teardownAt, lessThan(assignAt),
        reason: '_silentTeardown() 必须在 `_sock = sock` 之前调用');

    final ai = orch.indexOf('Future<void> connectAprsIs() async {');
    expect(ai, greaterThan(0));
    final aiBody = orch.substring(ai, ai + 700);
    expect(
      aiBody.contains('if (isUp(srcAprsIs)) return;'),
      isTrue,
      reason: 'connectAprsIs 必须先判断「已经连着」，否则重连 tick 会反复重建 TCP 连接',
    );

    final ci2 = orch.indexOf('Future<void> connectAll({bool autoRetry = false}) async {');
    expect(ci2, greaterThan(0));
    final connectBody = orch.substring(ci2, ci2 + 1200);
    for (final probe in [
      'aprsIsOn && !isUp(srcAprsIs)',
      'tncOn && !isUp(srcTnc)',
      'audioOn && !isUp(srcAudio)',
      'pkwdwplOn && !isUp(srcPkwdwpl)',
    ]) {
      expect(connectBody.contains(probe), isTrue,
          reason: 'connectAll() 必须用「未连上」条件包住每条链路（缺：$probe）');
    }

    expect(orch.contains('bool _permanentlyDown(String src)'), isTrue,
        reason: '需要 _permanentlyDown 识别「永久失败」的链路（未绑定设备等）');
    expect(orch.contains('|| _permanentlyDown(s));'), isTrue,
        reason: '_allExpectedLinksUp 必须把永久失败的链路也算作「不用再重试」');
  });

  test('射频链路在退出/销毁时必须被释放（不能只断 APRS-IS）', () {
    final src = File('lib/app/app_container.dart').readAsStringSync();
    final shutdown = src.indexOf('Future<void> shutdownForExit()');
    final dispose = src.indexOf('void dispose()', shutdown);
    expect(shutdown, greaterThan(0));
    expect(dispose, greaterThan(shutdown));

    for (final name in ['shutdownForExit', 'dispose']) {
      final from = name == 'shutdownForExit' ? shutdown : dispose;
      final seg = src.substring(from, from + 1600);
      for (final link in ['tnc', 'audio', 'pkwdwpl']) {
        expect(
          seg.contains('$link.disconnect(manual: false)'),
          isTrue,
          reason: '$name 里应当释放 $link —— 蓝牙 socket / 串口句柄不释放会占住电台，'
              '下次打开可能连不上',
        );
      }
    }
  });
}
