import '../../../domain/radio/audio/audio_export_base.dart';
import 'audio_export_stub.dart'
    if (dart.library.io) 'audio_export_io.dart' as impl;

export '../../../domain/radio/audio/audio_export_base.dart';

Future<AudioExportResult> saveAudioBytes(String filename, List<int> bytes) =>
    impl.saveAudioBytes(filename, bytes);

Future<String> defaultAudioPath(String filename) =>
    impl.defaultAudioPath(filename);

Future<(String, List<int>)?> pickAudioBytes() => impl.pickAudioBytes();
