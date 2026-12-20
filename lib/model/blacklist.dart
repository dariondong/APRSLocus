class BlacklistEntry {
  final String? call;
  final String? device;
  final String reason;
  final String at;

  final bool hard;

  const BlacklistEntry({
    this.call,
    this.device,
    this.reason = '',
    this.at = '',
    this.hard = true,
  });

  bool get usable =>
      (call != null &&
          call!.replaceAll('*', '').replaceAll('-', '').isNotEmpty) ||
      (device != null && device!.isNotEmpty);

  bool hitsCall(String call) {
    final c = call.trim().toUpperCase();
    final p = this.call;
    if (p == null || p.isEmpty || c.isEmpty) return false;
    if (!p.contains('-') && !p.contains('*')) {
      return _withSsids(p, c);
    }
    if (!p.contains('*')) return p == c;
    final head = p.endsWith('-*') ? p.substring(0, p.length - 2) : null;
    if (head != null && head.isNotEmpty && !head.contains('*')) {
      return _withSsids(head, c);
    }
    return RegExp('^${p.split('*').map(RegExp.escape).join('.*')}\$')
        .hasMatch(c);
  }

  static bool _withSsids(String base, String call) =>
      call == base ||
      RegExp('^${RegExp.escape(base)}-[0-9]{1,2}\$').hasMatch(call);

  static BlacklistEntry? fromJson(Object? j) {
    if (j is! Map) return null;
    String? s(Object? v) {
      final t = v?.toString().trim() ?? '';
      return t.isEmpty ? null : t;
    }

    return BlacklistEntry(
      call: s(j['call'])?.toUpperCase(),
      device: s(j['device'])?.toLowerCase(),
      reason: j['reason']?.toString() ?? '',
      at: j['at']?.toString() ?? '',
      hard: j['hard'] is bool ? (j['hard'] as bool) : true,
    );
  }
}

class BlacklistHit {
  final String reason;
  final String matched;

  final bool hard;

  const BlacklistHit(this.reason, this.matched, {this.hard = true});
}
