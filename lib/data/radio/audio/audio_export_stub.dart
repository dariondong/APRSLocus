library;

import '../../../domain/radio/audio/audio_export_base.dart';

Future<AudioExportResult> saveAudioBytes(
        String filename, List<int> bytes) async =>
    const AudioExportResult.fail('unsupported');

Future<String> defaultAudioPath(String filename) async => filename;

Future<(String, List<int>)?> pickAudioBytes() async => null;
