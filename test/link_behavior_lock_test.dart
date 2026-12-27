import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/data/sources/pref_write_cache.dart';
import 'package:aprslocus/domain/device/k10_work_mode.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/domain/radio/input_history.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:aprslocus/domain/radio/link/services/input_history_store.dart';
import 'package:aprslocus/app/services/link_orchestrator.dart';
import 'package:aprslocus/domain/radio/tnc/conn_phase.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_secure_key_value_store.dart';
import 'support/fakes/fake_timers.dart';

class _LockAprs extends AprsConnector {
  bool accept = true;
  String? rejectContains;
  final sent = <String>[];
  int connectCalls = 0;
  int disconnectCalls = 0;

  @override
  Future<bool> connect() async {
    connectCalls++;
    connected = accept;
    return accept;
  }

  @override
  bool send(String raw) {
    if (!accept) return false;
    final rej = rejectContains;
    if (rej != null && raw.contains(rej)) return false;
    sent.add(raw);
    return true;
  }

  @override
  void disconnect() {
    disconnectCalls++;
    connected = false;
  }

  void drop() {
    connected = false;
    emitDisconnected();
  }
}

class _LockHarness {
  _LockHarness._({
    required this.aprs,
    required this.links,
    required this.clock,
    required this.timers,
    required this.store,
    required this.secure,
    required this.historyStore,
  });

  factory _LockHarness({
    Map<String, Object?>? prefs,
    String statusText = '',
    void Function(bool armed)? onSetBeaconArmed,
    void Function(bool enabled)? onSetBeaconEnabled,
    void Function()? onClearK10Acks,
    void Function()? onClearPendingTx,
    void Function()? onStopAllMsgResend,
    void Function(Packet packet)? onPushPacket,
    void Function()? onBumpPacketsTx,
    void Function()? onClearPackets,
    void Function(String key)? onBumpAchievement,
  }) {
    final clock = FakeClock();
    final timers = FakeTimerFactory(clock);
    final aprs = _LockAprs()..server = 'test.example';
    final store = FakeKeyValueStore(prefs);
    final secure = FakeSecureKeyValueStore();
    late final InputHistoryStore historyStore;
    historyStore = InputHistoryStore(
      env: LinkEnvironment(
        l10n: () => throw UnimplementedError(),
        log: (level, source, message) {},
        persist: () {},
        notify: () {},
        notifyRx: () {},
        reloadUi: () {},
      ),
    );
    final links = LinkOrchestrator(
      credentials: inMemoryCredentialStore(
        secure: secure,
        prefs: PreferencesDao(store),
      ),
      aprs: aprs,
      clock: clock,
      timers: timers,
      inputHistoryStore: historyStore,
      getMyCall: () => 'BG7LZQ',
      getMyFullCall: () => 'BG7LZQ-9',
      getAprsStatusText: () => statusText,
      onSetBeaconArmed: onSetBeaconArmed,
      onSetBeaconEnabled: onSetBeaconEnabled,
      onClearK10Acks: onClearK10Acks,
      onClearPendingTx: onClearPendingTx,
      onStopAllMsgResend: onStopAllMsgResend,
      onPushPacket: onPushPacket,
      onBumpPacketsTx: onBumpPacketsTx,
      onClearPackets: onClearPackets,
      onBumpAchievement: onBumpAchievement,
      onLog: (level, source, message) {},
    );
    return _LockHarness._(
      aprs: aprs,
      links: links,
      clock: clock,
      timers: timers,
      store: store,
      secure: secure,
      historyStore: historyStore,
    );
  }

  final _LockAprs aprs;
  final LinkOrchestrator links;
  final FakeClock clock;
  final FakeTimerFactory timers;
  final FakeKeyValueStore store;
  final FakeSecureKeyValueStore secure;
  final InputHistoryStore historyStore;

  void dispose() => links.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('连接状态序列', () {
    test('空闲→连接→手动断开的 ConnPhase 与 userDisconnected 转换', () async {
      final h = _LockHarness();
      try {
        expect(h.links.connPhase, ConnPhase.idle);
        expect(h.links.connected, isFalse);
        expect(h.links.userDisconnected, isFalse);

        await h.links.toggleConnect();
        expect(h.aprs.connectCalls, 1);
        expect(h.links.isUp(AppContainer.srcAprsIs), isTrue);
        expect(h.links.connected, isTrue);
        expect(h.links.connPhase, ConnPhase.online);
        expect(h.links.userDisconnected, isFalse);

        await h.links.toggleConnect();
        expect(h.aprs.disconnectCalls, greaterThanOrEqualTo(1));
        expect(h.links.isUp(AppContainer.srcAprsIs), isFalse);
        expect(h.links.connected, isFalse);
        expect(h.links.userDisconnected, isTrue);
        expect(h.links.connPhase, ConnPhase.manual);
      } finally {
        h.dispose();
      }
    });

    test('服务器断联后按退避自动重连并恢复在线', () async {
      final h = _LockHarness();
      try {
        await h.links.toggleConnect();
        expect(h.links.isUp(AppContainer.srcAprsIs), isTrue);
        expect(h.aprs.connectCalls, 1);

        h.aprs.drop();
        await Future<void>.delayed(Duration.zero);
        expect(h.links.connPhase, ConnPhase.linkLostServer);
        expect(h.links.isUp(AppContainer.srcAprsIs), isFalse);

        h.timers.advance(const Duration(seconds: 8));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        expect(h.aprs.connectCalls, 2);
        expect(h.links.isUp(AppContainer.srcAprsIs), isTrue);
        expect(h.links.connPhase, ConnPhase.online);

        h.aprs.drop();
        await Future<void>.delayed(Duration.zero);
        h.timers.advance(const Duration(seconds: 8));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        expect(h.aprs.connectCalls, 3);
        expect(h.links.isUp(AppContainer.srcAprsIs), isTrue);
      } finally {
        h.dispose();
      }
    });

    test('未填服务器时点击连接只递增 connectNoServerSeq 不发起连接', () async {
      final h = _LockHarness();
      try {
        h.aprs.server = '';
        h.aprs.wsUrl = null;
        final seq = h.links.connectNoServerSeq;
        await h.links.toggleConnect();
        expect(h.links.connectNoServerSeq, seq + 1);
        expect(h.aprs.connectCalls, 0);
        expect(h.links.connPhase, ConnPhase.idle);
      } finally {
        h.dispose();
      }
    });

    test('plannedLinkChange 显式置 userDisconnected 且复位 beaconArmed', () {
      var armed = true;
      final h = _LockHarness(onSetBeaconArmed: (v) => armed = v);
      try {
        h.links.plannedLinkChange(disconnecting: true);
        expect(h.links.userDisconnected, isTrue);
        expect(armed, isFalse);
        h.links.plannedLinkChange(disconnecting: false);
        expect(h.links.userDisconnected, isFalse);
      } finally {
        h.dispose();
      }
    });
  });

  group('来源切换与回退', () {
    test('允许关闭最后一条来源；移除当前源时两条来源各自回退', () async {
      final h = _LockHarness();
      try {
        await h.links.toggleSource(AppContainer.srcTnc, true);
        expect(h.links.enabledSources, contains(AppContainer.srcTnc));
        h.links.setTxSource(AppContainer.srcTnc);
        h.links.setTxMsgSource(AppContainer.srcTnc);
        expect(h.links.dataSource, AppContainer.srcTnc);
        expect(h.links.dataSourceMsg, AppContainer.srcTnc);

        await h.links.toggleSource(AppContainer.srcTnc, false);
        expect(h.links.dataSource, AppContainer.srcAprsIs);
        expect(h.links.dataSourceMsg, AppContainer.srcAprsIs);

        await h.links.toggleSource(AppContainer.srcAprsIs, false);
        expect(h.links.enabledSources, isEmpty);
        expect(h.links.readOnlyMode, isTrue);
      } finally {
        h.dispose();
      }
    });

    test('从 K10 切走发射源时 beacon 与 K10 工作模式复位', () {
      var armed = true;
      var enabled = true;
      final h = _LockHarness(
        onSetBeaconArmed: (v) => armed = v,
        onSetBeaconEnabled: (v) => enabled = v,
      );
      try {
        h.links.dataSource = AppContainer.srcK10;
        h.links.k10WorkMode = K10WorkMode.radio;
        h.links.setTxSource(AppContainer.srcAprsIs);
        expect(h.links.dataSource, AppContainer.srcAprsIs);
        expect(armed, isFalse);
        expect(enabled, isFalse);
        expect(h.links.k10WorkMode, K10WorkMode.custom);
      } finally {
        h.dispose();
      }
    });

    test('消息源从 K10 切走时清理 ACK、待发与重发并复位工作模式', () {
      var acks = 0;
      var pending = 0;
      var resend = 0;
      final h = _LockHarness(
        onClearK10Acks: () => acks++,
        onClearPendingTx: () => pending++,
        onStopAllMsgResend: () => resend++,
      );
      try {
        h.links.dataSourceMsg = AppContainer.srcK10;
        h.links.k10WorkMode = K10WorkMode.radio;
        h.links.setTxMsgSource(AppContainer.srcAprsIs);
        expect(h.links.dataSourceMsg, AppContainer.srcAprsIs);
        expect(acks, 1);
        expect(pending, 1);
        expect(resend, 1);
        expect(h.links.k10WorkMode, K10WorkMode.custom);
      } finally {
        h.dispose();
      }
    });

    test('srcK10 不进 enabledSources；非法 src 归一化为 aprsis', () {
      final h = _LockHarness();
      try {
        expect(h.links.normalizeSrc('garbage'), AppContainer.srcAprsIs);
        expect(h.links.normalizeSrc(AppContainer.srcK10), AppContainer.srcK10);
        expect(h.links.enabledSources.contains(AppContainer.srcK10), isFalse);
      } finally {
        h.dispose();
      }
    });
  });

  group('偏好键往返', () {
    test('save/reset 覆盖 16 键，含历史上限与默认值复位', () async {
      final h = _LockHarness();
      try {
        final allKeys = <String>{
          ...h.links.prefKeys,
          ...h.historyStore.prefKeys,
          ...h.links.sourceRouter.prefKeys,
        };
        expect(
          allKeys,
          containsAll(<String>[
            'packetSearchHistory',
            'serverHistory',
            'server',
            'port',
            'aprsAccount',
            'statusIntervalSec',
            'acnOn',
            'acnServer',
            'acnPort',
            'acnHttpPort',
            'acnAccount',
            'dataSource',
            'dataSourceMsg',
            'enabledSources',
            'posTxExtra',
            'advChannels',
          ]),
        );
        expect(allKeys.length, 16);
        expect(h.links.prefKeys.contains('packetSearchHistory'), isFalse);
        expect(h.historyStore.prefKeys, {
          'packetSearchHistory',
          'serverHistory',
        });
        expect(h.links.sourceRouter.prefKeys, {
          'dataSource',
          'dataSourceMsg',
          'enabledSources',
          'posTxExtra',
          'advChannels',
        });

        for (var i = 0; i < 10; i++) {
          h.links.rememberInput(InputHistory.packetSearch, 'q$i');
        }
        expect(h.links.packetSearchHistory.length, 8);
        expect(h.links.packetSearchHistory.first, 'q9');

        h.links.advChannels = true;
        final writer = PrefWriteCache(h.store);
        await h.historyStore.save(writer);
        await h.links.save(writer);
        await h.links.sourceRouter.save(writer);
        expect(h.store.getStringList('packetSearchHistory')?.length, 8);
        expect(h.store.getBool('advChannels'), isTrue);

        await h.historyStore.resetToDefaults();
        await h.links.resetToDefaults();
        await h.links.sourceRouter.resetToDefaults();
        expect(h.links.packetSearchHistory, isEmpty);
        expect(h.links.serverHistory, isEmpty);
        expect(h.links.dataSource, AppContainer.srcAprsIs);
        expect(h.links.dataSourceMsg, AppContainer.srcAprsIs);
        expect(h.links.advChannels, isFalse);
        expect(h.links.enabledSources, {AppContainer.srcAprsIs});
      } finally {
        h.dispose();
      }
    });

    test('load：旧 acnOn 键并入 enabledSources，非法 dataSource 回退', () async {
      final h = _LockHarness(
        prefs: {
          'acnOn': true,
          'dataSource': 'bogus',
          'enabledSources': ['tnc', 'k10'],
          'posTxExtra': ['k10', 'tnc', 'bogus'],
          'acnHttpPort': 99999,
        },
      );
      try {
        final reader = _prefsDao(h.store);
        await h.historyStore.load(reader);
        await h.links.load(reader);
        await h.links.sourceRouter.load(reader);
        expect(
          h.links.dataSource,
          AppContainer.srcTnc,
          reason: '非法 dataSource 回退到首个可发射的已启用源',
        );
        expect(h.links.dataSourceMsg, AppContainer.srcTnc);
        expect(h.links.enabledSources, contains(AppContainer.srcAcn));
        expect(h.links.enabledSources, contains(AppContainer.srcTnc));
        expect(h.links.enabledSources.contains(AppContainer.srcK10), isFalse);
        expect(h.links.posTxExtra.contains(AppContainer.srcK10), isFalse);
        expect(h.links.acnHttpPort, 8899);
      } finally {
        h.dispose();
      }
    });
  });

  group('状态包发送间隔', () {
    test('默认 30，set/save/load/reset 往返', () async {
      final h = _LockHarness();
      try {
        expect(h.links.statusIntervalSec, 30);
        h.links.setStatusIntervalSec(120);
        expect(h.links.statusIntervalSec, 120);
        h.links.setStatusIntervalSec(-5);
        expect(h.links.statusIntervalSec, 0);
        h.links.setStatusIntervalSec(120);
        final writer = PrefWriteCache(h.store);
        await h.links.save(writer);
        expect(h.store.getInt('statusIntervalSec'), 120);
        await h.links.resetToDefaults();
        expect(h.links.statusIntervalSec, 30);

        final h2 = _LockHarness(prefs: {'statusIntervalSec': 300});
        try {
          await h2.links.load(_prefsDao(h2.store));
          expect(h2.links.statusIntervalSec, 300);
        } finally {
          h2.dispose();
        }
      } finally {
        h.dispose();
      }
    });

    test('0：连接后停止周期状态包，注册状态包仍发送', () async {
      final h = _LockHarness();
      try {
        h.links.setStatusIntervalSec(0);
        await h.links.toggleConnect();
        expect(h.aprs.sent.any((f) => f.contains('APRSlocus CONNECT')), isTrue);
        h.aprs.sent.clear();
        h.links.startTimers();
        h.timers.advance(const Duration(seconds: 300));
        expect(h.aprs.sent, isEmpty);
      } finally {
        h.dispose();
      }
    });

    test('>0：距上次周期状态至少间隔秒数才再发', () async {
      final h = _LockHarness();
      try {
        h.links.setStatusIntervalSec(60);
        await h.links.toggleConnect();
        h.aprs.sent.clear();
        h.links.startTimers();
        h.timers.advance(const Duration(seconds: 45));
        expect(h.aprs.sent, isEmpty);
        h.timers.advance(const Duration(seconds: 15));
        expect(h.aprs.sent, hasLength(1));
        h.timers.advance(const Duration(seconds: 45));
        expect(h.aprs.sent, hasLength(1));
        h.timers.advance(const Duration(seconds: 15));
        expect(h.aprs.sent, hasLength(2));
      } finally {
        h.dispose();
      }
    });

    test('从偏好加载的间隔：连接注册包之后也按间隔等待', () async {
      final h = _LockHarness(prefs: {'statusIntervalSec': 600});
      try {
        await h.links.load(_prefsDao(h.store));
        expect(h.links.statusIntervalSec, 600);
        await h.links.toggleConnect();
        expect(
          h.aprs.sent.any((f) => f.contains('APRSlocus CONNECT')),
          isTrue,
        );
        h.aprs.sent.clear();
        h.links.startTimers();
        h.timers.advance(const Duration(seconds: 60));
        expect(h.aprs.sent, isEmpty);
      } finally {
        h.dispose();
      }
    });

    test('从偏好加载的间隔从连接后开始计算', () async {
      final h = _LockHarness(prefs: {'statusIntervalSec': 300});
      try {
        await h.links.load(_prefsDao(h.store));
        await h.links.toggleConnect();
        h.aprs.sent.clear();
        h.links.startTimers();
        h.timers.advance(const Duration(seconds: 120));
        expect(h.aprs.sent, isEmpty);
        h.timers.advance(const Duration(seconds: 180));
        expect(h.aprs.sent, hasLength(1));
      } finally {
        h.dispose();
      }
    });

    test('0：自定义状态丢帧后仍补发', () async {
      final h = _LockHarness(statusText: 'IN SHACK');
      try {
        h.aprs.rejectContains = 'IN SHACK';
        h.links.setStatusIntervalSec(0);
        await h.links.toggleConnect();
        expect(h.aprs.sent.where((f) => f.contains('IN SHACK')), isEmpty);
        h.aprs.rejectContains = null;
        h.links.startTimers();
        h.timers.advance(const Duration(seconds: 15));
        expect(h.aprs.sent.where((f) => f.contains('IN SHACK')), hasLength(1));
      } finally {
        h.dispose();
      }
    });
  });

  group('错误码与格式校验', () {
    test('sendVia 只读分支与 validateTnc2 逐字保持', () {
      final h = _LockHarness();
      try {
        expect(h.links.sendVia(AppContainer.srcBox, 'x'), 'read-only');
        expect(h.links.validateTnc2(''), 'bad-format');
        expect(h.links.validateTnc2('A>B'), 'bad-format');
        expect(h.links.validateTnc2('A> :hi'), 'bad-format');
        expect(h.links.validateTnc2('A>B:'), isNull);
        expect(h.links.validateTnc2('A>APRS:>hi'), isNull);
      } finally {
        h.dispose();
      }
    });

    test('未连接时 sendVia 网络源返回 not-connected', () {
      final h = _LockHarness();
      try {
        expect(h.links.sendVia(AppContainer.srcAcn, 'A>B:C'), 'not-connected');
      } finally {
        h.dispose();
      }
    });

    test('sendPacket 未连接返回 not-connected 且不入包', () {
      final packets = <Packet>[];
      final h = _LockHarness(onPushPacket: packets.add);
      try {
        expect(h.links.sendPacket('A>B:C'), 'not-connected');
        expect(packets, isEmpty);
      } finally {
        h.dispose();
      }
    });

    test('injectRawPacket 的输入为空与缺少 header 文案', () {
      final h = _LockHarness();
      try {
        expect(h.links.injectRawPacket(''), '输入为空');
        expect(h.links.injectRawPacket('no-header'), contains('格式异常'));
      } finally {
        h.dispose();
      }
    });
  });

  group('数据包与计数副作用', () {
    test('pushPacket/bumpPacketsTx/bumpAchievement/clearPackets 各自触发端口', () {
      final packets = <Packet>[];
      var bumpTx = 0;
      var clear = 0;
      final achievements = <String>[];
      final h = _LockHarness(
        onPushPacket: packets.add,
        onBumpPacketsTx: () => bumpTx++,
        onClearPackets: () => clear++,
        onBumpAchievement: achievements.add,
      );
      try {
        final packet = Packet(
          'A>B:C',
          'A',
          'APRS',
          'status',
          DateTime(2026, 12, 19),
        );
        h.links.pushPacket(packet);
        expect(packets, [packet]);
        h.links.bumpPacketsTx();
        expect(bumpTx, 1);
        h.links.bumpAchievement('first-login');
        expect(achievements, ['first-login']);
        h.links.clearPackets();
        expect(clear, 1);
      } finally {
        h.dispose();
      }
    });

    test('markTx 更新 lastTx', () {
      final h = _LockHarness();
      try {
        final before = h.links.lastTx;
        h.clock.advance(const Duration(seconds: 1));
        h.links.markTx();
        expect(h.links.lastTx.isAfter(before), isTrue);
      } finally {
        h.dispose();
      }
    });
  });

  group('设备绑定与冲突', () {
    test('deviceBoundBy / tncPkwdwplConflict / takeOverDeviceBinding 保持', () {
      final h = _LockHarness();
      try {
        final device = TncDevice(id: 'dev-1', name: 'Test-dev-1');
        h.links.tnc.bind(device);
        expect(h.links.deviceBoundBy('dev-1'), AppContainer.srcTnc);
        expect(h.links.tncPkwdwplConflict, isFalse);

        h.links.pkwdwpl.bind(device);
        expect(h.links.tncPkwdwplConflict, isTrue);
        expect(h.links.blockedByConflict(AppContainer.srcPkwdwpl), isTrue);

        expect(
          h.links.takeOverDeviceBinding(AppContainer.srcPkwdwpl, device),
          isTrue,
        );
        expect(h.links.tnc.device, isNull, reason: '接管会解绑占用方（tnc），不主动绑定新设备');
        expect(h.links.pkwdwpl.device?.id, 'dev-1');
      } finally {
        h.dispose();
      }
    });
  });
}

PreferencesDao _prefsDao(FakeKeyValueStore store) => PreferencesDao(store);
