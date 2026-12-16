import '../../model/strategy_map.dart';

abstract class StrategyPort {
  void ingestStrategy(String src, String groupId, StrategyFrame frame);

  void acknowledgeStrategy(String id, String src);
}
