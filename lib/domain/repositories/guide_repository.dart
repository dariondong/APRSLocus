import 'package:flutter/foundation.dart';

abstract class GuideRepository implements Listenable {
  bool isSeen(String id);
  void markSeen(String id);
  void resetSeen();
}
