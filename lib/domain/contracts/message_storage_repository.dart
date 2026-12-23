import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';

abstract class MessageStorageRepository {
  bool get available;

  Future<void> init();

  Future<List<AprsMsg>> loadMessages();

  void enqueueInsertMessage(AprsMsg message, {int maxMessages = 1000});

  void enqueueUpdateMessage(AprsMsg message);

  Future<void> replaceMessages(List<AprsMsg> messages);

  Future<void> deleteGroupMessages(String groupId);

  Future<void> clearMessages();

  Future<List<ChatGroup>> loadGroups();

  void enqueueUpsertGroup(ChatGroup group);

  void enqueueDeleteGroup(String groupId);

  Future<void> replaceGroups(List<ChatGroup> groups);

  Future<void> clearGroups();

  Future<void> flush();

  Future<void> close();
}
