import 'dart:io';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../domain/export/adif_codec.dart' show Adif;
import '../../../domain/repositories/adif_export_repository.dart';
import '../../../domain/result.dart';
import '../../../model/chat_group.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'export_adif_view_model.dart';

Future<String?> _saveAdifFile(String filename, String content) async {
  const channel = MethodChannel('com.aprslocus/export');
  if (kIsWeb) return null;
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      return await channel.invokeMethod<String>('saveToDownloads', {
        'filename': filename,
        'content': content,
      });
    } on Object catch (_) {
      return null;
    }
  }
  try {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}${Platform.pathSeparator}$filename');
    await f.writeAsString(content, flush: true);
    return f.path;
  } on Object catch (_) {
    return null;
  }
}

class ExportAdifPage extends StatelessWidget {
  final ExportAdifViewModel? viewModel;

  const ExportAdifPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<ExportAdifViewModel>.value(
        value: vm,
        child: const _ExportAdifView(),
      );
    }
    return ChangeNotifierProvider<ExportAdifViewModel>(
      create: (ctx) => ExportAdifViewModel(
        repo: ctx.read<AdifExportRepository>(),
        saveFile: _saveAdifFile,
      ),
      child: const _ExportAdifView(),
    );
  }
}

class _ExportAdifView extends StatefulWidget {
  const _ExportAdifView();

  @override
  State<_ExportAdifView> createState() => _ExportAdifViewState();
}

class _ExportAdifViewState extends State<_ExportAdifView> {
  late final TextEditingController _freqCtrl;
  late final FocusNode _freqFocus;

  @override
  void initState() {
    super.initState();
    final vm = context.read<ExportAdifViewModel>();
    _freqCtrl = TextEditingController(text: vm.state.freqText);
    _freqFocus = FocusNode()
      ..addListener(() {
        if (!_freqFocus.hasFocus) vm.commitOptions();
      });
  }

  @override
  void dispose() {
    _freqCtrl.dispose();
    _freqFocus.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _export(ExportAdifViewModel vm) async {
    if (vm.state.busy) return;
    final loc = S.of(context);
    await vm.exportCommand.execute();
    if (!mounted) return;
    final res = vm.exportCommand.result;
    if (res is! Ok<ExportAdifOutcome>) {
      _toast(loc.adifExportFailed);
      return;
    }
    final outcome = res.value;
    switch (outcome.status) {
      case ExportAdifStatus.noSelection:
        _toast(loc.adifNoSelection);
        return;
      case ExportAdifStatus.freqInvalid:
        _toast(loc.adifFreqInvalid);
        return;
      case ExportAdifStatus.failed:
        _toast(loc.adifExportFailed);
        return;
      case ExportAdifStatus.saved:
        await _showExportDoneDialog(loc, outcome.path!, outcome.count);
        return;
    }
  }

  Future<void> _showExportDoneDialog(S loc, String path, int n) async {
    final canOpenFolder =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
    final act = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.adifExportDone, style: T.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.adifExported(n), style: ts(13, w: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(loc.adifSavedTo(path), style: ts(11, c: C.slate, h: 1.4)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'copy'),
            child: Text(loc.adifCopyPath, style: ts(13, c: C.blue)),
          ),
          if (canOpenFolder)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'open'),
              child: Text(
                loc.openContainingFolder,
                style: ts(13, c: C.blue),
              ),
            ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.blue),
            onPressed: () => Navigator.pop(ctx, 'done'),
            child: Text(loc.done, style: ts(13)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (act == 'copy') {
      await Clipboard.setData(ClipboardData(text: path));
      if (!mounted) return;
      _toast(loc.adifPathCopied);
    } else if (act == 'open') {
      _openFolder(path);
    }
  }

  void _openFolder(String path) {
    try {
      Process.run('explorer', ['/select,', path]);
    } on Object catch (error) {
      debugPrint('ExportAdifPage openFolder failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<ExportAdifViewModel>();
    final state = context.watch<ExportAdifViewModel>().state;
    final groups = state.exportableGroups;
    final calls = state.exportableCalls;
    final preview = state.previewText;

    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          centerTitle: true,
          title: Text(s.exportAdif),
        ),
      ),
      body: state.totalCount == 0
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  s.noConversations,
                  textAlign: TextAlign.center,
                  style: ts(13, c: C.grey),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _hintCard(s),
                const SizedBox(height: 12),
                _toolbar(s, vm, state),
                const SizedBox(height: 12),
                _optionsCard(s, vm, state),
                const SizedBox(height: 12),
                if (preview != null) ...[
                  _previewCard(s, preview),
                  const SizedBox(height: 12),
                ],
                for (final g in groups) _groupRow(s, vm, state, g),
                for (final p in calls) _callRow(s, vm, state, p),
                const SizedBox(height: 16),
                _exportButton(s, vm, state),
                if (state.lastPath != null) ...[
                  const SizedBox(height: 12),
                  _savedCard(s, state.lastPath!),
                ],
              ],
            ),
    );
  }

  Widget _hintCard(S s) => Container(
    padding: const EdgeInsets.all(14),
    decoration: cardDeco(),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 16, color: C.blue),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.exportAdifDesc,
                style: ts(12, c: C.slate, w: FontWeight.w600, h: 1.4),
              ),
              const SizedBox(height: 4),
              Text(s.adifHint, style: ts(11, c: C.grey, h: 1.4)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _toolbar(S s, ExportAdifViewModel vm, ExportAdifState state) => Row(
    children: [
      Text(s.selectedCount(state.selectedCount), style: T.h3),
      const Spacer(),
      TextButton(
        onPressed: vm.toggleSelectAll,
        child: Text(
          state.allSelected ? s.deselectAll : s.selectAll,
          style: ts(12, c: C.blue, w: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _tile({
    required IconData icon,
    required Color color,
    required Color bg,
    required String title,
    required String subtitle,
    required bool checked,
    required String chip,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 10, 14, 10),
            decoration: cardDeco().copyWith(
              color: checked ? C.blueBg : C.white,
            ),
            child: Row(
              children: [
                Checkbox(
                  value: checked,
                  activeColor: C.blue,
                  onChanged: (_) => onTap(),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(13, w: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              chip,
                              style: ts(9, c: color, w: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ts(11, c: C.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime t) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${p(t.month)}-${p(t.day)} ${p(t.hour)}:${p(t.minute)}';
  }

  Widget _groupRow(
    S s,
    ExportAdifViewModel vm,
    ExportAdifState state,
    ChatGroup g,
  ) {
    final checked = state.selectedGroups.contains(g.id);
    final t = state.groupFirstTimes[g.id]!;
    final count = state.groupMessageCounts[g.id] ?? 0;
    return _tile(
      icon: Icons.group_rounded,
      color: C.orange,
      bg: C.orangeBg,
      title: g.name,
      subtitle: '${s.messageTotal(count)} · ${_fmt(t)}',
      chip: s.groupShortLabel,
      checked: checked,
      onTap: () => vm.toggleGroup(g.id),
    );
  }

  Widget _callRow(
    S s,
    ExportAdifViewModel vm,
    ExportAdifState state,
    String p,
  ) {
    final checked = state.selectedCalls.contains(p);
    final t = state.callFirstTimes[p]!;
    final count = state.callMessageCounts[p] ?? 0;
    return _tile(
      icon: Icons.person_rounded,
      color: C.blue,
      bg: C.blueBg,
      title: p,
      subtitle: '${s.messageTotal(count)} · ${_fmt(t)}',
      chip: s.chatShortLabel,
      checked: checked,
      onTap: () => vm.toggleCall(p),
    );
  }

  List<String> get _modeItems => [for (final v in Adif.modeChoices) v ?? ''];
  List<String> get _bandItems => [for (final v in Adif.bandChoices) v ?? ''];

  String _modeLabel(S s, String v) {
    switch (v) {
      case 'PKT':
        return s.adifModePkt;
      case 'FM':
        return s.adifModeFm;
      case 'DATA':
        return s.adifModeData;
      default:
        return v;
    }
  }

  Widget _dropRow({
    required String label,
    required String value,
    required List<String> items,
    required String Function(String) labelOf,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      children: [
        Text(label, style: ts(12, c: C.slate, w: FontWeight.w600)),
        const Spacer(),
        DropdownButton<String>(
          value: value,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(12),
          style: ts(12),
          items: [
            for (final it in items)
              DropdownMenuItem<String>(
                value: it,
                child: Text(labelOf(it), style: ts(12)),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _rowSwitch({
    required String title,
    required bool value,
    required VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(title, style: ts(12, c: C.slate, w: FontWeight.w600))),
          Switch(
            value: value,
            activeThumbColor: C.blue,
            onChanged: onTap == null ? null : (_) => onTap(),
          ),
        ],
      ),
    ),
  );

  Widget _optionsCard(
    S s,
    ExportAdifViewModel vm,
    ExportAdifState state,
  ) {
    final opts = state.options;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, size: 16, color: C.blue),
              const SizedBox(width: 6),
              Text(s.adifOptions, style: ts(12, w: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 4),
          Text(s.adifModeRequiredHint, style: ts(10, c: C.grey, h: 1.4)),
          const SizedBox(height: 10),
          _dropRow(
            label: s.adifMode,
            value: opts.mode ?? '',
            items: _modeItems,
            labelOf: (v) => v.isEmpty ? s.adifNotWritten : _modeLabel(s, v),
            onChanged: (v) => vm.setOptions(
              opts.copyWith(mode: (v == null || v.isEmpty) ? null : v),
            ),
          ),
          _rowSwitch(
            title: s.adifSubModeAprs,
            value: opts.subModeAprs && opts.mode != null,
            onTap: opts.mode == null
                ? null
                : () => vm.setOptions(
                      opts.copyWith(subModeAprs: !opts.subModeAprs),
                    ),
          ),
          _dropRow(
            label: s.adifBand,
            value: opts.band ?? '',
            items: _bandItems,
            labelOf: (v) => v.isEmpty ? s.adifNotWritten : v,
            onChanged: (v) => vm.setOptions(
              opts.copyWith(band: (v == null || v.isEmpty) ? null : v),
            ),
          ),
          _freqRow(s, vm, state),
          _rowSwitch(
            title: s.adifStripSsid,
            value: opts.stripSsid,
            onTap: () => vm.setOptions(
              opts.copyWith(stripSsid: !opts.stripSsid),
            ),
          ),
        ],
      ),
    );
  }

  Widget _freqRow(S s, ExportAdifViewModel vm, ExportAdifState state) {
    final invalid = state.freqInvalid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(s.adifFreq, style: ts(12, c: C.slate, w: FontWeight.w600)),
            const Spacer(),
            SizedBox(
              width: 120,
              child: TextField(
                controller: _freqCtrl,
                focusNode: _freqFocus,
                textAlign: TextAlign.right,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: ts(12),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '144.640',
                  hintStyle: ts(12, c: C.greyLight),
                  filled: true,
                  fillColor: C.bgSoft,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: invalid ? C.red : C.blue,
                      width: 1.2,
                    ),
                  ),
                ),
                onChanged: vm.setFreqText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final f in Adif.freqPresets)
              GestureDetector(
                onTap: () {
                  _freqCtrl.text = f;
                  vm.setFreqText(f);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: state.freqText.trim() == f ? C.blue : C.bgSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    f,
                    style: ts(
                      11,
                      c: state.freqText.trim() == f ? Colors.white : C.slate,
                      w: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          invalid ? s.adifFreqInvalid : s.adifFreqHint,
          style: ts(10, c: invalid ? C.red : C.grey, h: 1.4),
        ),
      ],
    );
  }

  Widget _previewCard(S s, String previewText) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.visibility_rounded, size: 16, color: C.cyan),
              const SizedBox(width: 6),
              Text(s.adifPreview, style: ts(12, w: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: C.bgSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              previewText,
              style: mono(11, c: C.slate),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exportButton(S s, ExportAdifViewModel vm, ExportAdifState state) {
    final enabled = state.canExport;
    return SizedBox(
      height: 46,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: enabled ? C.blue : C.greyLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: enabled ? () => _export(vm) : null,
        icon: state.busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.file_download_rounded, size: 18),
        label: Text(
          s.export,
          style: ts(13, c: Colors.white, w: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _savedCard(S s, String path) => Container(
    padding: const EdgeInsets.all(14),
    decoration: cardDeco(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle_rounded, size: 16, color: C.green),
            const SizedBox(width: 6),
            Text(
              s.adifSavedTo(''),
              style: ts(12, c: C.green, w: FontWeight.w700),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: path));
                if (!mounted) return;
                _toast(s.adifPathCopied);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: C.blueBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  s.adifCopyPath,
                  style: ts(11, c: C.blue, w: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SelectableText(path, style: ts(11, c: C.slate, h: 1.4)),
      ],
    ),
  );
}
