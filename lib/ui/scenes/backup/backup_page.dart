import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:shared_preferences/shared_preferences.dart';


import '../../../data/platform/backup_io.dart' if (dart.library.html) '../../../data/platform/backup_io_web.dart' as backup_io;
import '../../../data/platform/exit_app.dart';
import '../../widgets/settings_widgets.dart';
import 'package:provider/provider.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/system/cloud_sync_service.dart';
import '../../../model/app_info.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../../model/theme.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/backup.dart';
import '../../../data/sources/backup_store.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final Set<BackupCategory> _expCats = kBackupGroups.map((g) => g.id).toSet();

  final Set<BackupCategory> _impCats = {};

  bool _busy = false;
  String? _lastPath;

  bool _withThemeImages = true;

  int _trackDayCount = 0;

  Map<BackupCategory, int> _counts = const {};

  BackupData? _data;
  String _dataName = '';

  late final BackupRepository _repo;
  late final CloudSyncService _sync;

  @override
  void initState() {
    super.initState();
    _repo = context.read<BackupRepository>();
    _sync = context.read<CloudSyncService>();
    _refreshCounts();
  }

  Future<void> _refreshCounts() async {
    try {
      await _repo.persistNow();
      final p = await SharedPreferences.getInstance();
      final counts = backupCounts(
        snapshotFromPrefs(p),
        kBackupGroups.map((g) => g.id).toSet(),
      );
      var days = 0;
      try {
        days = (await backup_io.loadTrackDays()).length;
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _counts = counts;
        _trackDayCount = days;
      });
    } catch (_) {}
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  String _errText(S s, BackupErrorCode code) {
    switch (code) {
      case BackupErrorCode.notJson:
        return s.backupErrNotJson;
      case BackupErrorCode.notBackup:
        return s.backupErrNotBackup;
      case BackupErrorCode.schemaNewer:
        return s.backupErrSchemaNewer;
      case BackupErrorCode.empty:
        return s.backupErrEmpty;
    }
  }


  Future<void> _export({required bool toFile}) async {
    final s = S.of(context);
    if (_expCats.isEmpty) {
      _toast(s.backupNoSelection);
      return;
    }
    setState(() => _busy = true);
    String? json;
    String? path;
    try {
      await _repo.flushForBackup();
      final p = await SharedPreferences.getInstance();
      final snap = snapshotFromPrefs(p);
      if (_withThemeImages && _expCats.contains(BackupCategory.theme)) {
        final raw = snap[ThemeController.kPrefsKey];
        if (raw is String && raw.isNotEmpty) {
          final images = await ThemeController.instance.collectImagesForExport();
          if (images.isNotEmpty) snap[ThemeController.kPrefsKey] = attachImages(raw, images);
        }
      }
      var trackDays = const <String, Object?>{};
      if (_expCats.contains(BackupCategory.settings)) {
        try {
          trackDays = await backup_io.loadTrackDays();
        } catch (_) {}
      }
      json = buildBackupJson(
        snapshot: snap,
        categories: _expCats.toSet(),
        appVersion: AppInfo.version,
        platform: defaultTargetPlatform.name,
        trackDays: trackDays,
      );
      if (!toFile) {
        await Clipboard.setData(ClipboardData(text: json));
      } else {
        path = await backup_io.saveBackupFile(
          backupFileName(DateTime.now()),
          json,
        );
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _busy = false;
      _lastPath = path;
    });
    if (!toFile) {
      _toast(s.backupCopyDone);
      return;
    }
    if (path == null) {
      _toast(s.backupExportFailed);
      return;
    }
    await _showSavedDialog(s, path);
  }

  Future<void> _showSavedDialog(S s, String path) async {
    final act = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.backupExportDone, style: T.h2),
        content: Text(s.backupSavedTo(path), style: ts(12, c: C.slate, h: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'copy'),
            child: Text(S.of(ctx).adifCopyPath, style: ts(13, c: C.blue)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () => Navigator.pop(ctx, 'done'),
            child: Text(S.of(ctx).done, style: ts(13)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (act == 'copy') {
      await Clipboard.setData(ClipboardData(text: path));
      if (!mounted) return;
      _toast(s.adifPathCopied);
    }
  }


  Future<void> _pick() async {
    final s = S.of(context);
    if (_busy) return;
    setState(() => _busy = true);
    backup_io.BackupPickResult r;
    try {
      r = await backup_io.pickBackupFile();
    } catch (_) {
      r = const backup_io.BackupPickResult.fail(
        backup_io.BackupPickError.readFailed,
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final f = r.file;
    if (f == null) {
      switch (r.error) {
        case backup_io.BackupPickError.cancelled:
          return;
        case backup_io.BackupPickError.tooLarge:
          _toast(s.backupErrTooLarge);
          return;
        case backup_io.BackupPickError.unsupported:
          _toast(s.backupErrUnsupported);
          return;
        default:
          _toast(s.backupErrRead);
          return;
      }
    }
    _loadPicked(s, f.name, f.content);
  }

  Future<void> _paste() async {
    final s = S.of(context);
    Object? text;
    try {
      final d = await Clipboard.getData('text/plain');
      text = d?.text;
    } catch (_) {}
    if (!mounted) return;
    final t = (text ?? '').toString();
    if (t.trim().isEmpty) {
      _toast(s.backupPasteEmpty);
      return;
    }
    _loadPicked(s, 'clipboard', t);
  }

  void _loadPicked(S s, String name, String content) {
    try {
      final data = parseBackupJson(content);
      setState(() {
        _data = data;
        _dataName = name;
        _impCats
          ..clear()
          ..addAll(data.categories);
      });
    } on BackupException catch (e) {
      _toast(_errText(s, e.code));
    } catch (_) {
      _toast(s.backupErrRead);
    }
  }

  Future<void> _doImport() async {
    final s = S.of(context);
    final data = _data;
    if (data == null) return;
    final cats =
        _impCats.where((c) => data.groups.containsKey(c)).toSet();
    if (cats.isEmpty) {
      _toast(s.backupImportNothing);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.backupImportConfirmTitle, style: T.h2),
        content: Text(s.backupImportConfirm, style: ts(12, c: C.slate, h: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.orange),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.backupImportSelected, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    BackupApplyResult? res;
    var days = 0;
    try {
      res = await applyBackup(data, cats);
      if (cats.contains(BackupCategory.settings) && data.trackDays.isNotEmpty) {
        try {
          days = await backup_io.applyTrackDays(data.trackDays);
        } catch (_) {}
      }
      if (res.applied > 0 || days > 0) await _repo.reloadFromPrefs();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
    if (res == null) {
      _toast(s.backupErrRead);
      return;
    }
    await _refreshCounts();
    if (!mounted) return;
    setState(() {
      _data = null;
      _impCats.clear();
    });
    await _showImportedDialog(s, res, days);
  }

  Future<void> _showImportedDialog(S s, BackupApplyResult res, int days) async {
    final act = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final parts = <String>[s.backupImported(res.applied)];
        if (days > 0) parts.add(s.backupTracks(days));
        if (res.skipped > 0) parts.add(s.backupSkipped(res.skipped));
        parts.add(s.backupRestartHint);
        return AlertDialog(
          title: Text(s.backupRestartTitle, style: T.h2),
          content: Text(parts.join('\n\n'), style: ts(12, c: C.slate, h: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'later'),
              child: Text(s.backupLater, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.blue),
              onPressed: () => Navigator.pop(ctx, 'quit'),
              child: Text(s.backupRestartNow, style: ts(13)),
            ),
          ],
        );
      },
    );
    if (act == 'quit') await exitApplication();
  }


  Widget _catRow({
    required S s,
    required String title,
    required String desc,
    required int count,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: color,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(12, w: FontWeight.w600)),
                  Text(desc, style: ts(10, c: C.grey, h: 1.35)),
                ],
              ),
            ),
            if (count > 0)
              Text(s.backupItems(count), style: ts(10, c: C.grey)),
          ],
        ),
      ),
    );
  }

  Widget _tip(String text, Color color, IconData icon) => SettingsHint(
        text,
        color: color,
        icon: icon,
      );

  Widget _buttons({required S s, required bool toFile}) {
    final busy = _busy;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          if (toFile && !kIsWeb)
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: C.blue,
                  disabledBackgroundColor: C.greyBg,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: busy ? null : () => _export(toFile: true),
                icon: busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_alt_rounded, size: 16),
                label: Text(s.backupExportToFile, style: ts(12)),
              ),
            ),
          if (toFile && !kIsWeb) const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: BorderSide(color: C.blue.withValues(alpha: 0.4)),
              ),
              onPressed: busy ? null : () => _export(toFile: false),
              icon: Icon(Icons.copy_all_rounded, size: 16, color: C.blue),
              label: Text(
                s.backupCopyJson,
                style: ts(12, c: C.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _cloudUpload() async {
    final s = S.of(context);
    if (!_sync.syncReady) {
      _toast(s.syncNeedLogin);
      return;
    }
    if (_expCats.isEmpty) {
      _toast(s.backupNoSelection);
      return;
    }
    setState(() => _busy = true);
    String? json;
    try {
      await _repo.flushForBackup();
      final p = await SharedPreferences.getInstance();
      final snap = snapshotFromPrefs(p);
      if (_withThemeImages && _expCats.contains(BackupCategory.theme)) {
        final raw = snap[ThemeController.kPrefsKey];
        if (raw is String && raw.isNotEmpty) {
          final images = await ThemeController.instance.collectImagesForExport();
          if (images.isNotEmpty) {
            snap[ThemeController.kPrefsKey] = attachImages(raw, images);
          }
        }
      }
      json = buildBackupJson(
        snapshot: snap,
        categories: _expCats.toSet(),
        appVersion: AppInfo.version,
        platform: defaultTargetPlatform.name,
      );
    } catch (_) {}
    if (!mounted) return;
    if (json == null) {
      setState(() => _busy = false);
      _toast(s.backupExportFailed);
      return;
    }
    final code = await _sync.syncUploadBackup(json, defaultTargetPlatform.name);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(code.isEmpty ? s.backupCloudDone : '${s.backupCloudFailed}（$code）');
  }

  Future<void> _cloudRestore() async {
    final s = S.of(context);
    if (!_sync.syncReady) {
      _toast(s.syncNeedLogin);
      return;
    }
    setState(() => _busy = true);
    var list = const <Map<String, dynamic>>[];
    try {
      list = await _sync.syncApi.backups();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
    if (list.isEmpty) {
      _toast(s.backupCloudEmpty);
      return;
    }
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Row(
                  children: [
                    Text(s.backupCloudRestore,
                        style: ts(13, w: FontWeight.w700)),
                  ],
                ),
              ),
              for (final row in list)
                ListTile(
                  dense: true,
                  leading: Icon(Icons.cloud_download_rounded,
                      size: 18, color: C.purple),
                  title: Text(
                    _cloudLabel(row),
                    style: ts(13, w: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _cloudSize(row),
                    style: ts(11, c: C.slate),
                  ),
                  onTap: () => Navigator.pop(ctx, (row['id'] as String?) ?? ''),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (!mounted || pick == null || pick.isEmpty) return;
    setState(() => _busy = true);
    final text = await _sync.syncDownloadBackup(pick);
    if (!mounted) return;
    setState(() => _busy = false);
    if (text.startsWith('error:')) {
      _toast('${s.backupCloudFailed}（${text.substring(6)}）');
      return;
    }
    _loadPicked(s, 'cloud:$pick', text);
  }

  String _cloudLabel(Map<String, dynamic> row) {
    final label = (row['label'] as String?) ?? '';
    final created = (row['created'] as String?) ?? '';
    final stamp = DateTime.tryParse(created)?.toLocal();
    final when = stamp == null
        ? created
        : '${stamp.year}-${stamp.month.toString().padLeft(2, '0')}-'
            '${stamp.day.toString().padLeft(2, '0')} '
            '${stamp.hour.toString().padLeft(2, '0')}:'
            '${stamp.minute.toString().padLeft(2, '0')}';
    return label.isEmpty ? when : '$when · $label';
  }

  String _cloudSize(Map<String, dynamic> row) {
    final size = (row['size'] as num?)?.toInt() ?? 0;
    if (size <= 0) return '';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).round()} KB';
    return '${(size / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final syncReady = context.watch<CloudSyncService>().syncReady;
    final all = _expCats.length == kBackupGroups.length;
    return SettingsPageShell(
      guideId: 'backup',
      title: s.backupTitle,
      subtitle: s.backupSubtitle,
      icon: Icons.settings_backup_restore_rounded,
      color: C.purple,
      body: Column(
        children: [
          SettingsSectionCard(
            title: s.backupTitle,
            subtitle: s.backupDesc,
            icon: Icons.info_outline_rounded,
            color: C.purple,
            children: [
              _tip(s.backupSecurityTip, C.orange, Icons.lock_outline_rounded),
              if (kIsWeb) _tip(s.backupWebHint, C.slate, Icons.language_rounded),
            ],
          ),
          const SizedBox(height: 16),

          SettingsSectionCard(
            title: s.backupExport,
            subtitle: s.backupExportDesc,
            icon: Icons.upload_file_rounded,
            color: C.green,
            trailing: TextButton(
              onPressed: () => setState(() {
                if (all) {
                  _expCats.clear();
                } else {
                  _expCats
                    ..clear()
                    ..addAll(kBackupGroups.map((g) => g.id));
                }
              }),
              child: Text(
                s.backupSelectAll,
                style: ts(11, c: all ? C.grey : C.blue),
              ),
            ),
            children: [
              for (final spec in kBackupGroups)
                _catRow(
                  s: s,
                  title: _catName(s, spec.id),
                  desc: _catDesc(s, spec.id),
                  count: (_counts[spec.id] ?? 0) +
                      (spec.id == BackupCategory.settings
                          ? _trackDayCount
                          : 0),
                  value: _expCats.contains(spec.id),
                  color: C.green,
                  onChanged: (v) => setState(() {
                    if (v) {
                      _expCats.add(spec.id);
                    } else {
                      _expCats.remove(spec.id);
                    }
                  }),
                ),
              if (_expCats.contains(BackupCategory.settings) &&
                  _trackDayCount > 0)
                _tip(
                  s.backupTracks(_trackDayCount),
                  C.green,
                  Icons.route_rounded,
                ),
              if (_lastPath != null)
                _tip(
                  s.backupSavedTo(_lastPath!),
                  C.green,
                  Icons.check_circle_outline_rounded,
                ),
              if (_expCats.contains(BackupCategory.theme))
                SettingsSwitch(
                  s.themeExportWithImages,
                  value: _withThemeImages,
                  color: C.green,
                  onChanged: (v) => setState(() => _withThemeImages = v),
                ),
              if (_expCats.contains(BackupCategory.theme))
                SettingsHint(
                  _withThemeImages
                      ? s.backupThemeImagesHint
                      : s.backupThemeImagesOff,
                  color: _withThemeImages ? C.green : C.orange,
                  icon: Icons.info_outline_rounded,
                ),
              _buttons(s: s, toFile: true),
            ],
          ),
          const SizedBox(height: 16),

          SettingsSectionCard(
            title: s.backupImport,
            subtitle: s.backupImportDesc,
            icon: Icons.download_rounded,
            color: C.orange,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    if (!kIsWeb) ...[
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: C.orange,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: _busy ? null : _pick,
                          icon: const Icon(Icons.folder_open_rounded, size: 16),
                          label: Text(s.backupPickFile, style: ts(12)),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                            color: C.orange.withValues(alpha: 0.4),
                          ),
                        ),
                        onPressed: _busy ? null : _paste,
                        icon: Icon(
                          Icons.content_paste_rounded,
                          size: 16,
                          color: C.orange,
                        ),
                        label: Text(
                          s.backupPaste,
                          style: ts(12, c: C.orange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_data != null) ..._preview(s, _data!),
            ],
          ),
          const SizedBox(height: 16),

          SettingsSectionCard(
            title: s.backupCloud,
            subtitle: syncReady ? null : s.syncNeedLogin,
            icon: Icons.cloud_rounded,
            color: C.blue,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: C.blue,
                          disabledBackgroundColor: C.greyBg,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed:
                            (_busy || !syncReady) ? null : _cloudUpload,
                        icon: const Icon(Icons.cloud_upload_rounded, size: 16),
                        label: Text(s.backupCloudUpload, style: ts(12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                              color: C.blue.withValues(alpha: 0.4)),
                        ),
                        onPressed:
                            (_busy || !syncReady) ? null : _cloudRestore,
                        icon: Icon(Icons.cloud_download_rounded,
                            size: 16, color: C.blue),
                        label: Text(s.backupCloudRestore,
                            style: ts(12, c: C.blue)),
                      ),
                    ),
                  ],
                ),
              ),
              SettingsHint(s.backupCloudHint),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _preview(S s, BackupData data) {
    final stamp = data.exportedAt?.toLocal();
    final meta = <String>[
      if (data.appVersion.isNotEmpty) s.backupFromVersion(data.appVersion),
      if (stamp != null) s.backupExportedAt(_fmtTime(stamp)),
      if (_dataName.isNotEmpty) _dataName,
    ].join(' · ');
    return [
      Container(
        width: double.infinity,
        color: C.orangeBg,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.backupPreview,
              style: ts(12, w: FontWeight.w700, c: C.orange),
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(meta, style: ts(10, c: C.slate, h: 1.4)),
            ],
            if (data.skippedKeys > 0) ...[
              const SizedBox(height: 2),
              Text(
                s.backupSkipped(data.skippedKeys),
                style: ts(10, c: C.orange, h: 1.4),
              ),
            ],
            if (data.trackDays.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                s.backupTracks(data.trackDays.length),
                style: ts(10, c: C.orange, h: 1.4),
              ),
            ],
          ],
        ),
      ),
      for (final cat in data.categories)
        _catRow(
          s: s,
          title: _catName(s, cat),
          desc: _catDesc(s, cat),
          count: data.displayCountOf(cat),
          value: _impCats.contains(cat),
          color: C.orange,
          onChanged: (v) => setState(() {
            if (v) {
              _impCats.add(cat);
            } else {
              _impCats.remove(cat);
            }
          }),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: C.orange,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: _busy ? null : _doImport,
            icon: const Icon(Icons.restore_rounded, size: 16),
            label: Text(s.backupImportSelected, style: ts(12)),
          ),
        ),
      ),
    ];
  }

  String _catName(S s, BackupCategory id) {
    switch (id) {
      case BackupCategory.settings:
        return s.backupCatSettings;
      case BackupCategory.stations:
        return s.backupCatStations;
      case BackupCategory.messages:
        return s.backupCatMessages;
      case BackupCategory.chats:
        return s.backupCatChats;
      case BackupCategory.translate:
        return s.backupCatTranslate;
      case BackupCategory.honors:
        return s.backupCatHonors;
      case BackupCategory.theme:
        return s.themeTitle;
    }
  }

  String _catDesc(S s, BackupCategory id) {
    switch (id) {
      case BackupCategory.settings:
        return s.backupCatSettingsDesc;
      case BackupCategory.stations:
        return s.backupCatStationsDesc;
      case BackupCategory.messages:
        return s.backupCatMessagesDesc;
      case BackupCategory.chats:
        return s.backupCatChatsDesc;
      case BackupCategory.translate:
        return s.backupCatTranslateDesc;
      case BackupCategory.honors:
        return s.backupCatHonorsDesc;
      case BackupCategory.theme:
        return s.themeEntryDesc;
    }
  }

  String _fmtTime(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} '
        '${two(t.hour)}:${two(t.minute)}';
  }
}
