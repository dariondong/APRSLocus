import 'package:aprslocus/domain/repositories/group_repository.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:flutter/foundation.dart';

class FakeGroupRepository extends ChangeNotifier implements GroupRepository {
  void publish() => notifyListeners();

  @override
  List<ChatGroup> chatGroups = [];

  @override
  bool groupChatAllowed = true;

  final List<({String name, Set<String> members, String? groupCall, String? owner})>
      created = [];
  final List<String> deleted = [];
  final List<({String groupCall, String memberCall, String groupName})>
      invites = [];
  final List<({String ownerCall, String groupCall})> leaves = [];
  final List<String> clearedGroups = [];
  final List<String> markedGroupRead = [];
  int saveCalls = 0;
  ChatGroup? createResult;

  @override
  void Function(String from, String groupCall, String groupName)?
      onInviteReceived;

  @override
  void Function(String groupCall, String event)? onGroupEvent;

  final List<({String ownerCall, String groupCall})> joinConfirms = [];

  @override
  void sendJoinConfirm(String ownerCall, String groupCall) {
    joinConfirms.add((ownerCall: ownerCall, groupCall: groupCall));
  }

  @override
  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  }) {
    created.add(
      (name: name, members: members, groupCall: groupCall, owner: owner),
    );
    final g = createResult ??
        ChatGroup(
          id: 'g${chatGroups.length + 1}',
          name: name,
          groupCall: groupCall ?? 'BG7LZG-9',
          owner: owner ?? 'BG7LZG-9',
          activeMembers: {...members},
        );
    chatGroups = [...chatGroups, g];
    notifyListeners();
    return g;
  }

  @override
  void deleteGroup(String groupId) {
    deleted.add(groupId);
    chatGroups = chatGroups.where((g) => g.id != groupId).toList();
    notifyListeners();
  }

  @override
  void sendInvite(String groupCall, String memberCall, String groupName) {
    invites.add(
      (groupCall: groupCall, memberCall: memberCall, groupName: groupName),
    );
  }

  @override
  void sendLeave(String ownerCall, String groupCall) {
    leaves.add((ownerCall: ownerCall, groupCall: groupCall));
  }

  @override
  void saveGroupNow() {
    saveCalls++;
  }

  @override
  int groupUnreadCount(String groupId) => 0;

  @override
  void markGroupRead(String groupId) {
    markedGroupRead.add(groupId);
  }

  @override
  void clearGroupConversation(String groupId) {
    clearedGroups.add(groupId);
  }
}
