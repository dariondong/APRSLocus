library;

enum GroupKind {
  invite,

  joinConfirm,

  decline,

  joinRequest,

  leave,

  memberJoined,

  memberLeft,
}

class GroupMsg {
  final GroupKind kind;

  final String groupCall;

  final String name;

  const GroupMsg(this.kind, {this.groupCall = '', this.name = ''});

  @override
  String toString() => 'GroupMsg($kind, group=$groupCall, name=$name)';
}

class GroupProto {
  GroupProto._();

  static final RegExp _groupCallRe =
      RegExp(r'^[A-Z0-9]+(-[A-Z0-9]{1,2})?$');
  static final RegExp _wsRe = RegExp(r'\s+');

  static const String version = 'G2';

  static const int maxGroupCallLen = 9;

  static const int maxGroupNameLen = 24;


  static String invite(String groupCall, String name) =>
      'INVITE ${groupCall.trim().toUpperCase()} ${name.trim()}';

  static String joinConfirm(String groupCall) =>
      'JOIN_CONFIRM ${groupCall.trim().toUpperCase()}';

  static String decline(String groupCall) =>
      'DECLINE ${groupCall.trim().toUpperCase()}';

  static String joinRequest(String groupCall) =>
      'JOIN_REQ ${groupCall.trim().toUpperCase()}';

  static String leave(String groupCall) =>
      'LEFT ${groupCall.trim().toUpperCase()}';

  static String memberJoined(String call) => '【JOIN】${call.trim().toUpperCase()}';

  static String memberLeft(String call) => '【LEAVE】${call.trim().toUpperCase()}';


  static String? validateName(String name) {
    final n = name.trim();
    if (n.isEmpty) return 'empty';
    if (n.contains('\n') || n.contains('\r') || n.contains(':')) return 'invalid';
    if (n.runes.length > maxGroupNameLen) return 'too-long';
    return null;
  }

  static String? validateGroupCall(String call) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return 'empty';
    if (c.length > maxGroupCallLen) return 'too-long';
    if (!_groupCallRe.hasMatch(c)) return 'invalid';
    return null;
  }


  static GroupMsg? parse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final upper = text.toUpperCase();

    for (final tag in const ['JOIN', 'LEAVE']) {
      for (final pair in const [('【', '】'), ('[', ']')]) {
        final prefix = '${pair.$1}$tag${pair.$2}';
        if (upper.startsWith(prefix)) {
          final who = text.substring(prefix.length).trim().toUpperCase();
          if (who.isEmpty) return null;
          return GroupMsg(
            tag == 'JOIN' ? GroupKind.memberJoined : GroupKind.memberLeft,
            name: who,
          );
        }
      }
    }

    final parts = text.split(_wsRe);
    if (parts.isEmpty) return null;
    final cmd = parts.first.toUpperCase();
    final rest = parts.skip(1).toList();

    String arg(int i) => i < rest.length ? rest[i].trim().toUpperCase() : '';

    switch (cmd) {
      case 'INVITE':
        if (rest.length < 2) return null;
        final gc = arg(0);
        final name = rest.skip(1).join(' ').trim();
        if (gc.isEmpty || name.isEmpty) return null;
        return GroupMsg(GroupKind.invite, groupCall: gc, name: name);
      case 'JOIN_CONFIRM':
      case 'JACK':
        final gc = arg(0);
        return gc.isEmpty ? null : GroupMsg(GroupKind.joinConfirm, groupCall: gc);
      case 'DECLINE':
        final gc = arg(0);
        return gc.isEmpty ? null : GroupMsg(GroupKind.decline, groupCall: gc);
      case 'JOIN_REQ':
      case 'JREQ':
        final gc = arg(0);
        return gc.isEmpty
            ? null
            : GroupMsg(GroupKind.joinRequest, groupCall: gc);
      case 'LEFT':
      case 'LACK':
        final gc = arg(0);
        return gc.isEmpty ? null : GroupMsg(GroupKind.leave, groupCall: gc);
      default:
        return null;
    }
  }

  static bool isAddressedToOwner(GroupKind k) =>
      k == GroupKind.joinConfirm ||
      k == GroupKind.decline ||
      k == GroupKind.joinRequest ||
      k == GroupKind.leave;
}
