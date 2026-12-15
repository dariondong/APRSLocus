import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:path_provider/path_provider.dart';
import '../sources/track_log_store.dart';



class PickedBackup {
  final String name;
  final String content;

  const PickedBackup(this.name, this.content);
}

enum BackupPickError {
  cancelled,

  unsupported,

  tooLarge,

  readFailed,
}

class BackupPickResult {
  final PickedBackup? file;
  final BackupPickError? error;

  const BackupPickResult.ok(PickedBackup this.file) : error = null;
  const BackupPickResult.fail(BackupPickError this.error) : file = null;

  bool get isOk => file != null;
}

const int kBackupMaxBytes = 32 * 1024 * 1024;

const _exportChannel = MethodChannel('com.aprslocus/export');

Future<BackupPickResult> pickBackupFile() async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      final r = await _exportChannel
          .invokeMapMethod<String, dynamic>('pickTextFile')
          .timeout(const Duration(minutes: 5));
      if (r == null) {
        return const BackupPickResult.fail(BackupPickError.cancelled);
      }
      return BackupPickResult.ok(
        PickedBackup('${r['name'] ?? 'backup.json'}', '${r['content'] ?? ''}'),
      );
    } on PlatformException catch (e) {
      return BackupPickResult.fail(
        e.code == 'TOO_LARGE'
            ? BackupPickError.tooLarge
            : BackupPickError.readFailed,
      );
    } catch (_) {
      return const BackupPickResult.fail(BackupPickError.readFailed);
    }
  }
  return _pickOnDesktop();
}

Future<BackupPickResult> _pickOnDesktop() async {
  String? path;
  try {
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        path = await _runPicker('powershell', [
          '-NoProfile',
          '-Sta',
          '-Command',
          _winPickScript,
        ]);
      case TargetPlatform.linux:
        path = await _runPicker('zenity', [
          '--file-selection',
          '--title=APRSlocus',
          '--file-filter=APRSlocus backup (*.json) | *.json',
          '--file-filter=APRSdroid profile (*.aprs) | *.aprs',
          '--file-filter=All files | *',
        ]);
      case TargetPlatform.macOS:
        path = await _runPicker('osascript', [
          '-e',
          'try',
          '-e',
          'POSIX path of (choose file with prompt "APRSlocus")',
          '-e',
          'end try',
        ]);
      default:
        return const BackupPickResult.fail(BackupPickError.unsupported);
    }
  } on ProcessException {
    return const BackupPickResult.fail(BackupPickError.unsupported);
  }
  final p = (path ?? '').trim();
  if (p.isEmpty) {
    return const BackupPickResult.fail(BackupPickError.cancelled);
  }
  try {
    final f = File(p);
    if (!await f.exists()) {
      return const BackupPickResult.fail(BackupPickError.cancelled);
    }
    if (await f.length() > kBackupMaxBytes) {
      return const BackupPickResult.fail(BackupPickError.tooLarge);
    }
    return BackupPickResult.ok(
      PickedBackup(p.split(Platform.pathSeparator).last, await f.readAsString()),
    );
  } catch (_) {
    return const BackupPickResult.fail(BackupPickError.readFailed);
  }
}

Future<String?> _runPicker(String exe, List<String> args) async {
  final r = await Process.run(exe, args, stdoutEncoding: utf8);
  return '${r.stdout}';
}

const String _winPickScript = r'''
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.Windows.Forms | Out-Null
$d = New-Object System.Windows.Forms.OpenFileDialog
$d.Title = 'APRSlocus'
$d.Filter = 'APRSlocus backup (*.json)|*.json|APRSdroid profile (*.aprs)|*.aprs|All files (*.*)|*.*'
$d.CheckFileExists = $true
if ($d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
  [Console]::Out.Write($d.FileName)
}
''';

Future<String?> saveBackupFile(
  String filename,
  String content, {
  String mimeType = 'application/json',
}) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      return await _exportChannel.invokeMethod<String>('saveToDownloads', {
        'filename': filename,
        'content': content,
        'mimeType': mimeType,
      });
    } catch (_) {
      return null;
    }
  }
  try {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}${Platform.pathSeparator}$filename');
    await f.writeAsString(content, flush: true);
    return f.path;
  } catch (_) {
    return null;
  }
}

Future<bool> shareTextFile(
  String filename,
  String content, {
  String mimeType = 'text/plain',
}) async {
  if (defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    final r = await _exportChannel.invokeMethod<bool>('shareFile', {
      'filename': filename,
      'content': content,
      'mimeType': mimeType,
    });
    return r == true;
  } catch (_) {
    return false;
  }
}

bool get shareToSystemSupported =>
    defaultTargetPlatform == TargetPlatform.android;

Future<String?> saveImageBytes(String filename, List<int> bytes) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      return await _exportChannel.invokeMethod<String>(
        'saveBytesToDownloads',
        {
          'filename': filename,
          'base64': base64Encode(bytes),
          'mimeType': 'image/png',
        },
      );
    } catch (_) {
      return null;
    }
  }
  try {
    final dir = await _downloadsDir();
    final f = File('${dir.path}${Platform.pathSeparator}$filename');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  } catch (_) {
    return null;
  }
}

Future<Directory> _downloadsDir() async {
  try {
    final d = await getDownloadsDirectory();
    if (d != null) return d;
  } catch (_) {}
  return getApplicationDocumentsDirectory();
}

bool get shareImageSupported =>
    defaultTargetPlatform == TargetPlatform.android;

Future<bool> shareImageBytes(String filename, List<int> bytes) async {
  if (!shareImageSupported) return false;
  try {
    final r = await _exportChannel.invokeMethod<bool>('shareBytes', {
      'filename': filename,
      'base64': base64Encode(bytes),
      'mimeType': 'image/png',
    });
    return r == true;
  } catch (_) {
    return false;
  }
}

Future<Map<String, Object?>> loadTrackDays() =>
    TrackLogStore.instance.exportRawDays();

Future<int> applyTrackDays(Map<String, Object?> raw) =>
    TrackLogStore.instance.importRawDays(raw);
