List<String> updateNotesSummary(String body, {int max = 5}) {
  if (body.trim().isEmpty || max <= 0) return const [];
  final out = <String>[];
  var inSection = false;
  for (final raw in body.split('\n')) {
    final line = raw.trimRight();
    if (line.startsWith('## ')) {
      if (inSection) break;
      inSection = true;
      continue;
    }
    if (!inSection) continue;
    final t = line.trim();
    if (!t.startsWith('- ') && !t.startsWith('* ')) continue;
    final text = _plain(t.substring(2));
    if (text.isEmpty) continue;
    if (out.contains(text)) continue;
    out.add(text);
    if (out.length >= max) break;
  }
  if (out.isNotEmpty) return out;
  for (final raw in body.split('\n')) {
    final t = raw.trim();
    if (!t.startsWith('- ') && !t.startsWith('* ')) continue;
    final text = _plain(t.substring(2));
    if (text.isEmpty || out.contains(text)) continue;
    out.add(text);
    if (out.length >= max) break;
  }
  return out;
}

String _plain(String s) {
  var t = s.replaceAll('**', '').replaceAll('`', '');
  t = t.replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (m) => m.group(1) ?? '');
  return t.trim();
}
