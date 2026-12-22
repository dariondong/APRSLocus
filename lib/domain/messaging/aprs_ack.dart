final _ackPattern = RegExp(
  r'^(ack|rej)([A-Za-z0-9]{1,5})(?:\}[A-Za-z0-9]{0,2})?$',
  caseSensitive: false,
);

typedef AprsAck = ({String recipient, String id, bool accepted});

AprsAck? parseAprsAck(String body) {
  if (!body.startsWith(':')) return null;
  final separator = body.indexOf(':', 1);
  if (separator < 2) return null;
  final match = _ackPattern.firstMatch(body.substring(separator + 1).trim());
  if (match == null) return null;
  return (
    recipient: body.substring(1, separator).trim().toUpperCase(),
    id: match[2]!,
    accepted: match[1]!.toLowerCase() == 'ack',
  );
}
