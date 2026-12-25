import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/platform/backup_io.dart'
    if (dart.library.html) '../../../data/platform/backup_io_web.dart'
    as backup_io;
import '../../../data/platform/exit_app.dart';
import '../../../data/sources/backup_store.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/repositories/cloud_sync_repository.dart';
import '../../../domain/theme/theme_controller.dart';
import '../../../model/app_info.dart';
import '../../../model/backup.dart';
import '../../../model/theme.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'backup_view_model.dart';

class BackupPage extends StatelessWidget {
  final BackupViewModel? viewModel;

  const BackupPage({super.key, this.viewModel});

  static Future<Map<BackupCategory, int>> _readCounts(
    BackupRepository repo,
    Set<BackupCategory> categories,
  ) async {
    final p = await SharedPreferences.getInstance();
    final snap = snapshotFromPrefs(p);
    for (final k in repo.dbBackupKeys()) {
      snap.putIfAbsent(k, () => '');
    }
    return backupCounts(snap, categories);
  }

  static Future<int> _readTrackDays() async =>
      (await backup_io.loadTrackDays()).length;

  static Future<String> _buildJson(
    BackupRepository repo,
    Set<BackupCategory> categories, {
    required bool withThemeImages,
    required bool includeTrackDays,
  }) async {
    final p = await SharedPreferences.getInstance();
    final snap = snapshotFromPrefs(p);
    snap.addAll(await repo.dbBackupEntries());
    if (withThemeImages && categories.contains(BackupCategory.theme)) {
      final raw = snap[ThemeController.kPrefsKey];
      if (raw is String && raw.isNotEmpty) {
        final images = await ThemeController.instance.collectImagesForExport();
        if (images.isNotEmpty) {
          snap[ThemeController.kPrefsKey] = attachImages(raw, images);
        }
      }
    }
    var trackDays = const <String, Object?>{};
    if (includeTrackDays && categories.contains(BackupCategory.settings)) {
      try {
        trackDays = await backup_io.loadTrackDays();
      } catch (_) {
        trackDays = const <String, Object?>{};
      }
    }
    return buildBackupJsonAsync(
      snapshot: snap,
      categories: categories,
      appVersion: AppInfo.version,
      platform: defaultTargetPlatform.name,
      trackDays: trackDays,
    );
  }

  static Future<BackupPickOutcome> _pickFile() async {
    final r = await backup_io.pickBackupFile();
    final f = r.file;
    if (f != null) {
      return BackupPickOutcome(
        status: BackupPickStatus.ok,
        name: f.name,
        content: f.content,
      );
    }
    return switch (r.error) {
      backup_io.BackupPickError.cancelled =>
        const BackupPickOutcome(status: BackupPickStatus.cancelled),
      backup_io.BackupPickError.tooLarge =>
        const BackupPickOutcome(status: BackupPickStatus.tooLarge),
      backup_io.BackupPickError.unsupported =>
        const BackupPickOutcome(status: BackupPickStatus.unsupported),
      _ => const BackupPickOutcome(status: BackupPickStatus.readFailed),
    };
  }

  static Future<BackupImportOutcome> _applyBackup(
    BackupData data,
    Set<BackupCategory> cats,
  ) async {
    final res = await applyBackup(data, cats);
    var days = 0;
    if (cats.contains(BackupCategory.settings) && data.trackDays.isNotEmpty) {
      try {
        days = await backup_io.applyTrackDays(data.trackDays);
      } catch (_) {
        days = 0;
      }
    }
    return BackupImportOutcome(result: res, trackDays: days);
  }

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<BackupViewModel>.value(
        value: vm,
        child: const _BackupView(),
      );
    }
    return ChangeNotifierProvider<BackupViewModel>(
      create: (ctx) {
        final repo = ctx.read<BackupRepository>();
        return BackupViewModel(
          repo: repo,
          sync: ctx.read<CloudSyncRepository>(),
          readCounts: (categories) => _readCounts(repo, categories),
          readTrackDays: _readTrackDays,
          buildJson: (
            categories, {
            required withThemeImages,
            required includeTrackDays,
          }) =>
              _buildJson(
                repo,
                categories,
                withThemeImages: withThemeImages,
                includeTrackDays: includeTrackDays,
              ),
          saveFile: (json) =>
              backup_io.saveBackupFile(backupFileName(DateTime.now()), json),
          pickFile: _pickFile,
          parseBackup: parseBackupJsonAsync,
          applySelectedBackup: _applyBackup,
        );
      },
      child: const _BackupView(),
    );
  }
}

class _BackupView extends StatefulWidget {
  const _BackupView();

  @override
  State<_BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends State<_BackupView> {
  void _toast(String msg) {
    if (!mounted) return;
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

  Future<void> _export(BackupViewModel vm, {required bool toFile}) async {
    final s = S.of(context);
    if (vm.state.expCats.isEmpty) {
      _toast(s.backupNoSelection);
      return;
    }
    await vm.exportCommand.execute(toFile);
    if (!mounted) return;
    final res = vm.exportCommand.result;
    final out = res is Ok<BackupExportOutcome> ? res.value : null;
    if (!toFile) {
      final json = out?.json;
      if (json == null) {
        _toast(s.backupExportFailed);
        return;
      }
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      _toast(s.backupCopyDone);
      return;
    }
    final path = out?.path;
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

  Future<void> _pick(BackupViewModel vm) async {
    final s = S.of(context);
    if (vm.state.busy) return;
    await vm.pickFileCommand.execute();
    if (!mounted) return;
    final res = vm.pickFileCommand.result;
    if (res is! Ok<BackupPickOutcome>) {
      _toast(s.backupErrRead);
      return;
    }
    final outcome = res.value;
    switch (outcome.status) {
      case BackupPickStatus.ok:
        await _loadPicked(s, vm, outcome.name, outcome.content);
      case BackupPickStatus.cancelled:
        return;
      case BackupPickStatus.tooLarge:
        _toast(s.backupErrTooLarge);
      case BackupPickStatus.unsupported:
        _toast(s.backupErrUnsupported);
      case BackupPickStatus.readFailed:
        _toast(s.backupErrRead);
    }
  }

  Future<void> _paste(BackupViewModel vm) async {
    final s = S.of(context);
    Object? text;
    try {
      final d = await Clipboard.getData('text/plain');
      text = d?.text;
    } catch (_) {
      text = null;
    }
    if (!mounted) return;
    final t = (text ?? '').toString();
    if (t.trim().isEmpty) {
      _toast(s.backupPasteEmpty);
      return;
    }
    await _loadPicked(s, vm, 'clipboard', t);
  }

  Future<void> _loadPicked(
    S s,
    BackupViewModel vm,
    String name,
    String content,
  ) async {
    final err = await vm.loadBackupContent(name, content);
    if (!mounted) return;
    if (err != null) {
      _toast(_errText(s, err));
    }
  }

  Future<void> _doImport(BackupViewModel vm) async {
    final s = S.of(context);
    final st = vm.state;
    final data = st.data;
    if (data == null) return;
    final cats =
        st.impCats.where((c) => data.groups.containsKey(c)).toSet();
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

    await vm.importCommand.execute();
    if (!mounted) return;
    final res = vm.importCommand.result;
    final outcome = res is Ok<BackupImportOutcome> ? res.value : null;
    final applied = outcome?.result;
    if (applied == null) {
      _toast(s.backupErrRead);
      return;
    }
    await _showImportedDialog(s, applied, outcome!.trackDays);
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

  Widget _buttons({
    required S s,
    required BackupViewModel vm,
    required bool busy,
    required bool toFile,
  }) {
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
                onPressed: busy ? null : () => _export(vm, toFile: true),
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
              onPressed: busy ? null : () => _export(vm, toFile: false),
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

  Future<void> _cloudUpload(BackupViewModel vm) async {
    final s = S.of(context);
    if (!vm.state.syncReady) {
      _toast(s.syncNeedLogin);
      return;
    }
    if (vm.state.expCats.isEmpty) {
      _toast(s.backupNoSelection);
      return;
    }
    await vm.cloudUploadCommand.execute(defaultTargetPlatform.name);
    if (!mounted) return;
    final res = vm.cloudUploadCommand.result;
    final code = res is Ok<String> ? res.value : 'error:export-failed';
    if (code == 'error:export-failed' || code == 'error:precondition') {
      _toast(s.backupExportFailed);
      return;
    }
    _toast(code.isEmpty ? s.backupCloudDone : '${s.backupCloudFailed}（$code）');
  }

  Future<void> _cloudRestore(BackupViewModel vm) async {
    final s = S.of(context);
    if (!vm.state.syncReady) {
      _toast(s.syncNeedLogin);
      return;
    }
    await vm.fetchCloudBackupsCommand.execute();
    if (!mounted) return;
    final listRes = vm.fetchCloudBackupsCommand.result;
    final list = listRes is Ok<List<Map<String, dynamic>>>
        ? listRes.value
        : const <Map<String, dynamic>>[];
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
    await vm.downloadCloudBackupCommand.execute(pick);
    if (!mounted) return;
    final dlRes = vm.downloadCloudBackupCommand.result;
    final text = dlRes is Ok<String> ? dlRes.value : '';
    if (text.startsWith('error:')) {
      _toast('${s.backupCloudFailed}（${text.substring(6)}）');
      return;
    }
    await _loadPicked(s, vm, 'cloud:$pick', text);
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
    final vm = context.watch<BackupViewModel>();
    final st = vm.state;
    final all = st.allExportSelected;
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
              onPressed: vm.toggleSelectAllExport,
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
                  count: (st.counts[spec.id] ?? 0) +
                      (spec.id == BackupCategory.settings
                          ? st.trackDayCount
                          : 0),
                  value: st.expCats.contains(spec.id),
                  color: C.green,
                  onChanged: (v) => vm.toggleExportCategory(spec.id, v),
                ),
              if (st.expCats.contains(BackupCategory.settings) &&
                  st.trackDayCount > 0)
                _tip(
                  s.backupTracks(st.trackDayCount),
                  C.green,
                  Icons.route_rounded,
                ),
              if (st.lastPath != null)
                _tip(
                  s.backupSavedTo(st.lastPath!),
                  C.green,
                  Icons.check_circle_outline_rounded,
                ),
              if (st.expCats.contains(BackupCategory.theme))
                SettingsSwitch(
                  s.themeExportWithImages,
                  value: st.withThemeImages,
                  color: C.green,
                  onChanged: vm.setWithThemeImages,
                ),
              if (st.expCats.contains(BackupCategory.theme))
                SettingsHint(
                  st.withThemeImages
                      ? s.backupThemeImagesHint
                      : s.backupThemeImagesOff,
                  color: st.withThemeImages ? C.green : C.orange,
                  icon: Icons.info_outline_rounded,
                ),
              _buttons(s: s, vm: vm, busy: st.busy, toFile: true),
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
                          onPressed: st.busy ? null : () => _pick(vm),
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
                        onPressed: st.busy ? null : () => _paste(vm),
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
              if (st.data != null) ..._preview(s, vm, st, st.data!),
            ],
          ),
          const SizedBox(height: 16),
          SettingsSectionCard(
            title: s.backupCloud,
            subtitle: st.syncReady ? null : s.syncNeedLogin,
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
                        onPressed: (st.busy || !st.syncReady)
                            ? null
                            : () => _cloudUpload(vm),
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
                        onPressed: (st.busy || !st.syncReady)
                            ? null
                            : () => _cloudRestore(vm),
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

  List<Widget> _preview(
    S s,
    BackupViewModel vm,
    BackupState st,
    BackupData data,
  ) {
    final stamp = data.exportedAt?.toLocal();
    final meta = <String>[
      if (data.appVersion.isNotEmpty) s.backupFromVersion(data.appVersion),
      if (stamp != null) s.backupExportedAt(_fmtTime(stamp)),
      if (st.dataName.isNotEmpty) st.dataName,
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
          value: st.impCats.contains(cat),
          color: C.orange,
          onChanged: (v) => vm.toggleImportCategory(cat, v),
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
            onPressed: st.busy ? null : () => _doImport(vm),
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
