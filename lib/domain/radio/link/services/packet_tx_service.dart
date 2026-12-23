import 'package:flutter/foundation.dart';

import '../../../../model/app_info.dart';
import '../../../../model/install_mark.dart';
import '../../../../model/log_entry.dart';
import '../../../../model/packet.dart';
import '../../../../model/parsed_position.dart';
import '../../../../utils/geo.dart';
import '../../../device/device_sources.dart';
import '../../../services/clock.dart';
import '../../aprs_position_parser.dart';
import '../../../station/station_coordinator.dart';
import '../../tnc/conn_phase.dart';
import '../ports/achievement_port.dart';
import '../ports/identity_port.dart';
import '../ports/k10_send_port.dart';
import '../ports/link_capability_read.dart';
import '../ports/link_environment.dart';
import '../ports/messaging_link_port.dart';
import '../ports/packet_journal_port.dart';
import '../ports/packet_tx_status_port.dart';
import '../ports/rf_relay_port.dart';
import '../ports/station_upsert_port.dart';
import '../ports/tx_activity_port.dart';
import 'link_source_router.dart';

class PacketTxService implements TxActivityPort {
  PacketTxService({
    required this.capabilities,
    required this.router,
    required this.env,
    required this.rfRelay,
    required this.identity,
    required this.journal,
    required this.achievement,
    required this.stations,
    required this.messaging,
    required this.clock,
    required this.k10,
    required this.status,
  }) : _lastTx = clock.now();

  final LinkCapabilityRead capabilities;
  final LinkSourceRouter router;
  final LinkEnvironment env;
  final RfRelayPort rfRelay;
  final IdentityPort identity;
  final PacketJournalPort journal;
  final AchievementPort achievement;
  final StationUpsertPort stations;
  final MessagingLinkPort messaging;
  final Clock clock;
  final K10SendPort k10;
  final PacketTxStatusPort status;

  static const int statusMaxLen = 60;
  static const int tncMaxMsgLen = 67;
  static const String apalocToCall = 'APALOC';
  static final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');

  static String get _platformTag {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  static String get _defaultStatusText =>
      'APRSlocus CONNECT v${AppInfo.version} $_platformTag';

  static String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  @override
  DateTime get lastTx => _lastTx;

  @override
  set lastTx(DateTime value) => _lastTx = value;

  int get k10MessageByteLimit => k10.messageByteLimit;

  int get rfMaxFrame => router.usingK10
      ? k10.maxFrame
      : capabilities.maxFrame(
          router.usingTnc ? DeviceSources.tnc : DeviceSources.audio,
        );

  String? sendVia(String src, String raw, {void Function(bool)? onK10Result}) {
    if (!DeviceSources.canTransmit(src)) {
      env.log(
        LogLevel.warn,
        router.sourceName(src),
        '该链路为只读，已拒绝发送：${_trunc(raw)}',
      );
      return 'read-only';
    }
    if (src == DeviceSources.k10) {
      return k10.send(src, raw, onK10Result: onK10Result);
    }
    if (src == DeviceSources.tnc || src == DeviceSources.audio) {
      final sender = capabilities.frameSender(src);
      final err = sender == null ? 'send-failed' : sender.sendFrame(raw);
      if (err != null) {
        env.log(
          LogLevel.warn,
          src == DeviceSources.tnc ? 'TNC' : '音频',
          '发送失败（$err）：${_trunc(raw)}',
        );
      } else {
        rfRelay.noteRfTx(raw);
      }
      return err;
    }
    if (src == DeviceSources.acn) {
      if (!capabilities.isConnected(src)) {
        env.log(LogLevel.warn, 'APRSNETCN', '链路没在线，这条没有发：${_trunc(raw)}');
        return 'not-connected';
      }
      final sender = capabilities.lineSender(src);
      final err = sender == null ? 'send-failed' : sender.sendLine(raw);
      if (err != null) {
        env.log(LogLevel.warn, 'APRSNETCN', '发送失败：${_trunc(raw)}');
        return 'send-failed';
      }
      return null;
    }
    final sender = capabilities.lineSender(DeviceSources.aprsIs);
    final err = sender == null ? 'send-failed' : sender.sendLine(raw);
    if (err != null) {
      env.log(LogLevel.warn, '连接', 'APRS-IS 没有发出：${_trunc(raw)}');
      return 'send-failed';
    }
    return null;
  }

  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) => sendVia(
    router.dataSourceMsg,
    router.dataSourceMsg == DeviceSources.k10
        ? raw
        : router.lineForLink(router.dataSourceMsg, raw),
    onK10Result: onK10Result,
  );

  bool sendRaw(String raw) {
    var accepted = false;
    for (final src in router.posTxTargets) {
      if (sendVia(src, router.lineForLink(src, raw)) != null) continue;
      accepted = true;
      if (src != DeviceSources.k10) journal.bumpPacketsTx();
    }
    return accepted;
  }

  void markTx() => _lastTx = clock.now();

  DateTime _lastTx;

  void bumpPacketsTx() => journal.bumpPacketsTx();

  void pushPacket(Packet packet) => journal.pushPacket(packet);

  void bumpAchievement(String key) => achievement.bump(key);

  void clearPackets() => journal.clearPackets();

  String get _destHeader {
    final p = router.txPath;
    final comma = p.indexOf(',');
    return comma < 0 ? p : p.substring(0, comma);
  }

  String get defaultStatusFrame =>
      '$myFullCall>$apalocToCall,TCPIP*:>$_defaultStatusText';

  String? customStatusFrame() {
    final custom = identity.aprsStatusText.trim();
    if (custom.isEmpty) return null;
    var txt = custom.replaceAll(_lineBreaksRe, ' ').trim();
    if (txt.length > statusMaxLen) txt = txt.substring(0, statusMaxLen);
    return '$myFullCall>$_destHeader:>$txt';
  }

  String get myCall => identity.myCall;

  String get myFullCall => identity.myFullCall;

  String sendStatus() {
    var text = identity.aprsStatusText.trim();
    if (text.isEmpty) {
      text = _defaultStatusText;
    }
    if (text.length > statusMaxLen) {
      text = text.substring(0, statusMaxLen);
    }
    text = text.replaceAll(_lineBreaksRe, ' ').trim();
    final raw = '$myFullCall>$_destHeader:>$text';
    if (router.usingK10) {
      sendVia(DeviceSources.k10, raw);
      return raw;
    }
    pushPacket(
      Packet(
        raw,
        myFullCall,
        'APRS',
        'status',
        clock.now(),
        source: router.dataSource,
        info: text,
      ),
    );
    sendRaw(raw);
    lastTx = clock.now();
    env.log(LogLevel.info, '状态', '已发出状态报文：${_trunc(text)}');
    status.setConnPhase(
      router.usingTnc
          ? ConnPhase.statusSentTnc
          : (router.usingAudio
                ? ConnPhase.statusSentAudio
                : ConnPhase.statusSent),
      arg: myCall,
    );
    env.notify();
    status.updateNotification();
    return raw;
  }

  String? validateTnc2(String raw) {
    final line = raw.trim();
    if (line.isEmpty) return 'bad-format';
    final gt = line.indexOf('>');
    if (gt <= 0) return 'bad-format';
    final rest = line.substring(gt + 1);
    final colon = rest.indexOf(':');
    if (colon < 0) return 'bad-format';
    if (rest.substring(0, colon).trim().isEmpty) return 'bad-format';
    return null;
  }

  String? sendPacket(String raw) {
    final line = raw.trim();
    final bad = validateTnc2(line);
    if (bad != null) {
      env.log(
        LogLevel.warn,
        '发送',
        '手动注入被拒绝（格式应为 SRC>DEST,PATH:info）：${_trunc(line)}',
      );
      return bad;
    }
    if (router.usingRf && line.toUpperCase().contains('TCPIP')) {
      env.log(LogLevel.warn, '发送', '报文含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）');
    }
    if (!status.connected) {
      env.log(
        LogLevel.warn,
        '发送',
        '未连接（${router.sourceName(router.dataSource)}），未发送：${_trunc(line)}',
      );
      return 'not-connected';
    }
    if (router.usingK10) return sendVia(DeviceSources.k10, line);
    final src = line.substring(0, line.indexOf('>')).trim();
    pushPacket(
      Packet(
        line,
        src.isEmpty ? myCall : src,
        'APRS',
        'unknown',
        clock.now(),
        info: line,
      ),
    );
    final err = sendVia(router.dataSource, line);
    if (err == null) {
      bumpPacketsTx();
      lastTx = clock.now();
      env.log(LogLevel.info, '发送', '手动注入已发出：${_trunc(line)}');
    } else {
      env.log(LogLevel.warn, '发送', '手动注入发送失败（$err）：${_trunc(line)}');
    }
    env.notify();
    return err;
  }

  String injectRawPacket(String raw) {
    if (raw.trim().isEmpty) return '输入为空';
    try {
      final hdr = StationCoordinator.unwrapThirdParty(
        StationCoordinator.splitTnc2Header(raw),
      );
      if (hdr.src.isEmpty) {
        pushPacket(
          Packet(
            raw.trim(),
            '?',
            'APRS',
            'unknown',
            clock.now(),
            source: 'local',
            info: raw.trim(),
          ),
        );
        env.notify();
        return '格式异常：缺少 > 或 :';
      }
      final src = hdr.src;
      final body = hdr.body;
      final toCall = hdr.toCall;
      if (body.startsWith('!') ||
          body.startsWith('=') ||
          body.startsWith('/') ||
          body.startsWith('@') ||
          body.startsWith("'") ||
          body.startsWith('`')) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          stations.upsert(src, p, raw: raw, toCall: toCall);
          pushPacket(
            Packet(
              raw.trim(),
              src,
              'APRS',
              'position',
              clock.now(),
              info:
                  '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
                  ' · ${maidenhead(p.lat, p.lng)}',
            ),
          );
          env.notify();
          return '已解析台站 $src：'
              '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}'
              ' 网格 ${maidenhead(p.lat, p.lng)}';
        }
      }
      final type = StationCoordinator.packetType(body);
      var info = body;
      if (body.startsWith(':')) {
        final parsed = messaging.parseIncomingMessage(src, body);
        if (parsed != null) info = parsed.$1;
      }
      if (hdr.relay.isNotEmpty) info = '$info  ·  [转递 ${hdr.relay}]';
      pushPacket(
        Packet(
          raw.trim(),
          src,
          'APRS',
          type,
          clock.now(),
          source: 'local',
          info: info,
        ),
      );
      env.notify();
      return '已加入数据包（$src · $type）';
    } catch (e) {
      return '解析异常：$e';
    }
  }

  Future<String?> installMarkPreview() async {
    if (identity.installMarkSent) return null;
    final mark = InstallMark.of(await identity.deviceId());
    if (mark == null) return null;
    return InstallMark.text('APRSlocus', mark, max: statusMaxLen);
  }

  bool commitInstallMark(String text) {
    if (identity.installMarkSent) return false;
    identity.markInstallSent();
    env.log(LogLevel.info, '连接', '首次上线：单独发一帧注册帧 $text');
    return true;
  }

  Future<String?> debugInstallMarkText() async {
    final text = await installMarkPreview();
    if (text == null) return null;
    return commitInstallMark(text) ? text : null;
  }
}
