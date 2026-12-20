class AgentAllowEntry {
  final String call;
  final String note;
  final String at;

  const AgentAllowEntry({required this.call, this.note = '', this.at = ''});

  bool get usable => call.replaceAll('*', '').replaceAll('-', '').isNotEmpty;

  bool hitsCall(String call) {
    final c = call.trim().toUpperCase();
    final p = this.call;
    if (p.isEmpty || c.isEmpty) return false;
    if (!p.contains('-') && !p.contains('*')) return _withSsids(p, c);
    if (!p.contains('*')) return p == c;
    final head = p.endsWith('-*') ? p.substring(0, p.length - 2) : null;
    if (head != null && head.isNotEmpty && !head.contains('*')) {
      return _withSsids(head, c);
    }
    return RegExp('^${p.split('*').map(RegExp.escape).join('.*')}\$').hasMatch(c);
  }

  static bool _withSsids(String base, String call) =>
      call == base ||
      RegExp('^${RegExp.escape(base)}-[0-9]{1,2}\$').hasMatch(call);

  static AgentAllowEntry? fromJson(Object? j) {
    if (j is! Map) return null;
    final call = j['call']?.toString().trim().toUpperCase() ?? '';
    if (call.isEmpty) return null;
    return AgentAllowEntry(
      call: call,
      note: j['note']?.toString() ?? '',
      at: j['at']?.toString() ?? '',
    );
  }
}
