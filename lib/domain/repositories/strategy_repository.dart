import 'package:flutter/foundation.dart';

import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../model/chat_group.dart';

abstract class StrategyRepository implements Listenable {
  List<StrategyItem> strategyOf(String groupCall);
  List<Station> strategyTeammates(ChatGroup g);
  int strategyAckPending(String groupCall);
  bool putStrategy(
    String groupCall,
    StrategyKind kind, {
    required double lat,
    required double lng,
    String id = '',
    int radiusM = 0,
    List<(double, double)> path = const [],
    String label = '',
    int colorIndex = -1,
  });
  void deleteStrategy(String groupCall, String id);
  void requestStrategySnapshot(String groupCall);
  void clearStrategy(String groupCall);
  int retryStrategy(String groupCall, {bool all = false});
}
