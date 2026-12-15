import 'dart:io';

Future<List<int>?> readAudioFile(String path) async {
  try {
    final f = File(path);
    if (!await f.exists()) return null;
    return await f.readAsBytes();
  } catch (_) {
    return null;
  }
}

Future<String?> writeAudioFile(String path, List<int> bytes) async {
  try {
    await File(path).writeAsBytes(bytes, flush: true);
    return null;
  } catch (e) {
    return '$e';
  }
}
