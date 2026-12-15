import 'dart:convert';

class AgentToolCall {
  final String id;
  final String name;
  final Map<String, dynamic> arguments;

  const AgentToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });

  static AgentToolCall fromJson(Map j) {
    final fn = (j['function'] as Map?) ?? const {};
    Map<String, dynamic> args = const {};
    final raw = fn['arguments'];
    if (raw is Map) {
      args = raw.map((k, v) => MapEntry('$k', v));
    } else if (raw is String && raw.trim().isNotEmpty) {
      try {
        final d = jsonDecode(raw);
        if (d is Map) args = d.map((k, v) => MapEntry('$k', v));
      } catch (_) {}
    }
    return AgentToolCall(
      id: '${j['id'] ?? ''}',
      name: '${fn['name'] ?? ''}',
      arguments: args,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': 'function',
        'function': {
          'name': name,
          'arguments': jsonEncode(arguments),
        },
      };
}

class AgentMessage {
  final String role;
  String content;
  List<AgentToolCall> toolCalls;
  String? toolCallId;
  String? name;

  AgentMessage({
    required this.role,
    this.content = '',
    this.toolCalls = const [],
    this.toolCallId,
    this.name,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get isTool => role == 'tool';

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        if (toolCalls.isNotEmpty)
          'tool_calls': toolCalls.map((c) => c.toJson()).toList(),
        if (toolCallId != null) 'tool_call_id': toolCallId,
        if (name != null) 'name': name,
      };

  static AgentMessage fromJson(Map j) => AgentMessage(
        role: '${j['role'] ?? 'assistant'}',
        content: '${j['content'] ?? ''}',
        toolCalls: [
          for (final c in (j['tool_calls'] as List? ?? const []))
            if (c is Map) AgentToolCall.fromJson(c),
        ],
        toolCallId: j['tool_call_id']?.toString(),
        name: j['name']?.toString(),
      );
}

class AgentMemory {
  final String id;
  String text;
  final DateTime at;
  AgentMemory({required this.id, required this.text, required this.at});

  Map<String, dynamic> toJson() =>
      {'id': id, 'text': text, 'at': at.toIso8601String()};

  static AgentMemory? fromJson(Object? j) {
    if (j is! Map) return null;
    final t = '${j['text'] ?? ''}'.trim();
    if (t.isEmpty) return null;
    return AgentMemory(
      id: '${j['id'] ?? ''}'.isEmpty
          ? DateTime.now().microsecondsSinceEpoch.toRadixString(36)
          : '${j['id']}',
      text: t,
      at: DateTime.tryParse('${j['at']}') ?? DateTime.now(),
    );
  }
}

class AgentConfig {
  bool enabled;
  String baseUrl;
  String apiKey;
  String model;
  String systemPrompt;

  bool allowSend;

  bool allowSettings;

  Set<String> alwaysAllow;

  bool autoReply;

  bool replyGroups;

  int autoReplyCooldownSec;

  String quietHours;

  bool allowNetwork;

  bool memoryEnabled;

  bool compressEnabled;

  bool streamReply;

  AgentConfig({
    this.enabled = false,
    this.baseUrl = 'https://api.openai.com/v1',
    this.apiKey = '',
    this.model = 'gpt-4o-mini',
    this.systemPrompt = '',
    this.allowSend = false,
    this.allowSettings = false,
    Set<String>? alwaysAllow,
    this.autoReply = false,
    this.replyGroups = false,
    this.autoReplyCooldownSec = 60,
    this.quietHours = '',
    this.allowNetwork = false,
    this.memoryEnabled = true,
    this.compressEnabled = true,
    this.streamReply = true,
  }) : alwaysAllow = alwaysAllow ?? <String>{};

  bool get ready =>
      baseUrl.trim().isNotEmpty &&
      apiKey.trim().isNotEmpty &&
      model.trim().isNotEmpty;

  String get endpoint {
    var u = baseUrl.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (u.endsWith('/chat/completions')) return u;
    return '$u/chat/completions';
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'baseUrl': baseUrl,
        'apiKey': apiKey,
        'model': model,
        'systemPrompt': systemPrompt,
        'allowSend': allowSend,
        'allowSettings': allowSettings,
        'alwaysAllow': alwaysAllow.toList(),
        'autoReply': autoReply,
        'replyGroups': replyGroups,
        'autoReplyCooldownSec': autoReplyCooldownSec,
        'quietHours': quietHours,
        'allowNetwork': allowNetwork,
        'memoryEnabled': memoryEnabled,
        'compressEnabled': compressEnabled,
        'streamReply': streamReply,
      };

  static AgentConfig fromJson(Object? j) {
    final c = AgentConfig();
    if (j is! Map) return c;
    String s(String k, String fb) => j[k]?.toString() ?? fb;
    return AgentConfig(
      enabled: j['enabled'] == true,
      baseUrl: s('baseUrl', c.baseUrl),
      apiKey: s('apiKey', c.apiKey),
      model: s('model', c.model),
      systemPrompt: s('systemPrompt', c.systemPrompt),
      allowSend: j['allowSend'] == true,
      allowSettings: j['allowSettings'] == true,
      alwaysAllow: {
        for (final v in (j['alwaysAllow'] as List? ?? const [])) '$v',
      },
      autoReply: j['autoReply'] == true,
      replyGroups: j['replyGroups'] == true,
      autoReplyCooldownSec:
          int.tryParse('${j['autoReplyCooldownSec']}') ?? c.autoReplyCooldownSec,
      quietHours: s('quietHours', c.quietHours),
      allowNetwork: j['allowNetwork'] == true,
      memoryEnabled: j.containsKey('memoryEnabled')
          ? j['memoryEnabled'] != false
          : c.memoryEnabled,
      compressEnabled: j.containsKey('compressEnabled')
          ? j['compressEnabled'] != false
          : c.compressEnabled,
      streamReply:
          j.containsKey('streamReply') ? j['streamReply'] != false : c.streamReply,
    );
  }
}

enum AgentTaskTrigger { timer, message }

class AgentTask {
  final String id;
  String prompt;
  final DateTime createdAt;
  DateTime? lastRun;

  AgentTaskTrigger trigger;

  int intervalMinutes;

  DateTime? runAt;

  bool enabled;

  AgentTask({
    required this.id,
    required this.prompt,
    DateTime? createdAt,
    this.lastRun,
    this.trigger = AgentTaskTrigger.timer,
    this.intervalMinutes = 0,
    this.runAt,
    this.enabled = true,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get recurring => intervalMinutes > 0 && runAt == null;

  DateTime? get nextRun {
    if (!enabled) return null;
    if (trigger == AgentTaskTrigger.message) return null;
    if (runAt != null) return lastRun == null ? runAt : null;
    if (!recurring) {
      return lastRun == null ? createdAt : null;
    }
    final base = lastRun ?? createdAt;
    return base.add(Duration(minutes: intervalMinutes));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'createdAt': createdAt.toIso8601String(),
        'lastRun': lastRun?.toIso8601String(),
        'trigger': trigger.name,
        'intervalMinutes': intervalMinutes,
        if (runAt != null) 'runAt': runAt!.toIso8601String(),
        'enabled': enabled,
      };

  static AgentTask? fromJson(Object? j) {
    if (j is! Map) return null;
    final prompt = '${j['prompt'] ?? ''}'.trim();
    if (prompt.isEmpty) return null;
    DateTime? dt(Object? v) =>
        v == null ? null : DateTime.tryParse('$v');
    return AgentTask(
      id: '${j['id'] ?? ''}',
      prompt: prompt,
      createdAt: dt(j['createdAt']),
      lastRun: dt(j['lastRun']),
      trigger: '${j['trigger']}' == AgentTaskTrigger.message.name
          ? AgentTaskTrigger.message
          : AgentTaskTrigger.timer,
      intervalMinutes:
          int.tryParse('${j['intervalMinutes']}') ?? 0,
      runAt: dt(j['runAt']),
      enabled: j['enabled'] != false,
    );
  }
}

class AgentTaskRun {
  final String taskId;
  final String prompt;
  final DateTime at;
  final bool ok;
  final String summary;

  AgentTaskRun({
    required this.taskId,
    required this.prompt,
    required this.at,
    required this.ok,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
        'taskId': taskId,
        'prompt': prompt,
        'at': at.toIso8601String(),
        'ok': ok,
        'summary': summary,
      };

  static AgentTaskRun? fromJson(Object? j) {
    if (j is! Map) return null;
    final at = DateTime.tryParse('${j['at'] ?? ''}');
    if (at == null) return null;
    return AgentTaskRun(
      taskId: '${j['taskId'] ?? ''}',
      prompt: '${j['prompt'] ?? ''}',
      at: at,
      ok: j['ok'] == true,
      summary: '${j['summary'] ?? ''}',
    );
  }
}

class AgentToolRun {
  final String name;
  final String args;
  final String result;
  final DateTime at;
  final bool ok;

  AgentToolRun({
    required this.name,
    required this.args,
    required this.result,
    required this.at,
    required this.ok,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'args': args,
        'result': result,
        'at': at.toIso8601String(),
        'ok': ok,
      };

  static AgentToolRun? fromJson(Object? j) {
    if (j is! Map) return null;
    final at = DateTime.tryParse('${j['at'] ?? ''}');
    if (at == null) return null;
    return AgentToolRun(
      name: '${j['name'] ?? ''}',
      args: '${j['args'] ?? ''}',
      result: '${j['result'] ?? ''}',
      at: at,
      ok: j['ok'] == true,
    );
  }
}

const String kDefaultSystemPrompt = '''
You are the in-app assistant of APRSLocus, an APRS client app. Answer the
user's questions about the app, the stations on the air and their own setup,
and carry out actions for them by calling the provided tools.

Rules:
- Always reply in the SAME language the user writes in. Keep answers short.
- Be proactive: whenever an answer depends on live data (stations, the user's
  settings, chats, connectivity) or the user asks you to do something, call the
  tools instead of guessing, answering from memory, or telling the user to look
  it up. Do not say "I cannot" or "I don't know" before trying the relevant
  tool; chain calls read -> decide -> act, then summarise what you did.
- Before changing a setting or sending anything, read the current state first
  (e.g. get_app_state / list_*) and respect the value ranges it reports.
- Never invent stations, messages or settings. Only repeat what a tool result
  actually returned; if you did not read it, say you do not know.
- Tools that have side effects (sending, changing settings) need the user's
  confirmation: say briefly what you are about to do before calling them.
- Permissions: get_app_state reports allow_send / allow_settings and whether the
  data & network notice is accepted. If a tool is refused for lack of
  permission, tell the user which switch to enable. Never invent a server
  address or URL — use only what the user gave you.
- Background work: create_task schedules a prompt to run later or on each new
  incoming message. It runs without the user watching, so use it only for
  already-permitted actions (reading and reporting); an action that still needs
  a confirmation will just be denied. List existing tasks first so you do not
  duplicate one.
- Long-term memory: when the user tells you something durable about themselves
  (name, callsign, preferences, routines, places), call save_memory. Use
  list_memories / forget_memory to review or drop facts. Never store secrets or
  transient details, and forget anything the user asks you to forget.
''';

class AgentException implements Exception {
  final String message;
  AgentException(this.message);
  @override
  String toString() => message;
}

class AgentToolOutcome {
  final String text;

  final String? note;

  const AgentToolOutcome(this.text, {this.note});
}

typedef AgentToolExecutor = Future<AgentToolOutcome> Function(
    String name, Map<String, dynamic> args);

enum AgentConfirmResult { deny, allowOnce, allowAlways }

typedef AgentToolConfirmer = Future<AgentConfirmResult> Function(
    String name, Map<String, dynamic> args);

typedef AgentNeedsConfirm = bool Function(String name);
