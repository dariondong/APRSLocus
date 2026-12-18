import '../../model/aprs_message.dart';

abstract class MessageTxPort {
  List<AprsMsg> get messages;

  void trySend(String raw);

  void saveMessages();

  Future<void> saveMessagesNow();

  int groupUnreadCount(String groupId);

  void markGroupRead(String groupId);

  void clearGroupConversation(String groupId);
}
