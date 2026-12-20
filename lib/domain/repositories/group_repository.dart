import 'package:flutter/foundation.dart';

import '../../model/chat_group.dart';

abstract class GroupRepository implements Listenable {
  List<ChatGroup> get chatGroups;
  bool get groupChatAllowed;
  ChatGroup createGroup(
    String name,
    Set<String> members, {
    String? groupCall,
    String? owner,
  });
  void deleteGroup(String groupId);
  void sendInvite(String groupCall, String memberCall, String groupName);
  void sendLeave(String ownerCall, String groupCall);
  void saveGroupNow();
  void Function(String from, String groupCall, String groupName)?
      get onInviteReceived;
  set onInviteReceived(
    void Function(String from, String groupCall, String groupName)? f,
  );
  void Function(String groupCall, String event)? get onGroupEvent;
  set onGroupEvent(void Function(String groupCall, String event)? f);
  void sendJoinConfirm(String ownerCall, String groupCall);
  int groupUnreadCount(String groupId);
  void markGroupRead(String groupId);
  void clearGroupConversation(String groupId);
}
