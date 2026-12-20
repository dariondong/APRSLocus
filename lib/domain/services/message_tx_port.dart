import '../../model/aprs_message.dart';

abstract class MessageTxPort {
  List<AprsMsg> get messages;

  String get msgSendCall;

  String? k10MessageId();

  void noteK10MessageTx(AprsMsg message, bool accepted);

  bool trySend(String raw);

  void saveMessages();

  Future<void> saveMessagesNow();

  int groupUnreadCount(String groupId);

  void markGroupRead(String groupId);

  void clearGroupConversation(String groupId);
}
