import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../contracts/message_dao.dart';

class NoopMessageDao implements MessageDao {
  @override
  bool get available => false;

  @override
  Future<void> init() async {}

  @override
  Future<List<AprsMsg>> loadMessages() async => const [];

  @override
  void enqueueInsertMessage(AprsMsg message, {int maxMessages = 1000}) {}

  @override
  void enqueueUpdateMessage(AprsMsg message) {}

  @override
  Future<void> replaceMessages(List<AprsMsg> messages) async {}

  @override
  Future<void> deleteGroupMessages(String groupId) async {}

  @override
  Future<void> clearMessages() async {}

  @override
  Future<List<ChatGroup>> loadGroups() async => const [];

  @override
  void enqueueUpsertGroup(ChatGroup group) {}

  @override
  void enqueueDeleteGroup(String groupId) {}

  @override
  Future<void> replaceGroups(List<ChatGroup> groups) async {}

  @override
  Future<void> clearGroups() async {}

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {}
}

MessageDao createMessageDao() => NoopMessageDao();
