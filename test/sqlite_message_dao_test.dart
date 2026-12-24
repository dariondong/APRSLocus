import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/data/repositories/message_storage_repository_impl.dart';
import 'package:aprslocus/data/sources/sqlite_message_dao.dart';
import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/domain/messaging/group_chat_coordinator.dart';
import 'package:aprslocus/domain/messaging/messaging_coordinator.dart';
import 'package:aprslocus/domain/repositories/identity_repository.dart';
import 'package:aprslocus/domain/services/coordinator_store.dart';
import 'package:aprslocus/domain/services/group_chat_event_sink.dart';
import 'package:aprslocus/domain/services/group_chat_strings.dart';
import 'package:aprslocus/domain/services/messaging_event_sink.dart';
import 'package:aprslocus/domain/services/messaging_host.dart';
import 'package:aprslocus/domain/services/station_directory.dart';
import 'package:aprslocus/domain/services/strategy_port.dart';
import 'package:aprslocus/domain/services/transport_service.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/strategy_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _MemStore implements KeyValueStore {
  final Map<String, Object> data = {};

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
  Future<void> setString(String key, String value) async => data[key] = value;
  @override
  Future<void> setInt(String key, int value) async => data[key] = value;
  @override
  Future<void> setBool(String key, bool value) async => data[key] = value;
  @override
  Future<void> setDouble(String key, double value) async => data[key] = value;
  @override
  Future<void> setStringList(String key, List<String> value) async =>
      data[key] = value;
  @override
  Future<void> remove(String key) async => data.remove(key);
  @override
  Future<void> clear() async => data.clear();
}

class _Store implements CoordinatorStore {
  _Store(this.store);
  final KeyValueStore store;
  @override
  Future<KeyValueStore?> openStore() async => store;
}

class _Identity implements IdentityRepository {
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
  void applyCallsign(String call, String ssid) {}
  @override
  void applySymbol(String symbol) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transport implements TransportService {
  @override
  bool msgLinkUp = true;
  @override
  bool usingRfMsg = false;
  @override
  String dataSourceMsg = 'aprsis';
  @override
  String txPathMsg = 'WIDE1-1';
  @override
  int tncMaxMsgLen = 67;
  @override
  int k10MessageByteLimit = 67;
  @override
  void markTx() {}
  @override
  void bumpPacketsTx() {}
  @override
  void bumpAchievement(String key) {}
  @override
  void pushPacket(Packet packet) {}
  @override
  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) => null;
}

class _MsgEvents implements MessagingEventSink {
  @override
  void onChanged() {}
  @override
  void onPersist() {}
  @override
  void onLog(LogLevel level, String source, String message) {}
  @override
  void emitNewMessage(String src, String text, String? groupId) {}
}

class _MsgHost implements MessagingHost {
  @override
  bool get canSaveMessages => true;
  @override
  bool get acnConnected => false;
  @override
  String get msgLocation => '位置';
  @override
  bool isValidCallsign(String call) => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StationDir implements StationDirectory {
  @override
  final List<Station> stations = [];
  @override
  void bumpStationsVersion() {}
  @override
  void saveStations() {}
}

class _Strategy implements StrategyPort {
  @override
  void acknowledgeStrategy(String ackId, String from) {}
  @override
  void ingestStrategy(String src, String groupId, StrategyFrame frame) {}
}

class _GrpEvents implements GroupChatEventSink {
  @override
  void onChanged() {}
  @override
  void onLog(LogLevel level, String source, String message) {}
  @override
  void onGroupsChanged() {}
  @override
  void showGroupNotification(String title, String body) {}
  @override
  void onInviteReceived(String from, String groupCall, String groupName) {}
  @override
  void onGroupEvent(String groupCall, String event) {}
}

class _GrpStrings implements GroupChatStrings {
  @override
  String get grpInviteTitle => '邀请';
  @override
  String grpInviteBody(String from, String name) => '$from $name';
  @override
  String grpSysJoined(String call) => '$call joined';
  @override
  String grpSysLeft(String call) => '$call left';
}

void main() {
  test('SqliteMessageDao persists messages, updates ack/tries, prunes, and manages chat groups',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_msg_dao_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbPath = p.join(dir.path, 'messages.db');
    final dao = SqliteMessageDao(
      path: dbPath,
      flushDelay: const Duration(hours: 1),
      flushBatchSize: 500,
    );
    await dao.init();
    expect(dao.available, isTrue);

    final base = DateTime(2026, 1, 1, 10, 0, 0);
    final m1 = AprsMsg('BG7LZG-9', 'BG1AAA', 'first', base, sent: true, id: '1');
    final m2 = AprsMsg(
      'BG1AAA',
      'BG7LZG-9',
      'second',
      base.add(const Duration(seconds: 1)),
      groupId: 'g1',
    );
    final m3 = AprsMsg(
      'BG2BBB',
      'BG7LZG-9',
      'third',
      base.add(const Duration(seconds: 2)),
      type: 'location',
      lat: 39.9,
      lng: 116.4,
      stationCall: 'BG2BBB',
    );
    dao.enqueueInsertMessage(m1, maxMessages: 2);
    dao.enqueueInsertMessage(m2, maxMessages: 2);
    dao.enqueueInsertMessage(m3, maxMessages: 2);
    m3.acked = true;
    m3.tries = 2;
    dao.enqueueUpdateMessage(m3);

    final group = ChatGroup(
      id: 'g1',
      name: 'Alpha',
      groupCall: 'BG7LZG-G1',
      owner: 'BG7LZG-9',
      createdAt: base,
      memberStatus: {'BG7LZG-9': GroupMemberStatus.joined},
      activeMembers: {'BG1AAA'},
      blockedMembers: {'BG9BLK'},
    );
    dao.enqueueUpsertGroup(group);

    await dao.flush();
    final msgs = await dao.loadMessages();
    expect(msgs.length, 2);
    expect(msgs.first.text, 'third');
    expect(msgs.first.acked, isTrue);
    expect(msgs.first.tries, 2);
    expect(msgs.first.stationCall, 'BG2BBB');
    expect(msgs.last.text, 'second');

    await dao.deleteGroupMessages('g1');
    expect((await dao.loadMessages()).map((m) => m.text), ['third']);

    final groups = await dao.loadGroups();
    expect(groups.length, 1);
    expect(groups.first.name, 'Alpha');
    expect(groups.first.memberStatus['BG7LZG-9'], GroupMemberStatus.joined);
    expect(groups.first.activeMembers, {'BG1AAA'});
    expect(groups.first.blockedMembers, {'BG9BLK'});

    await dao.close();
    final reopened = SqliteMessageDao(path: dbPath);
    await reopened.init();
    expect((await reopened.loadMessages()).length, 1);
    expect((await reopened.loadGroups()).length, 1);
    await reopened.clearMessages();
    await reopened.clearGroups();
    expect(await reopened.loadMessages(), isEmpty);
    expect(await reopened.loadGroups(), isEmpty);
    await reopened.close();
  });

  test('MessagingCoordinator and GroupChatCoordinator migrate legacy prefs and exchange backup',
      () async {
    final dir = await Directory.systemTemp.createTemp('aprslocus_msg_mig_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final dbPath = p.join(dir.path, 'messages.db');
    final store = _MemStore();
    final base = DateTime(2026, 1, 1, 12, 0, 0);
    await store.setString(
      'messages',
      jsonEncode([
        AprsMsg('BG1OLD', 'BG7LZG-9', 'legacy msg', base).toJson(),
      ]),
    );
    await store.setString(
      'chatGroups',
      jsonEncode([
        ChatGroup(
          id: 'grp_old',
          name: 'Legacy',
          groupCall: 'BG7LZG-G1',
          owner: 'BG7LZG-9',
          createdAt: base,
        ).toJson(),
      ]),
    );

    final storage = MessageStorageRepositoryImpl(
      SqliteMessageDao(
        path: dbPath,
        flushDelay: const Duration(hours: 1),
        flushBatchSize: 500,
      ),
    );
    final identity = _Identity();
    final transport = _Transport();
    final coordStore = _Store(store);
    final mc = MessagingCoordinator(
      identity: identity,
      transport: transport,
      events: _MsgEvents(),
      host: _MsgHost(),
      stations: _StationDir(),
      store: coordStore,
      messageStorage: storage,
    );
    final gc = GroupChatCoordinator(
      identity: identity,
      transport: transport,
      messageTx: mc,
      events: _GrpEvents(),
      strings: _GrpStrings(),
      store: coordStore,
      messageStorage: storage,
    );
    mc.bindGroupChat(gc);
    mc.bindStrategy(_Strategy());

    await mc.load(store);
    await gc.load(store);
    expect(store.containsKey('messages'), isFalse);
    expect(store.containsKey('chatGroups'), isFalse);
    expect(mc.messages.map((m) => m.text), ['legacy msg']);
    expect(gc.chatGroups.map((g) => g.name), ['Legacy']);

    mc.sendMessage('BG2NEW', 'hello sqlite');
    gc.createGroup('Bravo', {'BG2NEW'});
    await mc.saveMessagesNow();
    await gc.saveGroupsNow();
    expect(store.containsKey('messages'), isFalse);
    expect(store.containsKey('chatGroups'), isFalse);
    expect((await storage.loadMessages()).length, 2);
    expect((await storage.loadGroups()).length, 2);

    final msgBackup = await mc.encodeBackupMessages();
    final grpBackup = await gc.encodeBackupGroups();
    expect(msgBackup, isNotNull);
    expect(grpBackup, isNotNull);
    expect(store.containsKey('messages'), isFalse);
    expect(store.containsKey('chatGroups'), isFalse);

    await mc.clearMessageStorage();
    await gc.clearGroupStorage();
    expect(await storage.loadMessages(), isEmpty);
    expect(await storage.loadGroups(), isEmpty);

    await store.setString('messages', msgBackup!);
    await store.setString('chatGroups', grpBackup!);
    await mc.restoreMessagesFromStore(store);
    await gc.restoreGroupsFromStore(store);
    expect(store.containsKey('messages'), isFalse);
    expect(store.containsKey('chatGroups'), isFalse);
    expect(mc.messages.length, 2);
    expect(gc.chatGroups.length, 2);

    await store.setString('messages', msgBackup);
    await store.setString('chatGroups', grpBackup);
    final mc2 = MessagingCoordinator(
      identity: identity,
      transport: transport,
      rfRelay: _RfRelay(),
      events: _MsgEvents(),
      host: _MsgHost(),
      stations: _StationDir(),
      store: coordStore,
      messageStorage: storage,
    );
    final gc2 = GroupChatCoordinator(
      identity: identity,
      transport: transport,
      messageTx: mc2,
      events: _GrpEvents(),
      strings: _GrpStrings(),
      store: coordStore,
      messageStorage: storage,
    );
    mc2.bindGroupChat(gc2);
    mc2.bindStrategy(_Strategy());
    await mc2.load(store);
    await gc2.load(store);
    expect(store.containsKey('messages'), isFalse);
    expect(store.containsKey('chatGroups'), isFalse);
    expect(mc2.messages.length, 2);
    expect(gc2.chatGroups.length, 2);
    gc2.dispose();
    mc2.dispose();

    gc.dispose();
    mc.dispose();
    await storage.close();
  });
}
