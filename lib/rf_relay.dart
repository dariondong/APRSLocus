import 'kiss.dart' show Ax25;

enum RfStatus {
  idle,
  waitingIngress,
  ingress,
  noIngress,
  waitingAck,
  ack,
  rej,
  noAck,
  txAccepted,
  txUnconfirmed,
}

/// Conservative RF extension helpers. Never re-encode a digipeated payload.
class RfRelay {
  static final callPattern = RegExp(r'^[A-Z0-9]{1,6}(?:-(?:[0-9]|1[0-5]))?$');
  static bool validCall(String call) => callPattern.hasMatch(call);

  static String? source(String line) {
    final i = line.indexOf('>');
    if (i <= 0) return null;
    final call = line.substring(0, i).toUpperCase();
    return validCall(call) ? call : null;
  }

  static String? key(String line) {
    final i = line.indexOf('>');
    final j = line.indexOf(':');
    if (i <= 0 || j <= i) return null;
    final dest = line.substring(i + 1, j).split(',').first.toUpperCase();
    return '${line.substring(0, i).toUpperCase()}>$dest:${line.substring(j + 1)}';
  }

  static bool position(String line) {
    final i = line.indexOf(':');
    return i >= 0 && i + 1 < line.length && "!=/@'`".contains(line[i + 1]);
  }

  static final _wide = RegExp(r'^WIDE([1-7])$');
  static const maxRfDigis = 8;
  static const maxFrameLength = 330;

  static String _callAt(List<int> frame, int offset) {
    final (call, ssid, _) = Ax25.readAddress(frame, offset);
    return ssid == 0 ? call : '$call-$ssid';
  }

  /// Validate shifted address bytes before making routing decisions.
  static bool _validAddress(List<int> frame, int offset) {
    for (var i = 0; i < 6; i++) {
      final b = frame[offset + i];
      if (b < 0 || b > 255 || (b & 1) != 0) return false;
    }
    return validCall(_callAt(frame, offset));
  }

  /// Reject malformed UI frames, overlong paths and non-contiguous H bits.
  static int? _infoOffset(List<int> frame, int maxLength) {
    if (frame.length < 17 ||
        frame.length > maxLength ||
        !_validAddress(frame, 0) ||
        !_validAddress(frame, 7) ||
        (frame[6] & 1) != 0) {
      return null;
    }
    var offset = 14;
    var last = (frame[13] & 1) != 0;
    var seenUnused = false;
    var count = 0;
    while (!last) {
      if (++count > maxRfDigis ||
          offset + 7 > frame.length ||
          !_validAddress(frame, offset)) {
        return null;
      }
      final flags = frame[offset + 6];
      final used = (flags & 0x80) != 0;
      if (used && seenUnused) return null;
      if (!used) seenUnused = true;
      last = (flags & 1) != 0;
      offset += 7;
    }
    if (offset + 2 >= frame.length ||
        (frame[offset] & 0xef) != 3 ||
        frame[offset + 1] != 0xf0) {
      return null;
    }
    return offset + 2;
  }

  /// Ignore the changing path but keep both SSIDs and exact information bytes.
  static String? rfKey(List<int> frame, {int maxLength = maxFrameLength}) {
    final info = _infoOffset(frame, maxLength);
    if (info == null) return null;
    return 'rf:${_callAt(frame, 7)}>${_callAt(frame, 0)}:'
        '${String.fromCharCodes(frame.sublist(info))}';
  }

  /// New-N traced digipeating: consume the FIRST unused address only.
  /// N=1 replaces the alias with our used call; N>1 inserts our used call
  /// and leaves the decremented WIDEn-(N-1) for the next station.
  /// maxWide=1 is a fill-in; operators may opt into classes 2..7.
  /// Never truncate a path or payload to fit the selected link's TX buffer.
  static List<int>? digipeat(
    List<int> frame,
    String local, {
    int maxWide = 1,
    int maxLength = maxFrameLength,
  }) {
    if (!validCall(local) || maxWide < 1 || maxWide > 7) return null;
    final info = _infoOffset(frame, maxLength);
    if (info == null || _callAt(frame, 7) == local || frame[info] == 0x7d) {
      return null;
    }
    final end = info - 2;
    int? firstUnused;
    for (var offset = 14; offset < end; offset += 7) {
      final (call, ssid, _) = Ax25.readAddress(frame, offset);
      final used = (frame[offset + 6] & 0x80) != 0;
      if (call.startsWith('TCPIP') || call.startsWith('TCPXX')) return null;
      if (call == 'NOGATE' || call == 'RFONLY') return null;
      if (_callAt(frame, offset) == local) return null;
      if (!used) {
        firstUnused ??= offset;
        if (call.startsWith('WIDE')) {
          final match = _wide.firstMatch(call);
          final n = match == null ? 0 : int.parse(match.group(1)!);
          if (ssid < 1 || ssid > n) return null;
        }
      }
    }
    if (firstUnused == null) return null;
    final offset = firstUnused;
    final (alias, remaining, last) = Ax25.readAddress(frame, offset);
    final match = _wide.firstMatch(alias);
    if (match == null || int.parse(match.group(1)!) > maxWide) return null;
    final out = List<int>.of(frame);
    final localAddress = Ax25.address(local, last: remaining == 1 && last);
    localAddress[6] |= 0x80;
    if (remaining == 1) {
      out.setRange(offset, offset + 7, localAddress);
      return out;
    }
    final count = (end - 14) ~/ 7;
    if (count >= maxRfDigis || frame.length + 7 > maxLength) return null;
    final next = frame.sublist(offset, offset + 7);
    next[6] = (next[6] & 0xe1) | ((remaining - 1) << 1);
    out.replaceRange(offset, offset + 7, [...localAddress, ...next]);
    return out;
  }

  static List<int>? fillIn(
    List<int> frame,
    String local, {
    int maxLength = maxFrameLength,
  }) => digipeat(frame, local, maxLength: maxLength);

  /// Third-party transmission through the selected RF path. Preserve the
  /// internet sender inside the information field, with loop prevention tags.
  static String? thirdParty(
    String line,
    String local, {
    String rfHeader = 'APALOC',
  }) {
    final src = source(line);
    final i = line.indexOf('>');
    final j = line.indexOf(':');
    if (!validCall(local) ||
        src == null ||
        src == local ||
        j <= i ||
        j + 1 >= line.length ||
        line.contains('\r') ||
        line.contains('\n')) {
      return null;
    }
    final outer = rfHeader.split(',');
    if (outer.length > maxRfDigis + 1 ||
        outer.any(
          (address) =>
              !validCall(address) ||
              address.startsWith('TCPIP') ||
              address.startsWith('TCPXX'),
        )) {
      return null;
    }
    final parts = line.substring(i + 1, j).split(',');
    final dest = parts.first.toUpperCase();
    if (!validCall(dest) ||
        line[j + 1] == '}' ||
        parts
            .skip(1)
            .any(
              (p) => const [
                'NOGATE',
                'RFONLY',
                'TCPXX',
              ].contains(p.toUpperCase().replaceAll('*', '')),
            )) {
      return null;
    }
    return '$local>$rfHeader:}$src>$dest,TCPIP,$local*:${line.substring(j + 1)}';
  }

  /// qAR/qAO indicates an RF ingress; don't treat our own gate or direct
  /// TCPIP uploads as over-the-air confirmation.
  static String? receivingGate(String line, String local) {
    final i = line.indexOf('>');
    final j = line.indexOf(':');
    if (i <= 0 || j <= i) return null;
    final path = line.substring(i + 1, j).split(',');
    if (path.any(
      (p) =>
          p.toUpperCase().startsWith('TCPIP') ||
          p.toUpperCase().startsWith('TCPXX'),
    )) {
      return null;
    }
    for (var n = 1; n + 1 < path.length; n++) {
      if (const ['qAR', 'qAO', 'qAr', 'qAo'].contains(path[n])) {
        final gate = path[n + 1].toUpperCase();
        return validCall(gate) && gate != local ? gate : null;
      }
    }
    return null;
  }
}
