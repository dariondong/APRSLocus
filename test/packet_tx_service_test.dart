import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/ports/achievement_port.dart';
import 'package:aprslocus/domain/radio/link/ports/audio_mode_port.dart';
import 'package:aprslocus/domain/radio/link/ports/frame_sender.dart';
import 'package:aprslocus/domain/radio/link/ports/heard_port.dart';
import 'package:aprslocus/domain/radio/link/ports/identity_port.dart';
import 'package:aprslocus/domain/radio/link/ports/k10_route_port.dart';
import 'package:aprslocus/domain/radio/link/ports/k10_send_port.dart';
import 'package:aprslocus/domain/radio/link/ports/link_capability_read.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/ports/line_sender.dart';
import 'package:aprslocus/domain/radio/link/ports/messaging_link_port.dart';
import 'package:aprslocus/domain/radio/link/ports/packet_journal_port.dart';
import 'package:aprslocus/domain/radio/link/ports/packet_tx_status_port.dart';
import 'package:aprslocus/domain/radio/link/ports/path_config_port.dart';
import 'package:aprslocus/domain/radio/link/ports/rf_relay_port.dart';
import 'package:aprslocus/domain/radio/link/ports/source_reconcile_port.dart';
import 'package:aprslocus/domain/radio/link/ports/station_upsert_port.dart';
import 'package:aprslocus/domain/radio/link/services/link_source_router.dart';
import 'package:aprslocus/domain/radio/link/services/packet_tx_service.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/services/station_directory.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/parsed_position.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_link_environment.dart';
import 'support/fakes/fake_link_status.dart';
import 'support/fakes/fake_timers.dart';

class _Line implements LineSender {
  _Line(this.err);

  String? err;
  final sent = <String>[];

  @override
  String? sendLine(String raw) {
    sent.add(raw);
    return err;
  }
}

class _Frame implements FrameSender {
  _Frame(this.err);

  String? err;
  final sent = <String>[];

  @override
  int get txFrames => sent.length;

  @override
  int get rxFrames => 0;

  @override
  String? sendFrame(
    String raw, {
    bool Function()? allowed,
    void Function(bool ok)? onResult,
  }) {
    sent.add(raw);
    return err;
  }
}

class _Cap implements LinkCapabilityRead {
  final line = <String, _Line>{};
  final frame = <String, _Frame>{};
  final connected = <String>{};

  @override
  LineSender? lineSender(String src) => line[src];

  @override
  FrameSender? frameSender(String src) => frame[src];

  @override
  bool isConnected(String src) => connected.contains(src);

  @override
  int maxFrame(String src) => 256;
}

class _Identity implements IdentityPort {
  @override
  String myCall = 'BG7LZQ';

  @override
  String myFullCall = 'BG7LZQ-9';

  @override
  String aprsStatusText = '';

  @override
  bool installMarkSent = false;

  int markCalls = 0;

  @override
  void markInstallSent() {
    markCalls++;
    installMarkSent = true;
  }

  @override
  Future<String> deviceId() async => 'test-device-id';
}

class _Journal implements PacketJournalPort {
  final packets = <Packet>[];
  int bump = 0;
  int clear = 0;

  @override
  void pushPacket(Packet packet) => packets.add(packet);

  @override
  void bumpPacketsTx() => bump++;

  @override
  void clearPackets() => clear++;
}

class _Ach implements AchievementPort {
  final keys = <String>[];

  @override
  void bump(String key) => keys.add(key);
}

class _Stations implements StationUpsertPort {
  int calls = 0;

  @override
  void upsert(String call, ParsedPos pos, {String? raw, String? toCall}) =>
      calls++;
}

class _Messaging implements MessagingLinkPort {
  @override
  (String, String?)? parseIncomingMessage(String src, String body) => null;

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) => true;

  @override
  void flushPendingTx() {}

  @override
  void clearPendingTx() {}

  @override
  void stopAllMsgResend() {}
}

class _K10 implements K10SendPort {
  final sent = <String>[];

  @override
  String? send(String src, String raw, {void Function(bool)? onK10Result}) {
    sent.add(raw);
    return null;
  }

  @override
  int get messageByteLimit => 60;

  @override
  int get maxFrame => 256;
}

class _TxStatus implements PacketTxStatusPort {
  bool connectedValue = false;
  final phases = <ConnPhase>[];
  int updates = 0;

  @override
  bool get connected => connectedValue;

  @override
  void setConnPhase(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      phases.add(phase);

  @override
  void updateNotification() => updates++;
}

class _Rf implements RfRelayPort {
  final tx = <String>[];

  @override
  void clearRfSession() {}

  @override
  void rfSessionEnded(String source) {}

  @override
  void noteRfTx(String raw) => tx.add(raw);

  @override
  void noteK10Tx(String preview, {required String kind, required String info}) {}

  @override
  void recordRfRelay(String event) {}

  @override
  int get rfEpoch => 0;

  @override
  void clearK10Acks() {}

  @override
  void clearIgateDedupe() {}
}

class _NoopAudio implements AudioModePort {
  @override
  bool get icomLanSelected => false;

  @override
  bool get deviceSelected => true;
}

class _NoopHeard implements HeardPort {
  @override
  void clearHeard() {}
}

class _NoopK10Route implements K10RoutePort {
  @override
  bool get k10GlobalTxReady => false;

  @override
  bool get k10On => false;

  @override
  bool get k10ReceivingAprs => false;

  @override
  String? k10PreviousPos;

  @override
  String? k10PreviousMsg;

  @override
  List<String>? k10PreviousExtras;

  @override
  String k10Path(String src) => '';

  @override
  String? get k10RadioCall => null;
}

class _NoopPath implements PathConfigPort {
  @override
  String get myFullCall => 'BG7LZQ-9';

  @override
  bool get satelliteMode => false;

  @override
  String get satPath => '';

  @override
  String rfPath(String src) => '';

  @override
  String toCallOf(String src) => 'APALOC';
}

class _NoopReconcile implements SourceReconcilePort {
  @override
  Future<void> reconcileSources() async {}

  @override
  void refreshConnected() {}

  @override
  void disarmK10({bool restoreRoutes = false}) {}

  @override
  void resetK10BeaconState() {}

  @override
  void resetK10WorkMode() {}
}

class _NoopStations implements StationDirectory {
  @override
  List<Station> get stations => const [];

  @override
  void bumpStationsVersion() {}

  @override
  void saveStations() {}
}

class _Harness {
  _Harness() {
    router = LinkSourceRouter(
      hub: status,
      env: LinkEnvironment(
        l10n: _env.l10n,
        log: _env.log,
        persist: _env.persist,
        notify: _env.notify,
        notifyRx: _env.notifyRx,
        reloadUi: _env.reloadUi,
      ),
      messaging: messaging,
      stations: _NoopStations(),
      audioMode: _NoopAudio(),
      heard: _NoopHeard(),
      rfRelay: rf,
      k10Route: _NoopK10Route(),
      pathConfig: _NoopPath(),
      reconcile: _NoopReconcile(),
    );
    service = PacketTxService(
      capabilities: cap,
      router: router,
      env: LinkEnvironment(
        l10n: _env.l10n,
        log: _env.log,
        persist: _env.persist,
        notify: _env.notify,
        notifyRx: _env.notifyRx,
        reloadUi: _env.reloadUi,
      ),
      rfRelay: rf,
      identity: identity,
      journal: journal,
      achievement: ach,
      stations: stations,
      messaging: messaging,
      clock: clock,
      k10: k10,
      status: txStatus,
    );
  }

  final status = FakeLinkStatus();
  final _env = FakeLinkEnvironment();
  final cap = _Cap();
  final identity = _Identity();
  final journal = _Journal();
  final ach = _Ach();
  final stations = _Stations();
  final messaging = _Messaging();
  final clock = FakeClock();
  final k10 = _K10();
  final txStatus = _TxStatus();
  final rf = _Rf();
  late final LinkSourceRouter router;
  late final PacketTxService service;

  FakeLinkEnvironment get env => _env;
}

void main() {
  test('sendVia 错误码与成功路径逐字保持', () {
    final h = _Harness();
    expect(h.service.sendVia(DeviceSources.box, 'x'), 'read-only');
    expect(h.cap.line[DeviceSources.acn], isNull);
    h.cap.line[DeviceSources.acn] = _Line('send-failed');
    expect(h.service.sendVia(DeviceSources.acn, 'x'), 'not-connected');
    h.cap.connected.add(DeviceSources.acn);
    expect(h.service.sendVia(DeviceSources.acn, 'x'), 'send-failed');
    h.cap.line[DeviceSources.acn] = _Line(null);
    expect(h.service.sendVia(DeviceSources.acn, 'x'), isNull);

    h.cap.frame[DeviceSources.tnc] = _Frame(null);
    expect(h.service.sendVia(DeviceSources.tnc, 'A>B:C'), isNull);
    expect(h.rf.tx, ['A>B:C']);
    h.cap.frame[DeviceSources.tnc] = _Frame('busy');
    expect(h.service.sendVia(DeviceSources.tnc, 'A>B:C'), 'busy');
  });

  test('sendVia 的 K10 分支经窄端口转发', () {
    final h = _Harness();
    expect(h.service.sendVia(DeviceSources.k10, 'A>B:C'), isNull);
    expect(h.k10.sent, ['A>B:C']);
  });

  test('validateTnc2 逐字保持', () {
    final h = _Harness();
    expect(h.service.validateTnc2(''), 'bad-format');
    expect(h.service.validateTnc2('  '), 'bad-format');
    expect(h.service.validateTnc2('A'), 'bad-format');
    expect(h.service.validateTnc2('>B:C'), 'bad-format');
    expect(h.service.validateTnc2('A>B'), 'bad-format');
    expect(h.service.validateTnc2('A> :hi'), 'bad-format');
    expect(h.service.validateTnc2('A>B:'), isNull);
    expect(h.service.validateTnc2('A>B:hi'), isNull);
  });

  test('sendPacket 未连接返回 not-connected 且不入包', () {
    final h = _Harness();
    expect(h.service.sendPacket('A>B:C'), 'not-connected');
    expect(h.journal.packets, isEmpty);
  });

  test('injectRawPacket 空输入与格式异常分别返回原文案', () {
    final h = _Harness();
    expect(h.service.injectRawPacket(''), '输入为空');
    expect(h.service.injectRawPacket('   '), '输入为空');
    expect(h.service.injectRawPacket('no-header'), contains('格式异常'));
  });

  test('markTx/计数/clearPackets 走各自端口', () {
    final h = _Harness();
    final before = h.service.lastTx;
    h.clock.advance(const Duration(seconds: 1));
    h.service.markTx();
    expect(h.service.lastTx.isAfter(before), isTrue);
    h.service.bumpPacketsTx();
    h.service.bumpAchievement('first-login');
    h.service.clearPackets();
    expect(h.journal.bump, 1);
    expect(h.ach.keys, ['first-login']);
    expect(h.journal.clear, 1);
  });

  test('安装标记：未发送时生成文本，提交后不再重复', () async {
    final h = _Harness();
    h.identity.installMarkSent = true;
    expect(await h.service.installMarkPreview(), isNull);
    h.identity.installMarkSent = false;
    expect(h.service.commitInstallMark('mark'), isTrue);
    expect(h.identity.markCalls, 1);
    expect(h.service.commitInstallMark('mark'), isFalse);
  });

  test('k10MessageByteLimit/rfMaxFrame 取端口值', () {
    final h = _Harness();
    expect(h.service.k10MessageByteLimit, 60);
    expect(h.service.rfMaxFrame, 256);
  });

  test('sendVia APRS-IS 失败记 warn 日志且返回 send-failed，成功无日志', () {
    final h = _Harness();
    h.cap.line[DeviceSources.aprsIs] = _Line('send-failed');
    expect(h.service.sendVia(DeviceSources.aprsIs, 'A>B:hello'), 'send-failed');
    expect(h.env.logs.length, 1);
    expect(h.env.logs.single.$1, LogLevel.warn);
    expect(h.env.logs.single.$2, '连接');
    expect(h.env.logs.single.$3, 'APRS-IS 没有发出：A>B:hello');

    h.env.logs.clear();
    h.cap.line[DeviceSources.aprsIs] = _Line(null);
    expect(h.service.sendVia(DeviceSources.aprsIs, 'A>B:hello'), isNull);
    expect(h.env.logs, isEmpty);
  });
}
