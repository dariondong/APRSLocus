import '../../model/aprs_message.dart';

abstract class MessageTxPort {
  List<AprsMsg> get messages;

  void trySend(String raw);

  void saveMessages();

  Future<void> saveMessagesNow();
}
