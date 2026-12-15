library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'net/http_send.dart';
import 'agent_stream.dart' show AgentStreamAssembler;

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

class AgentService extends ChangeNotifier {
  AgentService._();
  static final AgentService instance = AgentService._();

  static const _kConfig = 'agentConfigJson';
  static const _kHistory = 'agentChatHistoryJson';
  static const _kTasks = 'agentTasksJson';
  static const _kTaskRuns = 'agentTaskRunsJson';
  static const _kToolRuns = 'agentToolRunsJson';
  static const _kMemory = 'agentMemoryJson';
  static const _kSummary = 'agentHistorySummary';

  static const int maxToolRounds = 6;

  static const int _kMaxMemories = 50;
  static const int _kMaxMemoryLen = 500;

  static const int _kKeepMessages = 80;

  static const int _kCompressThreshold = 40;

  static const int _kCompressKeepRecent = 16;

  final AgentConfig config = AgentConfig();
  final List<AgentMessage> messages = [];

  final List<AgentMemory> memories = [];

  String historySummary = '';

  final List<AgentTask> tasks = [];

  final List<AgentTaskRun> taskRuns = [];
  static const int _kMaxTaskRuns = 100;

  final List<AgentToolRun> toolRuns = [];
  static const int _kMaxToolRuns = 120;

  String? currentTool;

  bool loaded = false;
  bool busy = false;

  String streamText = '';

  final Map<String, DateTime> _autoReplyAt = {};

  int _epoch = 0;

  Future<void>? _loadFuture;

  Future<void> load() => _loadFuture ??= _loadFromDisk();

  Future<void> _loadFromDisk() async {
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        _copy(AgentConfig.fromJson(jsonDecode(c)), config);
      }
      final h = p.getString(_kHistory);
      if (h != null && h.isNotEmpty) {
        final list = jsonDecode(h);
        if (list is List) {
          for (final m in list) {
            if (m is Map) messages.add(AgentMessage.fromJson(m));
          }
        }
      }
      final tk = p.getString(_kTasks);
      if (tk != null && tk.isNotEmpty) {
        final list = jsonDecode(tk);
        if (list is List) {
          for (final t in list) {
            final task = AgentTask.fromJson(t);
            if (task != null) tasks.add(task);
          }
        }
      }
      final tr = p.getString(_kTaskRuns);
      if (tr != null && tr.isNotEmpty) {
        final list = jsonDecode(tr);
        if (list is List) {
          for (final r in list) {
            final run = AgentTaskRun.fromJson(r);
            if (run != null) taskRuns.add(run);
          }
        }
      }
      final urn = p.getString(_kToolRuns);
      if (urn != null && urn.isNotEmpty) {
        final list = jsonDecode(urn);
        if (list is List) {
          for (final r in list) {
            final run = AgentToolRun.fromJson(r);
            if (run != null) toolRuns.add(run);
          }
        }
      }
      final mem = p.getString(_kMemory);
      if (mem != null && mem.isNotEmpty) {
        final list = jsonDecode(mem);
        if (list is List) {
          for (final m in list) {
            final e = AgentMemory.fromJson(m);
            if (e != null) memories.add(e);
          }
        }
      }
      historySummary = p.getString(_kSummary) ?? '';
    } catch (_) {}
    loaded = true;
    notifyListeners();
  }

  Future<void> _saveMemories() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _kMemory, jsonEncode(memories.map((m) => m.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> _saveSummary() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kSummary, historySummary);
    } catch (_) {}
  }

  Future<bool> addMemory(String text) async {
    final t = text.trim();
    if (t.isEmpty) return false;
    final capped = t.length > _kMaxMemoryLen ? t.substring(0, _kMaxMemoryLen) : t;
    final dup = memories.where((m) => m.text == capped).firstOrNull;
    if (dup != null) {
      memories.remove(dup);
      memories.add(dup);
      await _saveMemories();
      notifyListeners();
      return false;
    }
    memories.add(AgentMemory(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      text: capped,
      at: DateTime.now(),
    ));
    while (memories.length > _kMaxMemories) {
      memories.removeAt(0);
    }
    await _saveMemories();
    notifyListeners();
    return true;
  }

  Future<int> forgetMemory(String key) async {
    final k = key.trim().toLowerCase();
    if (k.isEmpty) return 0;
    final before = memories.length;
    memories.removeWhere((m) =>
        m.id == key.trim() || m.text.toLowerCase().contains(k));
    final removed = before - memories.length;
    if (removed > 0) {
      await _saveMemories();
      notifyListeners();
    }
    return removed;
  }

  Future<void> clearMemories() async {
    memories.clear();
    await _saveMemories();
    notifyListeners();
  }

  Future<void> _saveToolRuns() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _kToolRuns, jsonEncode(toolRuns.map((r) => r.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> recordToolRun(String name, String args, String result,
      {required bool ok}) async {
    toolRuns.insert(
      0,
      AgentToolRun(
        name: name,
        args: _brief(args),
        result: _brief(result),
        at: DateTime.now(),
        ok: ok,
      ),
    );
    while (toolRuns.length > _kMaxToolRuns) {
      toolRuns.removeLast();
    }
    await _saveToolRuns();
    notifyListeners();
  }

  Future<void> clearToolRuns() async {
    toolRuns.clear();
    await _saveToolRuns();
    notifyListeners();
  }

  static void _copy(AgentConfig from, AgentConfig to) {
    to
      ..enabled = from.enabled
      ..baseUrl = from.baseUrl
      ..apiKey = from.apiKey
      ..model = from.model
      ..systemPrompt = from.systemPrompt
      ..allowSend = from.allowSend
      ..allowSettings = from.allowSettings
      ..alwaysAllow = {...from.alwaysAllow}
      ..autoReply = from.autoReply
      ..replyGroups = from.replyGroups
      ..autoReplyCooldownSec = from.autoReplyCooldownSec
      ..quietHours = from.quietHours
      ..allowNetwork = from.allowNetwork
      ..memoryEnabled = from.memoryEnabled
      ..compressEnabled = from.compressEnabled;
  }

  Future<void> saveConfig() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kConfig, jsonEncode(config.toJson()));
    } catch (_) {}
    notifyListeners();
  }

  Future<void> saveTasks() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _kTasks, jsonEncode(tasks.map((t) => t.toJson()).toList()));
    } catch (_) {}
    notifyListeners();
  }

  Future<AgentTask> addTask(
    String prompt, {
    AgentTaskTrigger trigger = AgentTaskTrigger.timer,
    int intervalMinutes = 0,
  }) async {
    final t = AgentTask(
      id: 't${DateTime.now().microsecondsSinceEpoch}',
      prompt: prompt.trim(),
      trigger: trigger,
      intervalMinutes: intervalMinutes < 0 ? 0 : intervalMinutes,
    );
    tasks.add(t);
    await saveTasks();
    return t;
  }

  Future<void> removeTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    await saveTasks();
  }

  Future<bool> updateTask(
    String id, {
    String? prompt,
    AgentTaskTrigger? trigger,
    int? intervalMinutes,
    DateTime? runAt,
    bool clearRunAt = false,
  }) async {
    final t = tasks.where((t) => t.id == id).firstOrNull;
    if (t == null) return false;
    if (prompt != null && prompt.trim().isNotEmpty) t.prompt = prompt.trim();
    if (trigger != null) t.trigger = trigger;
    if (runAt != null) {
      t.runAt = runAt;
      t.intervalMinutes = 0;
    } else if (clearRunAt) {
      t.runAt = null;
    }
    if (intervalMinutes != null) {
      t.intervalMinutes = intervalMinutes < 0 ? 0 : intervalMinutes;
      t.runAt = null;
    }
    t.lastRun = null;
    t.enabled = true;
    await saveTasks();
    return true;
  }

  Future<void> recordTaskRun(
      String taskId, String prompt, bool ok, String summary) async {
    taskRuns.insert(
      0,
      AgentTaskRun(
        taskId: taskId,
        prompt: prompt,
        at: DateTime.now(),
        ok: ok,
        summary: summary,
      ),
    );
    if (taskRuns.length > _kMaxTaskRuns) {
      taskRuns.removeRange(_kMaxTaskRuns, taskRuns.length);
    }
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _kTaskRuns, jsonEncode(taskRuns.map((r) => r.toJson()).toList()));
    } catch (_) {}
    notifyListeners();
  }

  List<AgentTaskRun> taskRunsFor(String taskId) => taskId.isEmpty
      ? List.unmodifiable(taskRuns)
      : [for (final r in taskRuns) if (r.taskId == taskId) r];

  Future<void> clearTaskRuns(String taskId) async {
    if (taskId.isEmpty) {
      taskRuns.clear();
    } else {
      taskRuns.removeWhere((r) => r.taskId == taskId);
    }
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _kTaskRuns, jsonEncode(taskRuns.map((r) => r.toJson()).toList()));
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setTaskEnabled(String id, bool on) async {
    final t = tasks.where((t) => t.id == id).firstOrNull;
    if (t == null) return;
    t.enabled = on;
    await saveTasks();
  }

  Future<void> markTaskRun(String id) async {
    final t = tasks.where((t) => t.id == id).firstOrNull;
    if (t == null) return;
    t.lastRun = DateTime.now();
    if (!t.recurring) t.enabled = false;
    await saveTasks();
  }

  Future<void> touchTaskRun(String id) async {
    final t = tasks.where((t) => t.id == id).firstOrNull;
    if (t == null) return;
    t.lastRun = DateTime.now();
    await saveTasks();
    notifyListeners();
  }

  List<AgentTask> dueTasks(DateTime now) =>
      [for (final t in tasks) if (t.nextRun != null && !t.nextRun!.isAfter(now)) t];

  List<AgentTask> messageTasks() => [
        for (final t in tasks)
          if (t.enabled && t.trigger == AgentTaskTrigger.message) t
      ];

  Future<void> saveHistory() async {
    try {
      final p = await SharedPreferences.getInstance();
      var start = messages.length > _kKeepMessages
          ? messages.length - _kKeepMessages
          : 0;
      while (start < messages.length && messages[start].role != 'user') {
        start++;
      }
      final recent = messages.sublist(start);
      await p.setString(
          _kHistory, jsonEncode(recent.map((m) => m.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    messages.clear();
    historySummary = '';
    await saveHistory();
    await _saveSummary();
    notifyListeners();
  }

  Future<bool> compressNow({String instructions = ''}) async {
    if (messages.length <= _kCompressKeepRecent) return false;
    String keep;
    try {
      keep = await _summarize(instructions: instructions);
    } on AgentException {
      rethrow;
    } catch (e) {
      throw AgentException('$e');
    }
    if (keep.trim().isEmpty) return false;
    historySummary = keep.trim();
    final drop = messages.length - _kCompressKeepRecent;
    _compressOldMessages(drop);
    await _saveSummary();
    await saveHistory();
    notifyListeners();
    return true;
  }

  void _compressOldMessages(int count) {
    if (count <= 0 || count >= messages.length) return;
    messages.removeRange(0, count);
  }

  Future<void> _maybeAutoCompress() async {
    if (!config.compressEnabled) return;
    if (messages.length <= _kCompressThreshold) return;
    try {
      final keep = await _summarize();
      if (keep.trim().isEmpty) return;
      historySummary = keep.trim();
      _compressOldMessages(messages.length - _kCompressKeepRecent);
      await _saveSummary();
      await saveHistory();
      notifyListeners();
    } catch (_) {
    }
  }

  Future<String> _summarize({String instructions = ''}) async {
    final sb = StringBuffer();
    if (historySummary.trim().isNotEmpty) {
      sb.writeln('Existing summary:\n${historySummary.trim()}\n');
    }
    sb.writeln('Conversation to fold in:');
    for (final m in messages) {
      final role = switch (m.role) {
        'user' => 'User',
        'assistant' => 'Assistant',
        _ => 'Tool(${m.name ?? ''})',
      };
      final c = m.content.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (c.isEmpty && m.toolCalls.isEmpty) continue;
      final tc = m.toolCalls.isEmpty
          ? ''
          : ' [tools: ${m.toolCalls.map((t) => t.name).join(', ')}]';
      final line = c.length > 300 ? '${c.substring(0, 300)}…' : c;
      sb.writeln('$role: $line$tc');
    }
    if (instructions.trim().isNotEmpty) {
      sb.writeln('\nExtra focus: ${instructions.trim()}');
    }
    final body = <String, dynamic>{
      'model': config.model.trim(),
      'messages': [
        {
          'role': 'system',
          'content': 'You compress chat history for a personal APRS assistant. '
              'Produce a concise summary (<=200 words) capturing the user\'s '
              'goals, preferences, decisions, important facts (callsigns, '
              'places, settings) and any pending items. Plain text, keep names '
              'and numbers exact, no preamble.',
        },
        {'role': 'user', 'content': sb.toString()},
      ],
      'temperature': 0.2,
      'max_tokens': 500,
    };
    final resp = await httpSend(
      'POST',
      Uri.parse(config.endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${config.apiKey.trim()}',
      },
      body: jsonEncode(body),
      timeout: const Duration(seconds: 60),
    );
    final data = jsonDecode(resp);
    if (data is! Map) throw AgentException('Unexpected response');
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) return '';
    final msg = (choices.first as Map)['message'];
    if (msg is! Map) return '';
    return '${msg['content'] ?? ''}'.trim();
  }

  void resetToDefaults() {
    _epoch++;
    _copy(AgentConfig(), config);
    messages.clear();
    memories.clear();
    historySummary = '';
    tasks.clear();
    taskRuns.clear();
    toolRuns.clear();
    currentTool = null;
    streamText = '';
    _autoReplyAt.clear();
    busy = false;
    notifyListeners();
  }

  bool canAutoReply(DateTime now) =>
      config.enabled && config.autoReply && !inQuietHours(now);

  bool inQuietHours(DateTime now) {
    final r = _parseQuiet(config.quietHours);
    if (r == null) return false;
    final m = now.hour * 60 + now.minute;
    final (a, b) = r;
    return a <= b ? (m >= a && m < b) : (m >= a || m < b);
  }

  static (int, int)? _parseQuiet(String s) {
    final m =
        RegExp(r'^\s*(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})\s*$').firstMatch(s);
    if (m == null) return null;
    int h(int i) => int.parse(m.group(i)!);
    int mi(int i) => int.parse(m.group(i + 1)!);
    final a = h(1) * 60 + mi(1);
    final b = h(3) * 60 + mi(3);
    if (a >= 1440 || b > 1440) return null;
    return (a, b);
  }

  bool autoReplyAllowed(String convoKey, DateTime now) {
    final last = _autoReplyAt[convoKey];
    if (last != null &&
        now.difference(last).inSeconds < config.autoReplyCooldownSec) {
      return false;
    }
    _autoReplyAt[convoKey] = now;
    return true;
  }

  void cancel() {
    _epoch++;
    busy = false;
    streamText = '';
    notifyListeners();
  }

  Future<void> send(
    String text, {
    required List<Map<String, dynamic>> tools,
    required AgentToolExecutor execute,
    required AgentToolConfirmer confirm,
    required AgentNeedsConfirm needsConfirm,
    required String needConfigText,
    required String Function(String raw) formatError,
    required String noFinalAnswerText,
  }) async {
    final t = text.trim();
    if (t.isEmpty || busy) return;
    if (!config.ready) {
      throw AgentException(needConfigText);
    }
    final my = ++_epoch;
    busy = true;
    messages.add(AgentMessage(role: 'user', content: t));
    notifyListeners();

    try {
      var nudged = false;
      var answered = false;
      for (var round = 0; round < maxToolRounds; round++) {
        if (_epoch != my) return;
        final force = !nudged && tools.isNotEmpty;
        nudged = true;
        AgentMessage reply;
        try {
          reply = await _chat(tools, requireTool: force);
        } on AgentException {
          if (!force) rethrow;
          reply = await _chat(tools);
        }
        if (_epoch != my) return;
        final calls = reply.toolCalls;

        if (calls.isEmpty && force) {
          answered = reply.content.trim().isNotEmpty;
          if (answered) {
            messages.add(reply);
            notifyListeners();
          }
          break;
        }

        if (reply.content.trim().isNotEmpty || calls.isNotEmpty) {
          messages.add(reply);
          notifyListeners();
        }

        if (calls.isEmpty) {
          answered = reply.content.trim().isNotEmpty;
          break;
        }

        for (final call in calls) {
          if (_epoch != my) {
            messages.add(AgentMessage(
              role: 'tool',
              content: 'Canceled by user.',
              toolCallId: call.id,
              name: call.name,
            ));
            continue;
          }
          var result = '';
          var denied = false;
          final needsAsk =
              needsConfirm(call.name) && !config.alwaysAllow.contains(call.name);
          currentTool = call.name;
          notifyListeners();
          try {
            if (needsAsk) {
              final decision = await confirm(call.name, call.arguments);
              if (decision == AgentConfirmResult.deny) {
                result = 'User denied this action.';
                denied = true;
              } else {
                if (decision == AgentConfirmResult.allowAlways) {
                  config.alwaysAllow.add(call.name);
                  unawaited(saveConfig());
                }
                final outcome = await execute(call.name, call.arguments);
                result = outcome.text;
              }
            } else {
              final outcome = await execute(call.name, call.arguments);
              result = outcome.text;
            }
          } catch (e) {
            result = 'ERROR: $e';
          } finally {
            currentTool = null;
          }
          unawaited(recordToolRun(call.name, jsonEncode(call.arguments), result,
              ok: !denied && !result.startsWith('ERROR:')));
          messages.add(AgentMessage(
            role: 'tool',
            content: result,
            toolCallId: call.id,
            name: call.name,
          ));
          notifyListeners();
        }
        if (_epoch != my) return;
      }

      if (!answered && _epoch == my) {
        var tail = '';
        try {
          final closing = await _chat(const []);
          if (_epoch != my) return;
          tail = closing.content.trim();
        } catch (e) {
          tail = formatError('$e');
        }
        messages.add(AgentMessage(
          role: 'assistant',
          content: tail.isEmpty ? noFinalAnswerText : tail,
        ));
        notifyListeners();
      }
    } catch (e) {
      messages.add(AgentMessage(
        role: 'assistant',
        content: formatError('$e'),
      ));
    } finally {
      if (_epoch == my) busy = false;
      notifyListeners();
      unawaited(saveHistory());
      if (_epoch == my) unawaited(_maybeAutoCompress());
    }
  }

  List<Map<String, dynamic>> _wireMessages() {
    final out = <Map<String, dynamic>>[];
    final sp = config.systemPrompt.trim().isEmpty
        ? kDefaultSystemPrompt
        : config.systemPrompt.trim();
    out.add({'role': 'system', 'content': '$sp${_contextBlock()}'});
    for (final m in messages) {
      out.add(m.toJson());
    }
    return out;
  }

  String _contextBlock() {
    final b = StringBuffer();
    if (config.memoryEnabled && memories.isNotEmpty) {
      b.writeln('\n\n## Long-term memory (facts you chose to remember about '
          'this user; treat as true, keep obeying them)');
      for (final m in memories) {
        b.writeln('- ${m.text}');
      }
    }
    if (historySummary.trim().isNotEmpty) {
      b.writeln('\n\n## Summary of earlier conversation (older turns were '
          'folded to save space; use for context)');
      b.writeln(historySummary.trim());
    }
    return b.toString();
  }

  Future<AgentMessage> _chat(List<Map<String, dynamic>> tools,
      {bool requireTool = false}) async {
    final my = _epoch;
    final body = <String, dynamic>{
      'model': config.model.trim(),
      'messages': _wireMessages(),
      if (tools.isNotEmpty) 'tools': tools,
      if (tools.isNotEmpty)
        'tool_choice': requireTool ? 'required' : 'auto',
      'temperature': 0.3,
    };
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${config.apiKey.trim()}',
    };
    final raw = jsonEncode(body);
    if (config.streamReply) {
      try {
        final streamed = await _chatStreaming(
            headers, jsonEncode({...body, 'stream': true}));
        if (_epoch != my) return AgentMessage(role: 'assistant');
        if (streamed != null) return streamed;
      } on AgentException {
      }
    }
    final reply = await _chatOnce(headers, raw);
    if (config.streamReply) await _typeOut(reply);
    return reply;
  }

  Future<void> _typeOut(AgentMessage reply) async {
    final text = reply.content;
    if (text.trim().isEmpty) return;
    final my = _epoch;
    final total = text.length;
    final steps = (total ~/ 3).clamp(12, 60);
    final per = (total / steps).ceil();
    try {
      for (var end = per; end <= total; end += per) {
        if (_epoch != my) return;
        streamText = text.substring(0, end);
        notifyListeners();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    } finally {
      streamText = '';
      if (_epoch == my) notifyListeners();
    }
  }

  Future<AgentMessage?> _chatStreaming(
      Map<String, String> headers, String body) async {
    final my = _epoch;
    final asm = AgentStreamAssembler();
    streamText = '';
    var lastNotify = 0;
    try {
      await for (final line in httpSendLines(
        'POST',
        Uri.parse(config.endpoint),
        headers: headers,
        body: body,
        timeout: const Duration(seconds: 60),
      )) {
        if (_epoch != my) return null;
        if (!asm.feed(line)) continue;
        streamText = asm.text;
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - lastNotify >= 60) {
          lastNotify = now;
          notifyListeners();
        }
      }
    } on HttpStatusError catch (e) {
      throw AgentException('HTTP ${e.status}: ${_brief(e.body)}');
    } on UnsupportedError {
      throw AgentException(
          'Network requests are not supported on this platform.');
    } on TimeoutException {
      throw AgentException('Stream timed out');
    } catch (e) {
      throw AgentException('$e');
    } finally {
      streamText = '';
      if (_epoch == my) notifyListeners();
    }
    if (asm.error != null) throw AgentException(asm.error!);
    if (asm.isEmpty) return null;
    return asm.build();
  }

  Future<AgentMessage> _chatOnce(
      Map<String, String> headers, String body) async {
    String resp;
    try {
      resp = await httpSend(
        'POST',
        Uri.parse(config.endpoint),
        headers: headers,
        body: body,
        timeout: const Duration(seconds: 60),
      );
    } on HttpStatusError catch (e) {
      throw AgentException('HTTP ${e.status}: ${_brief(e.body)}');
    } on UnsupportedError {
      throw AgentException(
          'Network requests are not supported on this platform.');
    } catch (e) {
      throw AgentException('$e');
    }
    final data = jsonDecode(resp);
    if (data is! Map) throw AgentException('Unexpected response');
    final err = data['error'];
    if (err != null) {
      final msg = err is Map ? (err['message'] ?? err) : err;
      throw AgentException('$msg');
    }
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) {
      throw AgentException('Empty response');
    }
    final msg = (choices.first as Map)['message'];
    if (msg is! Map) throw AgentException('Empty message');
    return AgentMessage(
      role: 'assistant',
      content: '${msg['content'] ?? ''}',
      toolCalls: [
        for (final c in (msg['tool_calls'] as List? ?? const []))
          if (c is Map) AgentToolCall.fromJson(c),
      ],
    );
  }

  Future<String> testConnection() async {
    if (!config.ready) {
      throw AgentException('Incomplete configuration');
    }
    final old = _epoch;
    final body = {
      'model': config.model.trim(),
      'messages': const [
        {'role': 'user', 'content': 'ping'},
      ],
      'max_tokens': 8,
    };
    String resp;
    try {
      resp = await httpSend(
        'POST',
        Uri.parse(config.endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${config.apiKey.trim()}',
        },
        body: jsonEncode(body),
        timeout: const Duration(seconds: 30),
      );
    } on HttpStatusError catch (e) {
      throw AgentException('HTTP ${e.status}: ${_brief(e.body)}');
    } catch (e) {
      throw AgentException('$e');
    }
    if (_epoch != old) return config.model;
    final data = jsonDecode(resp);
    if (data is Map) {
      final choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final msg = (choices.first as Map)['message'];
        if (msg is Map && '${msg['content']}'.trim().isNotEmpty) {
          return '${msg['content']}'.trim();
        }
      }
    }
    return config.model;
  }

  static String _brief(String s) {
    final t = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.length > 160 ? '${t.substring(0, 160)}…' : t;
  }
}
