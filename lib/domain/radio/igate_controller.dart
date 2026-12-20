library;

class GateDecision {
  final bool ok;

  final String reason;

  const GateDecision(this.ok, this.reason);

  static const GateDecision allow = GateDecision(true, 'ok');
}

class Igate {
  Igate._();

  static final RegExp _qConstructRe = RegExp(r'^QA[A-Z]$');
  static final RegExp _waypointCallRe = RegExp(
    r'^[A-Z0-9]{1,6}(-[0-9]{1,2})?$',
  );

  static const int maxRfDigis = 8;

  static const Duration dedupeWindow = Duration(seconds: 30);

  static GateDecision toIs({
    required String tnc2,
    required String myFullCall,
    bool allowOwn = false,
    String? radioCall,
  }) => _checkedRf(tnc2, myFullCall, allowOwn, radioCall: radioCall).$1;

  static (GateDecision, String?) _checkedRf(
    String line,
    String myFullCall,
    bool allowOwn, {
    String? radioCall,
  }) {
    if (line.contains('\r') || line.contains('\n')) {
      return (const GateDecision(false, 'malformed'), null);
    }
    for (var depth = 0; depth < 4; depth++) {
      final gt = line.indexOf('>');
      final colon = line.indexOf(':');
      if (gt <= 0 || colon <= gt) {
        return (const GateDecision(false, 'malformed'), null);
      }
      final src = line.substring(0, gt).trim().toUpperCase();
      final parts = line.substring(gt + 1, colon).split(',');
      final body = line.substring(colon + 1);
      if (src.isEmpty || parts.first.trim().isEmpty) {
        return (const GateDecision(false, 'malformed'), null);
      }
      if (body.trim().isEmpty) {
        return (const GateDecision(false, 'empty-body'), null);
      }
      for (final part in parts) {
        final token = part.trim().toUpperCase().replaceAll('*', '');
        if (token.startsWith('TCPIP') || token.startsWith('TCPXX')) {
          return (const GateDecision(false, 'from-is'), null);
        }
        if (_isQConstruct(token)) {
          return (const GateDecision(false, 'has-q-construct'), null);
        }
        if (token == 'NOGATE' || token == 'RFONLY') {
          return (const GateDecision(false, 'no-gate'), null);
        }
      }
      if (parts.length > maxRfDigis + 1 || parts.any((p) => p.trim().isEmpty)) {
        return (const GateDecision(false, 'malformed'), null);
      }
      if (!allowOwn &&
          (src == myFullCall.toUpperCase() ||
              src == radioCall?.toUpperCase())) {
        return (const GateDecision(false, 'own-packet'), null);
      }
      if (body.startsWith('?')) {
        return (const GateDecision(false, 'generic-query'), null);
      }
      if (!body.startsWith('}')) return (GateDecision.allow, line);
      line = body.substring(1);
    }
    return (const GateDecision(false, 'malformed'), null);
  }

  static List<String> rfDigisOf(List<String> parts, {int max = maxRfDigis}) {
    final out = <String>[];
    var skipNext = false;
    for (final raw in parts.skip(1)) {
      final u = raw.trim().toUpperCase().replaceAll('*', '');
      if (u.isEmpty) continue;
      if (skipNext) {
        skipNext = false;
        continue;
      }
      if (u.startsWith('TCPIP') || u.startsWith('TCPXX')) continue;
      if (u.startsWith('Q') && _isQConstruct(u)) {
        skipNext = true;
        continue;
      }
      out.add(raw.replaceAll('*', '').trim());
      if (out.length >= max) break;
    }
    return out;
  }

  static bool _isQConstruct(String upper) => _qConstructRe.hasMatch(upper);

  static String? toIsLine({
    required String tnc2,
    required String myFullCall,
    required bool twoWay,
  }) {
    final (decision, line) = _checkedRf(tnc2, myFullCall, true);
    if (!decision.ok || line == null) return null;
    final colon = line.indexOf(':');
    final q = twoWay ? 'qAR' : 'qAO';
    return '${line.substring(0, colon)},$q,${myFullCall.toUpperCase()}${line.substring(colon)}';
  }

  static String? waypointTnc2({
    required String callsign,
    required double lat,
    required double lng,
    required String symbolTable,
    required String symbolCode,
  }) {
    final call = callsign.trim().toUpperCase();
    if (call.isEmpty || !_waypointCallRe.hasMatch(call)) {
      return null;
    }
    if (!lat.isFinite || !lng.isFinite) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    String dm(double v, int degDigits) {
      final abs = v.abs();
      final deg = abs.floor();
      final min = (abs - deg) * 60;
      return '${deg.toString().padLeft(degDigits, '0')}'
          '${min.toStringAsFixed(2).padLeft(5, '0')}';
    }

    final table = symbolTable.isEmpty ? '/' : symbolTable[0];
    final code = symbolCode.isEmpty ? '>' : symbolCode[0];
    return '$call>APRS:!${dm(lat, 2)}${lat >= 0 ? 'N' : 'S'}/'
        '${dm(lng, 3)}${lng >= 0 ? 'E' : 'W'}$table$code';
  }

  static bool directInternet(String line) {
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return false;
    return line.substring(gt + 1, colon).split(',').skip(1).any((part) {
      final p = part.trim().toUpperCase();
      return p == 'TCPIP*' || p == 'TCPXX*';
    });
  }

  static bool internetThirdParty(String line) {
    for (var depth = 0; depth < 4; depth++) {
      final colon = line.indexOf(':');
      if (colon < 0 || colon + 1 >= line.length || line[colon + 1] != '}')
        return false;
      line = line.substring(colon + 2);
      final gt = line.indexOf('>');
      final end = line.indexOf(':');
      if (gt <= 0 || end <= gt) return false;
      if (line.substring(gt + 1, end).split(',').skip(1).any((part) {
        final p = part.trim().toUpperCase().replaceAll('*', '');
        return p == 'TCPIP' || p == 'TCPXX';
      }))
        return true;
    }
    return false;
  }

  static bool noRfGateMarker(String line) {
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return true;
    return line
        .substring(gt + 1, colon)
        .split(',')
        .skip(1)
        .any(
          (part) => const {
            'TCPXX',
            'NOGATE',
            'RFONLY',
          }.contains(part.trim().toUpperCase().replaceAll('*', '')),
        );
  }

  static int rfHops(String line) {
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return 99;
    final path = line.substring(gt + 1, colon).split(',').skip(1).toList();
    return path.lastIndexWhere((p) => p.trim().endsWith('*')) + 1;
  }

  static String? messageAddressee(String body) {
    if (!body.startsWith(':')) return null;
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    final to = rest.substring(0, colon).trim();
    return to.isEmpty ? null : to.toUpperCase();
  }

  static GateDecision toRf({
    required String tnc2,
    required Set<String> heardOnRf,
    required String myFullCall,
    required bool allowMessages,
  }) {
    if (!allowMessages) return const GateDecision(false, 'is-to-rf-off');
    final line = tnc2.trim();
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return const GateDecision(false, 'malformed');
    final src = line.substring(0, gt).trim().toUpperCase();
    if (src == myFullCall.toUpperCase()) {
      return const GateDecision(false, 'own-packet');
    }
    if (noRfGateMarker(line)) return const GateDecision(false, 'no-rf-gate');
    final body = line.substring(colon + 1);
    final to = messageAddressee(body);
    if (to == null) return const GateDecision(false, 'not-a-message');
    if (!heardOnRf.contains(to)) {
      return const GateDecision(false, 'addressee-not-heard');
    }
    return GateDecision.allow;
  }

  static String? toRfLine({required String tnc2, required String rfPath}) {
    final line = tnc2.trim();
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return null;
    final src = line.substring(0, gt).trim().toUpperCase();
    final header = line.substring(gt + 1, colon);
    final body = line.substring(colon + 1);

    final parts = header
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;
    final dest = parts.first;
    if (dest.isEmpty) return null;
    final digis = rfDigisOf(parts);
    final rf = rfPath
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .where((s) => !s.toUpperCase().startsWith('TCPIP'))
        .toList();
    final path = [dest, ...digis, ...rf].join(',');
    return '$src>$path:$body';
  }

  static String dedupeKey(String tnc2) {
    final line = tnc2.trim();
    final gt = line.indexOf('>');
    final colon = line.indexOf(':');
    if (gt <= 0 || colon <= gt) return line.toUpperCase();
    final src = line.substring(0, gt).trim().toUpperCase();
    final dest = line.substring(gt + 1, colon).split(',').first.toUpperCase();
    final body = tnc2.substring(tnc2.indexOf(':') + 1);
    return '$src>$dest:$body';
  }
}

class GateDedupe {
  static const int maxEntries = 512;

  final Map<String, DateTime> _seen = {};

  bool accept(String key, {required Duration window, DateTime? now}) {
    final t = now ?? DateTime.now();
    final last = _seen[key];
    if (last != null && t.difference(last) < window) return false;
    _seen[key] = t;
    if (_seen.length > maxEntries) {
      _seen.removeWhere((_, v) => t.difference(v) >= window);
    }
    return true;
  }

  int get size => _seen.length;

  void forget(String key) => _seen.remove(key);

  void clear() => _seen.clear();
}

class HeardList {
  HeardList({this.ttl = const Duration(hours: 1)});

  final Duration ttl;
  final Map<String, DateTime> _last = {};

  void heard(String call, {DateTime? now}) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    final t = now ?? DateTime.now();
    _last.remove(c);
    _last[c] = t;
    if (_last.length > 2048) {
      _last.removeWhere((_, at) => t.difference(at) >= ttl);
      while (_last.length > 2048) {
        _last.remove(_last.keys.first);
      }
    }
  }

  bool contains(String call, {DateTime? now}) {
    final c = call.trim().toUpperCase();
    final t = _last[c];
    if (t == null) return false;
    return (now ?? DateTime.now()).difference(t) < ttl;
  }

  Set<String> active({DateTime? now}) {
    final t = now ?? DateTime.now();
    return _last.entries
        .where((e) => t.difference(e.value) < ttl)
        .map((e) => e.key)
        .toSet();
  }

  int get size => _last.length;

  void clear() => _last.clear();
}
