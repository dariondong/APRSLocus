enum K10MessageTx { queued, accepted, unconfirmed }

class AprsMsg {
  final String from, to, text;
  final DateTime time;
  final bool sent;
  final String? id;
  final String? groupId;
  final bool system;
  bool acked;
  K10MessageTx? k10Tx;

  int tries;

  final String? sentAs;

  final String? type;

  final double? lat;
  final double? lng;

  final String? stationCall;

  bool get translated => sentAs != null && sentAs!.isNotEmpty && sentAs != text;

  bool matchesK10Ack(String sender, String recipient, String messageId) =>
      sent &&
      k10Tx != null &&
      id == messageId &&
      to.toUpperCase() == sender.toUpperCase() &&
      from.toUpperCase() == recipient.toUpperCase();

  AprsMsg(
    this.from,
    this.to,
    this.text,
    this.time, {
    this.sent = false,
    this.id,
    this.acked = false,
    this.k10Tx,
    this.tries = 0,
    this.groupId,
    this.system = false,
    this.sentAs,
    this.type,
    this.lat,
    this.lng,
    this.stationCall,
  });

  Map<String, dynamic> toJson() => {
    'from': from,
    'to': to,
    'text': text,
    'time': time.millisecondsSinceEpoch,
    'sent': sent,
    'id': id,
    'acked': acked,
    if (k10Tx != null) 'k10Tx': k10Tx!.name,
    if (tries > 0) 'tries': tries,
    if (groupId != null) 'groupId': groupId,
    if (system) 'system': system,
    if (sentAs != null) 'sentAs': sentAs,
    if (type != null) 'type': type,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (stationCall != null) 'stationCall': stationCall,
  };

  factory AprsMsg.fromJson(Map<String, dynamic> j) => AprsMsg(
    j['from'] as String,
    j['to'] as String,
    j['text'] as String,
    DateTime.fromMillisecondsSinceEpoch(j['time'] as int),
    sent: j['sent'] as bool? ?? false,
    id: j['id'] as String?,
    acked: j['acked'] as bool? ?? false,
    k10Tx: switch (j['k10Tx']) {
      'queued' || 'unconfirmed' => K10MessageTx.unconfirmed,
      'accepted' => K10MessageTx.accepted,
      _ => null,
    },
    tries: (j['tries'] as num?)?.toInt() ?? 0,
    groupId: j['groupId'] as String?,
    system: j['system'] as bool? ?? false,
    sentAs: j['sentAs'] as String?,
    type: j['type'] as String?,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    stationCall: j['stationCall'] as String?,
  );
}
