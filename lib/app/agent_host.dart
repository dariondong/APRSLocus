import '../domain/agent/agent_tool_context.dart';
import '../domain/agent/agent_tools.dart';
import '../domain/services/agent_host.dart';
import '../model/agent.dart';
import '../model/chat_group.dart';

class AppAgentHost implements AgentHost {
  const AppAgentHost(
    this._context,
    this._addListener,
    this._removeListener,
  );

  final AgentToolContext _context;
  final void Function(
      void Function(String src, String text, String? groupId)) _addListener;
  final void Function(
      void Function(String src, String text, String? groupId)) _removeListener;

  @override
  void addNewMessageListener(
          void Function(String src, String text, String? groupId) f) =>
      _addListener(f);

  @override
  void removeNewMessageListener(
          void Function(String src, String text, String? groupId) f) =>
      _removeListener(f);

  @override
  List<ChatGroup> get chatGroups => _context.chatGroups;

  @override
  String? sendMessage(String to, String text) => _context.sendMessage(to, text);

  @override
  Future<AgentToolOutcome> executeTool(String name, Map<String, dynamic> args,
          {required bool allowedSend,
          required bool allowedSettings,
          bool allowedNetwork = false}) =>
      executeAgentTool(_context, name, args,
          allowedSend: allowedSend,
          allowedSettings: allowedSettings,
          allowedNetwork: allowedNetwork);
}
