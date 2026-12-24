import 'dart:typed_data';

import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/platform/desktop_metrics_monitor.dart';
import 'package:aprslocus/data/platform/location_service.dart';
import 'package:aprslocus/data/radio/tnc/tnc_link.dart';
import 'package:aprslocus/data/repositories/location_repository_impl.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/domain/beacon/beacon_coordinator.dart';
import 'package:aprslocus/domain/beacon/beacon_send_result.dart';
import 'package:aprslocus/domain/messaging/group_protocol.dart';
import 'package:aprslocus/domain/messaging/messaging_coordinator.dart';
import 'package:aprslocus/domain/position/location_host.dart';
import 'package:aprslocus/domain/radio/link_maintenance_timers.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/domain/services/acn_port.dart';
import 'package:aprslocus/domain/services/cloud_sync_host.dart';
import 'package:aprslocus/domain/services/coordinator_store.dart';
import 'package:aprslocus/domain/services/group_chat_port.dart';
import 'package:aprslocus/domain/services/messaging_event_sink.dart';
import 'package:aprslocus/domain/services/messaging_host.dart';
import 'package:aprslocus/domain/services/station_directory.dart';
import 'package:aprslocus/domain/services/station_event_sink.dart';
import 'package:aprslocus/domain/services/station_gate_port.dart';
import 'package:aprslocus/domain/services/strategy_port.dart';
import 'package:aprslocus/domain/services/transport_service.dart';
import 'package:aprslocus/domain/station/station_coordinator.dart';
import 'package:aprslocus/app/services/cloud_sync_service.dart';

import 'support/fakes/fake_secure_key_value_store.dart';
import 'package:aprslocus/domain/system/tick_service.dart';
import 'package:aprslocus/l10n/app_localizations_zh.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/device/nmea_gps_config.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/strategy_map.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_timers.dart';

class _StubIdentity implements IdentityRepository {
  @override
  String myCall = 'BG7LZG-9';

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String myComment = '';

  @override
  String beaconSymbolNow = '>';

  @override
  String mySymbol = '>';

  @override
  String mySsid = '';

  @override
  void setCall(String call) {}

  @override
  void setComment(String comment) {}

  @override
  bool setSsid(String raw) => true;

  @override
  void applyCallsign(String call, String ssid) {}

  @override
  void applySymbol(String symbol) {}

  @override
  void addListener(void Function() listener) {}

  @override
  void removeListener(void Function() listener) {}
}

class _FakeTransport implements TransportService {
  @override
  String dataSourceMsg = 'aprsis';

  @override
  String txPathMsg = 'APALOC,TCPIP*';

  @override
  bool msgLinkUp = true;

  @override
  bool usingRfMsg = false;

  @override
  int k10MessageByteLimit = 60;

  @override
  int tncMaxMsgLen = 67;

  final List<String> sent = [];

  @override
  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) {
    sent.add(raw);
    return null;
  }

  @override
  void markTx() {}

  @override
  void bumpPacketsTx() {}

  @override
  void pushPacket(Packet packet) {}

  @override
  void bumpAchievement(String key) {}
}

class _FakeMessagingEvents implements MessagingEventSink {
  int changed = 0;

  @override
  void onChanged() => changed++;

  @override
  void onPersist() {}

  @override
  void onLog(LogLevel level, String source, String message) {}

  @override
  void emitNewMessage(String src, String text, String? groupId) {}
}

class _FakeMessagingHost implements MessagingHost {
  @override
  bool acnConnected = false;

  @override
  bool canSaveMessages = false;

  @override
  String msgLocation = '';

  @override
  bool isValidCallsign(String call) => true;

  @override
  void onSsidActivate() {}

  @override
  void onSsidBeacon() {}

  @override
  void onSsidStop() {}
}

class _FakeStationDirectory implements StationDirectory {
  @override
  final List<Station> stations = [];

  @override
  void bumpStationsVersion() {}

  @override
  void saveStations() {}
}

class _FakeCoordinatorStore implements CoordinatorStore {
  @override
  Future<KeyValueStore?> openStore() async => null;
}

class _FakeStrategyPort implements StrategyPort {
  @override
  void ingestStrategy(String src, String groupId, StrategyFrame frame) {}

  @override
  void acknowledgeStrategy(String id, String src) {}
}

class _FakeGroupChatPort implements GroupChatPort {
  @override
  List<ChatGroup> get chatGroups => const [];

  @override
  void addGroupSystemMessage(String groupId, String text, {String? type}) {}

  @override
  bool handleGroupProtocol(String src, String? groupId, GroupMsg proto) => false;

  @override
  void noteGroupSender(String groupId, String src) {}

  @override
  int sendGroupMessage(String groupCall, String text, {String? groupId}) => 0;
}

class _FakeCloudHost implements CloudSyncHost {
  @override
  bool cloudSyncOn = true;

  @override
  String server = 'sync.example.com';

  @override
  int httpPort = 8080;

  @override
  String myBaseCall = 'BG7LZQ';

  @override
  String myFullCall = 'BG7LZQ-7';

  @override
  final List<AprsMsg> messages = [];

  int notifies = 0;
  int persists = 0;

  @override
  Future<void> saveMessages() async {}

  @override
  void onPersist() => persists++;

  @override
  void onNotify() => notifies++;
}

class _FakeLocationHost implements LocationHost {
  @override
  bool isDisposed = false;

  @override
  bool gpsDebug = false;

  @override
  bool nmeaGpsFresh = false;

  @override
  bool garminOn = false;

  @override
  bool garminFresh = false;

  int notifies = 0;
  final List<String> logs = [];

  @override
  void locationLog(LogLevel level, String source, String message) {
    logs.add(message);
  }

  @override
  void locationNotify({bool coalesced = false}) => notifies++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocService extends LocService {
  bool _paused = false;
  int pauses = 0;
  int resumes = 0;
  int starts = 0;

  @override
  bool get pausedForExternal => _paused;

  @override
  Future<bool> pauseForExternal() async {
    pauses++;
    _paused = true;
    return true;
  }

  @override
  Future<bool> resumeFromExternal() async {
    resumes++;
    _paused = false;
    return true;
  }

  @override
  Future<bool> start() async {
    starts++;
    return true;
  }

  @override
  void stop() {}
}

class _FakeStationEvents implements StationEventSink {
  int changed = 0;
  final List<int> achievements = [];

  @override
  void onChanged() => changed++;

  @override
  void onPersist() {}

  @override
  void onLog(LogLevel level, String source, String message) {}

  @override
  void onNotifyRx() {}

  @override
  void noteSubscriptions(Packet packet) {}

  @override
  void bumpAchievement(String key, {int by = 1}) {}

  @override
  void onStationAchievement(int count) => achievements.add(count);

  @override
  Future<KeyValueStore?> openStore() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePosition implements PositionRepository {
  @override
  final bool myHasFix = true;

  @override
  final double? myLat = 39.9;

  @override
  final double? myLng = 116.4;

  @override
  final double? myAlt = 50;

  @override
  final double? mySpeed = 0;

  @override
  final double? myCourse = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGate implements StationGatePort {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAcnPort implements AcnPort {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNmeaTransport implements TncTransport {
  @override
  bool connected = false;

  @override
  void Function(List<int> bytes)? onBytes;

  @override
  void Function(String status)? onStatus;

  @override
  void Function()? onClosed;

  @override
  void Function(String reason)? onTxFailed;

  @override
  void Function(int size)? onTxAck;

  @override
  Future<bool> get supported async => true;

  @override
  Future<List<TncDevice>> listDevices() async => const [];

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<String?> connect(TncDevice device) async {
    connected = true;
    return null;
  }

  @override
  Future<void> disconnect() async {
    connected = false;
  }

  @override
  void send(Uint8List bytes) {}
}

class _BeaconHarness {
  _BeaconHarness(this.clock, this.timers) {
    coordinator = BeaconCoordinator(
          prefs: PreferencesDao(FakeKeyValueStore()),
          isDisposed: () => false,
          myPositionReportable: () => reportable,
          connected: () => connected,
          myHasFix: () => hasFix,
          myLat: () => lat,
          myLng: () => lng,
          myAlt: () => 50,
          mySpeed: () => speed,
          myFixCoarse: () => false,
          myCourse: () => null,
          myHr: () => heartRate,
          mySats: () => null,
          myPressure: () => null,
          myGrid: () => 'OM89',
          myCall: () => 'BG7LZG-9',
          myFullCall: () => 'BG7LZG-9',
          mySymbol: () => '>',
          myComment: () => '',
          txPath: () => 'APALOC,TCPIP*',
          locationMode: () => 'gps_network',
          nmeaGpsSupplying: () => false,
          garminSupplying: () => false,
          usingK10: () => false,
          usingRf: () => false,
          usingTnc: () => false,
          usingAudio: () => false,
          k10GlobalTxReady: () => false,
          tncRfBeacon: () => true,
          audioRfBeacon: () => true,
          enableTncRfBeacon: () async {},
          enableAudioRfBeacon: () async {},
          dataSource: () => 'aprsis',
          sourceName: (src) => src,
          aprsIsOn: () => true,
          acnOn: () => false,
          isUp: (src) => true,
          oobeDone: () => true,
          anyLinkUp: () => true,
          toggleConnect: () async {},
          consentSatisfied: () => true,
          ensureBeaconConsent: ({then}) => true,
          ensureRfConsent: ([then]) => true,
          sendRaw: (raw) {
            sent.add(raw);
            return acceptsSend;
          },
          sendVia: (src, raw) {
            sent.add(raw);
            return null;
          },
          pushPacket: (packet) => packets.add(packet),
          markLastTxNow: () {},
          onK10FollowBeacon: () {},
          setConnStatus: (phase, {arg = ''}) {},
          battery: () => 80,
          stepsToday: () => 0,
          satQso: () => null,
          stations: () => const [],
          chatGroups: () => const [],
          stationAllowedFor: (s) => true,
          mapType: () => 'osm',
          coordDatum: () => 'WGS84',
          coordFmt: () => CoordFormat.dec,
          tileCacheOn: () => false,
          offlineOnly: () => false,
          l10n: () => AppLocalizationsZh(),
          log: (level, source, message) {},
          onPersist: () {},
          onChanged: () {},
          onUpdateNotification: () {},
          clock: clock,
          timers: timers,
        );
  }

  final FakeClock clock;
  final FakeTimerFactory timers;
  late final BeaconCoordinator coordinator;
  final List<String> sent = [];
  final List<Packet> packets = [];
  bool reportable = true;
  bool connected = true;
  bool hasFix = true;
  double lat = 39.9;
  double lng = 116.4;
  double speed = 0;
  int? heartRate;
  bool acceptsSend = true;
}

void main() {
  group('TickService', () {
    test('每 1 秒计数一次，暂停停止，恢复继续，销毁取消定时器', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final service = TickService(timers: timers);
      expect(timers.active, isEmpty);

      service.startTimers();
      expect(timers.active, hasLength(1));
      timers.advance(const Duration(seconds: 3));
      expect(service.tick.value, 3);

      service.pauseTimers();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(seconds: 2));
      expect(service.tick.value, 3);

      service.resumeTimers();
      timers.advance(const Duration(seconds: 2));
      expect(service.tick.value, 5);

      service.disposeTimers();
      expect(timers.active, isEmpty);
    });
  });

  group('MessagingCoordinator resend', () {
    late FakeClock clock;
    late FakeTimerFactory timers;
    late _FakeTransport transport;
    late MessagingCoordinator messaging;

    setUp(() {
      clock = FakeClock();
      timers = FakeTimerFactory(clock);
      transport = _FakeTransport();
      messaging = MessagingCoordinator(
        identity: _StubIdentity(),
        transport: transport,
        events: _FakeMessagingEvents(),
        host: _FakeMessagingHost(),
        stations: _FakeStationDirectory(),
        store: _FakeCoordinatorStore(),
        clock: clock,
        timers: timers,
      );
      messaging.bindGroupChat(_FakeGroupChatPort());
      messaging.bindStrategy(_FakeStrategyPort());
    });

    tearDown(() {
      messaging.dispose();
    });

    test('按最早到期装单次 timer，取消/暂停/恢复/次数用完都正确', () {
      messaging.startTimers();
      expect(timers.active, isEmpty);

      messaging.setMsgResendGap(15);
      messaging.sendMessage('BG0TST-9', '第一条');
      final first = messaging.messages.first;
      messaging.setMsgResendGap(30);
      messaging.sendMessage('BG0TST-8', '第二条');
      final second = messaging.messages.first;
      final firstId = first.id!;
      final secondId = second.id!;
      expect(messaging.msgResendOf(firstId), isNotNull);
      expect(messaging.msgResendOf(secondId), isNotNull);
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(seconds: 15));

      timers.advance(const Duration(seconds: 14));
      expect(messaging.msgResendOf(firstId)!.tries, 0);

      timers.advance(const Duration(seconds: 1));
      expect(messaging.msgResendOf(firstId)!.tries, 1);
      expect(messaging.msgResendOf(secondId)!.tries, 0);
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(seconds: 15));

      timers.advance(const Duration(seconds: 15));
      expect(messaging.msgResendOf(secondId)!.tries, 1);

      expect(messaging.cancelMsgResend(first), isTrue);
      expect(messaging.msgResendOf(firstId), isNull);
      expect(messaging.msgResendOf(secondId), isNotNull);

      messaging.pauseTimers();
      expect(timers.active, isEmpty);
      final sentBefore = transport.sent.length;
      timers.advance(const Duration(seconds: 60));
      expect(transport.sent.length, sentBefore);

      messaging.resumeTimers();
      expect(timers.active, hasLength(1));
      timers.advance(Duration.zero);
      expect(messaging.msgResendOf(secondId)!.tries, 2);
      expect(timers.active, hasLength(1));
      timers.advance(const Duration(seconds: 30));
      expect(messaging.msgResendOf(secondId), isNull);
      expect(timers.active, isEmpty);
    });

    test('链路断开后到期仍重装，15 分钟超时后放弃', () {
      messaging.startTimers();
      messaging.setMsgResendGap(15);
      messaging.sendMessage('BG0TST-9', '断线');
      final id = messaging.messages.first.id!;
      transport.msgLinkUp = false;

      timers.advance(const Duration(seconds: 15));
      expect(messaging.msgResendOf(id)!.tries, 0);
      expect(timers.active.single.delay, const Duration(seconds: 2));

      timers.advance(const Duration(minutes: 16));
      expect(messaging.msgResendOf(id), isNull);
      expect(timers.active, isEmpty);
    });
  });

  group('CloudSyncService auto schedule', () {
    test('单次到期同步，完成后重装下次，暂停取消，恢复立刻补跑', () async {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final host = _FakeCloudHost();
      final service = CloudSyncService(
        host: host,
        credentials: inMemoryCredentialStore(),
        clock: clock,
        timers: timers,
      );
      service.syncMessagesOn = false;
      service.syncTracksOn = false;
      service.syncToken = 'tok';
      service.setSyncMode('auto');
      host.notifies = 0;
      expect(timers.active, isEmpty);

      service.startTimers();
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, Duration.zero);

      timers.advance(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(host.notifies, 2);
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(minutes: 5));

      timers.advance(const Duration(minutes: 4));
      expect(host.notifies, 2);
      timers.advance(const Duration(minutes: 1));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(host.notifies, 4);

      service.pauseTimers();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(minutes: 10));
      expect(host.notifies, 4);

      service.resumeTimers();
      expect(timers.active, hasLength(1));
      timers.advance(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(host.notifies, 6);
      service.dispose();
    });
  });

  group('StationCoordinator timers and achievement', () {
    test('每秒单次链检查状态版本，暂停取消，恢复继续；成就只在台站新增时触发', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final events = _FakeStationEvents();
      final coordinator = StationCoordinator(
        identity: _StubIdentity(),
        position: _FakePosition(),
        events: events,
        gate: _FakeGate(),
        acn: _FakeAcnPort(),
        clock: clock,
        timers: timers,
      );
      coordinator.startTimers();
      expect(timers.active, hasLength(1));

      timers.advance(const Duration(seconds: 1));
      expect(timers.active, hasLength(1));

      coordinator.stations.add(Station(
        call: 'BG1AAA-9',
        symbol: '>',
        lat: 0,
        lng: 0,
        lastHeard: DateTime.now(),
        status: St.moving,
      ));
      coordinator.bumpStationsVersion();
      final version = coordinator.stationsVersion;
      final changed = events.changed;
      timers.advance(const Duration(seconds: 1));
      expect(coordinator.stationsVersion, greaterThan(version));
      expect(events.changed, greaterThan(changed));
      expect(timers.active, hasLength(1));

      coordinator.pauseTimers();
      expect(timers.active, isEmpty);
      final afterPause = coordinator.stationsVersion;
      timers.advance(const Duration(seconds: 5));
      expect(coordinator.stationsVersion, afterPause);
      coordinator.resumeTimers();
      expect(timers.active, hasLength(1));

      for (var i = 0; i < 498; i++) {
        coordinator.stations.add(Station(
          call: 'BGX$i',
          symbol: '>',
          lat: 0,
          lng: 0,
          lastHeard: DateTime.now(),
          status: St.offline,
        ));
      }
      expect(events.achievements, isEmpty);
      coordinator.addManualStation('BG9ZZZ');
      expect(events.achievements, [500]);
      coordinator.close();
    });
  });

  group('LocationRepositoryImpl phone GPS timer', () {
    test('每秒同步外置定位待机/恢复，暂停取消，恢复继续', () async {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final host = _FakeLocationHost();
      final loc = _FakeLocService();
      final repo = LocationRepositoryImpl(
        host: host,
        loc: loc,
        clock: clock,
        timers: timers,
      );
      repo.startTimers();
      expect(timers.active, hasLength(1));

      host.nmeaGpsFresh = true;
      timers.advance(const Duration(seconds: 1));
      expect(loc.pauses, 1);
      expect(repo.locStatus, contains('待机'));

      repo.pauseTimers();
      expect(timers.active, isEmpty);
      host.nmeaGpsFresh = false;
      timers.advance(const Duration(seconds: 3));
      expect(loc.resumes, 0);

      repo.resumeTimers();
      timers.advance(const Duration(seconds: 1));
      await Future<void>.delayed(Duration.zero);
      expect(loc.resumes, 1);
      expect(repo.locStatus, contains('手机 GPS'));

      repo.disposeLocation();
      repo.dispose();
      expect(timers.active, isEmpty);
    });
  });

  group('NmeaGpsLink heartbeat timer', () {
    test('只在连接后跑 1s timer，断开/暂停取消，恢复重新装', () async {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final transport = _FakeNmeaTransport();
      final link = NmeaGpsLink(
        transport: transport,
        clock: clock.now,
        timers: timers,
      );
      link.startTimers();
      expect(timers.active, isEmpty);

      expect(await link.connect(TncDevice(id: 'aa:bb', name: 'GPS')), isTrue);
      expect(timers.active, hasLength(1));

      timers.advance(const Duration(seconds: 11));
      expect(link.status, NmeaGpsStatus.silent);

      link.pauseTimers();
      expect(timers.active, isEmpty);
      link.resumeTimers();
      expect(timers.active, hasLength(1));

      await link.disconnect();
      expect(timers.active, isEmpty);
      link.dispose();
    });
  });

  group('DesktopMetricsMonitor', () {
    test('只在启用时跑 60s timer，切换关闭/暂停取消', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      var enabled = false;
      var refreshes = 0;
      final monitor = DesktopMetricsMonitor(
        enabled: () => enabled,
        refresh: () async {
          refreshes++;
        },
        timers: timers,
      );
      monitor.startTimers();
      expect(timers.active, isEmpty);
      expect(refreshes, 0);

      enabled = true;
      monitor.sync();
      expect(timers.active, hasLength(1));
      expect(refreshes, 1);
      timers.advance(const Duration(seconds: 59));
      expect(refreshes, 1);
      timers.advance(const Duration(seconds: 1));
      expect(refreshes, 2);

      enabled = false;
      monitor.sync();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(seconds: 120));
      expect(refreshes, 2);

      enabled = true;
      monitor.resumeTimers();
      expect(timers.active, hasLength(1));
      monitor.pauseTimers();
      expect(timers.active, isEmpty);
      monitor.disposeTimers();
      expect(timers.active, isEmpty);
    });
  });

  group('LinkMaintenanceTimers', () {
    test('1s 与 15s 节奏、暂停/恢复/销毁', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      var keepalive = 0;
      var second = 0;
      final service = LinkMaintenanceTimers(
        onKeepalive: () => keepalive++,
        onSecond: () => second++,
        timers: timers,
      );
      service.startTimers();
      expect(timers.active, hasLength(2));
      timers.advance(const Duration(seconds: 15));
      expect(second, 15);
      expect(keepalive, 1);

      service.pauseTimers();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(seconds: 30));
      expect(second, 15);
      expect(keepalive, 1);

      service.resumeTimers();
      timers.advance(const Duration(seconds: 15));
      expect(second, 30);
      expect(keepalive, 2);
      service.disposeTimers();
      expect(timers.active, isEmpty);
    });
  });

  group('BeaconCoordinator auto beacon timer', () {
    test('发射被拒绝后自动信标按配置周期再尝试', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final h = _BeaconHarness(clock, timers)..acceptsSend = false;
      addTearDown(h.coordinator.dispose);
      h.coordinator.setBeaconEnabled(true);
      h.coordinator.setBeaconInterval(10);
      h.coordinator.beaconArmed = true;
      h.coordinator.startTimers();
      timers.advance(const Duration(seconds: 10));
      expect(h.sent, hasLength(1));
      expect(h.coordinator.beaconsSent, isZero);
      timers.advance(const Duration(seconds: 9));
      expect(h.sent, hasLength(1));
      timers.advance(const Duration(seconds: 1));
      expect(h.sent, hasLength(2));
    });

    test('已提交的位置报文和发射结果使用同一个心率读数', () {
      final clock = FakeClock();
      final h = _BeaconHarness(clock, FakeTimerFactory(clock))
        ..lat = 1.25
        ..lng = -2.5
        ..heartRate = 82;
      addTearDown(h.coordinator.dispose);
      final submitted = h.coordinator.sendBeacon();
      expect(submitted.status, BeaconSendStatus.submitted);
      expect(submitted.heartRate, 82);
      expect(h.sent.single, contains('HR=82'));

      h.coordinator.setBeaconIncludeHr(false);
      final withoutHeartRate = h.coordinator.sendBeacon();
      expect(withoutHeartRate.status, BeaconSendStatus.submitted);
      expect(withoutHeartRate.heartRate, isNull);
      expect(h.sent.last, isNot(contains('HR=')));
    });

    test('到点只发一次并重装；暂停取消；恢复到期补发', () {
      final clock = FakeClock();
      final timers = FakeTimerFactory(clock);
      final h = _BeaconHarness(clock, timers);
      h.coordinator.setBeaconEnabled(true);
      h.coordinator.setBeaconInterval(10);
      h.coordinator.beaconArmed = true;
      h.coordinator.startTimers();
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(seconds: 10));

      timers.advance(const Duration(seconds: 9));
      expect(h.coordinator.beaconsSent, 0);

      timers.advance(const Duration(seconds: 1));
      expect(h.coordinator.beaconsSent, 1);
      expect(h.sent, hasLength(1));
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(seconds: 10));

      timers.advance(const Duration(seconds: 10));
      expect(h.coordinator.beaconsSent, 2);
      expect(h.sent, hasLength(2));

      h.coordinator.pauseTimers();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(seconds: 30));
      expect(h.coordinator.beaconsSent, 2);

      h.coordinator.resumeTimers();
      expect(timers.active, hasLength(1));
      expect(timers.active.single.delay, const Duration(seconds: 1));
      timers.advance(const Duration(seconds: 1));
      expect(h.coordinator.beaconsSent, 3);
      h.coordinator.dispose();
      expect(timers.active, isEmpty);
    });
  });
}
