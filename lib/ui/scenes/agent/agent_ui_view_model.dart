import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/agent/agent_tools.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/services/agent_host.dart';
import '../../../model/agent.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

abstract class AgentServicePort {
  Listenable get listenable;
  AgentConfig get config;
  bool get loaded;
  bool get busy;
  String get streamText;
  String? get currentTool;
  List<AgentMessage> get messages;
  List<AgentMemory> get memories;
  List<AgentTask> get tasks;
  List<AgentToolRun> get toolRuns;

  Future<void> load();
  Future<void> saveConfig();
  Future<String> testConnection();
  Future<void> setTaskEnabled(String id, bool enabled);
  Future<void> removeTask(String id);
  Future<void> addTask(
    String prompt, {
    required AgentTaskTrigger trigger,
    int intervalMinutes = 0,
  });
  Future<void> clearMemories();
  Future<bool> compressNow();
  void clearHistory();
  void clearToolRuns();
  void cancel();
  List<AgentTask> dueTasks(DateTime now);
  List<AgentTask> messageTasks();
  Future<void> markTaskRun(String id);
  Future<void> touchTaskRun(String id);
  Future<void> recordTaskRun(
    String id,
    String prompt,
    bool ok,
    String summary,
  );
  bool canAutoReply(DateTime now);
  bool autoReplyAllowed(String key, DateTime now);
  Future<void> send(
    String text, {
    required List<Map<String, dynamic>> tools,
    required AgentToolExecutor execute,
    required AgentToolConfirmer confirm,
    required AgentNeedsConfirm needsConfirm,
    required String needConfigText,
    required String Function(String raw) formatError,
    required String noFinalAnswerText,
  });
}

class AgentSettingsState {
  final bool enabled;
  final bool agentAllowed;
  final bool ready;
  final bool streamReply;
  final bool allowSend;
  final bool allowSettings;
  final bool allowNetwork;
  final bool autoReply;
  final bool replyGroups;
  final bool memoryEnabled;
  final bool compressEnabled;
  final List<String> alwaysAllow;
  final List<AgentTask> timerTasks;
  final List<AgentTask> messageTasks;
  final List<AgentMemory> memories;
  final int tabIndex;
  final bool testing;
  final bool compressing;
  final String testResult;
  final bool testOk;

  const AgentSettingsState({
    this.enabled = false,
    this.agentAllowed = false,
    this.ready = false,
    this.streamReply = true,
    this.allowSend = false,
    this.allowSettings = false,
    this.allowNetwork = false,
    this.autoReply = false,
    this.replyGroups = false,
    this.memoryEnabled = true,
    this.compressEnabled = true,
    this.alwaysAllow = const <String>[],
    this.timerTasks = const <AgentTask>[],
    this.messageTasks = const <AgentTask>[],
    this.memories = const <AgentMemory>[],
    this.tabIndex = 0,
    this.testing = false,
    this.compressing = false,
    this.testResult = '',
    this.testOk = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentSettingsState &&
          other.enabled == enabled &&
          other.agentAllowed == agentAllowed &&
          other.ready == ready &&
          other.streamReply == streamReply &&
          other.allowSend == allowSend &&
          other.allowSettings == allowSettings &&
          other.allowNetwork == allowNetwork &&
          other.autoReply == autoReply &&
          other.replyGroups == replyGroups &&
          other.memoryEnabled == memoryEnabled &&
          other.compressEnabled == compressEnabled &&
          listEquals(other.alwaysAllow, alwaysAllow) &&
          listEquals(other.timerTasks, timerTasks) &&
          listEquals(other.messageTasks, messageTasks) &&
          listEquals(other.memories, memories) &&
          other.tabIndex == tabIndex &&
          other.testing == testing &&
          other.compressing == compressing &&
          other.testResult == testResult &&
          other.testOk == testOk;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        enabled,
        agentAllowed,
        ready,
        streamReply,
        allowSend,
        allowSettings,
        allowNetwork,
        autoReply,
        replyGroups,
        memoryEnabled,
        compressEnabled,
        Object.hashAll(alwaysAllow),
        Object.hashAll(timerTasks),
        Object.hashAll(messageTasks),
        Object.hashAll(memories),
        tabIndex,
        testing,
        compressing,
        testResult,
        testOk,
      ]);
}

class AgentSettingsViewModel extends ViewModel<AgentSettingsState> {
  AgentSettingsViewModel({
    required GateRepository gate,
    required AgentServicePort service,
  }) : this._(gate, service);

  AgentSettingsViewModel._(this._gate, this._service)
      : super(const AgentSettingsState()) {
    testConnectionCommand = Command0<String>(_testConnection);
    compressNowCommand = Command0<bool>(_compressNow);
    _gate.addListener(_sync);
    _service.listenable.addListener(_sync);
    testConnectionCommand.addListener(_sync);
    compressNowCommand.addListener(_sync);
    _sync();
  }

  final GateRepository _gate;
  final AgentServicePort _service;
  late final Command0<String> testConnectionCommand;
  late final Command0<bool> compressNowCommand;

  int _tabIndex = 0;
  String _testResult = '';
  bool _testOk = false;
  bool _disposed = false;

  AgentConfig get config => _service.config;

  void _sync() {
    if (_disposed) return;
    final cfg = _service.config;
    final always = cfg.alwaysAllow.toList()..sort();
    final next = AgentSettingsState(
      enabled: cfg.enabled,
      agentAllowed: _gate.agentAllowed,
      ready: cfg.ready,
      streamReply: cfg.streamReply,
      allowSend: cfg.allowSend,
      allowSettings: cfg.allowSettings,
      allowNetwork: cfg.allowNetwork,
      autoReply: cfg.autoReply,
      replyGroups: cfg.replyGroups,
      memoryEnabled: cfg.memoryEnabled,
      compressEnabled: cfg.compressEnabled,
      alwaysAllow: List<String>.unmodifiable(always),
      timerTasks: List<AgentTask>.unmodifiable(
        _service.tasks.where((t) => t.trigger == AgentTaskTrigger.timer),
      ),
      messageTasks: List<AgentTask>.unmodifiable(
        _service.tasks.where((t) => t.trigger == AgentTaskTrigger.message),
      ),
      memories: List<AgentMemory>.unmodifiable(_service.memories),
      tabIndex: _tabIndex,
      testing: testConnectionCommand.running,
      compressing: compressNowCommand.running,
      testResult: _testResult,
      testOk: _testOk,
    );
    if (next == state) return;
    state = next;
  }

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    _sync();
  }

  void setAgentEnabled(bool v) {
    _gate.setAgentEnabled(v);
    _sync();
  }

  Future<void> updateConnectionFields({
    required String baseUrl,
    required String apiKey,
    required String model,
    required String systemPrompt,
    required String quietHours,
  }) async {
    _service.config
      ..baseUrl = baseUrl.trim()
      ..apiKey = apiKey.trim()
      ..model = model.trim()
      ..systemPrompt = systemPrompt.trim()
      ..quietHours = quietHours.trim();
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setStreamReply(bool v) async {
    _service.config.streamReply = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAllowSend(bool v) async {
    _service.config.allowSend = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAllowSettings(bool v) async {
    _service.config.allowSettings = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAllowNetwork(bool v) async {
    _service.config.allowNetwork = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> clearAlwaysAllow() async {
    _service.config.alwaysAllow.clear();
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setAutoReply(bool v) async {
    _service.config.autoReply = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setReplyGroups(bool v) async {
    _service.config.replyGroups = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setMemoryEnabled(bool v) async {
    _service.config.memoryEnabled = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setCompressEnabled(bool v) async {
    _service.config.compressEnabled = v;
    await _service.saveConfig();
    if (_disposed) return;
    _sync();
  }

  Future<void> setTaskEnabled(String id, bool v) async {
    await _service.setTaskEnabled(id, v);
    if (_disposed) return;
    _sync();
  }

  Future<void> removeTask(String id) async {
    await _service.removeTask(id);
    if (_disposed) return;
    _sync();
  }

  Future<void> addTask(
    String prompt, {
    required AgentTaskTrigger trigger,
    int intervalMinutes = 0,
  }) async {
    await _service.addTask(
      prompt,
      trigger: trigger,
      intervalMinutes: trigger == AgentTaskTrigger.message || intervalMinutes < 0
          ? 0
          : intervalMinutes,
    );
    if (_disposed) return;
    _sync();
  }

  Future<void> clearMemories() async {
    await _service.clearMemories();
    if (_disposed) return;
    _sync();
  }

  void setTestOutcome({required bool ok, required String message}) {
    _testOk = ok;
    _testResult = message;
    _sync();
  }

  Future<Result<String>> _testConnection() async {
    _testResult = '';
    _sync();
    final reply = await _service.testConnection();
    return Ok<String>(reply);
  }

  Future<Result<bool>> _compressNow() async {
    final did = await _service.compressNow();
    return Ok<bool>(did);
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    _service.listenable.removeListener(_sync);
    testConnectionCommand.removeListener(_sync);
    compressNowCommand.removeListener(_sync);
    testConnectionCommand.dispose();
    compressNowCommand.dispose();
    super.dispose();
  }
}

class AgentOverlayState {
  final bool enabled;
  final bool ready;
  final bool busy;
  final String streamText;
  final String? currentTool;
  final List<AgentMessage> messages;
  final List<AgentToolRun> toolRuns;
  final bool allowSend;
  final bool allowSettings;
  final bool allowNetwork;

  const AgentOverlayState({
    this.enabled = false,
    this.ready = false,
    this.busy = false,
    this.streamText = '',
    this.currentTool,
    this.messages = const <AgentMessage>[],
    this.toolRuns = const <AgentToolRun>[],
    this.allowSend = false,
    this.allowSettings = false,
    this.allowNetwork = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgentOverlayState &&
          other.enabled == enabled &&
          other.ready == ready &&
          other.busy == busy &&
          other.streamText == streamText &&
          other.currentTool == currentTool &&
          listEquals(other.messages, messages) &&
          listEquals(other.toolRuns, toolRuns) &&
          other.allowSend == allowSend &&
          other.allowSettings == allowSettings &&
          other.allowNetwork == allowNetwork;

  @override
  int get hashCode => Object.hash(
        enabled,
        ready,
        busy,
        streamText,
        currentTool,
        Object.hashAll(messages),
        Object.hashAll(toolRuns),
        allowSend,
        allowSettings,
        allowNetwork,
      );
}

class AgentPromptStrings {
  final String needConfigText;
  final String Function(String raw) formatError;
  final String noFinalAnswerText;

  const AgentPromptStrings({
    required this.needConfigText,
    required this.formatError,
    required this.noFinalAnswerText,
  });
}

class AgentOverlayViewModel extends ViewModel<AgentOverlayState> {
  AgentOverlayViewModel({
    required AgentHost host,
    required AgentServicePort service,
    AgentPromptStrings? Function()? readPrompts,
    String Function(int index, String prompt, String src, String text)?
        formatMessageTaskPrompt,
    String Function(String src, String text)? formatAutoReplyPrompt,
    AgentToolConfirmer? confirmTool,
    void Function(String message)? onAgentError,
  }) : this._(
          host,
          service,
          readPrompts,
          formatMessageTaskPrompt,
          formatAutoReplyPrompt,
          confirmTool,
          onAgentError,
        );

  AgentOverlayViewModel._(
    this._host,
    this._service,
    this.readPrompts,
    this.formatMessageTaskPrompt,
    this.formatAutoReplyPrompt,
    this.confirmTool,
    this.onAgentError,
  ) : super(const AgentOverlayState()) {
    if (!_service.loaded) {
      unawaited(_service.load());
    }
    _host.addNewMessageListener(_messageListener);
    _service.listenable.addListener(_sync);
    _taskTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => unawaited(runDueTasks()),
    );
    _sync();
  }

  final AgentHost _host;
  final AgentServicePort _service;
  AgentPromptStrings? Function()? readPrompts;
  String Function(int index, String prompt, String src, String text)?
      formatMessageTaskPrompt;
  String Function(String src, String text)? formatAutoReplyPrompt;
  AgentToolConfirmer? confirmTool;
  void Function(String message)? onAgentError;

  Timer? _taskTimer;
  bool _disposed = false;
  late final void Function(String src, String text, String? groupId)
      _messageListener = _onIncoming;

  void _sync() {
    if (_disposed) return;
    final cfg = _service.config;
    final next = AgentOverlayState(
      enabled: cfg.enabled,
      ready: cfg.ready,
      busy: _service.busy,
      streamText: _service.streamText,
      currentTool: _service.currentTool,
      messages: List<AgentMessage>.unmodifiable(_service.messages),
      toolRuns: List<AgentToolRun>.unmodifiable(_service.toolRuns),
      allowSend: cfg.allowSend,
      allowSettings: cfg.allowSettings,
      allowNetwork: cfg.allowNetwork,
    );
    if (next == state) return;
    state = next;
  }

  void cancel() {
    _service.cancel();
    _sync();
  }

  void clearHistory() {
    _service.clearHistory();
    _sync();
  }

  void clearToolRuns() {
    _service.clearToolRuns();
    _sync();
  }

  Future<AgentConfirmResult> _denyBackground(
    String name,
    Map<String, dynamic> args,
  ) async =>
      AgentConfirmResult.deny;

  Future<String?> runChat(
    String text, {
    required bool background,
    required String needConfigText,
    required String Function(String raw) formatError,
    required String noFinalAnswerText,
  }) async {
    if (_disposed) return null;
    final cfg = _service.config;
    final before = _service.messages.length;
    try {
      await _service.send(
        text,
        tools: agentToolSchemas(
          allowSend: cfg.allowSend,
          allowNetwork: cfg.allowNetwork,
        ),
        execute: (name, args) => _host.executeTool(
          name,
          args,
          allowedSend: cfg.allowSend,
          allowedSettings: cfg.allowSettings,
          allowedNetwork: cfg.allowNetwork,
        ),
        confirm: background
            ? _denyBackground
            : (confirmTool ?? _denyBackground),
        needsConfirm: agentNeedsConfirm,
        needConfigText: needConfigText,
        formatError: formatError,
        noFinalAnswerText: noFinalAnswerText,
      );
    } on AgentException catch (e) {
      if (!background && !_disposed) {
        onAgentError?.call(e.message);
      }
      return null;
    }
    if (_disposed) return null;
    for (var i = _service.messages.length - 1; i >= before; i--) {
      final m = _service.messages[i];
      if (m.role == 'assistant' && m.content.trim().isNotEmpty) {
        return m.content.trim();
      }
    }
    return null;
  }

  Future<void> runDueTasks() async {
    final cfg = _service.config;
    if (_disposed || !cfg.enabled || _service.busy || !_service.loaded) {
      return;
    }
    final due = _service.dueTasks(DateTime.now());
    for (final t in due) {
      if (_disposed) return;
      await _service.markTaskRun(t.id);
      if (_disposed) return;
      if (!cfg.ready) {
        await _service.recordTaskRun(
          t.id,
          t.prompt,
          false,
          'Agent not configured',
        );
        continue;
      }
      final prompts = readPrompts?.call();
      if (prompts == null) return;
      final reply = await runChat(
        t.prompt,
        background: true,
        needConfigText: prompts.needConfigText,
        formatError: prompts.formatError,
        noFinalAnswerText: prompts.noFinalAnswerText,
      );
      if (_disposed) return;
      await _service.recordTaskRun(
        t.id,
        t.prompt,
        reply != null,
        reply ?? 'No reply (see chat)',
      );
    }
  }

  Future<void> _onIncoming(String src, String text, String? groupId) async {
    final now = DateTime.now();
    if (!_service.loaded) await _service.load();
    if (_disposed) return;
    final cfg = _service.config;
    if (!cfg.enabled) return;
    if (text.trim().isEmpty || src == '系统') return;
    if (groupId != null && !cfg.replyGroups) return;

    if (cfg.ready && !_service.busy) {
      final triggers = _service.messageTasks();
      if (triggers.isNotEmpty) {
        final prompts = readPrompts?.call();
        if (prompts != null) {
          for (var i = 0; i < triggers.length; i++) {
            if (_disposed || _service.busy) break;
            final tr = triggers[i];
            await _service.touchTaskRun(tr.id);
            if (_disposed || _service.busy) break;
            String? reply;
            Object? err;
            try {
              final promptText = formatMessageTaskPrompt?.call(
                    i + 1,
                    tr.prompt,
                    src,
                    text,
                  ) ??
                  tr.prompt;
              reply = await runChat(
                promptText,
                background: true,
                needConfigText: prompts.needConfigText,
                formatError: prompts.formatError,
                noFinalAnswerText: prompts.noFinalAnswerText,
              );
            } catch (e) {
              err = e;
            }
            if (_disposed) return;
            await _service.recordTaskRun(
              tr.id,
              tr.prompt,
              err == null && reply != null,
              err != null
                  ? 'Error: $err'
                  : 'Message from $src: ${reply ?? 'no reply'}',
            );
          }
        }
      }
    }
    if (_disposed) return;

    if (!_service.canAutoReply(now)) return;
    if (!cfg.allowSend || !cfg.ready || _service.busy) return;
    final key = (groupId ?? src).toUpperCase();
    if (!_service.autoReplyAllowed(key, now)) return;

    final prompts = readPrompts?.call();
    if (prompts == null) return;
    var target = src;
    if (groupId != null) {
      final g = _host.chatGroups.where((g) => g.id == groupId).firstOrNull;
      if (g == null) return;
      target = g.groupCall;
    }
    final promptText = formatAutoReplyPrompt?.call(src, text) ?? '$src: $text';
    final draft = await runChat(
      promptText,
      background: true,
      needConfigText: prompts.needConfigText,
      formatError: prompts.formatError,
      noFinalAnswerText: prompts.noFinalAnswerText,
    );
    if (draft == null || draft.isEmpty || _disposed) return;
    _host.sendMessage(target, draft);
  }

  @override
  void dispose() {
    _disposed = true;
    _taskTimer?.cancel();
    readPrompts = null;
    formatMessageTaskPrompt = null;
    formatAutoReplyPrompt = null;
    confirmTool = null;
    onAgentError = null;
    _service.listenable.removeListener(_sync);
    _host.removeNewMessageListener(_messageListener);
    super.dispose();
  }
}
