library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';

import '../../model/theme.dart' show kThemePackMaxBytes;

bool get supportsFileIcons => !kIsWeb;

enum IconImportError { cancelled, unsupportedPlatform, badFormat, tooLarge, failed }

class IconImportResult {
  final String? ref;
  final String? name;
  final IconImportError? error;

  const IconImportResult.ok(String this.ref, this.name) : error = null;
  const IconImportResult.fail(IconImportError this.error)
      : ref = null,
        name = null;

  bool get isOk => ref != null;
}

const int kIconMaxBytes = 2 * 1024 * 1024;

const int kBackgroundMaxBytes = 8 * 1024 * 1024;

const String kIconDirName = 'theme_icons';
const String kBackgroundDirName = 'theme_backgrounds';

const _exportChannel = MethodChannel('com.aprslocus/export');

final Map<String, Directory?> _dirs = {};
final Map<String, String> _dirErrors = {};

Future<Directory?> _ensureDir(String name) async {
  if (_dirs.containsKey(name)) return _dirs[name];
  if (_dirErrors.containsKey(name)) return null;
  try {
    final base = await getApplicationSupportDirectory();
    final d = Directory('${base.path}${Platform.pathSeparator}$name');
    if (!await d.exists()) await d.create(recursive: true);
    _dirs[name] = d;
    return d;
  } catch (e) {
    _dirErrors[name] = '$e';
    return null;
  }
}

bool _isSafeName(String name) =>
    name.isNotEmpty &&
    !name.contains('/') &&
    !name.contains('\\') &&
    !name.contains('..') &&
    RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name);

Future<String?> resolveImageRef(String ref) async {
  if (!ref.startsWith('file:')) return null;
  final name = ref.substring(5);
  if (!_isSafeName(name)) return null;
  for (final dir in const [kIconDirName, kBackgroundDirName]) {
    final d = await _ensureDir(dir);
    if (d == null) continue;
    final p = '${d.path}${Platform.pathSeparator}$name';
    if (await File(p).exists()) return p;
  }
  return null;
}

Future<String?> iconFilePath(String storedName) async =>
    resolveImageRef('file:$storedName');

Future<IconImportResult> importPickedImage({
  required int maxBytes,
  required String dirName,
  required String prefix,
}) async {
  try {
    final picked = await _pickBytes(maxBytes);
    if (picked == null) {
      return const IconImportResult.fail(IconImportError.cancelled);
    }
    final bytes = picked.bytes;
    if (bytes.length > maxBytes) {
      return const IconImportResult.fail(IconImportError.tooLarge);
    }
    final ext = _detectFormat(bytes);
    if (ext == null) {
      return const IconImportResult.fail(IconImportError.badFormat);
    }
    final d = await _ensureDir(dirName);
    if (d == null) {
      return const IconImportResult.fail(IconImportError.failed);
    }
    final stored = '${prefix}_${_fnv1a(bytes)}.$ext';
    final f = File('${d.path}${Platform.pathSeparator}$stored');
    if (!await f.exists()) {
      await f.writeAsBytes(bytes, flush: true);
    }
    return IconImportResult.ok('file:$stored', picked.name);
  } on _TooLarge {
    return const IconImportResult.fail(IconImportError.tooLarge);
  } on FileSystemException {
    return const IconImportResult.fail(IconImportError.failed);
  } catch (_) {
    return const IconImportResult.fail(IconImportError.failed);
  }
}

Future<IconImportResult> importIconFromPicker() => importPickedImage(
      maxBytes: kIconMaxBytes,
      dirName: kIconDirName,
      prefix: 'icon',
    );

Future<IconImportResult> importBackgroundFromPicker() => importPickedImage(
      maxBytes: kBackgroundMaxBytes,
      dirName: kBackgroundDirName,
      prefix: 'bg',
    );

class _Picked {
  final String name;
  final Uint8List bytes;

  const _Picked(this.name, this.bytes);
}

Future<_Picked?> _pickBytes(int maxBytes) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      final r = await _exportChannel.invokeMapMethod<String, dynamic>(
        'pickBinaryFile',
        {'maxBytes': maxBytes},
      ).timeout(const Duration(minutes: 5));
      if (r == null) return null;
      final b64 = '${r['data'] ?? ''}';
      if (b64.isEmpty) return null;
      return _Picked('${r['name'] ?? 'image.png'}', base64Decode(b64));
    } on PlatformException catch (e) {
      throw e.code == 'TOO_LARGE' ? const _TooLarge() : Exception(e.message);
    }
  }
  final path = await _pickPathOnDesktop();
  if (path == null || path.trim().isEmpty) return null;
  final f = File(path.trim());
  if (!await f.exists()) return null;
  if (await f.length() > maxBytes) throw const _TooLarge();
  return _Picked(path.trim().split(Platform.pathSeparator).last,
      await f.readAsBytes());
}

class _TooLarge implements Exception {
  const _TooLarge();
}

Future<String?> _pickPathOnDesktop() async {
  switch (defaultTargetPlatform) {
    case TargetPlatform.windows:
      return _run('powershell', [
        '-NoProfile',
        '-Sta',
        '-Command',
        _winScript,
      ]);
    case TargetPlatform.linux:
      return _run('zenity', [
        '--file-selection',
        '--title=APRSlocus',
        '--file-filter=Images (png/jpg/webp/svg) | *.png *.jpg *.jpeg *.webp *.gif *.bmp *.svg',
        '--file-filter=All files | *',
      ]);
    case TargetPlatform.macOS:
      return _run('osascript', [
        '-e',
        'try',
        '-e',
        'POSIX path of (choose file with prompt "APRSlocus")',
        '-e',
        'end try',
      ]);
    default:
      return null;
  }
}

Future<String?> _run(String exe, List<String> args) async {
  final r = await Process.run(exe, args, stdoutEncoding: utf8);
  return '${r.stdout}';
}

const String _winScript = r'''
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.Windows.Forms | Out-Null
$d = New-Object System.Windows.Forms.OpenFileDialog
$d.Title = 'APRSlocus'
$d.Filter = 'Images (png/jpg/webp/svg)|*.png;*.jpg;*.jpeg;*.webp;*.gif;*.bmp;*.svg|All files (*.*)|*.*'
$d.CheckFileExists = $true
if ($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  [Console]::Out.Write($d.FileName)
}
''';

String? _detectFormat(Uint8List b) {
  bool at(int i, List<int> sig) {
    if (b.length < i + sig.length) return false;
    for (var k = 0; k < sig.length; k++) {
      if (b[i + k] != sig[k]) return false;
    }
    return true;
  }

  if (at(0, [0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (at(0, [0xFF, 0xD8, 0xFF])) return 'jpg';
  if (at(0, [0x47, 0x49, 0x46, 0x38])) return 'gif';
  if (at(0, [0x42, 0x4D])) return 'bmp';
  if (at(0, [0x52, 0x49, 0x46, 0x46]) && at(8, [0x57, 0x45, 0x42, 0x50])) {
    return 'webp';
  }
  final head = String.fromCharCodes(
    b.length > 512 ? b.sublist(0, 512) : b,
  ).trimLeft();
  if (head.startsWith('<svg') ||
      (head.startsWith('<?xml') && head.contains('<svg'))) {
    return 'svg';
  }
  return null;
}

String _fnv1a(List<int> bytes) {
  var h = 0x811C9DC5;
  for (final b in bytes) {
    h ^= b & 0xFF;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16).padLeft(8, '0');
}


Future<String?> readImageBase64(String ref, {int maxBytes = kBackgroundMaxBytes}) async {
  final path = await resolveImageRef(ref);
  if (path == null) return null;
  try {
    final f = File(path);
    if (await f.length() > maxBytes) return null;
    return base64Encode(await f.readAsBytes());
  } catch (_) {
    return null;
  }
}

Future<int> imageByteSize(String ref) async {
  final path = await resolveImageRef(ref);
  if (path == null) return 0;
  try {
    return await File(path).length();
  } catch (_) {
    return 0;
  }
}

Future<IconImageImportOutcome> storeEmbeddedImages(
  Map<String, String> base64ByName,
) async {
  final remap = <String, String>{};
  var skipped = 0;
  var used = 0;
  final dir = await _ensureDir(kBackgroundDirName);
  final iconDir = await _ensureDir(kIconDirName);
  if (dir == null || iconDir == null) {
    return IconImageImportOutcome(remap: remap, skipped: base64ByName.length);
  }

  for (final e in base64ByName.entries) {
    Uint8List bytes;
    try {
      bytes = base64Decode(e.value);
    } catch (_) {
      skipped++;
      continue;
    }
    if (bytes.isEmpty || used + bytes.length > kThemePackMaxBytes) {
      skipped++;
      continue;
    }
    final ext = _detectFormat(bytes);
    if (ext == null) {
      skipped++;
      continue;
    }
    final isIcon = bytes.length <= kIconMaxBytes;
    final target = isIcon ? iconDir : dir;
    final stored = '${isIcon ? 'icon' : 'bg'}_${_fnv1a(bytes)}.$ext';
    try {
      final f = File('${target.path}${Platform.pathSeparator}$stored');
      if (!await f.exists()) await f.writeAsBytes(bytes, flush: true);
      remap[e.key] = stored;
      used += bytes.length;
    } catch (_) {
      skipped++;
    }
  }
  return IconImageImportOutcome(remap: remap, skipped: skipped);
}

class IconImageImportOutcome {
  final Map<String, String> remap;

  final int skipped;

  const IconImageImportOutcome({required this.remap, required this.skipped});

  bool get isEmpty => remap.isEmpty && skipped == 0;
}

Widget? buildFileImage(
  String ref, {
  double? size,
  BoxFit fit = BoxFit.contain,
  Widget Function()? fallback,
}) {
  if (!ref.startsWith('file:')) return null;
  final name = ref.substring(5);
  if (!_isSafeName(name)) return null;
  final path = _pathFor(name);
  if (path == null) return null;
  if (name.toLowerCase().endsWith('.svg')) {
    return SvgPicture.file(
      File(path),
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, _, _) => fallback?.call() ?? const SizedBox.shrink(),
    );
  }
  return Image.file(
    File(path),
    width: size,
    height: size,
    fit: fit,
    errorBuilder: (_, _, _) => fallback?.call() ?? const SizedBox.shrink(),
  );
}

String? _pathFor(String name) {
  for (final dir in const [kIconDirName, kBackgroundDirName]) {
    final d = _dirs[dir];
    if (d == null) continue;
    final p = '${d.path}${Platform.pathSeparator}$name';
    if (File(p).existsSync()) return p;
  }
  return null;
}

Widget? buildFileIcon(
  String storedName, {
  required double size,
  required Widget Function() fallback,
}) =>
    buildFileImage('file:$storedName', size: size, fallback: fallback);

Widget? buildBackgroundLayer(
  String ref, {
  required BoxFit fit,
  required bool tile,
  required Widget Function() fallback,
  Alignment alignment = Alignment.center,
  double scale = 1.0,
}) {
  Widget wrap(Widget child) {
    if (scale == 1.0 && alignment == Alignment.center) return child;
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: scale.clamp(0.1, 4.0),
        heightFactor: scale.clamp(0.1, 4.0),
        child: child,
      ),
    );
  }

  if (tile) {
    if (!ref.startsWith('file:')) return null;
    final name = ref.substring(5);
    if (!_isSafeName(name)) return null;
    final path = _pathFor(name);
    if (path == null) return null;
    if (!name.toLowerCase().endsWith('.svg')) {
      return Image.file(
        File(path),
        fit: BoxFit.none,
        repeat: ImageRepeat.repeat,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
  }
  final img = buildFileImage(ref, fit: fit, fallback: fallback);
  return img == null ? null : wrap(img);
}

bool get iconStoreReady => _dirs.isNotEmpty;

Future<void> warmImageStore() async {
  await _ensureDir(kIconDirName);
  await _ensureDir(kBackgroundDirName);
}
