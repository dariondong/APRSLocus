import 'package:flutter/foundation.dart';
import '../../domain/repositories/guide_repository.dart';

class GuideRepositoryImpl extends ChangeNotifier implements GuideRepository {
  final Set<String> _seen = <String>{};

  List<String> get seenIds => _seen.toList();

  @override
  bool isSeen(String id) => _seen.contains(id);

  @override
  void markSeen(String id) {
    if (!_seen.add(id)) return;
    notifyListeners();
  }

  @override
  void resetSeen() {
    if (_seen.isEmpty) return;
    _seen.clear();
    notifyListeners();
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
