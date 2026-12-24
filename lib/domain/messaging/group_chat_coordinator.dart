import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../contracts/message_storage_repository.dart';
import '../contracts/persistable_section.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../utils/aprs_format.dart';
import '../repositories/group_repository.dart';
import '../repositories/identity_repository.dart';
import '../services/coordinator_store.dart';
import '../services/group_chat_event_sink.dart';
import '../services/group_chat_port.dart';
import '../services/group_chat_strings.dart';
import '../services/message_tx_port.dart';
import '../services/transport_service.dart';
import 'group_protocol.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

String _encodeGroupsJson(List<Map<String, dynamic>> rows) => jsonEncode(rows);

class GroupChatCoordinator
    with ChangeNotifier
    implements GroupChatPort, GroupRepository, PersistableSection {
  GroupChatCoordinator({
    required IdentityRepository identity,
    required TransportService transport,
    required MessageTxPort messageTx,
    required GroupChatEventSink events,
    required GroupChatStrings strings,
    required CoordinatorStore store,
    MessageStorageRepository? messageStorage,
  }) : _identity = identity,
       _transport = transport,
       _messageTx = messageTx,
       _events = events,
       _strings = strings,
       _store = store,
       _messageStorage = messageStorage;

  final IdentityRepository _identity;
  final TransportService _transport;
  final MessageTxPort _messageTx;
  final GroupChatEventSink _events;
  final GroupChatStrings _strings;
  final CoordinatorStore _store;
  final MessageStorageRepository? _messageStorage;
  String? groupStorageError;

  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _groupSsidRe = RegExp(r'-G(\d+)$');

  @override
  final List<ChatGroup> chatGroups = [];

  @override
  bool get groupChatAllowed => true;

  @override
  void Function(String from, String groupCall, String groupName)?
  onInviteReceived;

  @override
  void Function(String groupCall, String event)? onGroupEvent;

  bool _detached = false;

  void detach() {
    _detached = true;
    onInviteReceived = null;
    onGroupEvent = null;
  }

  void _changed() {
    if (_detached) return;
    notifyListeners();
    _events.onChanged();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _events.onLog(level, source, message);
  }

  void _saveMessagesNow() {
    if (!_detached) _messageTx.saveMessages();
  }

  void _groupsChanged() {
    if (!_detached) _events.onGroupsChanged();
  }

  void _emitInvite(String from, String groupCall, String name) {
    if (_detached) return;
    onInviteReceived?.call(from, groupCall, name);
    _events.onInviteReceived(from, groupCall, name);
  }

  void _emitGroupEvent(String groupCall, String event) {
    if (_detached) return;
    onGroupEvent?.call(groupCall, event);
    _events.onGroupEvent(groupCall, event);
  }

  void _notifyGroup(String title, String body) {
    if (!_detached) _events.showGroupNotification(title, body);
  }

  @override
  Set<String> get prefKeys => const {'chatGroups'};

  bool get _useGroupDb =>
      _messageStorage != null && _messageStorage.available;

  void _persistUpsertGroup(ChatGroup g) {
    if (_useGroupDb) {
      _messageStorage!.enqueueUpsertGroup(g);
      _groupsChanged();
    } else {
      saveChatGroups();
    }
  }

  void _persistDeleteGroup(String groupId) {
    if (_useGroupDb) {
      _messageStorage!.enqueueDeleteGroup(groupId);
      _groupsChanged();
    } else {
      saveChatGroups();
    }
  }

  Future<void> clearGroupStorage() async {
    final storage = _messageStorage;
    if (storage != null && storage.available) {
      await storage.clearGroups();
    }
  }

  bool _decodeGroupsJson(String groupsJson) {
    try {
      final list = jsonDecode(groupsJson) as List;
      final parsed = list
          .map((j) => ChatGroup.fromJson(j as Map<String, dynamic>))
          .toList();
      chatGroups
        ..clear()
        ..addAll(parsed);
      return true;
    } catch (e) {
      groupStorageError = '$e';
      return false;
    }
  }

  Future<void> restoreGroupsFromStore(PrefReader p) async {
    final storage = _messageStorage;
    if (storage != null && !storage.available) {
      try {
        await storage.init();
      } catch (e) {
        groupStorageError = '$e';
      }
    }
    if (_useGroupDb) {
      final groupsJson = p.getString('chatGroups');
      if (groupsJson != null && groupsJson.isNotEmpty) {
        if (_decodeGroupsJson(groupsJson)) {
          await storage!.replaceGroups(List<ChatGroup>.of(chatGroups));
          final store = await _store.openStore();
          await store?.remove('chatGroups');
        }
      } else {
        final stored = await storage!.loadGroups();
        chatGroups
          ..clear()
          ..addAll(stored);
      }
      return;
    }
    final groupsJson = p.getString('chatGroups');
    if (groupsJson != null && groupsJson.isNotEmpty) {
      _decodeGroupsJson(groupsJson);
    }
  }

  @override
  Future<void> load(PrefReader p) async {
    final storage = _messageStorage;
    if (storage != null && !storage.available) {
      try {
        await storage.init();
      } catch (e) {
        groupStorageError = '$e';
      }
    }
    if (_useGroupDb) {
      final stored = await storage!.loadGroups();
      if (stored.isNotEmpty) {
        chatGroups
          ..clear()
          ..addAll(stored);
        if (p.containsKey('chatGroups')) {
          final store = await _store.openStore();
          await store?.remove('chatGroups');
        }
      } else {
        final groupsJson = p.getString('chatGroups');
        if (groupsJson != null && groupsJson.isNotEmpty) {
          if (_decodeGroupsJson(groupsJson)) {
            await storage.replaceGroups(List<ChatGroup>.of(chatGroups));
            final store = await _store.openStore();
            await store?.remove('chatGroups');
          }
        }
      }
      return;
    }
    final groupsJson = p.getString('chatGroups');
    if (groupsJson != null && groupsJson.isNotEmpty) {
      _decodeGroupsJson(groupsJson);
    }
  }

  @override
  Future<void> save(PrefWriter p) async {
    if (_useGroupDb) {
      await _messageStorage!.flush();
      return;
    }
    final groupsJson = jsonEncode(chatGroups.map((g) => g.toJson()).toList());
    await p.setString('chatGroups', groupsJson);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    chatGroups.clear();
  }

  void clearLoadedContent() {
    chatGroups.clear();
  }

  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) {
    final gc = groupCall ?? _generateGroupCall(owner ?? _identity.myCall);
    final g = ChatGroup(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      groupCall: gc,
      owner: owner ?? _identity.myCall,
    );
    g.memberStatus[g.owner.toUpperCase()] = GroupMemberStatus.joined;
    for (final m in members) {
      final who = m.toUpperCase();
      if (who == g.owner.toUpperCase()) continue;
      g.memberStatus[who] = GroupMemberStatus.pending;
    }
    chatGroups.add(g);
    _persistUpsertGroup(g);
    _transport.bumpAchievement('gather');
    _log(LogLevel.info, '群聊', '创建群组 ${g.name} ($gc)');
    _changed();
    return g;
  }

  String _generateGroupCall(String ownerCall) {
    final base = ownerCall.replaceAll(_baseSuffixRe, '');
    int maxIdx = 0;
    for (final g in chatGroups) {
      if (g.owner.toUpperCase() == ownerCall.toUpperCase()) {
        final m = _groupSsidRe.firstMatch(g.groupCall);
        if (m != null) {
          final idx = int.tryParse(m.group(1)!) ?? 0;
          if (idx > maxIdx) maxIdx = idx;
        }
      }
    }
    final nextIdx = maxIdx + 1;
    final call = '$base-G$nextIdx';
    return call.length > 9 ? call.substring(0, 9) : call;
  }

  void sendInvite(String groupCall, String memberCall, String groupName) {
    final raw = AprsFmt.message(
      _identity.myFullCall,
      memberCall,
      'INVITE $groupCall $groupName',
      AprsFmt.randId(),
      path: _transport.txPathMsg,
    );
    if (!_messageTx.trySend(raw)) return;
    _log(LogLevel.info, '群聊', '发送邀请给 $memberCall：$groupCall $groupName');
  }

  void sendJoinConfirm(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      _identity.myFullCall,
      ownerCall,
      'JOIN_CONFIRM $groupCall',
      AprsFmt.randId(),
      path: _transport.txPathMsg,
    );
    if (!_messageTx.trySend(raw)) return;
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[_identity.myCall.toUpperCase()] = GroupMemberStatus.joined;
      _persistUpsertGroup(g);
      addGroupSystemMessage(
        g.id,
        _strings.grpSysJoined(_identity.myCall.toUpperCase()),
      );
      _changed();
    }
    _log(LogLevel.info, '群聊', '确认加入 $groupCall');
  }

  void sendLeave(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      _identity.myFullCall,
      ownerCall,
      'LEFT $groupCall',
      AprsFmt.randId(),
      path: _transport.txPathMsg,
    );
    if (!_messageTx.trySend(raw)) return;
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[_identity.myCall.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(_identity.myCall.toUpperCase());
      _persistUpsertGroup(g);
      addGroupSystemMessage(
        g.id,
        _strings.grpSysLeft(_identity.myCall.toUpperCase()),
      );
      _changed();
    }
    _log(LogLevel.info, '群聊', '离开 $groupCall');
  }

  void updateGroup(
    String groupId, {
    String? name,
    Set<String>? members,
    Set<String>? remove,
  }) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    if (name != null) g.name = name;
    if (members != null) {
      for (final m in members) {
        g.memberStatus.putIfAbsent(
          m.toUpperCase(),
          () => GroupMemberStatus.pending,
        );
      }
    }
    if (remove != null) {
      for (final m in remove) {
        final who = m.toUpperCase();
        g.memberStatus.remove(who);
        g.activeMembers.remove(who);
      }
    }
    _persistUpsertGroup(g);
    _changed();
  }

  ChatGroup? findGroup(String query) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) return null;
    return chatGroups
        .where(
          (g) => g.groupCall.toUpperCase() == q || g.name.toUpperCase() == q,
        )
        .firstOrNull;
  }

  String? setMyGroupMembership(String groupId, bool joined) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return null;
    final me = _identity.myCall.toUpperCase();
    if (joined) {
      g.memberStatus[me] = GroupMemberStatus.joined;
      g.activeMembers.add(me);
    } else {
      g.memberStatus[me] = GroupMemberStatus.left;
      g.activeMembers.remove(me);
    }
    _persistUpsertGroup(g);
    _changed();
    return g.name;
  }

  void deleteGroup(String groupId) {
    chatGroups.removeWhere((g) => g.id == groupId);
    _persistDeleteGroup(groupId);
    _changed();
  }

  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    if (text.trim().isEmpty || groupCall.isEmpty) return 0;
    final k10Queued = _transport.dataSourceMsg == 'k10';
    final from = k10Queued ? _messageTx.msgSendCall : _identity.myFullCall;
    final id = k10Queued ? _messageTx.k10MessageId() : AprsFmt.randId();
    if (id == null) return 0;
    final raw = AprsFmt.messageNoAck(
      from,
      groupCall,
      text.trim(),
      id,
      path: _transport.txPathMsg,
    );
    final message = AprsMsg(
      from,
      groupCall,
      text.trim(),
      DateTime.now(),
      sent: true,
      id: id,
      groupId: groupId,
      k10Tx: k10Queued ? K10MessageTx.queued : null,
    );
    if (k10Queued &&
        _transport.sendRawMsg(
              raw,
              onK10Result: (accepted) {
                _messageTx.noteK10MessageTx(message, accepted);
              },
            ) !=
            null) {
      return 0;
    }
    _transport.bumpAchievement('sendMsg');
    _messageTx.messages.insert(0, message);
    if (_useGroupDb) {
      _messageStorage!.enqueueInsertMessage(message, maxMessages: 500);
    } else {
      _saveMessagesNow();
    }
    if (k10Queued) {
      _changed();
      return 1;
    }
    _transport.bumpPacketsTx();
    if (_transport.msgLinkUp) {
      _transport.sendRawMsg(raw);
      _transport.markTx();
    }
    _log(LogLevel.info, '群发', '发送到 $groupCall：$text');
    _transport.pushPacket(
      Packet(
        raw,
        _identity.myFullCall,
        'APRS',
        'message',
        DateTime.now(),
        source: _transport.dataSourceMsg,
        info: '群发到 $groupCall：$text',
      ),
    );
    _changed();
    return 1;
  }

  void addGroupSystemMessage(String groupId, String text, {String? type}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final list = _messageTx.messages;
    final sysMsg = AprsMsg(
      '系统',
      g.groupCall,
      text,
      DateTime.now(),
      groupId: groupId,
      system: true,
      type: type,
    );
    list.insert(0, sysMsg);
    if (list.length > 500) list.removeLast();
    if (_useGroupDb) {
      _messageStorage!.enqueueInsertMessage(sysMsg, maxMessages: 500);
    } else {
      _saveMessagesNow();
    }
    _changed();
  }

  bool handleGroupProtocol(String src, String? groupId, GroupMsg proto) {
    switch (proto.kind) {
      case GroupKind.memberJoined:
      case GroupKind.memberLeft:
        if (groupId == null) return false;
        final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
        if (g == null) return false;
        final who = proto.name;
        if (who.isEmpty) return true;
        final joined = proto.kind == GroupKind.memberJoined;
        if (joined) {
          g.activeMembers.add(who);
          g.memberStatus[who] = GroupMemberStatus.joined;
        } else {
          g.activeMembers.remove(who);
          g.memberStatus[who] = GroupMemberStatus.left;
        }
        _persistUpsertGroup(g);
        _log(LogLevel.info, '群聊', '${g.name}：$who ${joined ? '加入' : '离开'}');
        addGroupSystemMessage(
          groupId,
          joined ? _strings.grpSysJoined(who) : _strings.grpSysLeft(who),
        );
        _changed();
        return true;
      case GroupKind.invite:
        _processInvite(src, proto.groupCall, proto.name);
        return true;
      case GroupKind.joinConfirm:
        _processJoinConfirm(src, proto.groupCall);
        return true;
      case GroupKind.decline:
        _processDecline(src, proto.groupCall);
        return true;
      case GroupKind.joinRequest:
        _processJoinReq(src, proto.groupCall);
        return true;
      case GroupKind.leave:
        _processMemberLeft(src, proto.groupCall);
        return true;
    }
  }

  void _processInvite(String from, String groupCall, String name) {
    if (GroupProto.validateGroupCall(groupCall) != null) {
      _log(LogLevel.warn, '群聊', '忽略非法邀请：群呼号 $groupCall');
      return;
    }
    var g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    final isNew = g == null;
    if (g == null) {
      g = createGroup(
        name,
        {from, _identity.myCall},
        groupCall: groupCall,
        owner: from,
      );
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.joined;
      g.memberStatus[_identity.myCall.toUpperCase()] = GroupMemberStatus.joined;
      _persistUpsertGroup(g);
    }
    _log(LogLevel.info, '群聊', '收到 $from 的邀请：${g.name}');
    if (isNew) {
      _notifyGroup(
        _strings.grpInviteTitle,
        _strings.grpInviteBody(from, g.name),
      );
      _emitInvite(from, groupCall, name);
    }
    _changed();
  }

  void _processJoinConfirm(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(_identity.myCall)) {
      final who = from.toUpperCase();
      final changed =
          g.memberStatus[who] != GroupMemberStatus.joined ||
          !g.activeMembers.contains(who);
      g.memberStatus[who] = GroupMemberStatus.joined;
      g.activeMembers.add(who);
      if (!changed) return;
      _persistUpsertGroup(g);
      _log(LogLevel.info, '群聊', '${g.name}：$from 确认加入');
      addGroupSystemMessage(g.id, '$from 加入了群聊');
      _emitGroupEvent(groupCall, '$from 已加入群组');
      _notifyGroup('群聊·${g.name}', '$from 加入了群组');
      _changed();
    }
  }

  void _processDecline(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(_identity.myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.declined;
      _persistUpsertGroup(g);
      _log(LogLevel.info, '群聊', '${g.name}：$from 拒绝加入');
      addGroupSystemMessage(g.id, '$from 拒绝了邀请');
      _emitGroupEvent(groupCall, '$from 拒绝了邀请');
      _notifyGroup('群聊·${g.name}', '$from 拒绝了邀请');
      _changed();
    }
  }

  void _processMemberLeft(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(_identity.myCall)) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(from.toUpperCase());
      _persistUpsertGroup(g);
      _log(LogLevel.info, '群聊', '${g.name}：$from 离开');
      addGroupSystemMessage(g.id, '$from 离开了群聊');
      _emitGroupEvent(groupCall, '$from 已退出群组');
      _notifyGroup('群聊·${g.name}', '$from 已退出群组');
      _changed();
    }
  }

  void _processJoinReq(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(_identity.myCall)) {
      g.memberStatus.putIfAbsent(
        from.toUpperCase(),
        () => GroupMemberStatus.pending,
      );
      _persistUpsertGroup(g);
      _log(LogLevel.info, '群聊', '${g.name}：$from 申请加入');
      addGroupSystemMessage(g.id, '$from 申请加入群聊');
      _changed();
    }
  }

  void noteGroupSender(String groupId, String src) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g != null && !g.isOwner(src)) {
      g.activeMembers.add(src.toUpperCase());
      _persistUpsertGroup(g);
    }
  }

  void saveChatGroups() {
    unawaited(saveGroupsNow());
    _groupsChanged();
  }

  Future<void> saveGroupsNow() async {
    if (_detached) return;
    try {
      if (_useGroupDb) {
        await _messageStorage!.flush();
        return;
      }
      final store = await _store.openStore();
      if (_detached || store == null) return;
      final rows = chatGroups.map((g) => g.toJson()).toList(growable: false);
      final json = await compute(_encodeGroupsJson, rows);
      await store.setString('chatGroups', json);
    } catch (e) {
      groupStorageError = '$e';
    }
  }

  Future<String?> encodeBackupGroups() async {
    if (!_useGroupDb || chatGroups.isEmpty) return null;
    final rows = chatGroups.map((g) => g.toJson()).toList(growable: false);
    return compute(_encodeGroupsJson, rows);
  }

  @override
  void saveGroupNow() {
    if (_useGroupDb) {
      unawaited(_messageStorage!.replaceGroups(List<ChatGroup>.of(chatGroups)));
      _groupsChanged();
      _changed();
      return;
    }
    saveChatGroups();
    _changed();
  }

  @override
  int groupUnreadCount(String groupId) => _messageTx.groupUnreadCount(groupId);

  @override
  void markGroupRead(String groupId) => _messageTx.markGroupRead(groupId);

  @override
  void clearGroupConversation(String groupId) =>
      _messageTx.clearGroupConversation(groupId);
}
