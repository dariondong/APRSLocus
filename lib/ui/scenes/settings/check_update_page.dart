import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../data/network/pinned_http.dart';
import '../../../data/platform/device_abi.dart';
import '../../../data/platform/update_downloader.dart';
import '../../../data/platform/update_installer.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/services/update_downloader_host.dart';
import '../../../domain/system/update_service.dart';
import '../../../model/app_info.dart';
import '../../../model/update_channel.dart';
import '../../../model/update_packages.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../backup/backup_page.dart';
import 'check_update_view_model.dart';

class _ReleaseInfo {
  final String tagName;
  final String name;
  final String body;
  final bool prerelease;
  final List<Map<String, dynamic>> assets;

  _ReleaseInfo({
    required this.tagName,
    required this.name,
    required this.body,
    required this.prerelease,
    required this.assets,
  });

  factory _ReleaseInfo.fromItem(UpdateReleaseItem item) => _ReleaseInfo(
        tagName: item.tagName,
        name: item.name,
        body: item.body,
        prerelease: item.prerelease,
        assets: item.assets,
      );

  Map<String, dynamic>? assetFor(bool isWindows) {
    if (isWindows) {
      const exts = ['.exe', '.zip', '.msi'];
      for (final ext in exts) {
        for (final a in assets) {
          final n = (a['name'] ?? '').toString().toLowerCase();
          if (n.endsWith(ext)) return a;
        }
      }
      return null;
    }
    return pickUpdateAssetFor(assets, deviceAbi());
  }

  int assetSizeFor(bool isWindows) {
    final a = assetFor(isWindows);
    return a == null ? 0 : sizeOf(a);
  }

  String? assetUrlFor(bool isWindows) {
    final a = assetFor(isWindows);
    if (a == null) return null;
    return urlOf(a);
  }

  static String? urlOf(Map<String, dynamic> a) {
    for (final k in const ['browser_download_url', 'download_url', 'url']) {
      final v = a[k]?.toString();
      if (v != null && v.isNotEmpty && !v.endsWith('{?path}')) return v;
    }
    return null;
  }

  static int sizeOf(Map<String, dynamic> a) {
    final s = a['size'];
    return s is num ? s.toInt() : 0;
  }
}

class _CollapsibleNotes extends StatefulWidget {
  final String text;
  const _CollapsibleNotes(this.text);

  static const int collapsedLines = 8;

  @override
  State<_CollapsibleNotes> createState() => _CollapsibleNotesState();
}

class _CollapsibleNotesState extends State<_CollapsibleNotes> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final lines = widget.text.split('\n');
    final long = lines.length > _CollapsibleNotes.collapsedLines;
    final shown = (!_open && long)
        ? lines.take(_CollapsibleNotes.collapsedLines).join('\n')
        : widget.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(shown, style: ts(13, c: C.slate, h: 1.7)),
        if (long)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _open ? s.collapseNotes : s.expandNotes,
                    style: ts(12, c: C.blue, w: FontWeight.w700),
                  ),
                  Icon(
                    _open
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 16,
                    color: C.blue,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class CheckUpdatePage extends StatelessWidget {
  final CheckUpdateViewModel? viewModel;

  const CheckUpdatePage({super.key, this.viewModel});

  static Future<Directory> _downloadDir() async {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      final docs = await getDownloadsDirectory();
      if (docs != null) return docs;
      final tmp = await getTemporaryDirectory();
      return tmp;
    }
    final tmp = await getTemporaryDirectory();
    return Directory('${tmp.path}/update_dl');
  }

  static Future<({int statusCode, String body})> _fetchReleases(
    String url,
  ) async {
    final client = HttpClient(context: pinnedContextFor(url))
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'APRSlocus/${AppInfo.version}',
      );
      final resp = await req.close().timeout(const Duration(seconds: 20));
      final body = await resp.transform(utf8.decoder).join();
      return (statusCode: resp.statusCode, body: body);
    } finally {
      client.close();
    }
  }

  static Future<List<UpdatePkgItem>> _scanPackages(
    String savedPkgPath,
  ) async {
    final list = <UpdatePkgItem>[];
    try {
      if (UpdateInstaller.isAndroid) {
        for (final r in await UpdateInstaller.packages()) {
          list.add(UpdatePkgItem(r.key, r.value));
        }
        if (savedPkgPath.isNotEmpty) {
          final f = File(savedPkgPath);
          if (f.existsSync() &&
              !list.any((x) => x.name == f.uri.pathSegments.last)) {
            list.add(
              UpdatePkgItem(f.uri.pathSegments.last, f.lengthSync(), savedPkgPath),
            );
          }
        }
      } else {
        final dir = await _downloadDir();
        for (final f in dir.listSync().whereType<File>()) {
          final n = f.uri.pathSegments.last;
          if (n.toLowerCase().endsWith('.exe') && n.startsWith('APRSLocus')) {
            list.add(UpdatePkgItem(n, f.lengthSync(), f.path));
          }
        }
      }
    } catch (_) {
      return list;
    }
    return list;
  }

  static Future<String> _verifySignature(UpdatePkgItem p) async {
    if (!UpdateInstaller.isAndroid) return 'unreadable';
    final path = p.path;
    if (path != null && path.isNotEmpty) {
      return switch (await UpdateInstaller.verify(path)) {
        ApkTrust.ok => 'ok',
        ApkTrust.mismatch => 'mismatch',
        ApkTrust.unknown || ApkTrust.skip => 'unreadable',
      };
    }
    return switch (await UpdateInstaller.verifyDownloads(p.name)) {
      'ok' => 'ok',
      'sig-mismatch' => 'mismatch',
      _ => 'unreadable',
    };
  }

  static Future<void> _removePackage(UpdatePkgItem p) async {
    if (UpdateInstaller.isAndroid) {
      await UpdateInstaller.remove(p.name);
    }
    final path = p.path;
    if (path != null) {
      try {
        final f = File(path);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<CheckUpdateViewModel>.value(
        value: vm,
        child: const _CheckUpdateView(),
      );
    }
    final dl = UpdateDownloader.instance;
    return ChangeNotifierProvider<CheckUpdateViewModel>(
      create: (ctx) => CheckUpdateViewModel(
        service: ctx.read<UpdateService>(),
        logs: ctx.read<LogRepository>(),
        downloadHost: ctx.read<UpdateDownloaderHost>(),
        fetchReleases: _fetchReleases,
        scanPackages: _scanPackages,
        verifySignature: _verifySignature,
        downloadListenable: dl,
        readDownload: () => UpdateDownloadSnapshot(
          running: dl.running,
          tag: dl.tag,
          progress: dl.progress,
          statusText: dl.statusText,
          error: dl.error,
          doneSeq: dl.doneSeq,
          doneTag: dl.doneTag,
        ),
        bindDownloadHost: dl.bind,
        startDownload: ({
          required url,
          required fileName,
          required versionTag,
          required notes,
        }) =>
            dl.start(
              url: url,
              fileName: fileName,
              versionTag: versionTag,
              dirProvider: _downloadDir,
              notes: notes,
            ),
        cancelDownload: dl.cancel,
        clearDoneNotice: dl.clearDoneNotice,
        removePackage: _removePackage,
      ),
      child: const _CheckUpdateView(),
    );
  }
}

class _CheckUpdateView extends StatefulWidget {
  const _CheckUpdateView();

  @override
  State<_CheckUpdateView> createState() => _CheckUpdateViewState();
}

class _CheckUpdateViewState extends State<_CheckUpdateView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheen;
  late final CheckUpdateViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<CheckUpdateViewModel>();
    _vm.onDownloadCompleted = _onDownloadCompleted;
    _sheen = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    if (_vm.onDownloadCompleted == _onDownloadCompleted) {
      _vm.onDownloadCompleted = null;
    }
    _sheen.dispose();
    super.dispose();
  }

  void _onDownloadCompleted() {
    if (!mounted) return;
    final p = _vm.state.pkg;
    if (p == null) return;
    if (defaultTargetPlatform == TargetPlatform.windows) {
      _showWinDialog(p);
    } else {
      _showInstallDialog(p);
    }
  }

  void _switchChannel(CheckUpdateViewModel vm, CheckUpdateState st) {
    final channels = st.channels;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context).updateChannel,
                    style: ts(16, w: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < channels.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _channelOption(
                      channels[i].name,
                      _channelSub(channels[i]),
                      st.updateChannelId == channels[i].id,
                      () {
                        Navigator.pop(context);
                        vm.setUpdateChannel(channels[i].id);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _channelIcon(String name) => switch (name) {
        'public' => Icons.public_rounded,
        'cloud' => Icons.cloud_rounded,
        'cloud_done' => Icons.cloud_done_rounded,
        _ => Icons.dns_rounded,
      };

  String _channelSub(UpdateChannel c) {
    final hint = switch (c.hint) {
      'qingling' => S.of(context).updateChannelQinglingHint,
      _ => '',
    };
    return hint.isEmpty ? c.displayHost : hint;
  }

  Widget _channelOption(
    String name,
    String api,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? C.blueBg : C.bgSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? C.blue : C.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: selected ? C.blue : C.greyLight,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: ts(
                      13,
                      w: selected ? FontWeight.w700 : FontWeight.w500,
                      c: selected ? C.blue : C.ink,
                    ),
                  ),
                  Text(api, style: ts(10, c: C.grey)),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_rounded, size: 18, color: C.blue),
          ],
        ),
      ),
    );
  }

  Future<void> _download(
    CheckUpdateViewModel vm,
    CheckUpdateState st, [
    UpdateReleaseItem? target,
  ]) async {
    final relItem = target ?? st.latest;
    if (relItem == null) return;
    final rel = _ReleaseInfo.fromItem(relItem);
    final isWin = defaultTargetPlatform == TargetPlatform.windows;
    final url = rel.assetUrlFor(isWin);
    if (url == null) {
      _showSnack(
        isWin ? S.of(context).noWindowsInstaller : S.of(context).noApkInstaller,
      );
      return;
    }
    if (st.downloadingTag != null) {
      _showSnack(S.of(context).downloadAlreadyRunning);
      return;
    }
    unawaited(vm.startDownload(
      release: relItem,
      url: url,
      isWindows: isWin,
    ));
  }

  void _showInstallDialog(UpdatePkgItem p) {
    if (_vm.state.signatureStatus == 'mismatch') {
      final s = S.of(context);
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: C.white,
          title: Text(s.updateSigMismatchTitle,
              style: ts(15, w: FontWeight.w700)),
          content: Text(s.updateSigMismatchHelp, style: ts(13, h: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.blue),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BackupPage(),
                  ),
                );
              },
              child: Text(s.updateSigGoBackup),
            ),
          ],
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(S.of(context).installApk),
        content: Text(
          S.of(context).androidInstallHelp(_shownPath(p)),
          style: ts(13, h: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () async {
              Navigator.pop(ctx);
              await _installPkg(p);
            },
            child: Text(S.of(context).install),
          ),
        ],
      ),
    );
  }

  String _shownPath(UpdatePkgItem p) {
    final path = p.path;
    if (path != null) return path;
    return 'Download/${p.name}';
  }

  void _showWinDialog(UpdatePkgItem p) {
    final path = p.path;
    if (path == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(S.of(context).downloadComplete),
        content: Text(
          S.of(context).windowsInstallHelp(path),
          style: ts(13, h: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _openFolder(path);
            },
            child: Text(S.of(context).openContainingFolder),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () {
              Navigator.pop(ctx);
              _runExe(path);
            },
            child: Text(S.of(context).runNow),
          ),
        ],
      ),
    );
  }

  void _runExe(String path) {
    try {
      Process.start(path, [], mode: ProcessStartMode.detachedWithStdio);
    } catch (_) {
      _showSnack(S.of(context).cannotRunInstaller);
    }
  }

  Future<void> _installPkg(UpdatePkgItem p) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      final path = p.path;
      if (path != null) _runExe(path);
      return;
    }
    try {
      final can = await UpdateInstaller.canRequestInstall();
      if (!mounted) return;
      if (!can) {
        _showInstallPermissionDialog();
        return;
      }
      final path = p.path;
      if (path != null) {
        final trust = await UpdateInstaller.verify(path);
        if (!mounted) return;
        if (trust != ApkTrust.ok) {
          _showSnack(S.of(context).updatePkgSigBad);
          return;
        }
        final ok = await UpdateInstaller.installPath(path);
        if (!mounted) return;
        if (!ok) _showSnack(S.of(context).cannotLaunchInstaller);
        return;
      }
      final r = await UpdateInstaller.installFromDownloads(p.name);
      if (!mounted) return;
      switch (r) {
        case 'ok':
          return;
        case 'sig-mismatch':
          _showSnack(S.of(context).updatePkgSigBad);
          break;
        case 'no-file':
          _showSnack(S.of(context).updatePkgNoFile);
          break;
        default:
          _showSnack(S.of(context).cannotLaunchInstaller);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnack(S.of(context).cannotOpenPackage(e.toString()));
    }
  }

  void _showInstallPermissionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(S.of(context).installPermissionTitle),
        content: Text(
          S.of(context).installPermissionDesc,
          style: ts(13, h: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () {
              Navigator.pop(ctx);
              _openInstallSettings();
            },
            child: Text(S.of(context).goSettings),
          ),
        ],
      ),
    );
  }

  void _openInstallSettings() {
    try {
      unawaited(UpdateInstaller.openInstallSettings());
    } catch (_) {
      return;
    }
  }

  void _openFolder(String path) {
    try {
      Process.run('explorer', ['/select,', path]);
    } catch (_) {
      return;
    }
  }

  String _fmtSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes B';
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _errorMessage(S s, CheckUpdateState st) => switch (st.errorKind) {
        CheckUpdateErrorKind.none => '',
        CheckUpdateErrorKind.httpStatus =>
          s.serverReturned(st.errorStatusCode ?? 0),
        CheckUpdateErrorKind.invalidResponse => s.invalidResponseData,
        CheckUpdateErrorKind.noVersions => s.noVersionsFound,
        CheckUpdateErrorKind.exception => st.errorDetail,
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CheckUpdateViewModel>();
    final st = vm.state;
    final isWin = defaultTargetPlatform == TargetPlatform.windows;
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          title: Text(S.of(context).checkUpdate),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: S.of(context).allChangelog,
              onPressed: st.allReleases.isEmpty
                  ? null
                  : () => _showAllChangelog(st),
              icon: Icon(
                Icons.article_outlined,
                color: st.allReleases.isEmpty ? C.greyLight : C.blue,
              ),
            ),
            IconButton(
              tooltip: st.updateChannelName,
              onPressed: () => _switchChannel(vm, st),
              icon: Icon(
                _channelIcon(st.updateChannelIcon),
                color: C.blue,
              ),
            ),
            IconButton(
              tooltip: S.of(context).recheck,
              onPressed: st.checking
                  ? null
                  : () => unawaited(vm.checkCommand.execute()),
              icon: Icon(Icons.refresh_rounded, color: C.blue),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).viewPadding.bottom,
        ),
        children: [
          _versionCard(vm, st, isWin),
          const SizedBox(height: 16),
          ..._buildStatusArea(vm, st, isWin),
          const SizedBox(height: 16),
          if (st.pkg != null && st.downloadingTag == null)
            _downloadedCard(vm, st, isWin),
          if (st.allReleases.length > 1) ...[
            const SizedBox(height: 16),
            _moreVersionsCard(vm, st, isWin),
          ],
          const SizedBox(height: 16),
          _packagePrefsCard(vm, st),
        ],
      ),
    );
  }

  Widget _packagePrefsCard(CheckUpdateViewModel vm, CheckUpdateState st) {
    return SettingsSectionCard(
      title: S.of(context).updatePkgAction,
      icon: Icons.inventory_2_outlined,
      color: C.blue,
      children: [
        SettingsChoice<String>(
          S.of(context).updatePkgAfterUpdate,
          value: st.updatePkgAction,
          options: UpdateService.updatePkgActions,
          labelOf: (v) => switch (v) {
            'delete' => S.of(context).updatePkgActionDelete,
            'keep' => S.of(context).updatePkgActionKeep,
            _ => S.of(context).updatePkgActionAsk,
          },
          onChanged: vm.setUpdatePkgAction,
        ),
      ],
    );
  }

  Widget _versionCard(
    CheckUpdateViewModel vm,
    CheckUpdateState st,
    bool isWin,
  ) {
    final hasUpdate = !st.hasError && !st.checking && st.isNewer;
    final gradient = hasUpdate
        ? const LinearGradient(
            colors: [Color(0xFFFF6B35), Color(0xFFD6450C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF0A5CFF), Color(0xFF003D99)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: hasUpdate ? const Color(0x33D6450C) : const Color(0x33003D99),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(gradient: gradient),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.system_update_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.of(context).currentVersion,
                              style: ts(
                                11,
                                c: Colors.white70,
                                w: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'v${AppInfo.version}',
                              style: ts(26, c: Colors.white, w: FontWeight.w800),
                            ),
                            if (st.latest != null &&
                                !st.checking &&
                                !st.hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  st.isNewer
                                      ? S
                                            .of(context)
                                            .newVersionTitle(st.latest!.tagName)
                                      : S
                                            .of(context)
                                            .repoLatestTitle(st.latest!.tagName),
                                  style: ts(
                                    12,
                                    c: Colors.white,
                                    w: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _heroStatus(st),
                    ],
                  ),
                  if (st.alreadyDownloadedLatest) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0A5CFF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final p = st.pkg;
                          if (p == null) return;
                          if (isWin) {
                            final path = p.path;
                            if (path != null) _runExe(path);
                          } else {
                            unawaited(_installPkg(p));
                          }
                        },
                        icon: const Icon(Icons.install_mobile_rounded, size: 19),
                        label: Text(
                          isWin
                              ? S.of(context).runInstaller
                              : S.of(context).installNow,
                          style: ts(14, w: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                  if (st.isNewer &&
                      !st.checking &&
                      !st.hasError &&
                      st.downloadingTag == null &&
                      !st.alreadyDownloadedLatest) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: hasUpdate
                              ? const Color(0xFFD6450C)
                              : const Color(0xFF0A5CFF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _download(vm, st),
                        icon: const Icon(Icons.download_rounded, size: 19),
                        label: Text(
                          S.of(context).downloadNow,
                          style: ts(14, w: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                  if (st.downloadingTag != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: st.progress,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.22,
                              ),
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${(st.progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                          style: ts(14, c: Colors.white, w: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (hasUpdate || st.checking)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _sheen,
                    builder: (context, _) => FractionallySizedBox(
                      widthFactor: 0.32,
                      alignment: Alignment(-2.2 + 4.4 * _sheen.value, 0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.18),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (st.checking)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _heroStatus(CheckUpdateState st) {
    Widget child;
    if (st.checking) {
      child = const SizedBox(
        key: ValueKey('checking'),
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
      );
    } else if (st.hasError) {
      child = const Icon(
        Icons.warning_amber_rounded,
        key: ValueKey('error'),
        color: Colors.white,
        size: 28,
      );
    } else if (st.isNewer) {
      child = const SizedBox.shrink(key: ValueKey('updateBlank'));
    } else {
      child = const Icon(
        Icons.check_rounded,
        key: ValueKey('ok'),
        color: Colors.white,
        size: 28,
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: child,
    );
  }

  List<Widget> _buildStatusArea(
    CheckUpdateViewModel vm,
    CheckUpdateState st,
    bool isWin,
  ) {
    if (st.checking) {
      return [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: cardDeco(),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    backgroundColor: C.greyBg,
                    color: C.blue,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                S.of(context).checkingLatest,
                style: TextStyle(fontSize: 13, color: C.grey),
              ),
              const SizedBox(height: 4),
              Text(
                switch (st.updateChannelId) {
                  'github' => S.of(context).connectingGitHub,
                  'gitcode' => S.of(context).connectingGitCode,
                  'aliyun' || 'aliyun_hk' => S.of(context).connectingAliyun,
                  _ => S.of(context).connectingChannel(st.updateChannelName),
                },
                style: TextStyle(fontSize: 11, color: C.greyLight),
              ),
            ],
          ),
        ),
      ];
    }

    if (st.hasError) {
      return [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: cardDeco(),
          child: Column(
            children: [
              Icon(Icons.cloud_off_rounded, color: C.red, size: 40),
              const SizedBox(height: 12),
              Text(
                S.of(context).updateFailed,
                style: ts(16, w: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage(S.of(context), st),
                textAlign: TextAlign.center,
                style: ts(12, c: C.grey, h: 1.5),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: C.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => unawaited(vm.checkCommand.execute()),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(S.of(context).recheck),
                  ),
                ],
              ),
            ],
          ),
        ),
      ];
    }

    if (st.latest == null) return [const SizedBox()];

    final releaseItem = st.latest!;
    final release = _ReleaseInfo.fromItem(releaseItem);
    final latestHasAsset = release.assetUrlFor(isWin) != null;

    if (!st.isNewer) {
      return [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: C.greenBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.verified_rounded,
                      color: C.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).latestVersion,
                          style: ts(13, w: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          S
                              .of(context)
                              .localRepoVersion(
                                AppInfo.version,
                                release.tagName,
                              ),
                          style: ts(11, c: C.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_hasPackage(release, isWin)) ...[
                _packageLine(release, isWin),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Icon(Icons.notes_rounded, size: 14, color: C.greyLight),
                  const SizedBox(width: 4),
                  Text(
                    S.of(context).releaseNotes,
                    style: ts(12, c: C.grey, w: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    'v${release.tagName}',
                    style: ts(12, c: C.slate, w: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.greyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _CollapsibleNotes(
                  release.body.trim().isNotEmpty
                      ? release.body.trim()
                      : S.of(context).noReleaseNotes,
                ),
              ),
              const SizedBox(height: 16),
              if (st.downloadingTag != null &&
                  st.downloadingTag == release.tagName)
                _progressCard(vm, st)
              else if (st.dlError)
                _retryDownloadCard(vm, st)
              else if (st.pkg == null && !latestHasAsset)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: C.greyBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    S
                        .of(context)
                        .noInstallerHistoryHint(isWin ? 'Windows' : 'APK'),
                    textAlign: TextAlign.center,
                    style: ts(12, c: C.grey),
                  ),
                )
              else if (st.pkg == null)
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _download(vm, st),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      S.of(context).downloadAgain,
                      style: ts(13, w: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ];
    }

    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).latestVersionLabel,
                        style: ts(11, c: C.grey, w: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v${release.tagName}',
                        style: ts(20, w: FontWeight.w800, c: C.red),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: C.redBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_upward_rounded, color: C.red, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'v${AppInfo.version} → v${release.tagName}',
                        style: ts(12, c: C.red, w: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (release.assetSizeFor(isWin) > 0) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.sd_storage_rounded, size: 14, color: C.greyLight),
                  const SizedBox(width: 4),
                  Text(
                    S
                        .of(context)
                        .packageSize(
                          isWin ? 'Windows' : 'APK',
                          _fmtSize(release.assetSizeFor(isWin)),
                        ),
                    style: ts(12, c: C.grey),
                  ),
                ],
              ),
            ],
            if (_hasPackage(release, isWin)) ...[
              const SizedBox(height: 16),
              _packageLine(release, isWin),
            ],
            if (release.body.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.greyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.notes_rounded, size: 14, color: C.greyLight),
                        const SizedBox(width: 4),
                        Text(
                          S.of(context).updateContents,
                          style: ts(12, c: C.grey, w: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _CollapsibleNotes(release.body.trim()),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (st.downloadingTag != null && st.downloadingTag == release.tagName)
              _progressCard(vm, st)
            else if (st.dlError)
              _retryDownloadCard(vm, st)
            else if (st.pkg == null && !latestHasAsset)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: C.greyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  S
                      .of(context)
                      .noInstallerHistoryHint(isWin ? 'Windows' : 'APK'),
                  textAlign: TextAlign.center,
                  style: ts(12, c: C.grey),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _progressCard(CheckUpdateViewModel vm, CheckUpdateState st) {
    return Column(
      children: [
        Text(st.dlStatus, style: ts(12, c: C.grey)),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.cloud_download_outlined, size: 13, color: C.green),
            const SizedBox(width: 5),
            Expanded(
              child: Text(S.of(context).downloadBackgroundHint,
                  style: ts(10.5, c: C.green, h: 1.4)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: vm.cancelDownload,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: C.redBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(S.of(context).downloadCancel,
                    style: ts(10.5, c: C.red, w: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _retryDownloadCard(CheckUpdateViewModel vm, CheckUpdateState st) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: C.redBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            st.dlStatus,
            style: ts(12, c: C.red, w: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () => _download(vm, st),
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(
              S.of(context).redownload,
              style: ts(13, w: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  bool _hasPackage(_ReleaseInfo r, bool isWin) => r.assetFor(isWin) != null;

  Widget _packageLine(_ReleaseInfo release, bool isWin) {
    final a = release.assetFor(isWin);
    if (a == null) return const SizedBox.shrink();
    final name = (a['name'] ?? '').toString();
    final abi = isWin ? '' : ' · ${abiLabelOfAssetName(name)}';
    return Row(
      children: [
        Icon(Icons.inventory_2_outlined, size: 13, color: C.greyLight),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '$name$abi',
            style: ts(10.5, c: C.greyLight),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  IconData _sigIcon(String? sig) => switch (sig) {
        'ok' => Icons.verified_user_outlined,
        'mismatch' => Icons.gpp_bad_outlined,
        'checking' => Icons.hourglass_empty_rounded,
        _ => Icons.help_outline_rounded,
      };

  Color _sigColor(String? sig) => switch (sig) {
        'ok' => C.green,
        'mismatch' => C.red,
        _ => C.grey,
      };

  String _sigLabel(String? sig) => switch (sig) {
        'ok' => S.of(context).updatePkgSigOk,
        'mismatch' => S.of(context).updatePkgSigMismatch,
        'checking' => S.of(context).updatePkgSigChecking,
        _ => S.of(context).updatePkgSigUnchecked,
      };

  Widget _downloadedCard(
    CheckUpdateViewModel vm,
    CheckUpdateState st,
    bool isWin,
  ) {
    final p = st.pkg!;
    final sig = st.signatureStatus;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: C.greenBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.download_done_rounded,
                  color: C.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context).alreadyDownloaded,
                      style: ts(13, w: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v${p.tag} · ${_fmtSize(p.size)}',
                      style: ts(11, c: C.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: C.greyBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _shownPath(p),
              style: ts(11, c: C.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!isWin) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: sig == 'checking'
                  ? null
                  : () => unawaited(vm.recheckSignature()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    if (sig == 'checking')
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 1.6),
                      )
                    else
                      Icon(_sigIcon(sig), size: 13, color: _sigColor(sig)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _sigLabel(sig),
                        style: ts(11, c: _sigColor(sig)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (!isWin)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: C.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _installPkg(p),
                    icon: const Icon(Icons.android_rounded, size: 18),
                    label: Text(S.of(context).installNow),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: C.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      final path = p.path;
                      if (path != null) _runExe(path);
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(S.of(context).runInstaller),
                  ),
                ),
              ],
            ),
          if (isWin) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: C.blue),
                onPressed: () {
                  final path = p.path;
                  if (path != null) _openFolder(path);
                },
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: Text(S.of(context).openContainingFolder),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: C.blue),
              onPressed: () => _download(vm, st),
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: Text(
                S.of(context).downloadAgain,
                style: ts(13, w: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: C.red),
              onPressed: () => _deletePkg(vm, p),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: Text(
                S.of(context).deletePackage,
                style: ts(13, w: FontWeight.w700),
              ),
            ),
          ),
          if (st.localPackages.length > 1) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: C.red),
                onPressed: () => _deleteAllPackages(vm, st),
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: Text(
                  S
                      .of(context)
                      .deleteAllPackagesWithCount(st.localPackages.length),
                  style: ts(13, w: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _deletePkg(CheckUpdateViewModel vm, UpdatePkgItem p) {
    _confirmDelete(
      title: S.of(context).deletePackage,
      message: S.of(context).deletePackageConfirm(p.name),
      onConfirm: () async {
        await vm.deletePackage(p);
        if (mounted) _showSnack(S.of(context).packageDeleted);
      },
    );
  }

  void _deleteAllPackages(CheckUpdateViewModel vm, CheckUpdateState st) {
    if (st.localPackages.isEmpty) return;
    var total = 0;
    for (final p in st.localPackages) {
      total += p.size;
    }
    _confirmDelete(
      title: S.of(context).deleteAllPackages,
      message: S.of(context).deleteAllPackagesConfirm(
            st.localPackages.length,
            _fmtSize(total),
          ),
      onConfirm: () async {
        await vm.deleteAllPackages();
        if (mounted) _showSnack(S.of(context).packageDeleted);
      },
    );
  }

  void _confirmDelete({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(title, style: ts(16, w: FontWeight.w700)),
        content: Text(message, style: ts(13, h: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            child: Text(S.of(context).confirmDelete, style: ts(13)),
          ),
        ],
      ),
    );
  }

  Widget _moreVersionsCard(
    CheckUpdateViewModel vm,
    CheckUpdateState st,
    bool isWin,
  ) {
    final history =
        st.isNewer ? st.allReleases : st.allReleases.skip(1).toList();
    if (history.isEmpty) return const SizedBox();

    return Container(
      decoration: cardDeco(),
      child: Column(
        children: [
          InkWell(
            onTap: vm.toggleMoreOpen,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: C.blueBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.history_rounded, color: C.blue, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    S.of(context).historyVersions,
                    style: ts(13, w: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    S.of(context).versionCount(history.length),
                    style: ts(11, c: C.grey),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: st.moreOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: C.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (st.moreOpen)
            ...history.map((rel) => _versionRow(vm, st, isWin, rel)),
        ],
      ),
    );
  }

  Widget _versionRow(
    CheckUpdateViewModel vm,
    CheckUpdateState st,
    bool isWin,
    UpdateReleaseItem relItem,
  ) {
    final rel = _ReleaseInfo.fromItem(relItem);
    final isCurrent = rel.tagName == AppInfo.version;
    final tag = rel.tagName;
    final size = rel.assetSizeFor(isWin);
    final hasAsset = rel.assetUrlFor(isWin) != null;
    final busy = st.downloadingTag == tag;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.greyBg, width: 1)),
      ),
      child: busy
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'v$tag',
                      style: ts(13, w: FontWeight.w700, c: C.blue),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        S
                            .of(context)
                            .downloadProgress(
                              (st.progress * 100)
                                  .clamp(0, 100)
                                  .toStringAsFixed(0),
                            ),
                        style: ts(11, c: C.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: st.progress,
                    minHeight: 6,
                    backgroundColor: C.greyBg,
                    color: C.blue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  st.dlStatus.isNotEmpty
                      ? st.dlStatus
                      : S.of(context).connectingEllipsis,
                  style: ts(10, c: C.greyLight),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'v$tag',
                            style: ts(
                              13,
                              w: FontWeight.w700,
                              c: isCurrent ? C.green : C.slate,
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: C.greenBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                S.of(context).current,
                                style: ts(10, c: C.green, w: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (size > 0) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${isWin ? 'Windows' : 'APK'} ${_fmtSize(size)}',
                          style: ts(11, c: C.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!hasAsset)
                  Text(S.of(context).noInstaller, style: ts(11, c: C.greyLight))
                else
                  SizedBox(
                    height: 32,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: C.blue),
                      onPressed: () => _download(vm, st, relItem),
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: Text(
                        S.of(context).download,
                        style: ts(12, w: FontWeight.w700),
                      ),
                    ),
                  ),
                if (rel.body.trim().isNotEmpty)
                  IconButton(
                    tooltip: S.of(context).viewChangelog,
                    icon: Icon(Icons.notes_rounded, size: 16, color: C.grey),
                    onPressed: () => _showReleaseLog(rel),
                  ),
              ],
            ),
    );
  }

  void _showReleaseLog(_ReleaseInfo rel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Row(
          children: [
            Text(
              S.of(context).versionChangelog(rel.tagName),
              style: ts(16, w: FontWeight.w700),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(Icons.close_rounded, size: 18, color: C.grey),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            rel.body.trim().isNotEmpty
                ? rel.body.trim()
                : S.of(context).noReleaseNotes,
            style: ts(13, c: C.slate, h: 1.7),
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).gotIt),
          ),
        ],
      ),
    );
  }

  void _showAllChangelog(CheckUpdateState st) {
    if (st.allReleases.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.82,
        child: Container(
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 4),
                child: Row(
                  children: [
                    Icon(Icons.article_outlined, size: 20, color: C.blue),
                    const SizedBox(width: 8),
                    Text(
                      S.of(context).allChangelog,
                      style: ts(16, w: FontWeight.w800),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: C.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  children: [
                    for (final rel in st.allReleases) ...[
                      Row(
                        children: [
                          Text(
                            'v${rel.tagName}',
                            style: ts(13, c: C.blue, w: FontWeight.w800),
                          ),
                          if (rel.tagName == AppInfo.version) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: C.greenBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                S.of(context).current,
                                style: ts(10, c: C.green, w: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.greyBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          rel.body.trim().isNotEmpty
                              ? rel.body.trim()
                              : S.of(context).noReleaseNotes,
                          style: ts(12, c: C.slate, h: 1.6),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
