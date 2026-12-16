library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';



import '../../../l10n/app_localizations.dart';
import '../../widgets/markdown_view.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/settings_widgets.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/services/agent_host.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/agent.dart';
import '../../../data/sources/agent_service.dart';
import '../../../domain/agent/agent_tools.dart';


class _Preset {
  final String label;
  final String baseUrl;
  final String model;
  const _Preset(this.label, this.baseUrl, this.model);
}

const List<_Preset> _presets = [
  _Preset('OpenAI', 'https://api.openai.com/v1', 'gpt-4o-mini'),
  _Preset('DeepSeek', 'https://api.deepseek.com/v1', 'deepseek-chat'),
  _Preset('Moonshot', 'https://api.moonshot.cn/v1', 'moonshot-v1-8k'),
  _Preset('智谱 GLM', 'https://open.bigmodel.cn/api/paas/v4', 'glm-4-flash'),
  _Preset('通义千问', 'https://dashscope.aliyuncs.com/compatible-mode/v1',
      'qwen-plus'),
  _Preset('Ollama', 'http://localhost:11434/v1', 'llama3.1'),
  _Preset('LM Studio', 'http://localhost:1234/v1', 'local-model'),
];

class AgentSettingsPage extends StatefulWidget {
  const AgentSettingsPage({super.key});

  @override
  State<AgentSettingsPage> createState() => _AgentSettingsPageState();
}

class _AgentSettingsPageState extends State<AgentSettingsPage> {
  late final TextEditingController _baseUrl;
  late final TextEditingController _apiKey;
  late final TextEditingController _model;
  late final TextEditingController _systemPrompt;

  late final TextEditingController _quiet;

  bool _testing = false;
  bool _compressing = false;
  String _testResult = '';
  bool _testOk = false;

  AgentConfig get cfg => AgentService.instance.config;

  @override
  void initState() {
    super.initState();
    _baseUrl = TextEditingController(text: cfg.baseUrl);
    _apiKey = TextEditingController(text: cfg.apiKey);
    _model = TextEditingController(text: cfg.model);
    _systemPrompt = TextEditingController(text: cfg.systemPrompt);
    _quiet = TextEditingController(text: cfg.quietHours);
  }

  @override
  void dispose() {
    for (final c in [_baseUrl, _apiKey, _model, _systemPrompt, _quiet]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _collect() async {
    cfg
      ..baseUrl = _baseUrl.text.trim()
      ..apiKey = _apiKey.text.trim()
      ..model = _model.text.trim()
      ..systemPrompt = _systemPrompt.text.trim()
      ..quietHours = _quiet.text.trim();
    await AgentService.instance.saveConfig();
  }

  void _toast(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _test() async {
    await _collect();
    if (!mounted) return;
    final s = S.of(context);
    if (!cfg.ready) {
      _toast(s.agentNeedConfig, color: C.orange);
      return;
    }
    setState(() {
      _testing = true;
      _testResult = '';
    });
    try {
      final r = await AgentService.instance.testConnection();
      if (mounted) {
        setState(() {
          _testOk = true;
          _testResult = s.agentTestOk(r);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _testOk = false;
          _testResult = s.agentError('$e');
        });
      }
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final gate = context.watch<GateRepository>();
    return ListenableBuilder(
      listenable: AgentService.instance,
      builder: (context, _) => SettingsPageShell(
        title: s.agentSettings,
        subtitle: s.agentSettingsDesc,
        icon: Icons.smart_toy_rounded,
        color: C.purple,
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _segmented(s),
          const SizedBox(height: 14),
          if (_tab == 0) _connectionTab(s, gate),
          if (_tab == 1) _permissionsTab(s),
          if (_tab == 2) _automationTab(s),
          if (_tab == 3) _memoryTab(s),
        ]),
      ),
    );
  }

  Widget _segmented(S s) {
    final tabs = [
      s.agentTabConnection,
      s.agentTabPermissions,
      s.agentTabAutomation,
      s.agentMemory,
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      child: Row(children: [
        for (var i = 0; i < tabs.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _tab == i ? C.purple : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(tabs[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(12,
                        c: _tab == i ? Colors.white : C.slate,
                        w: FontWeight.w700)),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _connectionTab(S s, GateRepository gate) {
    return Column(children: [
      SettingsFold(
        title: s.agentMode,
        subtitle: s.agentModeDesc,
        icon: Icons.smart_toy_rounded,
        color: C.purple,
        open: true,
        onToggle: () {},
        children: [
          SettingsSwitch(s.agentEnabled,
              value: cfg.enabled, color: C.purple, onChanged: (v) async {
            gate.setAgentEnabled(v);
            if (mounted) setState(() {});
          }),
          if (!gate.agentAllowed) SettingsHint(s.agentAuthHint),
          SettingsHint(s.agentApiKeyTip),
        ],
      ),
      const SizedBox(height: 16),
      SettingsFold(
        title: s.agentInterfaceSection,
        subtitle: s.agentPresetHint,
        icon: Icons.key_rounded,
        color: C.blue,
        open: true,
        onToggle: () {},
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in _presets)
                GestureDetector(
                  onTap: () {
                    _baseUrl.text = p.baseUrl;
                    _model.text = p.model;
                    _collect();
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: C.border),
                    ),
                    child: Text(p.label,
                        style: ts(11, c: C.slate, w: FontWeight.w600)),
                  ),
                ),
            ]),
          ),
          SettingsInput(s.agentBaseUrl, _baseUrl,
              hint: 'https://api.openai.com/v1'),
          SettingsInput(s.agentApiKey, _apiKey,
              hint: 'sk-...', tip: s.agentApiKeyTip),
          SettingsInput(s.agentModel, _model, hint: 'gpt-4o-mini'),
          SettingsInput(s.agentSystemPrompt, _systemPrompt,
              hint: s.agentSystemPromptHint),
          SettingsSwitch(s.agentStreamReply,
              value: cfg.streamReply, color: C.blue, onChanged: (v) async {
            cfg.streamReply = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _testing ? null : _test,
                  icon: const Icon(Icons.wifi_tethering_rounded, size: 16),
                  label: Text(_testing ? s.agentTesting : s.agentTest),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.blue,
                    side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
            ]),
          ),
          if (_testResult.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _testOk ? C.greenBg : C.redBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_testResult,
                    style: ts(11,
                        c: _testOk ? C.green : C.red,
                        w: FontWeight.w600)),
              ),
            ),
        ],
      ),
    ]);
  }

  Widget _permissionsTab(S s) {
    final always = cfg.alwaysAllow.toList()..sort();
    return Column(children: [
      SettingsFold(
        title: s.agentPermissions,
        subtitle: '',
        icon: Icons.published_with_changes_rounded,
        color: C.orange,
        open: true,
        onToggle: () {},
        children: [
          SettingsSwitch(s.agentAllowSend,
              value: cfg.allowSend, color: C.orange, onChanged: (v) async {
            cfg.allowSend = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          SettingsSwitch(s.agentAllowSettings,
              value: cfg.allowSettings, color: C.orange, onChanged: (v) async {
            cfg.allowSettings = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          SettingsSwitch(s.agentAllowNetwork,
              value: cfg.allowNetwork, color: C.orange, onChanged: (v) async {
            cfg.allowNetwork = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          SettingsHint(s.agentAllowNetworkDesc),
        ],
      ),
      const SizedBox(height: 16),
      SettingsFold(
        title: s.agentAlwaysAllow,
        subtitle: s.agentAlwaysAllowDesc,
        icon: Icons.verified_user_rounded,
        color: C.green,
        open: true,
        onToggle: () {},
        children: [
          if (always.isEmpty)
            SettingsHint(s.agentAlwaysAllowEmpty)
          else
            for (final n in always)
              SettingsRow2(s.agentToolLabel(n), '✓', valueColor: C.green),
          if (always.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: () async {
                  cfg.alwaysAllow.clear();
                  await AgentService.instance.saveConfig();
                  if (mounted) setState(() {});
                },
                icon: const Icon(Icons.delete_sweep_rounded, size: 16),
                label: Text(s.agentAlwaysAllowClear),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.red,
                  side: BorderSide(color: C.red.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    ]);
  }

  Widget _automationTab(S s) {
    return Column(children: [
      SettingsFold(
        title: s.agentAutoReply,
        subtitle: s.agentAutoReplyDesc,
        icon: Icons.reply_rounded,
        color: C.cyan,
        open: true,
        onToggle: () {},
        children: [
          SettingsSwitch(s.agentAutoReplyOn,
              value: cfg.autoReply, color: C.cyan, onChanged: (v) async {
            cfg.autoReply = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          SettingsHint(s.agentAutoReplyHint),
          SettingsSwitch(s.agentReplyGroups,
              value: cfg.replyGroups, color: C.cyan, onChanged: (v) async {
            cfg.replyGroups = v;
            await AgentService.instance.saveConfig();
            if (mounted) setState(() {});
          }),
          SettingsHint(s.agentReplyGroupsDesc),
          SettingsInput(s.agentQuietHours, _quiet,
              hint: '23:00-07:00',
              onEditingComplete: () {
                _collect();
                setState(() {});
              }),
          SettingsHint(s.agentQuietHoursDesc),
        ],
      ),
      const SizedBox(height: 16),
      SettingsFold(
        title: s.agentTasks,
        subtitle: s.agentTasksDesc,
        icon: Icons.schedule_rounded,
        color: C.purple,
        open: true,
        onToggle: () {},
        children: [
          if (_tasksOf(AgentTaskTrigger.timer).isEmpty)
            SettingsHint(s.agentTasksEmpty)
          else
            for (final t in _tasksOf(AgentTaskTrigger.timer))
              _TaskRow(
                task: t,
                onToggle: (v) async {
                  await AgentService.instance.setTaskEnabled(t.id, v);
                  if (mounted) setState(() {});
                },
                onDelete: () async {
                  await AgentService.instance.removeTask(t.id);
                  if (mounted) setState(() {});
                },
              ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _newTask(AgentTaskTrigger.timer),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(s.agentTaskNew),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.purple,
                    side: BorderSide(color: C.purple.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
      const SizedBox(height: 16),
      SettingsFold(
        title: s.agentMessageTasks,
        subtitle: s.agentMessageTasksDesc,
        icon: Icons.mark_email_unread_rounded,
        color: C.cyan,
        open: true,
        onToggle: () {},
        children: [
          if (_tasksOf(AgentTaskTrigger.message).isEmpty)
            SettingsHint(s.agentMessageTasksEmpty)
          else
            for (final t in _tasksOf(AgentTaskTrigger.message))
              _TaskRow(
                task: t,
                onToggle: (v) async {
                  await AgentService.instance.setTaskEnabled(t.id, v);
                  if (mounted) setState(() {});
                },
                onDelete: () async {
                  await AgentService.instance.removeTask(t.id);
                  if (mounted) setState(() {});
                },
              ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _newTask(AgentTaskTrigger.message),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(s.agentMessageTaskNew),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.cyan,
                    side: BorderSide(color: C.cyan.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    ]);
  }

  List<AgentTask> _tasksOf(AgentTaskTrigger t) =>
      [for (final x in AgentService.instance.tasks) if (x.trigger == t) x];

  Widget _memoryTab(S s) {
    final svc = AgentService.instance;
    final mem = svc.memories;
    return Column(children: [
      SettingsFold(
        title: s.agentMemory,
        subtitle: s.agentMemoryDesc,
        icon: Icons.psychology_alt_rounded,
        color: C.purple,
        open: true,
        onToggle: () {},
        children: [
          SettingsSwitch(s.agentMemoryOn,
              value: cfg.memoryEnabled, color: C.purple, onChanged: (v) async {
            cfg.memoryEnabled = v;
            await svc.saveConfig();
            if (mounted) setState(() {});
          }),
          if (mem.isEmpty)
            SettingsHint(s.agentMemoryEmpty)
          else
            for (final m in mem) _memoryRow(m.text),
          if (mem.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(s.agentMemoryClearConfirm),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text(s.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: Text(s.agentMemoryClear),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await svc.clearMemories();
                    if (mounted) setState(() {});
                  }
                },
                icon: const Icon(Icons.delete_sweep_rounded, size: 16),
                label: Text(s.agentMemoryClear),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.red,
                  side: BorderSide(color: C.red.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      SettingsFold(
        title: s.agentCompress,
        subtitle: s.agentCompressDesc,
        icon: Icons.compress_rounded,
        color: C.blue,
        open: true,
        onToggle: () {},
        children: [
          SettingsSwitch(s.agentCompressOn,
              value: cfg.compressEnabled, color: C.blue, onChanged: (v) async {
            cfg.compressEnabled = v;
            await svc.saveConfig();
            if (mounted) setState(() {});
          }),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _compressing
                      ? null
                      : () async {
                          if (!svc.config.ready) {
                            _toast(s.agentNeedConfig, color: C.orange);
                            return;
                          }
                          setState(() => _compressing = true);
                          try {
                            final did = await svc.compressNow();
                            if (mounted) {
                              _toast(did
                                  ? s.agentCompressDone
                                  : s.agentCompressNothing);
                            }
                          } catch (e) {
                            if (mounted) {
                              _toast(s.agentError('$e'), color: C.orange);
                            }
                          } finally {
                            if (mounted) setState(() => _compressing = false);
                          }
                        },
                  icon: const Icon(Icons.compress_rounded, size: 16),
                  label: Text(s.agentCompressNow),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.blue,
                    side: BorderSide(color: C.blue.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    textStyle: ts(12, w: FontWeight.w600),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    ]);
  }

  Widget _memoryRow(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.circle, size: 6, color: C.purple),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: ts(12.5, c: C.slate, h: 1.4))),
      ]),
    );
  }

  Future<void> _newTask(AgentTaskTrigger trigger) async {
    final s = S.of(context);
    final isMessage = trigger == AgentTaskTrigger.message;
    final prompt = TextEditingController();
    final interval = TextEditingController(text: '0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isMessage ? s.agentMessageTaskNew : s.agentTaskNew),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: prompt,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: s.agentTaskPrompt,
              hintText: isMessage
                  ? s.agentMessageTaskPromptHint
                  : s.agentTaskPromptHint,
            ),
          ),
          if (!isMessage) ...[
            const SizedBox(height: 12),
            TextField(
              controller: interval,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.agentTaskInterval,
                helperText: s.agentTaskIntervalHint,
              ),
            ),
          ],
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.agentTaskCreate),
          ),
        ],
      ),
    );
    final p = prompt.text.trim();
    if (ok != true || p.isEmpty) {
      prompt.dispose();
      interval.dispose();
      return;
    }
    final mins = int.tryParse(interval.text.trim()) ?? 0;
    await AgentService.instance.addTask(
      p,
      trigger: trigger,
      intervalMinutes: trigger == AgentTaskTrigger.message || mins < 0 ? 0 : mins,
    );
    prompt.dispose();
    interval.dispose();
    if (mounted) setState(() {});
  }
}


class AgentOverlay extends StatefulWidget {
  const AgentOverlay({super.key});

  @override
  State<AgentOverlay> createState() => _AgentOverlayState();
}

class _AgentOverlayState extends State<AgentOverlay> {
  late final AgentHost _host;
  bool _minimized = false;
  Offset _drag = Offset.zero;

  Offset? _bubblePos;
  bool _bubbleDragged = false;
  bool _bubbleDragging = false;
  static const _kBubblePos = 'agentBubblePos';

  AgentToolCall? _pendingCall;
  Completer<AgentConfirmResult>? _pendingCompleter;

  bool _clearPending = false;

  final ScrollController _scroll = ScrollController();

  bool _scrollScheduled = false;

  AgentService get svc => AgentService.instance;
  AgentConfig get cfg => svc.config;

  void _scrollToBottom({bool animate = false}) {
    if (_scrollScheduled) return;
    _scrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollScheduled = false;
      if (!mounted || !_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (animate && (max - _scroll.position.pixels).abs() > 4) {
        _scroll.animateTo(max,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      } else {
        _scroll.jumpTo(max);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _host = context.read<AgentHost>();
    if (!svc.loaded) svc.load();
    _loadBubblePos();
    _taskTimer = Timer.periodic(const Duration(seconds: 60), (_) => _runDueTasks());
    _host.addNewMessageListener(_onIncoming);
    svc.addListener(_onSvcChanged);
    if (!_minimized) _scrollToBottom();
  }

  Timer? _taskTimer;

  void _onSvcChanged() {
    _scrollToBottom(animate: svc.streamText.isEmpty);
  }

  Future<void> _loadBubblePos() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_kBubblePos);
      final i = s?.indexOf(',') ?? -1;
      if (s == null || i < 0) return;
      final x = double.tryParse(s.substring(0, i));
      final y = double.tryParse(s.substring(i + 1));
      if (x == null || y == null || !mounted) return;
      setState(() => _bubblePos = Offset(x, y));
    } catch (_) {}
  }

  void _saveBubblePos(Offset pos) {
    unawaited(() async {
      try {
        final p = await SharedPreferences.getInstance();
        await p.setString(_kBubblePos, '${pos.dx},${pos.dy}');
      } catch (_) {}
    }());
  }

  Offset _clampBubble(Offset pos, Size screen) {
    const m = 6.0, size = 52.0;
    return Offset(
      pos.dx.clamp(m, screen.width - size - m),
      pos.dy.clamp(m, screen.height - size - m),
    );
  }

  void _snapBubble() {
    if (_bubblePos == null || !mounted) return;
    final screen = MediaQuery.of(context).size;
    final x = _bubblePos!.dx + 26 <= screen.width / 2
        ? _clampBubble(Offset.zero, screen).dx
        : screen.width - 52 - 6;
    final pos = _clampBubble(Offset(x, _bubblePos!.dy), screen);
    setState(() => _bubblePos = pos);
    _saveBubblePos(pos);
  }

  @override
  void dispose() {
    svc.removeListener(_onSvcChanged);
    _scroll.dispose();
    _taskTimer?.cancel();
    _host.removeNewMessageListener(_onIncoming);
    super.dispose();

  }

  Future<void> _runDueTasks() async {
    if (!mounted || !cfg.enabled || svc.busy) return;
    if (!svc.loaded) return;
    final due = svc.dueTasks(DateTime.now());
    for (final t in due) {
      if (!mounted) return;
      await svc.markTaskRun(t.id);
      if (!mounted) return;
      if (!cfg.ready) {
        await svc.recordTaskRun(t.id, t.prompt, false, 'Agent not configured');
        continue;
      }
      final s = S.of(context);
      final reply = await _runChat(s, t.prompt, background: true);
      if (!mounted) return;
      await svc.recordTaskRun(
        t.id,
        t.prompt,
        reply != null,
        reply == null ? 'No reply (see chat)' : reply,
      );
    }
  }

  Future<void> _onIncoming(String src, String text, String? groupId) async {
    final now = DateTime.now();
    if (!svc.loaded) await svc.load();
    if (!mounted) return;
    if (!cfg.enabled) return;
    if (text.trim().isEmpty || src == '系统') return;
    if (groupId != null && !cfg.replyGroups) return;

    if (cfg.ready && !svc.busy) {
      final triggers = svc.messageTasks();
      if (triggers.isNotEmpty) {
        if (!mounted) return;
        final s = S.of(context);
        for (var i = 0; i < triggers.length; i++) {
          if (!mounted || svc.busy) break;
          final tr = triggers[i];
          await svc.touchTaskRun(tr.id);
          if (!mounted || svc.busy) break;
          String? reply;
          Object? err;
          try {
            reply = await _runChat(
              s,
              s.agentMessageTaskRunPrompt(i + 1, tr.prompt, src, text),
              background: true,
            );
          } catch (e) {
            err = e;
          }
          if (!mounted) return;
          await svc.recordTaskRun(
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
    if (!mounted) return;

    if (!svc.canAutoReply(now)) return;
    if (!cfg.allowSend) return;
    if (!cfg.ready || svc.busy) return;
    final key = (groupId ?? src).toUpperCase();
    if (!svc.autoReplyAllowed(key, now)) return;
    if (!mounted) return;

    final s = S.of(context);
    String target = src;
    if (groupId != null) {
      final g =
          _host.chatGroups.where((g) => g.id == groupId).firstOrNull;
      if (g == null) return;
      target = g.groupCall;
    }
    final draft = await _runChat(
      s,
      s.agentAutoReplyPrompt(src, text),
      background: true,
    );
    if (draft == null || draft.isEmpty || !mounted) return;
    _host.sendMessage(target, draft);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        if (!cfg.enabled) return const SizedBox.shrink();
        if (_minimized) {
          final pos = _bubblePos == null
              ? null
              : _clampBubble(_bubblePos!, MediaQuery.of(context).size);
          return Stack(children: [
            if (pos == null)
              Positioned(right: 16, bottom: 96, child: _bubble())
            else if (_bubbleDragging)
              Positioned(left: pos.dx, top: pos.dy, child: _bubble())
            else
              AnimatedPositioned(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                left: pos.dx,
                top: pos.dy,
                child: _bubble(),
              ),
          ]);
        }
        return Stack(children: [
          Positioned(
            right: 12,
            bottom: _panelBottom(context),
            child: Transform.translate(offset: _drag, child: _panel(context)),
          ),
        ]);
      },
    );
  }

  double _panelBottom(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;
    return kb > 0 ? kb + 12 : 88.0;
  }

  Widget _bubble() {
    return GestureDetector(
      onTap: () {
        if (_bubbleDragged) {
          _bubbleDragged = false;
          return;
        }
        setState(() => _minimized = false);
        _scrollToBottom();
      },
      onPanStart: (_) {
        _bubbleDragged = false;
        _bubbleDragging = true;
        final screen = MediaQuery.of(context).size;
        _bubblePos ??= Offset(screen.width - 16 - 52, screen.height - 96 - 52);
      },
      onPanUpdate: (d) {
        _bubbleDragged = true;
        final screen = MediaQuery.of(context).size;
        setState(() => _bubblePos = _clampBubble(_bubblePos! + d.delta, screen));
      },
      onPanEnd: (_) {
        setState(() => _bubbleDragging = false);
        _snapBubble();
      },
      child: MaterialSurface(
        radius: 999,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: C.purple,
            shape: BoxShape.circle,
            boxShadow: elev2(),
          ),
          child: Stack(children: [
            const Center(
              child: Icon(Icons.smart_toy_rounded,
                  color: Colors.white, size: 24),
            ),
            if (svc.busy)
              Positioned(
                right: 6,
                top: 6,
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final w = size.width < 480 ? size.width - 24 : 380.0;
    final kb = mq.viewInsets.bottom;
    final maxH = (size.height - mq.viewPadding.top - kb - 24).clamp(240.0, 560.0);
    final h = (size.height * 0.62).clamp(320.0, maxH);
    final s = S.of(context);
    return GestureDetector(
      onPanUpdate: (d) => setState(() => _drag += d.delta),
      onPanEnd: (_) => setState(() {}),
      child: MaterialSurface(
        radius: 20,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: C.border),
              boxShadow: elev2(),
            ),
            child: Column(children: [
              _header(s),
              Divider(height: 1, color: C.border),
              if (!cfg.ready) _notReady(s),
              Expanded(child: _messageList(s)),
              if (svc.busy && _pendingCall == null && svc.streamText.isEmpty)
                _thinking(s),
              if (_clearPending) _clearBar(s),
              if (_pendingCall != null) _confirmBar(s, _pendingCall!),
              Divider(height: 1, color: C.border),
              _input(s),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _header(S s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Row(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: C.purpleBg,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(Icons.smart_toy_rounded, size: 16, color: C.purple),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(s.agentChatTitle,
              style: ts(13, w: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        if (svc.currentTool != null || (svc.busy && svc.streamText.isEmpty))
          _workBubble(s),
        Badge(
          isLabelVisible: svc.toolRuns.isNotEmpty,
          label: Text('${svc.toolRuns.length}'),
          backgroundColor: C.purple,
          textColor: Colors.white,
          child: IconButton(
            tooltip: s.agentToolHistory,
            onPressed: () => _openToolHistory(),
            icon: Icon(Icons.history_rounded, size: 18, color: C.grey),
            visualDensity: VisualDensity.compact,
          ),
        ),
        IconButton(
          tooltip: s.agentClear,
          onPressed: () => setState(() => _clearPending = true),
          icon: Icon(Icons.delete_outline_rounded, size: 18, color: C.grey),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          tooltip: s.agentOpenSettings,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => const AgentSettingsPage()),
          ),
          icon: Icon(Icons.settings_rounded, size: 18, color: C.grey),
          visualDensity: VisualDensity.compact,
        ),
        IconButton(
          tooltip: s.agentMinimize,
          onPressed: () {
            if (_pendingCompleter != null) {
              _resolveConfirm(AgentConfirmResult.deny);
            }
            setState(() => _minimized = true);
          },
          icon: Icon(Icons.close_fullscreen_rounded, size: 18, color: C.grey),
          visualDensity: VisualDensity.compact,
        ),
      ]),
    );
  }

  Widget _workBubble(S s) {
    final tool = svc.currentTool;
    final text =
        tool != null ? s.agentToolWorking(s.agentToolLabel(tool)) : s.agentThinking;
    return Tooltip(
      message: text,
      child: Container(
        margin: const EdgeInsets.only(right: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        constraints: const BoxConstraints(maxWidth: 96),
        decoration: BoxDecoration(
          color: C.purpleBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(strokeWidth: 1.8, color: C.purple),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: ts(10, c: C.purple),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      ),
    );
  }

  void _openToolHistory() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ToolHistorySheet(),
    );
  }

  Widget _notReady(S s) {
    return Container(
      width: double.infinity,
      color: C.orangeBg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(children: [
        Icon(Icons.info_outline_rounded, size: 14, color: C.orange),
        const SizedBox(width: 6),
        Expanded(
          child: Text(s.agentWelcome,
              style: ts(10, c: C.orange, h: 1.3),
              maxLines: 3,
              overflow: TextOverflow.ellipsis),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => const AgentSettingsPage()),
          ),
          child: Text(s.agentOpenSettings,
              style: ts(11, c: C.orange, w: FontWeight.w700)),
        ),
      ]),
    );
  }

  Widget _messageList(S s) {
    final msgs = svc.messages
        .where((m) => m.role == 'user' || m.role == 'assistant' || m.role == 'tool')
        .toList();
    final items = <Widget>[
      _welcomeBubble(s),
      for (final m in msgs) _bubbleFor(m, s),
    ];
    if (svc.streamText.isNotEmpty) items.add(_streamBubble(s));
    if (items.isEmpty) return const SizedBox.shrink();
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: items,
    );
  }

  Widget _streamBubble(S s) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: SelectionArea(child: MarkdownView('${svc.streamText}▌')),
        ),
      );

  Widget _welcomeBubble(S s) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(s.agentWelcome, style: ts(11, c: C.slate, h: 1.4)),
        ),
      );

  Widget _bubbleFor(AgentMessage m, S s) {
    if (m.role == 'tool') {
      final name = m.name ?? '';
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Icon(Icons.check_circle_outline_rounded, size: 13, color: C.green),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${s.agentExecuted} · ${s.agentToolLabel(name)}',
              style: ts(10, c: C.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      );
    }
    if (m.role == 'assistant' && m.content.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final isUser = m.role == 'user';
    final body = isUser
        ? SelectableText(
            m.content,
            style: ts(12, c: Colors.white, h: 1.4),
          )
        : SelectionArea(child: MarkdownView(m.content));
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? C.blue : C.bgSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: body,
      ),
    );
  }

  Widget _thinking(S s) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
        child: Row(children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2, color: C.purple),
          ),
          const SizedBox(width: 8),
          Text(s.agentThinking, style: ts(10, c: C.grey)),
        ]),
      );

  Widget _input(S s) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 8, 10, 8 + MediaQuery.of(context).viewPadding.bottom),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: !svc.busy,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            style: ts(12),
            decoration: InputDecoration(
              isDense: true,
              hintText: s.agentInputHint,
              hintStyle: ts(11, c: C.greyLight),
              filled: true,
              fillColor: C.bgSoft,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: C.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: C.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: C.purple, width: 1.4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 44,
          height: 44,
          child: svc.busy
              ? OutlinedButton(
                  onPressed: () {
                    if (_pendingCompleter != null) {
                      _resolveConfirm(AgentConfirmResult.deny);
                    }
                    svc.cancel();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: C.red),
                  ),
                  child: Icon(Icons.stop_rounded, size: 20, color: C.red),
                )
              : FilledButton(
                  onPressed: _send,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: C.purple,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Icon(Icons.send_rounded, size: 18, color: Colors.white),
                ),
        ),
      ]),
    );
  }

  final TextEditingController _controller = TextEditingController();

  Widget _clearBar(S s) {
    return Container(
      width: double.infinity,
      color: C.redBg,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(s.agentClearConfirm,
              style: ts(11, c: C.red, w: FontWeight.w600)),
        ),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () => setState(() => _clearPending = false),
              child: Text(s.cancel, style: ts(12, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.red,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () {
                svc.clearHistory();
                setState(() => _clearPending = false);
              },
              child: Text(s.agentClear,
                  style: ts(12, c: Colors.white, w: FontWeight.w700)),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _confirmBar(S s, AgentToolCall call) {
    final detail = _humanArgs(call.arguments);
    return Container(
      width: double.infinity,
      color: C.purpleBg,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${s.agentConfirmTitle}：${s.agentToolLabel(call.name)}',
            style: ts(11, c: C.purple, w: FontWeight.w700)),
        if (detail.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            detail,
            style: ts(10, c: C.slate),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 2),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: () => _resolveConfirm(AgentConfirmResult.deny),
              child: Text(s.agentConfirmDeny, style: ts(12, c: C.grey)),
            ),
            TextButton(
              onPressed: () => _resolveConfirm(AgentConfirmResult.allowAlways),
              child: Text(s.agentAlwaysAllow,
                  style: ts(12, c: C.purple, w: FontWeight.w600)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.purple,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => _resolveConfirm(AgentConfirmResult.allowOnce),
              child: Text(s.agentConfirmRun,
                  style: ts(12, c: Colors.white, w: FontWeight.w700)),
            ),
          ],
        ),
      ]),
    );
  }

  void _resolveConfirm(AgentConfirmResult r) {
    final c = _pendingCompleter;
    setState(() {
      _pendingCall = null;
      _pendingCompleter = null;
    });
    if (c != null && !c.isCompleted) c.complete(r);
  }

  Future<AgentConfirmResult> _confirm(
      String name, Map<String, dynamic> args) async {
    if (!mounted) return AgentConfirmResult.deny;
    final completer = Completer<AgentConfirmResult>();
    setState(() {
      _pendingCall = AgentToolCall(id: '', name: name, arguments: args);
      _pendingCompleter = completer;
      _minimized = false;
    });
    return completer.future;
  }

  Future<AgentConfirmResult> _denyBackground(
          String name, Map<String, dynamic> args) async =>
      AgentConfirmResult.deny;

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    final s = S.of(context);
    _controller.clear();
    setState(() {});
    await _runChat(s, text, background: false);
  }

  Future<String?> _runChat(S s, String text, {required bool background}) async {
    final before = svc.messages.length;
    try {
      await svc.send(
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
        confirm: background ? _denyBackground : _confirm,
        needsConfirm: agentNeedsConfirm,
        needConfigText: s.agentNeedConfig,
        formatError: (raw) => s.agentError(raw),
        noFinalAnswerText: s.agentNoFinalAnswer,
      );
    } on AgentException catch (e) {
      if (!background && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: C.orange,
        ));
      }
      return null;
    }
    for (var i = svc.messages.length - 1; i >= before; i--) {
      final m = svc.messages[i];
      if (m.role == 'assistant' && m.content.trim().isNotEmpty) {
        return m.content.trim();
      }
    }
    return null;
  }
}

class _ToolHistorySheet extends StatelessWidget {
  const _ToolHistorySheet();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final svc = AgentService.instance;
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final runs = svc.toolRuns;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10, bottom: 4),
                  decoration: BoxDecoration(
                    color: C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  child: Row(children: [
                    Icon(Icons.history_rounded, size: 18, color: C.purple),
                    const SizedBox(width: 8),
                    Text(s.agentToolHistory, style: ts(14, w: FontWeight.w700)),
                    const SizedBox(width: 8),
                    Text('${runs.length}', style: ts(12, c: C.grey)),
                    const Spacer(),
                    if (runs.isNotEmpty)
                      IconButton(
                        tooltip: s.agentClear,
                        onPressed: () => svc.clearToolRuns(),
                        icon: Icon(Icons.delete_outline_rounded,
                            size: 18, color: C.grey),
                        visualDensity: VisualDensity.compact,
                      ),
                    IconButton(
                      tooltip: s.close,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.close_rounded, size: 18, color: C.grey),
                      visualDensity: VisualDensity.compact,
                    ),
                  ]),
                ),
                Divider(height: 1, color: C.border),
                if (runs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      s.agentToolHistoryEmpty,
                      style: ts(12, c: C.grey, h: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: runs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => _toolRunRow(runs[i], s),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _toolRunRow(AgentToolRun r, S s) {
    final color = r.ok ? C.green : C.red;
    final status = r.result.startsWith('ERROR:')
        ? s.agentToolFailed
        : s.agentToolDenied;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
            r.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(s.agentToolLabel(r.name),
                style: ts(12, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          if (!r.ok) ...[
            Text(status, style: ts(9, c: C.red, w: FontWeight.w700)),
            const SizedBox(width: 6),
          ],
          Text(_clock(r.at), style: ts(10, c: C.grey)),
        ]),
        if (r.args.trim().isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(r.args,
              style: mono(10, c: C.slate),
              maxLines: 3,
              overflow: TextOverflow.ellipsis),
        ],
      ]),
    );
  }

  String _clock(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';
}

extension AgentToolLabel on AppLocalizations {
  String agentToolLabel(String name) {
    switch (name) {
      case 'get_app_state':
        return agentTool_get_app_state;
      case 'list_groups':
        return agentTool_list_groups;
      case 'search_stations':
        return agentTool_search_stations;
      case 'list_stations':
        return agentTool_list_stations;
      case 'station_detail':
        return agentTool_station_detail;
      case 'read_messages':
        return agentTool_read_messages;
      case 'send_message':
        return agentTool_send_message;
      case 'send_beacon_now':
        return agentTool_send_beacon_now;
      case 'set_preferences':
        return agentTool_set_preferences;
      case 'set_station_filters':
        return agentTool_set_station_filters;
      case 'set_nickname':
        return agentTool_set_nickname;
      case 'navigate':
        return agentTool_navigate;
      case 'create_task':
        return agentTool_create_task;
      case 'list_tasks':
        return agentTool_list_tasks;
      case 'cancel_task':
        return agentTool_cancel_task;
      case 'set_connection_server':
        return agentTool_set_connection_server;
      case 'set_connection_source':
        return agentTool_set_connection_source;
      case 'connect':
        return agentTool_connect;
      case 'disconnect':
        return agentTool_disconnect;
      case 'nearby_stations':
        return agentTool_nearby_stations;
      case 'reply_message':
        return agentTool_reply_message;
      case 'send_group_message':
        return agentTool_send_group_message;
      case 'create_group':
        return agentTool_create_group;
      case 'set_task_enabled':
        return agentTool_set_task_enabled;
      case 'http_request':
        return agentTool_http_request;
      case 'save_memory':
        return agentTool_save_memory;
      case 'list_memories':
        return agentTool_list_memories;
      case 'forget_memory':
        return agentTool_forget_memory;
      case 'list_strategy':
        return agentTool_list_strategy;
      case 'strategy_add_point':
        return agentTool_strategy_add_point;
      case 'strategy_add_rally':
        return agentTool_strategy_add_rally;
      case 'strategy_add_circle':
        return agentTool_strategy_add_circle;
      case 'strategy_add_line':
        return agentTool_strategy_add_line;
      case 'strategy_update':
        return agentTool_strategy_update;
      case 'strategy_delete':
        return agentTool_strategy_delete;
      case 'strategy_clear':
        return agentTool_strategy_clear;
      case 'strategy_request_snapshot':
        return agentTool_strategy_request_snapshot;
      default:
        return agentTool_unknown;
    }
  }
}

class _TaskRow extends StatelessWidget {
  final AgentTask task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  const _TaskRow(
      {required this.task, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final subtitle = task.trigger == AgentTaskTrigger.message
        ? s.agentMessageTaskEvery
        : (task.recurring
            ? s.agentTaskEvery(task.intervalMinutes)
            : s.agentTaskOnce);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.prompt,
                style: ts(12, w: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(subtitle,
                style: ts(10, c: task.enabled ? C.purple : C.greyLight)),
          ]),
        ),
        Switch(
          value: task.enabled,
          onChanged: onToggle,
          activeThumbColor: C.purple,
        ),
        IconButton(
          tooltip: s.agentTaskDelete,
          onPressed: onDelete,
          icon: Icon(Icons.delete_outline_rounded, size: 18, color: C.grey),
          visualDensity: VisualDensity.compact,
        ),
      ]),
    );
  }
}

String _humanArgs(Map<String, dynamic> args) {
  if (args.isEmpty) return '';
  final parts = <String>[];
  for (final e in args.entries) {
    if (e.value == null) continue;
    final v = e.value;
    var val = v is List ? v.join('、') : '$v';
    val = val.replaceAll('\n', ' ');
    if (val.length > 60) val = '${val.substring(0, 60)}…';
    parts.add('${e.key.replaceAll('_', ' ')}：$val');
    if (parts.length >= 4) break;
  }
  return parts.join('；');
}
