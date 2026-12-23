import '../../domain/contracts/message_storage_repository.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../contracts/message_dao.dart';

class MessageStorageRepositoryImpl implements MessageStorageRepository {
  MessageStorageRepositoryImpl(this._dao);

  final MessageDao _dao;

  @override
  bool get available => _dao.available;

  @override
  Future<void> init() => _dao.init();

  @override
  Future<List<AprsMsg>> loadMessages() => _dao.loadMessages();

  @override
  void enqueueInsertMessage(AprsMsg message, {int maxMessages = 1000}) =>
      _dao.enqueueInsertMessage(message, maxMessages: maxMessages);

  @override
  void enqueueUpdateMessage(AprsMsg message) =>
      _dao.enqueueUpdateMessage(message);

  @override
  Future<void> replaceMessages(List<AprsMsg> messages) =>
      _dao.replaceMessages(messages);

  @override
  Future<void> deleteGroupMessages(String groupId) =>
      _dao.deleteGroupMessages(groupId);

  @override
  Future<void> clearMessages() => _dao.clearMessages();

  @override
  Future<List<ChatGroup>> loadGroups() => _dao.loadGroups();

  @override
  void enqueueUpsertGroup(ChatGroup group) => _dao.enqueueUpsertGroup(group);

  @override
  void enqueueDeleteGroup(String groupId) => _dao.enqueueDeleteGroup(groupId);

  @override
  Future<void> replaceGroups(List<ChatGroup> groups) =>
      _dao.replaceGroups(groups);

  @override
  Future<void> clearGroups() => _dao.clearGroups();

  @override
  Future<void> flush() => _dao.flush();

  @override
  Future<void> close() => _dao.close();
}
