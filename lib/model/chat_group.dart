enum GroupMemberStatus { pending, joined, declined, left, timeout, blocked }

class ChatGroup {
  final String id;
  String name;
  final String groupCall;
  final String owner;
  final DateTime createdAt;

  final Map<String, GroupMemberStatus> memberStatus;

  final Set<String> activeMembers;

  final Set<String> blockedMembers;

  ChatGroup({
    required this.id,
    required this.name,
    required this.groupCall,
    required this.owner,
    DateTime? createdAt,
    Map<String, GroupMemberStatus>? memberStatus,
    Set<String>? activeMembers,
    Set<String>? blockedMembers,
  }) : createdAt = createdAt ?? DateTime.now(),
       memberStatus = memberStatus ?? {},
       activeMembers = activeMembers ?? {},
       blockedMembers = blockedMembers ?? {};

  Set<String> get allMemberCalls => {...memberStatus.keys, ...activeMembers};

  Set<String> get confirmedMembers => {
    ...memberStatus.entries
        .where(
          (e) =>
              e.value == GroupMemberStatus.joined ||
              e.value == GroupMemberStatus.pending,
        )
        .map((e) => e.key),
    ...activeMembers,
  };

  Set<String> get recipients => {
    ...memberStatus.entries
        .where((e) => e.value == GroupMemberStatus.joined)
        .map((e) => e.key),
    ...activeMembers,
  }.where((m) => !blockedMembers.contains(m)).toSet();

  bool isOwner(String call) => call.toUpperCase() == owner.toUpperCase();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'groupCall': groupCall,
    'owner': owner,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'memberStatus': memberStatus.map((k, v) => MapEntry(k, v.index)),
    'activeMembers': activeMembers.toList(),
    'blockedMembers': blockedMembers.toList(),
  };

  factory ChatGroup.fromJson(Map<String, dynamic> j) => ChatGroup(
    id: j['id'] as String,
    name: j['name'] as String,
    groupCall: j['groupCall'] as String,
    owner: j['owner'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(j['createdAt'] as int),
    memberStatus:
        (j['memberStatus'] as Map<String, dynamic>?)?.map(
          (k, v) => MapEntry(k, GroupMemberStatus.values[v as int]),
        ) ??
        {},
    activeMembers: Set<String>.from(j['activeMembers'] as List? ?? []),
    blockedMembers: Set<String>.from(j['blockedMembers'] as List? ?? []),
  );
}
