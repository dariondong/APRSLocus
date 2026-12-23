import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/custom_map_source.dart';
import '../../../model/ovital_map_import.dart';
import '../../theme/theme.dart';
import '../../widgets/settings_widgets.dart';
import 'custom_map_source_editor.dart';
import 'map_qr_image.dart';

class CustomMapLibraryPage extends StatefulWidget {
  const CustomMapLibraryPage({super.key});

  @override
  State<CustomMapLibraryPage> createState() => _CustomMapLibraryPageState();
}

class _CustomMapLibraryPageState extends State<CustomMapLibraryPage> {
  bool _importing = false;
  String? _status;

  void _edit(MapSettingsRepository repo, CustomMapSource? source) {
    showDialog<void>(
      context: context,
      builder: (_) => CustomMapSourceEditor(
        source: source,
        onSave: (saved) {
          if (saved == null) {
            if (source != null) repo.removeCustomMap(source.cacheId);
          } else {
            repo.saveCustomMaps([saved], replaceId: source?.cacheId);
          }
        },
      ),
    );
  }

  Future<void> _importImages(MapSettingsRepository repo) async {
    final s = AppLocalizations.of(context);
    setState(() {
      _importing = true;
      _status = null;
    });
    try {
      final images = await openFiles(
        acceptedTypeGroups: [mapQrImageTypes(s.customMapQrImage)],
      );
      if (images.isEmpty || !mounted) return;
      final sources = <CustomMapSource>[];
      var skipped = 0;
      for (final image in images) {
        if (!mounted) return;
        try {
          sources.add(importOvitalMap(await readMapQrFile(image)));
        } on Exception {
          skipped++;
        }
      }
      if (!mounted) return;
      if (sources.isEmpty) {
        setState(() => _status = s.customMapUnreadableQrImage);
        return;
      }
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.customMapImportImages),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (skipped > 0) Text(s.customMapSkippedImages(skipped)),
              for (final source in sources)
                ListTile(
                  dense: true,
                  title: Text(source.name),
                  subtitle: Text(source.tileUri(0, 0, source.minZoom)!.host),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.save),
            ),
          ],
        ),
      );
      if (!mounted || approved != true) return;
      final before = repo.customMaps.length;
      repo.saveCustomMaps(sources);
      setState(() {
        _status = s.customMapImportedCount(repo.customMaps.length - before);
      });
    } on Exception {
      if (mounted) setState(() => _status = s.customMapUnreadableQrImage);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<MapSettingsRepository>();
    final s = AppLocalizations.of(context);
    return SettingsPageShell(
      title: s.customMapLibrary,
      icon: Icons.map_outlined,
      color: C.blue,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _importing ? null : () => _edit(repo, null),
                icon: const Icon(Icons.add),
                label: Text(s.add),
              ),
              OutlinedButton.icon(
                onPressed: _importing ? null : () => _importImages(repo),
                icon: const Icon(Icons.collections_outlined),
                label: Text(s.customMapImportImages),
              ),
            ],
          ),
          if (_importing) const LinearProgressIndicator(),
          if (_status case final text?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Semantics(liveRegion: true, child: Text(text)),
            ),
          if (repo.customMaps.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(s.customMapLibraryEmpty),
            ),
          for (final source in repo.customMaps)
            ListTile(
              key: ValueKey(source.cacheId),
              title: Text(source.name),
              subtitle: Text(source.tileUri(0, 0, source.minZoom)!.host),
              leading: Icon(
                repo.customMap?.cacheId == source.cacheId &&
                        repo.mapType == source.mapType.name
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              trailing: IconButton(
                tooltip: s.customMapEdit,
                onPressed: _importing ? null : () => _edit(repo, source),
                icon: const Icon(Icons.edit_outlined),
              ),
              onTap: _importing
                  ? null
                  : () => repo.selectCustomMap(source.cacheId),
            ),
        ],
      ),
    );
  }
}
