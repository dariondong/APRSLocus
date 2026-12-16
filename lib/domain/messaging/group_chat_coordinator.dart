import 'dart:async';
import 'dart:convert';

import '../../data/contracts/key_value_store.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../utils/aprs_format.dart';
import 'group_protocol.dart';

class GroupChatCoordinator {
  GroupChatCoordinator({
    void Function()? onChanged,
    void Function(LogLevel, String, String)? onLog,
    List<AprsMsg> Function()? messages,
    void Function()? saveMessages,
    void Function()? onGroupsChanged,
    String Function()? myCall,
    String Function()? myFullCall,
    String Function()? txPathMsg,
    String Function()? dataSourceMsg,
    bool Function()? msgLinkUp,
    Future<KeyValueStore?> Function()? openStore,
    void Function(String)? trySend,
    String? Function(String)? sendRawMsg,
    void Function()? bumpPacketsTx,
    void Function()? markTx,
    void Function(Packet)? pushPacket,
    void Function(String)? bumpAchievement,
    void Function(String, String)? showGroupNotification,
    void Function(String from, String groupCall, String groupName)?
        onInviteReceived,
    void Function(String groupCall, String event)? onGroupEvent,
    String Function()? grpInviteTitle,
    String Function(String from, String name)? grpInviteBody,
    String Function(String who)? grpSysJoined,
    String Function(String who)? grpSysLeft,
  })  : _onChanged = onChanged ?? _noop,
        _onLog = onLog ?? _noopLog,
        _messages = messages ?? _defaultMessages,
        _saveMessages = saveMessages ?? _noop,
        _onGroupsChanged = onGroupsChanged ?? _noop,
        _myCall = myCall ?? _defaultEmpty,
        _myFullCall = myFullCall ?? _defaultEmpty,
        _txPathMsg = txPathMsg ?? _defaultEmpty,
        _dataSourceMsg = dataSourceMsg ?? _defaultEmpty,
        _msgLinkUp = msgLinkUp ?? _defaultFalse,
        _openStore = openStore ?? _defaultOpenStore,
        _trySend = trySend ?? _noopString,
        _sendRawMsg = sendRawMsg ?? _defaultSendRawMsg,
        _bumpPacketsTx = bumpPacketsTx ?? _noop,
        _markTx = markTx ?? _noop,
        _pushPacket = pushPacket ?? _noopPacket,
        _bumpAchievement = bumpAchievement ?? _noopString,
        _showGroupNotification = showGroupNotification ?? _noopPair,
        _onInviteReceived = onInviteReceived,
        _onGroupEvent = onGroupEvent,
        _grpInviteTitle = grpInviteTitle ?? _defaultEmpty,
        _grpInviteBody = grpInviteBody ?? _defaultPair,
        _grpSysJoined = grpSysJoined ?? _defaultString,
        _grpSysLeft = grpSysLeft ?? _defaultString;

  static void _noop() {}

  static void _noopLog(LogLevel level, String source, String message) {}

  static void _noopString(String value) {}

  static void _noopPair(String a, String b) {}

  static void _noopPacket(Packet p) {}

  static String _defaultEmpty() => '';

  static String _defaultString(String value) => '';

  static String _defaultPair(String a, String b) => '';

  static bool _defaultFalse() => false;

  static List<AprsMsg> _defaultMessages() => <AprsMsg>[];

  static Future<KeyValueStore?> _defaultOpenStore() async => null;

  static String? _defaultSendRawMsg(String raw) => null;

  final void Function() _onChanged;
  final void Function(LogLevel, String, String) _onLog;
  final List<AprsMsg> Function() _messages;
  final void Function() _saveMessages;
  final void Function() _onGroupsChanged;
  final String Function() _myCall;
  final String Function() _myFullCall;
  final String Function() _txPathMsg;
  final String Function() _dataSourceMsg;
  final bool Function() _msgLinkUp;
  final Future<KeyValueStore?> Function() _openStore;
  final void Function(String) _trySend;
  final String? Function(String) _sendRawMsg;
  final void Function() _bumpPacketsTx;
  final void Function() _markTx;
  final void Function(Packet) _pushPacket;
  final void Function(String) _bumpAchievement;
  final void Function(String, String) _showGroupNotification;
  final void Function(String from, String groupCall, String groupName)?
      _onInviteReceived;
  final void Function(String groupCall, String event)? _onGroupEvent;
  final String Function() _grpInviteTitle;
  final String Function(String from, String name) _grpInviteBody;
  final String Function(String who) _grpSysJoined;
  final String Function(String who) _grpSysLeft;

  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _groupSsidRe = RegExp(r'-G(\d+)$');

  final List<ChatGroup> chatGroups = [];
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _changed() {
    if (!_detached) _onChanged();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _onLog(level, source, message);
  }

  void _saveMessagesNow() {
    if (!_detached) _saveMessages();
  }

  void _groupsChanged() {
    if (!_detached) _onGroupsChanged();
  }

  void _emitInvite(String from, String groupCall, String name) {
    if (!_detached) _onInviteReceived?.call(from, groupCall, name);
  }

  void _emitGroupEvent(String groupCall, String event) {
    if (!_detached) _onGroupEvent?.call(groupCall, event);
  }

  void _notifyGroup(String title, String body) {
    if (!_detached) _showGroupNotification(title, body);
  }

  void load(KeyValueStore p) {
    final groupsJson = p.getString('chatGroups');
    if (groupsJson != null && groupsJson.isNotEmpty) {
      try {
        final list = jsonDecode(groupsJson) as List;
        chatGroups.clear();
        chatGroups.addAll(
          list.map((j) => ChatGroup.fromJson(j as Map<String, dynamic>)),
        );
      } catch (_) {}
    }
  }

  Future<void> save(KeyValueStore p) async {
    final groupsJson = jsonEncode(chatGroups.map((g) => g.toJson()).toList());
    await p.setString('chatGroups', groupsJson);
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
    final gc = groupCall ?? _generateGroupCall(owner ?? _myCall());
    final g = ChatGroup(
      id: 'grp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      groupCall: gc,
      owner: owner ?? _myCall(),
    );
    g.memberStatus[g.owner.toUpperCase()] = GroupMemberStatus.joined;
    for (final m in members) {
      final who = m.toUpperCase();
      if (who == g.owner.toUpperCase()) continue;
      g.memberStatus[who] = GroupMemberStatus.pending;
    }
    chatGroups.add(g);
    saveChatGroups();
    _bumpAchievement('gather');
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
      _myFullCall(),
      memberCall,
      'INVITE $groupCall $groupName',
      AprsFmt.randId(),
      path: _txPathMsg(),
    );
    _trySend(raw);
    _log(LogLevel.info, '群聊', '发送邀请给 $memberCall：$groupCall $groupName');
  }

  void sendJoinConfirm(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      _myFullCall(),
      ownerCall,
      'JOIN_CONFIRM $groupCall',
      AprsFmt.randId(),
      path: _txPathMsg(),
    );
    _trySend(raw);
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[_myCall().toUpperCase()] = GroupMemberStatus.joined;
      saveChatGroups();
      addGroupSystemMessage(g.id, _grpSysJoined(_myCall().toUpperCase()));
      _changed();
    }
    _log(LogLevel.info, '群聊', '确认加入 $groupCall');
  }

  void sendLeave(String ownerCall, String groupCall) {
    final raw = AprsFmt.message(
      _myFullCall(),
      ownerCall,
      'LEFT $groupCall',
      AprsFmt.randId(),
      path: _txPathMsg(),
    );
    _trySend(raw);
    final g = chatGroups
        .where((x) => x.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null) {
      g.memberStatus[_myCall().toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(_myCall().toUpperCase());
      saveChatGroups();
      addGroupSystemMessage(g.id, _grpSysLeft(_myCall().toUpperCase()));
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
    saveChatGroups();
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
    final me = _myCall().toUpperCase();
    if (joined) {
      g.memberStatus[me] = GroupMemberStatus.joined;
      g.activeMembers.add(me);
    } else {
      g.memberStatus[me] = GroupMemberStatus.left;
      g.activeMembers.remove(me);
    }
    saveChatGroups();
    _changed();
    return g.name;
  }

  void deleteGroup(String groupId) {
    chatGroups.removeWhere((g) => g.id == groupId);
    saveChatGroups();
    _changed();
  }

  int sendGroupMessage(String groupCall, String text, {String? groupId}) {
    if (text.trim().isEmpty || groupCall.isEmpty) return 0;
    final id = AprsFmt.randId();
    final raw = AprsFmt.messageNoAck(
      _myFullCall(),
      groupCall,
      text.trim(),
      id,
      path: _txPathMsg(),
    );
    final k10Queued = _dataSourceMsg() == 'k10';
    if (k10Queued && _sendRawMsg(raw) != null) return 0;
    _bumpAchievement('sendMsg');
    _messages().insert(
      0,
      AprsMsg(
        _myFullCall(),
        groupCall,
        text.trim(),
        DateTime.now(),
        sent: true,
        id: id,
        groupId: groupId,
      ),
    );
    _saveMessagesNow();
    if (!k10Queued) _bumpPacketsTx();
    if (!k10Queued && _msgLinkUp()) {
      _sendRawMsg(raw);
      _markTx();
    }
    _log(LogLevel.info, '群发', '发送到 $groupCall：$text');
    _pushPacket(
      Packet(
        raw,
        _myFullCall(),
        'APRS',
        'message',
        DateTime.now(),
        source: _dataSourceMsg(),
        info: '群发到 $groupCall：$text',
      ),
    );
    _changed();
    return 1;
  }

  void addGroupSystemMessage(String groupId, String text, {String? type}) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final list = _messages();
    list.insert(
      0,
      AprsMsg(
        '系统',
        g.groupCall,
        text,
        DateTime.now(),
        groupId: groupId,
        system: true,
        type: type,
      ),
    );
    if (list.length > 500) list.removeLast();
    _saveMessagesNow();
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
        saveChatGroups();
        _log(
          LogLevel.info,
          '群聊',
          '${g.name}：$who ${joined ? '加入' : '离开'}',
        );
        addGroupSystemMessage(
          groupId,
          joined ? _grpSysJoined(who) : _grpSysLeft(who),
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
        {from, _myCall()},
        groupCall: groupCall,
        owner: from,
      );
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.joined;
      g.memberStatus[_myCall().toUpperCase()] = GroupMemberStatus.joined;
      saveChatGroups();
    }
    _log(LogLevel.info, '群聊', '收到 $from 的邀请：${g.name}');
    if (isNew) {
      _notifyGroup(_grpInviteTitle(), _grpInviteBody(from, g.name));
      _emitInvite(from, groupCall, name);
    }
    _changed();
  }

  void _processJoinConfirm(String from, String groupCall) {
    final g = chatGroups
        .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
        .firstOrNull;
    if (g != null && g.isOwner(_myCall())) {
      final who = from.toUpperCase();
      final changed =
          g.memberStatus[who] != GroupMemberStatus.joined ||
              !g.activeMembers.contains(who);
      g.memberStatus[who] = GroupMemberStatus.joined;
      g.activeMembers.add(who);
      if (!changed) return;
      saveChatGroups();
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
    if (g != null && g.isOwner(_myCall())) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.declined;
      saveChatGroups();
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
    if (g != null && g.isOwner(_myCall())) {
      g.memberStatus[from.toUpperCase()] = GroupMemberStatus.left;
      g.activeMembers.remove(from.toUpperCase());
      saveChatGroups();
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
    if (g != null && g.isOwner(_myCall())) {
      g.memberStatus.putIfAbsent(
        from.toUpperCase(),
        () => GroupMemberStatus.pending,
      );
      saveChatGroups();
      _log(LogLevel.info, '群聊', '${g.name}：$from 申请加入');
      addGroupSystemMessage(g.id, '$from 申请加入群聊');
      _changed();
    }
  }

  void noteGroupSender(String groupId, String src) {
    final g = chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g != null && !g.isOwner(src)) {
      g.activeMembers.add(src.toUpperCase());
      saveChatGroups();
    }
  }

  void saveChatGroups() {
    unawaited(saveGroupsNow());
    _groupsChanged();
  }

  Future<void> saveGroupsNow() async {
    if (_detached) return;
    try {
      final store = await _openStore();
      if (_detached || store == null) return;
      final json = jsonEncode(chatGroups.map((g) => g.toJson()).toList());
      await store.setString('chatGroups', json);
    } catch (_) {}
  }

  void saveGroupNow() {
    saveChatGroups();
    _changed();
  }
}
