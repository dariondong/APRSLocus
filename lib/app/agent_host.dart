import '../domain/agent/agent_tools.dart';
import '../domain/services/agent_host.dart';
import '../model/agent.dart';
import '../model/chat_group.dart';
import 'app_container.dart';

class AppAgentHost implements AgentHost {
  const AppAgentHost(this._state);
  final AppContainer _state;
  @override
  void addNewMessageListener(
          void Function(String src, String text, String? groupId) f) =>
      _state.addNewMessageListener(f);
  @override
  void removeNewMessageListener(
          void Function(String src, String text, String? groupId) f) =>
      _state.removeNewMessageListener(f);
  @override
  List<ChatGroup> get chatGroups => _state.chatGroups;
  @override
  String? sendMessage(String to, String text) => _state.sendMessage(to, text);
  @override
  Future<AgentToolOutcome> executeTool(String name, Map<String, dynamic> args,
          {required bool allowedSend,
          required bool allowedSettings,
          bool allowedNetwork = false}) =>
      executeAgentTool(_state, name, args,
          allowedSend: allowedSend,
          allowedSettings: allowedSettings,
          allowedNetwork: allowedNetwork);
}
