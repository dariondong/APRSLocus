import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/domain/messaging/group_chat_coordinator.dart';
import 'package:aprslocus/domain/messaging/messaging_coordinator.dart';
import 'package:aprslocus/domain/messaging/strategy_coordinator.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/services/coordinator_store.dart';
import 'package:aprslocus/domain/services/group_chat_event_sink.dart';
import 'package:aprslocus/domain/services/group_chat_strings.dart';
import 'package:aprslocus/domain/services/messaging_event_sink.dart';
import 'package:aprslocus/domain/services/messaging_host.dart';
import 'package:aprslocus/domain/services/station_directory.dart';
import 'package:aprslocus/domain/services/strategy_event_sink.dart';
import 'package:aprslocus/domain/services/strategy_strings.dart';
import 'package:aprslocus/domain/services/transport_service.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/strategy_map.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeIdentity implements IdentityRepository {
  @override
  String myCall = 'BG7LZG-9';

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String myComment = 'test';

  @override
  String beaconSymbolNow = '>';

  @override
  String mySymbol = '>';

  @override
  String mySsid = '';

  @override
  void applyCallsign(String call, String ssid) {
    myCall = call;
    mySsid = ssid;
  }

  @override
  void applySymbol(String symbol) {
    mySymbol = symbol;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTransport implements TransportService {
  @override
  String dataSourceMsg = 'aprsis';

  @override
  String txPathMsg = 'WIDE1-1';

  @override
  bool msgLinkUp = true;

  @override
  bool usingRfMsg = false;

  @override
  int k10MessageByteLimit = 60;

  @override
  int tncMaxMsgLen = 67;

  final List<String> sent = [];
  final List<Packet> pushed = [];
  final List<String> achievements = [];
  int markTxCount = 0;
  int packetsTxCount = 0;

  @override
  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) {
    sent.add(raw);
    onK10Result?.call(true);
    return null;
  }

  @override
  void markTx() => markTxCount++;

  @override
  void bumpPacketsTx() => packetsTxCount++;

  @override
  void pushPacket(Packet packet) => pushed.add(packet);

  @override
  void bumpAchievement(String key) => achievements.add(key);
}

class _FakeMessagingEvents implements MessagingEventSink {
  int changed = 0;
  int persisted = 0;
  final List<String> logs = [];
  final List<({String src, String text, String? groupId})> emitted = [];

  @override
  void onChanged() => changed++;

  @override
  void onPersist() => persisted++;

  @override
  void onLog(LogLevel level, String source, String message) {
    logs.add('$source|$message');
  }

  @override
  void emitNewMessage(String src, String text, String? groupId) =>
      emitted.add((src: src, text: text, groupId: groupId));
}

class _FakeMessagingHost implements MessagingHost {
  @override
  bool acnConnected = false;

  @override
  bool canSaveMessages = true;

  @override
  String msgLocation = '测试位置';

  final List<String> validCalls = [];
  int ssidActivate = 0;
  int ssidBeacon = 0;
  int ssidStop = 0;

  @override
  bool isValidCallsign(String call) {
    validCalls.add(call);
    return call.contains('-');
  }

  @override
  void onSsidActivate() => ssidActivate++;

  @override
  void onSsidBeacon() => ssidBeacon++;

  @override
  void onSsidStop() => ssidStop++;
}

class _FakeStationDirectory implements StationDirectory {
  @override
  final List<Station> stations = [];

  int bumps = 0;
  int saves = 0;

  @override
  void bumpStationsVersion() => bumps++;

  @override
  void saveStations() => saves++;
}

class _MemoryStore implements KeyValueStore {
  final Map<String, Object?> data = {};

  @override
  Future<void> ensureReady() async {}

  @override
  String? getString(String key) => data[key] as String?;

  @override
  int? getInt(String key) => data[key] as int?;

  @override
  bool? getBool(String key) => data[key] as bool?;

  @override
  double? getDouble(String key) => data[key] as double?;

  @override
  List<String>? getStringList(String key) => data[key] as List<String>?;

  @override
  Object? get(String key) => data[key];

  @override
  bool containsKey(String key) => data.containsKey(key);

  @override
  Set<String> getKeys() => data.keys.toSet();

  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    data[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    data[key] = value;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    data[key] = value;
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    data.remove(key);
  }

  @override
  Future<void> clear() async {
    data.clear();
  }
}

class _FakeCoordinatorStore implements CoordinatorStore {
  _FakeCoordinatorStore([this.store]);

  final KeyValueStore? store;
  int opened = 0;

  @override
  Future<KeyValueStore?> openStore() async {
    opened++;
    return store;
  }
}

class _FakeGroupChatEvents implements GroupChatEventSink {
  int changed = 0;
  int groupsChanged = 0;
  final List<String> logs = [];
  final List<String> notifications = [];
  final List<String> invites = [];
  final List<String> groupEvents = [];

  @override
  void onChanged() => changed++;

  @override
  void onLog(LogLevel level, String source, String message) {
    logs.add('$source|$message');
  }

  @override
  void onGroupsChanged() => groupsChanged++;

  @override
  void showGroupNotification(String title, String body) =>
      notifications.add('$title|$body');

  @override
  void onInviteReceived(String from, String groupCall, String groupName) =>
      invites.add('$from|$groupCall|$groupName');

  @override
  void onGroupEvent(String groupCall, String event) =>
      groupEvents.add('$groupCall|$event');
}

class _FakeGroupChatStrings implements GroupChatStrings {
  @override
  String get grpInviteTitle => 'invite';

  @override
  String grpInviteBody(String from, String name) => 'invite:$from:$name';

  @override
  String grpSysJoined(String who) => 'joined:$who';

  @override
  String grpSysLeft(String who) => 'left:$who';
}

class _FakeStrategyEvents implements StrategyEventSink {
  int changed = 0;
  final List<String> logs = [];

  @override
  void onChanged() => changed++;

  @override
  void onLog(LogLevel level, String source, String message) {
    logs.add('$source|$message');
  }
}

class _FakeStrategyStrings implements StrategyStrings {
  final List<String> kinds = [];

  @override
  String strategyKindLabel(StrategyKind kind) {
    kinds.add(kind.name);
    return 'kind:${kind.name}';
  }

  @override
  String strategyClearedMsg(String owner) => 'cleared:$owner';

  @override
  String strategyDeletedItem(String owner, String kind) =>
      'deleted:$owner:$kind';

  @override
  String strategyUpdatedItem(String owner, String kind) =>
      'updated:$owner:$kind';

  @override
  String strategySharedItem(String owner, String kind) => 'shared:$owner:$kind';
}

class _Harness {
  _Harness({KeyValueStore? store}) {
    this.store = _FakeCoordinatorStore(store);
    messaging = MessagingCoordinator(
      identity: identity,
      transport: transport,
      events: messagingEvents,
      host: host,
      stations: stations,
      store: this.store,
    );
    groupChat = GroupChatCoordinator(
      identity: identity,
      transport: transport,
      messageTx: messaging,
      events: groupEvents,
      strings: groupStrings,
      store: this.store,
    );
    strategy = StrategyCoordinator(
      identity: identity,
      transport: transport,
      messageTx: messaging,
      groupChat: groupChat,
      stationDirectory: stations,
      events: strategyEvents,
      strings: strategyStrings,
      store: this.store,
    );
    messaging.bindGroupChat(groupChat);
    messaging.bindStrategy(strategy);
  }

  final identity = _FakeIdentity();
  final transport = _FakeTransport();
  final messagingEvents = _FakeMessagingEvents();
  final host = _FakeMessagingHost();
  final stations = _FakeStationDirectory();
  final groupEvents = _FakeGroupChatEvents();
  final groupStrings = _FakeGroupChatStrings();
  final strategyEvents = _FakeStrategyEvents();
  final strategyStrings = _FakeStrategyStrings();
  late final _FakeCoordinatorStore store;
  late final MessagingCoordinator messaging;
  late final GroupChatCoordinator groupChat;
  late final StrategyCoordinator strategy;
}

void main() {
  test('sendMessage uses identity transport and event sink', () {
    final h = _Harness();

    final err = h.messaging.sendMessage('BG1ABC-9', 'hello');

    expect(err, isNull);
    expect(h.transport.sent.length, 1);
    expect(h.transport.sent.first, startsWith('BG7LZG-9>WIDE1-1::BG1ABC-9 :'));
    expect(h.transport.sent.first, contains('hello{'));
    expect(h.transport.markTxCount, 1);
    expect(h.transport.packetsTxCount, 1);
    expect(h.transport.achievements, contains('sendMsg'));
    expect(h.transport.pushed.length, 1);
    expect(h.messaging.messages.length, 1);
    expect(h.messaging.messages.first.to, 'BG1ABC-9');
    expect(h.messagingEvents.changed, greaterThan(0));
    expect(
      h.messagingEvents.logs.any((l) => l.contains('发送给 BG1ABC-9')),
      isTrue,
    );
  });

  test('sendMessage rejects too long rf message via transport limits', () {
    final h = _Harness();
    h.transport.usingRfMsg = true;
    h.transport.tncMaxMsgLen = 5;

    final err = h.messaging.sendMessage('BG1ABC-9', 'hello world');

    expect(err, 'too-long');
    expect(h.transport.sent, isEmpty);
    expect(h.messagingEvents.logs.any((l) => l.contains('射频模式下单条消息限')), isTrue);
  });

  test('trySend queues when link down and flushes through transport', () {
    final h = _Harness();
    h.transport.msgLinkUp = false;

    h.messaging.trySend('RAW1');
    expect(h.transport.sent, isEmpty);

    h.transport.msgLinkUp = true;
    h.messaging.flushPendingTx();

    expect(h.transport.sent, ['RAW1']);
    expect(h.transport.markTxCount, 1);
    expect(h.transport.packetsTxCount, 1);
    expect(h.messagingEvents.changed, 1);
  });

  test('group call in sendMessage routes through group chat coordinator', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('test', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');

    final err = h.messaging.sendMessage(g.groupCall, 'group hi');

    expect(err, isNull);
    expect(h.messaging.messages.length, 1);
    expect(h.messaging.messages.first.groupId, g.id);
    expect(h.transport.sent.length, 1);
    expect(h.transport.sent.first, startsWith('BG7LZG-9>WIDE1-1::BG7LZG-G1:'));
    expect(
      h.groupEvents.logs.any((l) => l.contains('群发|发送到 BG7LZG-G1')),
      isTrue,
    );
  });

  test('createGroup and invite use identity transport and strings', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('team', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');

    expect(g.owner, 'BG7LZG-9');
    expect(g.memberStatus['BG1ABC-9'], GroupMemberStatus.pending);
    expect(h.transport.achievements, contains('gather'));
    expect(h.groupEvents.changed, 1);
    expect(h.groupEvents.groupsChanged, 1);

    h.groupChat.sendInvite(g.groupCall, 'BG1ABC-9', 'team');

    expect(h.transport.sent.length, 1);
    expect(h.transport.sent.first, contains('INVITE BG7LZG-G1 team'));
    expect(h.groupEvents.logs.any((l) => l.contains('发送邀请给 BG1ABC-9')), isTrue);
  });

  test('sendJoinConfirm adds localized system message through strings', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('team', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');

    h.groupChat.sendJoinConfirm('BG7LZG-9', g.groupCall);

    expect(h.transport.sent.first, contains('JOIN_CONFIRM BG7LZG-G1'));
    expect(h.messaging.messages.length, 1);
    expect(h.messaging.messages.first.text, 'joined:BG7LZG-9');
    expect(h.messaging.messages.first.groupId, g.id);
  });

  test(
    'parseIncomingMessage emits through event sink and marks group sender',
    () {
      final h = _Harness();
      final g = h.groupChat.createGroup('team', {
        'BG1ABC-9',
      }, groupCall: 'BG7LZG-G1');
      h.messaging.messages.add(
        AprsMsg(
          'BG1ABC-9',
          g.groupCall,
          'earlier',
          DateTime.now(),
          groupId: g.id,
        ),
      );

      final parsed = h.messaging.parseIncomingMessage(
        'BG1ABC-9',
        ':BG7LZG-G1:hi all',
      );

      expect(parsed, isNotNull);
      expect(parsed!.$1, 'hi all');
      expect(h.messagingEvents.emitted.length, 1);
      expect(h.messagingEvents.emitted.first.groupId, g.id);
      expect(h.messaging.messages.first.text, 'hi all');
      expect(h.messagingEvents.changed, greaterThan(0));
    },
  );

  test('applySsidCommand dispatches host callbacks', () {
    final h = _Harness();

    h.messaging.applySsidCommand(SsidCmd.activate);
    h.messaging.applySsidCommand(SsidCmd.beacon);
    h.messaging.applySsidCommand(SsidCmd.stop);

    expect(h.host.ssidActivate, 1);
    expect(h.host.ssidBeacon, 1);
    expect(h.host.ssidStop, 1);
    expect(h.messagingEvents.changed, 3);
  });

  test('saveMessagesNow persists through coordinator store port', () async {
    final store = _MemoryStore();
    final h = _Harness(store: store);

    h.messaging.messages.add(
      AprsMsg('BG7LZG-9', 'BG1ABC-9', 'saved', DateTime.now(), sent: true),
    );
    await h.messaging.saveMessagesNow();

    expect(h.store.opened, 1);
    expect(store.getString('messages'), contains('saved'));
    expect(store.getString('readAt'), isNotNull);
    expect(store.getString('groupReadAt'), isNotNull);
  });

  test('saveMessagesNow stops when host disallows saving', () async {
    final store = _MemoryStore();
    final h = _Harness(store: store);
    h.host.canSaveMessages = false;

    await h.messaging.saveMessagesNow();

    expect(h.store.opened, 0);
    expect(store.getKeys(), isEmpty);
  });

  test(
    'strategy putStrategy sends frame through message tx and records item',
    () {
      final h = _Harness();
      final g = h.groupChat.createGroup('team', {
        'BG1ABC-9',
      }, groupCall: 'BG7LZG-G1');

      final ok = h.strategy.putStrategy(
        g.groupCall,
        StrategyKind.point,
        lat: 39.9,
        lng: 116.4,
        label: 'P1',
      );

      expect(ok, isTrue);
      expect(h.strategy.strategyItems.length, 1);
      final item = h.strategy.strategyItems.values.first;
      expect(item.kind, StrategyKind.point);
      expect(item.owner, 'BG7LZG');
      expect(item.label, 'P1');
      expect(h.transport.sent.length, 1);
      expect(h.transport.sent.first, contains('BG7LZG-G1'));
      expect(h.transport.pushed.length, 1);
      expect(h.strategyEvents.changed, greaterThan(0));
      expect(
        h.strategyEvents.logs.any((l) => l.contains('策略地图|发送到 BG7LZG-G1')),
        isTrue,
      );
    },
  );

  test('strategy putStrategy rejects unknown group', () {
    final h = _Harness();

    final ok = h.strategy.putStrategy(
      'BG7LZG-G9',
      StrategyKind.point,
      lat: 39.9,
      lng: 116.4,
    );

    expect(ok, isFalse);
    expect(h.transport.sent, isEmpty);
  });

  test('strategy ingestStrategy writes system message via group chat port and strings', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('team', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');

    h.strategy.ingestStrategy(
      'BG1ABC-9',
      g.id,
      const StrategyFrame(
        op: 'P',
        id: 'ABC1',
        lat: 39.9,
        lng: 116.4,
        label: 'meet',
      ),
    );

    expect(h.strategy.strategyItems.containsKey('BG7LZG-G1|ABC1'), isTrue);
    expect(h.messaging.messages.length, 1);
    final sys = h.messaging.messages.first;
    expect(sys.system, isTrue);
    expect(sys.type, 'strategy');
    expect(sys.groupId, g.id);
    expect(sys.text, 'shared:BG1ABC:kind:point');
    expect(h.strategyStrings.kinds, ['point']);
    expect(h.strategyEvents.changed, greaterThan(0));
  });

  test('strategy ingestStrategy clear uses localized clear string', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('team', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');
    h.strategy.ingestStrategy(
      'BG1ABC-9',
      g.id,
      const StrategyFrame(op: 'P', id: 'ABC1', lat: 39.9, lng: 116.4),
    );

    h.strategy.ingestStrategy('BG1ABC-9', g.id, const StrategyFrame(op: 'X'));

    expect(h.strategy.strategyItems, isEmpty);
    expect(h.messaging.messages.first.text, 'cleared:BG1ABC');
    expect(h.messaging.messages.first.type, 'strategy');
  });

  test('strategy acknowledgeStrategy delegates to acknowledge', () {
    final h = _Harness();
    final g = h.groupChat.createGroup('team', {
      'BG1ABC-9',
    }, groupCall: 'BG7LZG-G1');
    h.transport.usingRfMsg = true;
    h.strategy.putStrategy(
      g.groupCall,
      StrategyKind.point,
      lat: 39.9,
      lng: 116.4,
      id: 'ABC1',
    );
    expect(h.strategy.strategyAckPending(g.groupCall), 1);
    final match = RegExp(r'\{(\d+)$').firstMatch(h.transport.sent.first);
    expect(match, isNotNull);

    h.strategy.acknowledgeStrategy(match!.group(1)!, 'BG1ABC-9');

    expect(h.strategy.strategyAckPending(g.groupCall), 0);
    expect(
      h.strategyEvents.logs.any((l) => l.contains('BG1ABC-9 已确认收到')),
      isTrue,
    );
  });
}
