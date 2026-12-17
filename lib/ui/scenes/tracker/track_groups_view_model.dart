import '../../../domain/repositories/track_group_repository.dart';
import '../../../model/chat_group.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

class TrackGroupsState {
  final List<ChatGroup> groups;
  final Map<String, int> onlineCounts;
  final List<String> candidates;
  final Set<String> pickedCalls;

  TrackGroupsState({
    List<ChatGroup> groups = const [],
    Map<String, int> onlineCounts = const {},
    List<String> candidates = const [],
    Set<String> pickedCalls = const {},
  })  : groups = List<ChatGroup>.unmodifiable(groups),
        onlineCounts = Map<String, int>.unmodifiable(onlineCounts),
        candidates = List<String>.unmodifiable(candidates),
        pickedCalls = Set<String>.unmodifiable(pickedCalls);

  const TrackGroupsState.initial()
      : groups = const [],
        onlineCounts = const {},
        candidates = const [],
        pickedCalls = const {};

  int onlineCountFor(ChatGroup group) => onlineCounts[group.id] ?? 0;

  TrackGroupsState copyWith({
    List<ChatGroup>? groups,
    Map<String, int>? onlineCounts,
    List<String>? candidates,
    Set<String>? pickedCalls,
  }) {
    return TrackGroupsState(
      groups: groups ?? this.groups,
      onlineCounts: onlineCounts ?? this.onlineCounts,
      candidates: candidates ?? this.candidates,
      pickedCalls: pickedCalls ?? this.pickedCalls,
    );
  }
}

class TrackGroupsViewModel extends ViewModel<TrackGroupsState> {
  final TrackGroupRepository _repo;
  final Set<String> _picked = <String>{};
  bool _disposed = false;

  TrackGroupsViewModel({
    required this._repo,
  }) : super(const TrackGroupsState.initial()) {
    _repo.addListener(_onRepoChanged);
    _sync();
  }

  void _onRepoChanged() {
    if (_disposed) return;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final groups = List<ChatGroup>.from(_repo.chatGroups)
      ..sort((a, b) => a.name.compareTo(b.name));

    final onlineSet = <String>{};
    final candidates = <String>[];
    final seen = <String>{};
    final myCallUpper = _repo.myFullCall.toUpperCase();

    for (final s in _repo.stations) {
      final upper = s.call.toUpperCase();
      if (s.effectiveStatus != St.offline) {
        onlineSet.add(upper);
      }
      if (!_repo.stationAllowedFor(s)) continue;
      if (upper == myCallUpper) continue;
      if (seen.add(upper)) {
        candidates.add(upper);
      }
    }
    candidates.sort();

    final onlineCounts = <String, int>{};
    for (final g in groups) {
      var count = 0;
      for (final m in g.confirmedMembers) {
        if (onlineSet.contains(m)) {
          count++;
        }
      }
      onlineCounts[g.id] = count;
    }

    state = TrackGroupsState(
      groups: groups,
      onlineCounts: onlineCounts,
      candidates: candidates,
      pickedCalls: Set<String>.of(_picked),
    );
  }

  void clearPicked() {
    if (_disposed || _picked.isEmpty) return;
    _picked.clear();
    state = state.copyWith(pickedCalls: const {});
  }

  void setPicked(String call, bool selected) {
    if (_disposed) return;
    final changed = selected ? _picked.add(call) : _picked.remove(call);
    if (!changed) return;
    state = state.copyWith(pickedCalls: Set<String>.of(_picked));
  }

  void addManualCalls(String rawText) {
    if (_disposed) return;
    final text = rawText.trim();
    if (text.isEmpty) return;
    var changed = false;
    for (final part in text.split(RegExp(r'[,\s;，；]'))) {
      final c = part.trim().toUpperCase();
      if (c.isEmpty) continue;
      if (!RegExp(r'^[A-Z0-9]+-[A-Z0-9]+$').hasMatch(c) &&
          !RegExp(r'^[A-Z0-9]+$').hasMatch(c)) {
        continue;
      }
      if (_picked.add(c)) {
        changed = true;
      }
    }
    if (changed) {
      state = state.copyWith(pickedCalls: Set<String>.of(_picked));
    }
  }

  ChatGroup buildQuickGroup(String rawName, {required String fallbackName}) {
    final trimmed = rawName.trim();
    final name = trimmed.isEmpty ? fallbackName : trimmed;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final g = ChatGroup(
      id: 'track_$nowMs',
      name: name,
      groupCall: 'T${nowMs % 100000}',
      owner: _repo.myCall,
    );
    for (final c in _picked) {
      g.memberStatus[c] = GroupMemberStatus.joined;
    }
    return g;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }
}
