import 'package:aprslocus/domain/repositories/guide_repository.dart';
import 'package:flutter/foundation.dart';

class FakeGuideRepository extends ChangeNotifier implements GuideRepository {
  final Set<String> seen = {};

  @override
  bool isSeen(String id) => seen.contains(id);

  @override
  void markSeen(String id) {
    if (!seen.add(id)) return;
    notifyListeners();
  }

  @override
  void resetSeen() {
    if (seen.isEmpty) return;
    seen.clear();
    notifyListeners();
  }
}
