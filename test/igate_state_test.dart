import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';
import 'package:aprslocus/domain/radio/link_orchestrator.dart';
import 'package:aprslocus/domain/radio/rf_relay_and_igate_coordinator.dart';
import 'package:aprslocus/model/consent.dart';
import 'package:aprslocus/model/device/pkwdwpl_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_container.dart';
import 'support/fakes/fake_secure_key_value_store.dart';

class _TestAprs extends AprsConnector {
  bool accept = true;
  final sent = <String>[];
  @override
  Future<bool> connect() async {
    connected = true;
    emitLine('# logresp $callsign verified');
    return true;
  }

  @override
  bool send(String raw) {
    if (!accept) return false;
    sent.add(raw);
    return true;
  }

  @override
  void disconnect() {
    connected = false;
  }
}

class _GateHarness {
  _GateHarness._({
    required this.app,
    required this.aprs,
    required this.links,
    required this.igate,
  });

  factory _GateHarness() {
    final app = TestAppContainer();
    final c = app.container;
    final aprs = _TestAprs();
    late final RfRelayAndIgateCoordinator igate;
    final links = LinkOrchestrator(
      credentials: inMemoryCredentialStore(),
      aprs: aprs,
      onHasConsent: c.gateRepository.hasConsent,
      onEnsureConsent: (want, {then}) =>
          c.gateRepository.ensureConsent(want, then: then),
      getMyCall: () => c.identityRepository.myCall,
      getMyFullCall: () => c.identityRepository.myFullCall,
      onClearRfSession: () => igate.clearRfSession(),
      onRfSessionEnded: (src) => igate.rfSessionEnded(src),
      onNoteRfTx: (raw) => igate.noteRfTx(raw),
      onClearK10Acks: () => igate.clearK10Acks(),
      onClearIgateDedupe: () => igate.clearIgateDedupe(),
    );
    igate = RfRelayAndIgateCoordinator(
      k10: links.k10,
      tnc: links.tnc,
      audio: links.audio,
      inboundRawFrames: links.inboundRawFrames,
      inboundWaypoints: links.inboundWaypoints,
      sessionEndedSources: links.sessionEndedSources,
      myFullCall: () => c.identityRepository.myFullCall,
      isBlacklistBlocked: () => c.gateRepository.blacklistHit != null,
      hasConsent: c.gateRepository.hasConsent,
      onEnsureRfConsent: ([then]) => c.linkOrchestrator.ensureRfConsent(then),
      onEnsureIgateConsent: ([then]) => c.gateRepository.ensureIgateConsent(then),
      isPasscodeInvalid: () => links.passcodeInvalid,
      onSetPasscodeInvalid: (v) => links.passcodeInvalid = v,
      isUp: links.isUp,
      isPkwdwplOn: () => links.pkwdwplOn,
      isAprsIsOn: () => links.aprsIsOn,
      activeRfSource: () => links.activeRfSource,
      isUsingRf: () => links.usingRf,
      isUsingK10: () => links.usingK10,
      pathFor: links.pathFor,
      destHeader: () => links.destHeader,
      isConnConnected: () => links.connConnected,
      onSetConnUnverified: links.setConnUnverified,
      enabledSources: () => links.enabledSources,
      onSendAprs: links.sendAprs,
      wireK10OnInit: false,
    );
    return _GateHarness._(app: app, aprs: aprs, links: links, igate: igate);
  }

  final TestAppContainer app;
  final _TestAprs aprs;
  final LinkOrchestrator links;
  final RfRelayAndIgateCoordinator igate;

  AppContainer get c => app.container;

  void feedLogresp(String line) =>
      igate.handleServerLine(line, rf: false, source: AppContainer.srcAprsIs);

  void feedTnc(String line) =>
      igate.gateRfToIsLine(line, source: AppContainer.srcTnc);

  void feedWpl(PkwdwplFix fix) => igate.handlePkwdwplFix(fix);

  void dispose() {
    igate.dispose();
    links.dispose();
    app.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<_GateHarness> fresh() async {
    final h = _GateHarness();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    h.c.gateRepository.debugGrantConsent();
    h.feedLogresp('# logresp ${h.c.identityRepository.myFullCall} verified');
    return h;
  }

  const rfLine = 'BG7LZQ-9>APALOC,WIDE1-1*,WIDE2-1*:!2230.00N/11400.00E>test';

  const qLine = 'BH7NOR-9>APDW16,WIDE1-1,qAR,BH7NOR-10:!2230.00N/11400.00E>';

  Future<_GateHarness> armed() async {
    final h = await fresh();
    await h.links.toggleSource(AppContainer.srcTnc, true);
    h.links.adoptDeviceLink(AppContainer.srcTnc, true);
    h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
    h.igate.setIgateEnabled(true);
    return h;
  }

  test('未验证、撤权和发送失败不计成功，失败后可接收同一帧', () async {
    final h = await armed();
    addTearDown(h.dispose);
    h.feedLogresp('# logresp ${h.c.identityRepository.myFullCall} unverified');
    h.feedTnc(rfLine);
    expect(h.igate.igateGated, 0);
    h.feedLogresp('# logresp ${h.c.identityRepository.myFullCall} verified');
    h.aprs.accept = false;
    h.feedTnc(rfLine);
    expect(h.igate.igateGated, 0);
    expect(h.igate.igateLastRfReject, 'send-failed');
    h.aprs.accept = true;
    h.feedTnc(rfLine);
    expect(h.igate.igateGated, 1);
    expect(h.aprs.sent.last, contains('WIDE2-1*,qAO,'));
    await h.c.gateRepository.revokeConsent(ConsentScope.igate);
    h.feedTnc('N1ABC>APRS:>new');
    expect(h.igate.igateGated, 1);
  });

  group('网关统计：射频收到数（判断「到底是没流量还是没转递」）', () {
    test('网关没开时也计射频收到数 —— 这正是它的用处', () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      expect(h.igate.igateEnabled, isFalse);

      h.feedTnc(rfLine);
      expect(h.igate.igateRfSeen, 1, reason: '射频流量与网关开关无关，必须能单独看出');
      expect(h.igate.igateGated, 0);
      h.dispose();
    });

    test('射频链路断了就不记 —— 0 必须是真的 0（否则它会去证明「射频没问题」）',
        () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      h.igate.setIgateEnabled(true);

      h.links.adoptDeviceLink(AppContainer.srcTnc, false);
      expect(h.igate.igateRfUp, isFalse);
      h.feedTnc(rfLine);
      h.feedTnc(qLine);
      expect(h.igate.igateRfSeen, 0, reason: '链路断了就没有「射频收到」这回事');
      expect(h.igate.igateBlocked, 0, reason: '顺带：断链期间的拒收也不该记账');
      expect(h.igate.igateIdleReason, 'rf-down');

      h.links.adoptDeviceLink(AppContainer.srcTnc, true);
      h.feedTnc(rfLine);
      expect(h.igate.igateRfSeen, 1);
      expect(h.igate.igateGated, 1);
      h.dispose();
    });
  });

  group('航点走与 TNC 相同的网关路径', () {
    PkwdwplFix wplFix() =>
        PkwdwplParser.parse(r'$GPWPL,3440.81,N,11225.98,E,BD6JQR-7*26').fix!;

    test('网关没开时不上传；开了且 APRS-IS 在线才转递', () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcPkwdwpl, true);
      h.links.adoptDeviceLink(AppContainer.srcPkwdwpl, true);
      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      expect(h.igate.igateEnabled, isFalse);

      h.feedWpl(wplFix());
      expect(h.igate.igateGated, 0, reason: '网关没开，一条都不能上传');

      h.igate.setIgateEnabled(true);
      h.feedWpl(wplFix());
      expect(h.igate.igateGated, 1);
      h.dispose();
    });

    test('同一呼号 + 同一坐标只上传一次', () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcPkwdwpl, true);
      h.links.adoptDeviceLink(AppContainer.srcPkwdwpl, true);
      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      h.igate.setIgateEnabled(true);
      h.feedWpl(wplFix());
      h.feedWpl(wplFix());
      expect(h.igate.igateGated, 1);
      h.dispose();
    });
  });

  group('网关统计：为什么是 0（igateIdleReason）', () {
    test('没勾射频来源 → no-rf-source', () async {
      final h = await fresh();
      h.igate.setIgateEnabled(true);
      expect(h.igate.igateIdleReason, 'no-rf-source');
      h.dispose();
    });

    test('勾了射频但链路没连上 → rf-down（不是「没勾」，得分开说）', () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      h.igate.setIgateEnabled(true);
      expect(h.links.isUp(AppContainer.srcTnc), isFalse);
      expect(h.igate.igateReady, isTrue, reason: '配置层面确实勾了');
      expect(h.igate.igateRfUp, isFalse);
      expect(h.igate.igateIdleReason, 'rf-down');
      h.dispose();
    });

    test('射频在收但 APRS-IS 没连上 → is-down，且数字保持 0（有据可查）', () async {
      final h = await fresh();
      await h.links.toggleSource(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcTnc, true);
      h.igate.setIgateEnabled(true);
      expect(h.igate.igateIdleReason, 'is-down');

      h.feedTnc(rfLine);
      h.feedTnc(rfLine.replaceAll('BG7LZQ-9', 'BH7NOR-9'));
      expect(h.igate.igateRfSeen, 2, reason: '射频确实收到了');
      expect(h.igate.igateGated, 0, reason: 'IS 没连上，一条都不该转');
      expect(h.igate.igateIdleReason, 'is-down');

      h.links.adoptDeviceLink(AppContainer.srcAprsIs, true);
      expect(h.igate.igateIdleReason, '');
      h.feedTnc('BI7NOR-2>APRS,WIDE1-1*:>hello');
      expect(h.igate.igateGated, 1);
      h.dispose();
    });

    test('条件齐了就没有「为什么」可说（空串）', () async {
      final h = await armed();
      expect(h.igate.igateIdleReason, '');
      h.feedTnc(rfLine);
      expect(h.igate.igateGated, 1);
      expect(h.igate.igateRfSeen, 1);
      h.dispose();
    });

    test('射频在收、IS 也连着，但全被环路防护拒收 → all-rejected（在正确工作）',
        () async {
      final h = await armed();
      h.feedTnc(qLine);
      expect(h.igate.igateRfSeen, 1);
      expect(h.igate.igateGated, 0);
      expect(h.igate.igateBlocked, 1);
      expect(h.igate.igateIdleReason, 'all-rejected');
      h.dispose();
    });
  });

  group('网关统计：不该被自己清零 / 漏计', () {
    test('关掉再打开网关**不清统计**（否则用户一折腾，历史数字就永远看不见）',
        () async {
      final h = await armed();
      h.feedTnc(rfLine);
      h.feedTnc(qLine);
      expect(h.igate.igateRfSeen, 2);
      expect(h.igate.igateGated, 1);

      h.igate.setIgateEnabled(false);
      expect(h.igate.igateRfSeen, 2, reason: '关网关不该改历史');
      expect(h.igate.igateGated, 1);

      h.igate.setIgateEnabled(true);
      expect(h.igate.igateRfSeen, 2,
          reason: '「不涨 → 关掉再打开」是用户的第一反应；若这会清零，'
              '统计就永远显示 0，看起来像从没工作过');
      expect(h.igate.igateGated, 1);
      h.dispose();
    });

    test('清空统计只认「清空统计」这个动作', () async {
      final h = await armed();
      h.feedTnc(rfLine);
      expect(h.igate.igateGated, 1);
      h.igate.resetIgateStats();
      expect(h.igate.igateRfSeen, 0);
      expect(h.igate.igateGated, 0);
      h.dispose();
    });

    test('切换射频来源会清掉去重表，但不动统计', () async {
      final h = await armed();
      h.feedTnc(rfLine);
      h.feedTnc(rfLine);
      expect(h.igate.igateGated, 1);
      expect(h.igate.igateDupDropped, 1);

      await h.links.toggleSource(AppContainer.srcTnc, false);
      await h.links.toggleSource(AppContainer.srcTnc, true);
      h.links.adoptDeviceLink(AppContainer.srcTnc, true);
      h.feedTnc(rfLine);
      expect(h.igate.igateGated, 2, reason: '去重表清了，首包必须转得出去');
      expect(h.igate.igateRfSeen, 3, reason: '统计不该被清 —— 用户正要用它对比换配置前后');
      h.dispose();
    });
  });

  group('网关统计：真实解码器的产物也能被转递（接缝）', () {
    test('AX.25 → TNC2 的形状不会被网关判成畸形', () async {
      final h = await armed();

      final tnc2 = Ax25.decodeToTnc2(Ax25.encodeUi(
        source: 'BG7LZQ-9',
        dest: 'APALOC',
        digis: ['WIDE1-1', 'WIDE2-1'],
        info: '!2230.00N/11400.00E>test',
      ));
      expect(tnc2, isNotNull);
      h.feedTnc(tnc2!);
      expect(h.igate.igateGated, 1, reason: '解码器与网关判据必须对得上');
      h.dispose();
    });
  });
}
