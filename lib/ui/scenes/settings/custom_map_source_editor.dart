import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/app_localizations.dart';
import '../../../model/custom_map_source.dart';
import '../../../model/ovital_map_import.dart';
import 'map_qr_image.dart';

class CustomMapSourceEditor extends StatefulWidget {
  const CustomMapSourceEditor({
    super.key,
    required this.source,
    required this.onSave,
  });

  final CustomMapSource? source;
  final ValueChanged<CustomMapSource?> onSave;

  @override
  State<CustomMapSourceEditor> createState() => _CustomMapSourceEditorState();
}

class _CustomMapSourceEditorState extends State<CustomMapSourceEditor> {
  final _name = TextEditingController();
  final _service = TextEditingController();
  final _template = TextEditingController();
  final _serverParts = TextEditingController();
  final _zoom = TextEditingController(text: '19');
  var _projection = CustomMapProjection.mercator;
  var _tileSize = 256;
  String? _error;
  var _importingImage = false;

  AppLocalizations get _s => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    final source = widget.source;
    if (source != null) _fill(source);
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _service,
      _template,
      _serverParts,
      _zoom,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _fill(CustomMapSource source) {
    _name.text = source.name;
    _service.clear();
    _template.text = source.ovitalTemplate;
    _serverParts.text = source.serverParts.join(',');
    _zoom.text = '${source.maxZoom}';
    _projection = source.projection;
    _tileSize = source.tileSize;
    _error = null;
  }

  String _errorMessage(CustomMapError error) => switch (error) {
    CustomMapError.name => _s.customMapInvalidName,
    CustomMapError.template => _s.customMapInvalidTemplate,
    CustomMapError.serverParts => _s.customMapInvalidServerParts,
    CustomMapError.zoom => _s.customMapInvalidZoom,
    CustomMapError.qr => _s.customMapInvalidQr,
  };

  void _importText(String text) {
    try {
      final source = importOvitalMap(text);
      setState(() => _fill(source));
    } on CustomMapError catch (error) {
      setState(() => _error = _errorMessage(error));
    }
  }

  Future<void> _paste() async {
    String? text;
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } on PlatformException {
      text = null;
    }
    if (mounted) _importText(text ?? '');
  }

  Future<void> _scan() async {
    final source = await Navigator.of(context).push<CustomMapSource>(
      MaterialPageRoute(builder: (_) => const _MapQrCamera()),
    );
    if (mounted && source != null) setState(() => _fill(source));
  }

  Future<void> _openImage() async {
    setState(() {
      _importingImage = true;
      _error = null;
    });
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            label: _s.customMapQrImage,
            extensions: const ['png', 'jpg', 'jpeg'],
            mimeTypes: const ['image/png', 'image/jpeg'],
            uniformTypeIdentifiers: const ['public.png', 'public.jpeg'],
          ),
        ],
      );
      if (file == null || !mounted) return;
      if (await file.length() > 16 * 1024 * 1024) throw const FormatException();
      final text = await readMapQrImage(await file.readAsBytes());
      if (mounted) _importText(text);
    } catch (_) {
      if (mounted) setState(() => _error = _s.customMapUnreadableQrImage);
    } finally {
      if (mounted) setState(() => _importingImage = false);
    }
  }

  void _save() {
    try {
      final source = CustomMapSource(
        name: _name.text,
        service: _service.text,
        template: _template.text,
        serverParts: _serverParts.text,
        projection: _projection,
        tileSize: _tileSize,
        maxZoom: int.tryParse(_zoom.text.trim()) ?? -1,
      );
      widget.onSave(source);
      Navigator.pop(context);
    } on CustomMapError catch (error) {
      setState(() => _error = _errorMessage(error));
    }
  }

  Future<void> _delete() async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_s.customMapDeleteTitle),
        content: Text(widget.source!.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_s.delete),
          ),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    widget.onSave(null);
    Navigator.pop(context);
  }

  String _projectionLabel(CustomMapProjection type) => switch (type) {
    CustomMapProjection.mercator => _s.customMapMercator,
    CustomMapProjection.chinaMercator => _s.customMapChinaMercator,
    CustomMapProjection.geographic => _s.customMapGeographic,
  };

  bool get _hasCameraScanner =>
      kIsWeb ||
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final error = _error;
    return AlertDialog(
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.customMapTitle),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
      scrollable: true,
      content: SizedBox(
        width: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (_hasCameraScanner)
                  OutlinedButton.icon(
                    onPressed: _importingImage ? null : _scan,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(s.customMapScanQr),
                  ),
                OutlinedButton.icon(
                  onPressed: _importingImage ? null : _openImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(s.customMapQrImage),
                ),
                TextButton(
                  onPressed: _importingImage ? null : _paste,
                  child: Text(s.customMapPasteQr),
                ),
              ],
            ),
            if (_importingImage) const LinearProgressIndicator(),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: s.customMapName),
            ),
            TextField(
              controller: _service,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: s.customMapService,
                hintText: 'https://tiles.example.org',
              ),
            ),
            TextField(
              controller: _template,
              autocorrect: false,
              enableSuggestions: false,
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: s.customMapTemplate,
                hintText: r'https://tiles.example.org/{$z}/{$x}/{$y}.png',
                helperText: s.customMapTemplateHint,
                helperMaxLines: 3,
              ),
            ),
            TextField(
              controller: _serverParts,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: s.customMapServerParts,
                hintText: 'a-c / 1-4 / t0,t1,t2',
              ),
            ),
            DropdownButtonFormField<CustomMapProjection>(
              key: ValueKey(_projection),
              initialValue: _projection,
              isExpanded: true,
              decoration: InputDecoration(labelText: s.customMapProjection),
              items: [
                for (final type in CustomMapProjection.values)
                  DropdownMenuItem(
                    value: type,
                    child: Text(
                      _projectionLabel(type),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _projection = value!),
            ),
            DropdownButtonFormField<int>(
              key: ValueKey(_tileSize),
              initialValue: _tileSize,
              decoration: InputDecoration(labelText: s.customMapTileSize),
              items: const [
                DropdownMenuItem(value: 256, child: Text('256 × 256')),
                DropdownMenuItem(value: 512, child: Text('512 × 512')),
              ],
              onChanged: (value) => setState(() => _tileSize = value!),
            ),
            TextField(
              controller: _zoom,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: s.customMapMaxZoom),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.source != null)
          TextButton(
            onPressed: _importingImage ? null : _delete,
            child: Text(s.delete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _importingImage ? null : _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _MapQrCamera extends StatefulWidget {
  const _MapQrCamera();

  @override
  State<_MapQrCamera> createState() => _MapQrCameraState();
}

class _MapQrCameraState extends State<_MapQrCamera> {
  bool _done = false;
  bool _hasInvalidCode = false;

  void _detect(BarcodeCapture capture) {
    if (!mounted || _done) return;
    for (final code in capture.barcodes) {
      final text = code.rawValue;
      if (code.format != BarcodeFormat.qrCode || text == null) continue;
      try {
        final source = importOvitalMap(text);
        if (ModalRoute.of(context)?.isCurrent != true) return;
        _done = true;
        Navigator.of(context).pop(source);
        return;
      } on CustomMapError {
        if (!_hasInvalidCode) setState(() => _hasInvalidCode = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.customMapScanQr)),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: _detect,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    s.customMapCameraError,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _hasInvalidCode ? s.customMapInvalidQr : s.customMapScanHint,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
