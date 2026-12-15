import 'audio_file_stub.dart'
    if (dart.library.io) 'audio_file_io.dart' as impl;

Future<List<int>?> readAudioFile(String path) => impl.readAudioFile(path);

Future<String?> writeAudioFile(String path, List<int> bytes) =>
    impl.writeAudioFile(path, bytes);
