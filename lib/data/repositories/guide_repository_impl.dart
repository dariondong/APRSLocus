import 'package:flutter/foundation.dart';
import '../../domain/repositories/guide_repository.dart';
import '../contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

class GuideRepositoryImpl extends ChangeNotifier
    implements GuideRepository, PersistableSection {
  GuideRepositoryImpl({VoidCallback? onPersist, VoidCallback? onChanged})
      : _onPersist = onPersist,
        _onChanged = onChanged;

  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;

  final Set<String> _seen = <String>{};

  List<String> get seenIds => _seen.toList();

  @override
  bool isSeen(String id) => _seen.contains(id);

  @override
  void markSeen(String id) {
    if (!_seen.add(id)) return;
    _onPersist?.call();
    notifyListeners();
    _onChanged?.call();
  }

  @override
  void resetSeen() {
    if (_seen.isEmpty) return;
    _seen.clear();
    _onPersist?.call();
    notifyListeners();
    _onChanged?.call();
  }

  @override
  Set<String> get prefKeys => const {'guideSeen'};

  @override
  Future<void> load(PreferencesDao prefs) async {
    final seen = prefs.getStringList('guideSeen');
    if (seen != null) loadSeen(seen);
  }

  @override
  Future<void> save(PrefWriteCache writer) async {
    await writer.setStringList('guideSeen', _seen.toList());
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void loadSeen(Iterable<String> ids) {
    _seen
      ..clear()
      ..addAll(ids);
  }

  void reset() {
    _seen.clear();
  }
}
