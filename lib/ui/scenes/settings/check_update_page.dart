import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/device_abi.dart';
import '../backup/backup_page.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/services/update_downloader_host.dart';
import '../../../domain/system/update_service.dart';
import '../../../model/app_info.dart';
import '../../../model/log_entry.dart';
import '../../../data/network/pinned_http.dart';
import '../../theme/theme.dart';



import '../../../utils/update_notes.dart';
import '../../../model/update_packages.dart';
import '../../widgets/settings_widgets.dart';
import '../../../utils/version_compare.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/app_surface.dart';
import '../../../model/update_channel.dart';
import '../../../data/platform/update_downloader.dart';
import '../../../data/platform/update_installer.dart';

class _Pkg {
  final String name;
  final int size;
  final String? path;

  const _Pkg(this.name, this.size, [this.path]);

  String get tag {
    final m = RegExp(r'[Vv]?(\d[\d._a-z]*)').firstMatch(name);
    return m?.group(1) ?? '';
  }
}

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
  String assetNameFor(bool isWindows) {
    final a = assetFor(isWindows);
    if (a != null) return (a['name'] ?? '').toString();
    return isWindows ? 'Windows 安装包' : 'APK 安装包';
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

class CheckUpdatePage extends StatefulWidget {
  const CheckUpdatePage({super.key});
  @override
  State<CheckUpdatePage> createState() => _CheckUpdatePageState();
}

class _CheckUpdatePageState extends State<CheckUpdatePage>
    with SingleTickerProviderStateMixin {
  static const _repoOwner = 'DarionDong';
  static const _repoName = 'APRSLocus';

  late final AnimationController _sheen;

  late final UpdateService _service;
  late final LogRepository _logs;
  late final UpdateDownloaderHost _downloadHost;

  String get _apiBase => _service.updateChannelBase;

  bool _checking = false;
  bool _hasError = false;
  String _errorMsg = '';
  _ReleaseInfo? _latest;
  List<_ReleaseInfo> _allReleases = [];
  bool _isNewer = false;
  bool _latestHasAsset = false;
  bool _moreOpen = false;

  final _dl = UpdateDownloader.instance;

  String? get _downloadingTag => _dl.running ? _dl.tag : null;
  double get _progress => _dl.progress;
  String get _dlStatus => _dl.statusText;
  bool get _dlError => _dl.error != null;

  _Pkg? _pkg;

  int _doneSeqSeen = 0;

  List<_Pkg> _localPackages = [];

  String? get _downloadedTag => _pkg?.tag;

  String? _sig;

  String? _sigFor;

  static bool _sameVersion(String? a, String? b) {
    if (a == null || b == null) return false;
    String norm(String s) => s.trim().replaceAll(RegExp('^[vV]'), '');
    final na = norm(a);
    return na.isNotEmpty && na == norm(b);
  }

  bool get _alreadyDownloadedLatest =>
      _pkg != null &&
      _downloadingTag == null &&
      _sameVersion(_downloadedTag, _latest?.tagName);

  @override
  void initState() {
    super.initState();
    _service = context.read<UpdateService>();
    _logs = context.read<LogRepository>();
    _downloadHost = context.read<UpdateDownloaderHost>();
    _sheen = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
    _check();
    unawaited(_scanPackages());
    unawaited(_service.refreshUpdateChannels());
    _dl.bind(_downloadHost);
    _doneSeqSeen = _dl.doneSeq;
    _dl.addListener(_onDownloadTick);
    if (_dl.doneTag != null) _dl.clearDoneNotice();
  }

  @override
  void dispose() {
    _dl.removeListener(_onDownloadTick);
    _sheen.dispose();
    super.dispose();
  }

  void _onDownloadTick() {
    if (!mounted) return;
    final done = _dl.doneSeq;
    if (done != _doneSeqSeen) {
      _doneSeqSeen = done;
      unawaited(_afterDownload());
      return;
    }
    setState(() {});
  }

  Future<void> _afterDownload() async {
    await _scanPackages();
    if (!mounted) return;
    final p = _pkg;
    if (p == null) return;
    if (defaultTargetPlatform == TargetPlatform.windows) {
      _showWinDialog(p);
    } else {
      _showInstallDialog(p);
    }
  }

  Future<void> _scanPackages() async {
    final list = <_Pkg>[];
    try {
      if (UpdateInstaller.isAndroid) {
        for (final r in await UpdateInstaller.packages()) {
          list.add(_Pkg(r.key, r.value));
        }
        final p = _service.updatePkgPath;
        if (p.isNotEmpty) {
          final f = File(p);
          if (f.existsSync() &&
              !list.any((x) => x.name == f.uri.pathSegments.last)) {
            list.add(_Pkg(f.uri.pathSegments.last, f.lengthSync(), p));
          }
        }
      } else {
        final dir = await _downloadDir();
        for (final f in dir.listSync().whereType<File>()) {
          final n = f.uri.pathSegments.last;
          if (n.toLowerCase().endsWith('.exe') && n.startsWith('APRSLocus')) {
            list.add(_Pkg(n, f.lengthSync(), f.path));
          }
        }
      }
    } catch (_) {}
    list.sort((a, b) {
      if (a.tag.isEmpty && b.tag.isEmpty) return b.name.compareTo(a.name);
      if (a.tag.isEmpty) return 1;
      if (b.tag.isEmpty) return -1;
      return compareVersions(b.tag, a.tag);
    });
    _localPackages = list;
    _pkg = list.isEmpty ? null : list.first;
    if (mounted) setState(() {});
    unawaited(_checkSignature());
  }

  Future<void> _checkSignature() async {
    final p = _pkg;
    if (p == null || !UpdateInstaller.isAndroid) {
      if (mounted && _sig != null) setState(() => _sig = null);
      return;
    }
    if (_sigFor == p.name && _sig != null && _sig != 'checking') return;
    final name = p.name;
    _sigFor = name;
    if (mounted) setState(() => _sig = 'checking');
    final path = p.path;
    String state;
    if (path != null && path.isNotEmpty) {
      state = switch (await UpdateInstaller.verify(path)) {
        ApkTrust.ok => 'ok',
        ApkTrust.mismatch => 'mismatch',
        ApkTrust.unknown || ApkTrust.skip => 'unreadable',
      };
    } else {
      state = switch (await UpdateInstaller.verifyDownloads(name)) {
        'ok' => 'ok',
        'sig-mismatch' => 'mismatch',
        _ => 'unreadable',
      };
    }
    _logs.logLine(
      state == 'ok' ? LogLevel.info : LogLevel.warn,
      '更新校验',
      state == 'ok' ? '签名与本机一致' : '签名没对上：$state',
    );
    if (!mounted || _pkg?.name != name) return;
    setState(() => _sig = state);
  }

  Future<Directory> _downloadDir() async {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      final docs = await getDownloadsDirectory();
      if (docs != null) return docs;
      final tmp = await getTemporaryDirectory();
      return tmp;
    }
    final tmp = await getTemporaryDirectory();
    return Directory('${tmp.path}/update_dl');
  }

  void _switchChannel() {
    final st = _service;
    final channels = st.updateChannels.channels;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                        st.setUpdateChannel(channels[i].id);
                        Navigator.pop(context);
                        _check();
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

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _hasError = false;
      _errorMsg = '';
    });
    try {
      final url = '$_apiBase/$_repoOwner/$_repoName/releases';
      final client = HttpClient(context: pinnedContextFor(url))
        ..connectionTimeout = const Duration(seconds: 15);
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
      client.close();

      if (resp.statusCode != 200) {
        throw Exception(S.of(context).serverReturned(resp.statusCode));
      }

      final data = jsonDecode(body);
      if (data is! List) throw Exception(S.of(context).invalidResponseData);

      List<_ReleaseInfo> releases = [];
      for (final r in data) {
        if (r is! Map) continue;
        final tag = (r['tag_name'] ?? '').toString().replaceFirst(
          RegExp(r'^[Vv]'),
          '',
        );
        releases.add(
          _ReleaseInfo(
            tagName: tag,
            name: (r['name'] ?? (r['tag_name'] ?? '')).toString(),
            body: (r['body'] ?? '').toString(),
            prerelease: r['prerelease'] == true,
            assets: (r['assets'] as List? ?? [])
                .whereType<Map>()
                .cast<Map<String, dynamic>>()
                .toList(),
          ),
        );
      }
      if (releases.isEmpty) throw Exception(S.of(context).noVersionsFound);

      final formal = releases.where((r) => !r.prerelease).toList();
      final pool = formal.isNotEmpty ? formal : releases;
      pool.sort((a, b) => _cmpVersion(b.tagName, a.tagName));

      _latest = pool.first;
      _allReleases = List.of(pool);
      _isNewer = _cmpVersion(_latest!.tagName, AppInfo.version) > 0;
      final isWin = defaultTargetPlatform == TargetPlatform.windows;
      _latestHasAsset = _latest!.assetUrlFor(isWin) != null;

      setState(() {
        _checking = false;
      });
    } catch (e) {
      setState(() {
        _checking = false;
        _hasError = true;
        _errorMsg = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  int _cmpVersion(String a, String b) {
    final sa = a.replaceAll(RegExp('^v'), '').split(RegExp(r'[._-]'));
    final sb = b.replaceAll(RegExp('^v'), '').split(RegExp(r'[._-]'));
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    final len = sa.length > sb.length ? sa.length : sb.length;
    for (var i = 0; i < len; i++) {
      final hasA = i < sa.length;
      final hasB = i < sb.length;
      if (!hasA && hasB) return -1;
      if (hasA && !hasB) return 1;
      final x = sa[i];
      final y = sb[i];
      final xv = int.tryParse(x);
      final yv = int.tryParse(y);
      if (xv != null && yv != null) {
        if (xv != yv) return xv - yv;
      } else if (xv != null && yv == null) {
        return 1;
      } else if (xv == null && yv != null) {
        return -1;
      } else {
        final xl = x.isNotEmpty ? letters.indexOf(x[0]) : -1;
        final yl = y.isNotEmpty ? letters.indexOf(y[0]) : -1;
        if (xl != yl) return xl - yl;
      }
    }
    return 0;
  }

  Future<void> _download([_ReleaseInfo? target]) async {
    final rel = target ?? _latest;
    if (rel == null) return;
    final isWin = defaultTargetPlatform == TargetPlatform.windows;
    final url = rel.assetUrlFor(isWin);
    if (url == null) {
      _showSnack(
        isWin ? S.of(context).noWindowsInstaller : S.of(context).noApkInstaller,
      );
      return;
    }
    if (_dl.running) {
      _showSnack(S.of(context).downloadAlreadyRunning);
      return;
    }
    final tag = rel.tagName;
    final ver = tag.replaceAll(RegExp('^v'), '');
    final fileName = isWin ? 'APRSLocus_$ver.exe' : 'APRSLocus_$ver.apk';
    unawaited(_dl.start(
      url: url,
      fileName: fileName,
      versionTag: tag,
      dirProvider: _downloadDir,
      notes: updateNotesSummary(rel.body),
    ));
  }

  void _showInstallDialog(_Pkg p) {
    if (_sig == 'mismatch') {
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

  String _shownPath(_Pkg p) {
    final path = p.path;
    if (path != null) return path;
    return 'Download/${p.name}';
  }

  void _showWinDialog(_Pkg p) {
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

  Future<void> _installPkg(_Pkg p) async {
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
    } catch (_) {}
  }

  void _openFolder(String path) {
    try {
      Process.run('explorer', ['/select,', path]);
    } catch (_) {}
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

  @override
  Widget build(BuildContext context) {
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
              onPressed: _allReleases.isEmpty ? null : _showAllChangelog,
              icon: Icon(
                Icons.article_outlined,
                color: _allReleases.isEmpty ? C.greyLight : C.blue,
              ),
            ),
            IconButton(
              tooltip: _service.updateChannelName,
              onPressed: _switchChannel,
              icon: Icon(
                _channelIcon(_service.updateChannelNow?.icon ?? ''),
                color: C.blue,
              ),
            ),
            IconButton(
              tooltip: S.of(context).recheck,
              onPressed: _checking ? null : _check,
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
          _versionCard(isWin),
          const SizedBox(height: 16),
          ..._buildStatusArea(isWin),
          const SizedBox(height: 16),
          if (_pkg != null && _downloadingTag == null)
            _downloadedCard(isWin),
          if (_allReleases.length > 1) ...[
            const SizedBox(height: 16),
            _moreVersionsCard(isWin),
          ],
          const SizedBox(height: 16),
          _packagePrefsCard(),
        ],
      ),
    );
  }

  Widget _packagePrefsCard() {
    final st = _service;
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
          onChanged: (v) => setState(() => st.setUpdatePkgAction(v)),
        ),
      ],
    );
  }

  Widget _versionCard(bool isWin) {
    final hasUpdate = !_hasError && !_checking && _isNewer;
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
                            if (_latest != null && !_checking && !_hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  _isNewer
                                      ? S
                                            .of(context)
                                            .newVersionTitle(_latest!.tagName)
                                      : S
                                            .of(context)
                                            .repoLatestTitle(_latest!.tagName),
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
                      _heroStatus(),
                    ],
                  ),
                  if (_alreadyDownloadedLatest) ...[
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
                          final p = _pkg;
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
                  if (_isNewer &&
                      !_checking &&
                      !_hasError &&
                      _downloadingTag == null &&
                      !_alreadyDownloadedLatest) ...[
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
                        onPressed: () => _download(),
                        icon: const Icon(Icons.download_rounded, size: 19),
                        label: Text(
                          S.of(context).downloadNow,
                          style: ts(14, w: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                  if (_downloadingTag != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: _progress,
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
                          '${(_progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                          style: ts(14, c: Colors.white, w: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (hasUpdate || _checking)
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
            if (_checking)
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

  Widget _heroStatus() {
    Widget child;
    if (_checking) {
      child = const SizedBox(
        key: ValueKey('checking'),
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
      );
    } else if (_hasError) {
      child = const Icon(
        Icons.warning_amber_rounded,
        key: ValueKey('error'),
        color: Colors.white,
        size: 28,
      );
    } else if (_isNewer) {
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

  List<Widget> _buildStatusArea(bool isWin) {
    if (_checking) {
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
              SizedBox(height: 14),
              Text(
                S.of(context).checkingLatest,
                style: TextStyle(fontSize: 13, color: C.grey),
              ),
              SizedBox(height: 4),
              Text(
                switch (_service.updateChannelId) {
                  'github' => S.of(context).connectingGitHub,
                  'gitcode' => S.of(context).connectingGitCode,
                  'aliyun' || 'aliyun_hk' => S.of(context).connectingAliyun,
                  _ => S.of(context)
                      .connectingChannel(_service.updateChannelName),
                },
                style: TextStyle(fontSize: 11, color: C.greyLight),
              ),
            ],
          ),
        ),
      ];
    }

    if (_hasError) {
      return [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: cardDeco(),
          child: Column(
            children: [
              Icon(Icons.cloud_off_rounded, color: C.red, size: 40),
              SizedBox(height: 12),
              Text(
                S.of(context).updateFailed,
                style: ts(16, w: FontWeight.w700),
              ),
              SizedBox(height: 8),
              Text(
                _errorMsg,
                textAlign: TextAlign.center,
                style: ts(12, c: C.grey, h: 1.5),
              ),
              SizedBox(height: 16),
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
                    onPressed: _check,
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

    if (_latest == null) return [SizedBox()];

    if (!_isNewer) {
      final release = _latest!;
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
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).latestVersion,
                          style: ts(13, w: FontWeight.w700),
                        ),
                        SizedBox(height: 2),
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
              SizedBox(height: 16),
              if (_hasPackage(release, isWin)) ...[
                _packageLine(release, isWin),
                SizedBox(height: 16),
              ],
              Row(
                children: [
                  Icon(Icons.notes_rounded, size: 14, color: C.greyLight),
                  SizedBox(width: 4),
                  Text(
                    S.of(context).releaseNotes,
                    style: ts(12, c: C.grey, w: FontWeight.w700),
                  ),
                  Spacer(),
                  Text(
                    'v${release.tagName}',
                    style: ts(12, c: C.slate, w: FontWeight.w700),
                  ),
                ],
              ),
              SizedBox(height: 8),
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
              SizedBox(height: 16),
              if (_downloadingTag != null && _downloadingTag == release.tagName)
                _progressCard()
              else if (_dlError)
                _retryDownloadCard()
              else if (_pkg == null && !_latestHasAsset)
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
              else if (_pkg == null)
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
                    onPressed: _download,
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

    final release = _latest!;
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
                      SizedBox(height: 2),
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
                      SizedBox(width: 4),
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
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.sd_storage_rounded, size: 14, color: C.greyLight),
                  SizedBox(width: 4),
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
              SizedBox(height: 16),
              _packageLine(release, isWin),
            ],
            if (release.body.trim().isNotEmpty) ...[
              SizedBox(height: 14),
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
                        SizedBox(width: 4),
                        Text(
                          S.of(context).updateContents,
                          style: ts(12, c: C.grey, w: FontWeight.w700),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    _CollapsibleNotes(release.body.trim()),
                  ],
                ),
              ),
            ],
            SizedBox(height: 18),
            if (_downloadingTag != null && _downloadingTag == release.tagName)
              _progressCard()
            else if (_dlError)
              _retryDownloadCard()
            else if (_pkg == null && !_latestHasAsset)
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

  Widget _progressCard() {
    return Column(
      children: [
        Text(_dlStatus, style: ts(12, c: C.grey)),
        SizedBox(height: 8),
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
              onTap: () => _dl.cancel(),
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

  Widget _retryDownloadCard() {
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
            _dlStatus,
            style: ts(12, c: C.red, w: FontWeight.w600),
          ),
        ),
        SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: _download,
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
        SizedBox(width: 4),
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

  IconData get _sigIcon => switch (_sig) {
        'ok' => Icons.verified_user_outlined,
        'mismatch' => Icons.gpp_bad_outlined,
        'checking' => Icons.hourglass_empty_rounded,
        _ => Icons.help_outline_rounded,
      };

  Color get _sigColor => switch (_sig) {
        'ok' => C.green,
        'mismatch' => C.red,
        _ => C.grey,
      };

  String get _sigLabel => switch (_sig) {
        'ok' => S.of(context).updatePkgSigOk,
        'mismatch' => S.of(context).updatePkgSigMismatch,
        'checking' => S.of(context).updatePkgSigChecking,
        _ => S.of(context).updatePkgSigUnchecked,
      };

  Widget _downloadedCard(bool isWin) {
    final p = _pkg!;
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
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context).alreadyDownloaded,
                      style: ts(13, w: FontWeight.w700),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'v${p.tag} · ${_fmtSize(p.size)}',
                      style: ts(11, c: C.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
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
            SizedBox(height: 8),
            InkWell(
              onTap: _sig == 'checking'
                  ? null
                  : () {
                      _sigFor = null;
                      _sig = null;
                      unawaited(_checkSignature());
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    if (_sig == 'checking')
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 1.6),
                      )
                    else
                      Icon(_sigIcon, size: 13, color: _sigColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(_sigLabel, style: ts(11, c: _sigColor)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: 12),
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
            SizedBox(height: 10),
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
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: C.blue),
              onPressed: _download,
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: Text(
                S.of(context).downloadAgain,
                style: ts(13, w: FontWeight.w700),
              ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: C.red),
              onPressed: () => _deletePkg(p),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: Text(
                S.of(context).deletePackage,
                style: ts(13, w: FontWeight.w700),
              ),
            ),
          ),
          if (_localPackages.length > 1) ...[
            SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: C.red),
                onPressed: _deleteAllPackages,
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: Text(
                  S
                      .of(context)
                      .deleteAllPackagesWithCount(_localPackages.length),
                  style: ts(13, w: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _deletePkg(_Pkg p) {
    _confirmDelete(
      title: S.of(context).deletePackage,
      message: S.of(context).deletePackageConfirm(p.name),
      onConfirm: () async {
        var ok = false;
        if (UpdateInstaller.isAndroid) {
          ok = await UpdateInstaller.remove(p.name);
        }
        final path = p.path;
        if (path != null) {
          try {
            final f = File(path);
            if (f.existsSync()) {
              f.deleteSync();
              ok = true;
            }
          } catch (_) {}
        }
        if (_service.updatePkgName == p.name ||
            (path != null && _service.updatePkgPath == path)) {
          _service.forgetUpdatePackage();
        }
        await _scanPackages();
        if (mounted) _showSnack(S.of(context).packageDeleted);
      },
    );
  }

  void _deleteAllPackages() {
    if (_localPackages.isEmpty) return;
    var total = 0;
    for (final p in _localPackages) {
      total += p.size;
    }
    _confirmDelete(
      title: S.of(context).deleteAllPackages,
      message: S.of(context).deleteAllPackagesConfirm(
        _localPackages.length,
        _fmtSize(total),
      ),
      onConfirm: () async {
        for (final p in _localPackages) {
          if (UpdateInstaller.isAndroid) {
            await UpdateInstaller.remove(p.name);
          }
          final path = p.path;
          if (path != null) {
            try {
              final f = File(path);
              if (f.existsSync()) f.deleteSync();
            } catch (_) {}
          }
        }
        _service.forgetUpdatePackage();
        setState(() {
          _localPackages = [];
          _pkg = null;
        });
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

  Widget _moreVersionsCard(bool isWin) {
    final history = _isNewer ? _allReleases : _allReleases.skip(1).toList();
    if (history.isEmpty) return SizedBox();

    return Container(
      decoration: cardDeco(),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _moreOpen = !_moreOpen),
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
                  SizedBox(width: 10),
                  Text(
                    S.of(context).historyVersions,
                    style: ts(13, w: FontWeight.w700),
                  ),
                  SizedBox(width: 6),
                  Text(
                    S.of(context).versionCount(history.length),
                    style: ts(11, c: C.grey),
                  ),
                  Spacer(),
                  AnimatedRotation(
                    turns: _moreOpen ? 0.5 : 0,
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
          if (_moreOpen) ...history.map((rel) => _versionRow(isWin, rel)),
        ],
      ),
    );
  }

  Widget _versionRow(bool isWin, _ReleaseInfo rel) {
    final isCurrent = rel.tagName == AppInfo.version;
    final tag = rel.tagName;
    final size = rel.assetSizeFor(isWin);
    final hasAsset = rel.assetUrlFor(isWin) != null;
    final busy = _downloadingTag == tag;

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
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        S
                            .of(context)
                            .downloadProgress(
                              (_progress * 100)
                                  .clamp(0, 100)
                                  .toStringAsFixed(0),
                            ),
                        style: ts(11, c: C.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 6,
                    backgroundColor: C.greyBg,
                    color: C.blue,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  _dlStatus.isNotEmpty
                      ? _dlStatus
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
                            SizedBox(width: 6),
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
                        SizedBox(height: 2),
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
                      onPressed: () => _download(rel),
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
            Spacer(),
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

  void _showAllChangelog() {
    if (_allReleases.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.82,
        child: Container(
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                    for (final rel in _allReleases) ...[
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
