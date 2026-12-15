library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:path_provider/path_provider.dart';

import '../../../domain/radio/audio/audio_export_base.dart';

const _exportChannel = MethodChannel('com.aprslocus/export');

Future<AudioExportResult> saveAudioBytes(
  String filename,
  List<int> bytes,
) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      final path = await _exportChannel.invokeMethod<String>(
        'saveBytesToDownloads',
        {
          'filename': filename,
          'base64': base64Encode(bytes),
          'mimeType': 'audio/wav',
        },
      );
      if (path == null || path.isEmpty) {
        return const AudioExportResult.fail('save-failed');
      }
      return AudioExportResult.ok(path);
    } on PlatformException catch (e) {
      return AudioExportResult.fail(e.code);
    } catch (e) {
      return AudioExportResult.fail('$e');
    }
  }
  try {
    final dir = await _desktopDir();
    final f = File('${dir.path}${Platform.pathSeparator}$filename');
    await f.writeAsBytes(bytes, flush: true);
    return AudioExportResult.ok(f.path);
  } catch (e) {
    return AudioExportResult.fail('$e');
  }
}

Future<Directory> _desktopDir() async {
  try {
    final d = await getDownloadsDirectory();
    if (d != null) return d;
  } catch (_) {}
  return getApplicationDocumentsDirectory();
}

Future<String> defaultAudioPath(String filename) async {
  if (defaultTargetPlatform == TargetPlatform.android) return filename;
  try {
    final dir = await _desktopDir();
    return '${dir.path}${Platform.pathSeparator}$filename';
  } catch (_) {
    return filename;
  }
}

Future<(String, List<int>)?> pickAudioBytes() async {
  if (defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final r = await _exportChannel
        .invokeMapMethod<String, dynamic>('pickBinaryFile', {
      'maxBytes': kAudioImportMaxBytes,
    }).timeout(const Duration(minutes: 5));
    if (r == null) return null;
    final b64 = '${r['data'] ?? ''}';
    if (b64.isEmpty) return null;
    return ('${r['name'] ?? 'audio.wav'}', base64Decode(b64));
  } on PlatformException {
    return null;
  } catch (_) {
    return null;
  }
}
