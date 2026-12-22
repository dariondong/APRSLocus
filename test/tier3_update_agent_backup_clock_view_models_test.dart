import 'dart:convert';

import 'package:aprslocus/domain/repositories/backup_repository.dart';
import 'package:aprslocus/domain/repositories/clock_mode_repository.dart';
import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/domain/services/agent_host.dart';
import 'package:aprslocus/domain/services/cloud_sync_host.dart';
import 'package:aprslocus/domain/services/update_downloader_host.dart';
import 'package:aprslocus/app/services/cloud_sync_service.dart';
import 'package:aprslocus/domain/system/update_service.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/agent.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/backup.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/clock_mode_config.dart';
import 'package:aprslocus/model/hf_state.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/agent/agent_ui.dart';
import 'package:aprslocus/ui/scenes/agent/agent_ui_view_model.dart';
import 'package:aprslocus/ui/scenes/backup/backup_page.dart';
import 'package:aprslocus/ui/scenes/backup/backup_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/check_update_page.dart';
import 'package:aprslocus/ui/scenes/settings/check_update_view_model.dart';
import 'package:aprslocus/ui/scenes/settings/clock_mode_page.dart';
import 'package:aprslocus/ui/scenes/settings/clock_mode_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_secure_key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes/fake_gate_repository.dart';
import 'support/fakes/fake_guide_repository.dart';
import 'support/fakes/fake_log_repository.dart';

class _FakeDownloaderHost implements UpdateDownloaderHost {
  @override
  String notifExtra = '';

  @override
  void setNotifExtra(String text) => notifExtra = text;

  @override
  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const <String>[],
  }) {}

  @override
  String get connectingEllipsis => 'Connecting...';

  @override
  String downloadHttpError(int statusCode) => 'HTTP $statusCode';

  @override
  String downloadedBytes(String got, String total) => '$got/$total';

  @override
  String get updatePkgSigBad => 'Bad sig';

  @override
  String get updatePkgSigUnknown => 'Unknown sig';

  @override
  String get downloadComplete => 'Complete';

  @override
  String get downloadFailed => 'Failed';

  @override
  String get downloadCanceled => 'Canceled';

  @override
  String notifUpdateDownload(String tag, String pct) => '$tag $pct%';

  @override
  String get notifUpdateFailed => 'Failed';

  @override
  String get notifUpdateReady => 'Ready';
}

class _FakeAgentServicePort extends ChangeNotifier implements AgentServicePort {
  @override
  Listenable get listenable => this;

  @override
  final AgentConfig config = AgentConfig();

  @override
  bool loaded = true;

  @override
  bool busy = false;

  @override
  String streamText = '';

  @override
  String? currentTool;

  @override
  final List<AgentMessage> messages = <AgentMessage>[];

  @override
  final List<AgentMemory> memories = <AgentMemory>[];

  @override
  final List<AgentTask> tasks = <AgentTask>[];

  @override
  final List<AgentToolRun> toolRuns = <AgentToolRun>[];

  int saveCalls = 0;
  int testCalls = 0;
  int compressCalls = 0;
  bool nextCompressResult = true;
  bool allowAutoReply = false;

  @override
  Future<void> load() async {
    loaded = true;
  }

  @override
  Future<void> saveConfig() async {
    saveCalls++;
    notifyListeners();
  }

  @override
  Future<String> testConnection() async {
    testCalls++;
    return 'pong';
  }

  @override
  Future<void> setTaskEnabled(String id, bool enabled) async {
    for (final t in tasks) {
      if (t.id == id) t.enabled = enabled;
    }
    notifyListeners();
  }

  @override
  Future<void> removeTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  @override
  Future<void> addTask(
    String prompt, {
    required AgentTaskTrigger trigger,
    int intervalMinutes = 0,
  }) async {
    tasks.add(AgentTask(
      id: 't${tasks.length + 1}',
      prompt: prompt,
      trigger: trigger,
      intervalMinutes: intervalMinutes,
    ));
    notifyListeners();
  }

  @override
  Future<void> clearMemories() async {
    memories.clear();
    notifyListeners();
  }

  @override
  Future<bool> compressNow() async {
    compressCalls++;
    return nextCompressResult;
  }

  @override
  void clearHistory() {
    messages.clear();
    notifyListeners();
  }

  @override
  void clearToolRuns() {
    toolRuns.clear();
    notifyListeners();
  }

  @override
  void cancel() {
    busy = false;
    notifyListeners();
  }

  @override
  List<AgentTask> dueTasks(DateTime now) => const <AgentTask>[];

  @override
  List<AgentTask> messageTasks() => const <AgentTask>[];

  @override
  Future<void> markTaskRun(String id) async {}

  @override
  Future<void> touchTaskRun(String id) async {}

  @override
  Future<void> recordTaskRun(
    String id,
    String prompt,
    bool ok,
    String summary,
  ) async {}

  @override
  bool canAutoReply(DateTime now) => allowAutoReply;

  @override
  bool autoReplyAllowed(String key, DateTime now) => allowAutoReply;

  @override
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
    messages.add(AgentMessage(role: 'user', content: text));
    messages.add(AgentMessage(role: 'assistant', content: 'echo:$text'));
    notifyListeners();
  }
}

class _FakeAgentHost implements AgentHost {
  void Function(String src, String text, String? groupId)? listener;
  final List<String> sent = <String>[];

  @override
  void addNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    listener = f;
  }

  @override
  void removeNewMessageListener(
    void Function(String src, String text, String? groupId) f,
  ) {
    if (listener == f) listener = null;
  }

  @override
  List<ChatGroup> get chatGroups => const <ChatGroup>[];

  @override
  String? sendMessage(String to, String text) {
    sent.add('$to:$text');
    return null;
  }

  @override
  Future<AgentToolOutcome> executeTool(
    String name,
    Map<String, dynamic> args, {
    required bool allowedSend,
    required bool allowedSettings,
    bool allowedNetwork = false,
  }) async =>
      const AgentToolOutcome('ok');
}

class _FakeBackupRepository implements BackupRepository {
  @override
  Future<bool> shareTextFile(
    String filename,
    String content, {
    String mimeType = 'text/plain',
  }) async => false;

  int persistCalls = 0;
  int flushCalls = 0;
  int reloadCalls = 0;

  @override
  Future<void> persistNow() async => persistCalls++;

  @override
  Future<void> flushForBackup() async => flushCalls++;

  @override
  Future<void> reloadFromPrefs() async => reloadCalls++;
}

class _FakeCloudSyncHost implements CloudSyncHost {
  @override
  bool cloudSyncOn = true;

  @override
  String server = 'sync.example.com';

  @override
  int httpPort = 8080;

  @override
  String myBaseCall = 'BG7LZG';

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  final List<AprsMsg> messages = <AprsMsg>[];

  @override
  Future<void> saveMessages() async {}

  @override
  void onPersist() {}

  @override
  void onNotify() {}
}

class _FakeClockModeRepository extends ChangeNotifier
    implements ClockModeRepository {
  @override
  ClockModeConfig clockMode = const ClockModeConfig();

  @override
  int packetsRx = 12;

  @override
  List<Station> stations = <Station>[];

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String myGrid = 'OL72';

  @override
  bool igateActive = false;

  @override
  void setClockMode(ClockModeConfig v) {
    clockMode = v;
    notifyListeners();
  }

  void publish() => notifyListeners();
}

Widget _app(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('CheckUpdateViewModel 检查版本、下载通知与包管理', () async {
    final service = UpdateService();
    final logs = FakeLogRepository();
    final host = _FakeDownloaderHost();
    final dlNotifier = ChangeNotifier();
    var running = false;
    var progress = 0.0;
    var doneSeq = 0;
    final deleted = <String>[];

    final vm = CheckUpdateViewModel(
      service: service,
      logs: logs,
      downloadHost: host,
      downloadListenable: dlNotifier,
      readDownload: () => UpdateDownloadSnapshot(
        running: running,
        tag: running ? '99.0.0' : null,
        progress: progress,
        doneSeq: doneSeq,
      ),
      fetchReleases: (_) async => (
        statusCode: 200,
        body: jsonEncode(<Map<String, Object?>>[
          <String, Object?>{
            'tag_name': 'v99.0.0',
            'name': 'v99.0.0',
            'body': 'Release notes',
            'prerelease': false,
            'assets': <Map<String, Object?>>[
              <String, Object?>{
                'name': 'APRSLocus_99.0.0.apk',
                'size': 1024,
                'browser_download_url': 'https://example.com/a.apk',
              },
            ],
          },
        ]),
      ),
      scanPackages: (_) async => const <UpdatePkgItem>[
        UpdatePkgItem('APRSLocus_99.0.0.apk', 1024, '/tmp/a.apk'),
      ],
      verifySignature: (_) async => 'ok',
      removePackage: (p) async => deleted.add(p.name),
    );

    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(vm.state.latest?.tagName, '99.0.0');
    expect(vm.state.isNewer, isTrue);
    expect(vm.state.pkg?.name, 'APRSLocus_99.0.0.apk');
    expect(vm.state.signatureStatus, 'ok');
    expect(vm.state.alreadyDownloadedLatest, isTrue);

    vm.setUpdatePkgAction('delete');
    expect(vm.state.updatePkgAction, 'delete');
    vm.toggleMoreOpen();
    expect(vm.state.moreOpen, isTrue);

    await vm.deletePackage(vm.state.pkg!);
    expect(deleted, <String>['APRSLocus_99.0.0.apk']);

    vm.dispose();
    running = true;
    progress = 0.5;
    doneSeq = 1;
    dlNotifier.notifyListeners();
    expect(vm.state.downloadingTag, isNull);

    dlNotifier.dispose();
    logs.dispose();
  });

  testWidgets('CheckUpdatePage 接收 viewModel 渲染最新版本卡片', (tester) async {
    final service = UpdateService();
    final logs = FakeLogRepository();
    final host = _FakeDownloaderHost();
    final vm = CheckUpdateViewModel(
      service: service,
      logs: logs,
      downloadHost: host,
      fetchReleases: (_) async => (
        statusCode: 200,
        body: jsonEncode(<Map<String, Object?>>[
          <String, Object?>{
            'tag_name': 'v99.0.0',
            'name': 'v99.0.0',
            'body': 'Notes',
            'prerelease': false,
            'assets': const <Map<String, Object?>>[],
          },
        ]),
      ),
    );
    addTearDown(vm.dispose);
    addTearDown(logs.dispose);

    await tester.pumpWidget(_app(CheckUpdatePage(viewModel: vm)));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CheckUpdatePage), findsOneWidget);
    expect(find.text('v99.0.0'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('AgentSettingsViewModel 与 AgentOverlayViewModel 管理配置、任务与自动回复',
      () async {
    final gate = FakeGateRepository();
    final svc = _FakeAgentServicePort();
    final settingsVm = AgentSettingsViewModel(gate: gate, service: svc);

    settingsVm.setAgentEnabled(true);
    expect(gate.setAgentEnabledCalls, 1);

    await settingsVm.updateConnectionFields(
      baseUrl: 'https://api.example.com/v1',
      apiKey: 'sk-test',
      model: 'gpt-4o-mini',
      systemPrompt: 'sys',
      quietHours: '23:00-07:00',
    );
    expect(settingsVm.state.ready, isTrue);

    await settingsVm.testConnectionCommand.execute();
    expect(svc.testCalls, 1);
    expect((settingsVm.testConnectionCommand.result as Ok<String>).value, 'pong');

    await settingsVm.addTask('Check band', trigger: AgentTaskTrigger.timer, intervalMinutes: 15);
    expect(settingsVm.state.timerTasks.length, 1);
    await settingsVm.setTaskEnabled(settingsVm.state.timerTasks.first.id, false);
    expect(settingsVm.state.timerTasks.first.enabled, isFalse);
    await settingsVm.removeTask(settingsVm.state.timerTasks.first.id);
    expect(settingsVm.state.timerTasks, isEmpty);

    settingsVm.dispose();

    final host = _FakeAgentHost();
    svc.config.enabled = true;
    svc.config.allowSend = true;
    svc.allowAutoReply = true;
    final overlayVm = AgentOverlayViewModel(
      host: host,
      service: svc,
      readPrompts: () => AgentPromptStrings(
        needConfigText: 'need config',
        formatError: (e) => e,
        noFinalAnswerText: 'no final',
      ),
      formatAutoReplyPrompt: (src, text) => 'reply $src:$text',
    );

    expect(host.listener, isNotNull);
    host.listener!.call('N1ABC', 'Hello', null);
    await Future<void>.delayed(Duration.zero);
    expect(host.sent, <String>['N1ABC:echo:reply N1ABC:Hello']);

    overlayVm.dispose();
    expect(host.listener, isNull);

    gate.dispose();
    svc.dispose();
  });

  testWidgets('AgentSettingsPage 与 AgentOverlay 接收 viewModel 渲染', (
    tester,
  ) async {
    final gate = FakeGateRepository();
    final svc = _FakeAgentServicePort();
    svc.config.enabled = true;
    final settingsVm = AgentSettingsViewModel(gate: gate, service: svc);
    final host = _FakeAgentHost();
    final overlayVm = AgentOverlayViewModel(host: host, service: svc);
    addTearDown(settingsVm.dispose);
    addTearDown(gate.dispose);
    addTearDown(svc.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(_app(AgentSettingsPage(viewModel: settingsVm)));
    await tester.pump();
    expect(find.text(l10n.agentSettings), findsOneWidget);

    await tester.pumpWidget(_app(Scaffold(body: AgentOverlay(viewModel: overlayVm))));
    await tester.pump();
    expect(find.text(l10n.agentChatTitle), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    overlayVm.dispose();
  });

  test('BackupViewModel 读写分类计数、解析导入与云备份命令', () async {
    final repo = _FakeBackupRepository();
    final syncHost = _FakeCloudSyncHost();
    final sync = CloudSyncService(host: syncHost, credentials: inMemoryCredentialStore());
    final vm = BackupViewModel(
      repo: repo,
      sync: sync,
      readCounts: (_) async => const <BackupCategory, int>{
        BackupCategory.settings: 12,
      },
      readTrackDays: () async => 3,
      buildJson: (cats, {required withThemeImages, required includeTrackDays}) async =>
          '{"cats":${cats.length}}',
      saveFile: (json) async => '/tmp/backup.json',
      parseBackup: (_) => const BackupData(
        schema: 2,
        appVersion: '2.2.45',
        exportedAt: null,
        platform: 'android',
        groups: <BackupCategory, Map<String, Object?>>{
          BackupCategory.settings: <String, Object?>{'myCall': 'BG7LZG'},
        },
      ),
      applySelectedBackup: (data, cats) async => BackupImportOutcome(
        result: BackupApplyResult(applied: 1, skipped: 0, groups: cats),
        trackDays: 0,
      ),
    );

    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.counts[BackupCategory.settings], 12);
    expect(vm.state.trackDayCount, 3);

    vm.toggleSelectAllExport();
    expect(vm.state.expCats, isEmpty);
    vm.toggleSelectAllExport();
    expect(vm.state.allExportSelected, isTrue);

    await vm.exportCommand.execute(true);
    expect(repo.flushCalls, 1);
    expect(vm.state.lastPath, '/tmp/backup.json');

    expect(vm.loadBackupContent('file.json', '{}'), isNull);
    expect(vm.state.data, isNotNull);

    await vm.importCommand.execute();
    expect(repo.reloadCalls, 1);
    expect(vm.state.data, isNull);

    vm.dispose();
    sync.dispose();
  });

  testWidgets('BackupPage 接收 viewModel 渲染导出与导入区', (tester) async {
    final repo = _FakeBackupRepository();
    final sync = CloudSyncService(host: _FakeCloudSyncHost(), credentials: inMemoryCredentialStore());
    final guide = FakeGuideRepository();
    final vm = BackupViewModel(
      repo: repo,
      sync: sync,
      readCounts: (_) async => const <BackupCategory, int>{},
      readTrackDays: () async => 0,
    );
    addTearDown(vm.dispose);
    addTearDown(sync.dispose);
    addTearDown(guide.dispose);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      ListenableProvider<GuideRepository>.value(
        value: guide,
        child: _app(BackupPage(viewModel: vm)),
      ),
    );
    await tester.pump();

    expect(find.text(l10n.backupExport), findsOneWidget);
    expect(find.text(l10n.backupImport), findsOneWidget);
  });

  test('ClockModeViewModel 同步电台、HF 状态并清理监听', () {
    final repo = _FakeClockModeRepository();
    final hfVersion = ValueNotifier<int>(0);
    HfNow? hfNow;
    final vm = ClockModeViewModel(
      repo: repo,
      readHf: () => hfNow,
      hfVersion: hfVersion,
    );

    expect(vm.state.myFullCall, 'BG7LZG-9');
    expect(vm.state.packetsRx, 12);

    hfNow = const HfNow(
      sfi: '150',
      sunspots: '110',
      aIndex: '7',
      kIndex: '2',
      xray: 'B1.0',
      solarWind: '400',
      geomag: 'Quiet',
      noise: 'S0',
      muf: '28',
      bands: <HfBand>[],
      updated: 'now',
    );
    hfVersion.value++;
    expect(vm.state.hf?.sfi, '150');

    vm.setClockMode(const ClockModeConfig(layout: ClockLayout.minimal));
    expect(vm.state.config.layout, ClockLayout.minimal);

    vm.dispose();
    repo.packetsRx = 99;
    repo.publish();
    expect(vm.state.packetsRx, 12);

    hfVersion.dispose();
    repo.dispose();
  });

  testWidgets('ClockModePage 接收 viewModel 渲染并切换布局', (tester) async {
    final repo = _FakeClockModeRepository();
    final vm = ClockModeViewModel(repo: repo);
    addTearDown(vm.dispose);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_app(ClockModePage(viewModel: vm)));
    await tester.pump();

    expect(find.byType(ClockModePage), findsOneWidget);
    expect(find.text('BG7LZG-9'), findsOneWidget);
  });
}
