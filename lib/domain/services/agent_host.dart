import '../../model/agent.dart';
import '../../model/chat_group.dart';

abstract class AgentHost {
  void addNewMessageListener(
      void Function(String src, String text, String? groupId) f);
  void removeNewMessageListener(
      void Function(String src, String text, String? groupId) f);
  List<ChatGroup> get chatGroups;
  String? sendMessage(String to, String text);
  Future<AgentToolOutcome> executeTool(
    String name,
    Map<String, dynamic> args, {
    required bool allowedSend,
    required bool allowedSettings,
    bool allowedNetwork = false,
  });
}
