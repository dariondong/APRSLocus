import '../../model/chat_group.dart';
import '../messaging/group_protocol.dart';

abstract class GroupChatPort {
  List<ChatGroup> get chatGroups;

  void noteGroupSender(String groupId, String src);

  bool handleGroupProtocol(String src, String? groupId, GroupMsg proto);

  int sendGroupMessage(String groupCall, String text, {String? groupId});

  void addGroupSystemMessage(String groupId, String text, {String? type});
}
