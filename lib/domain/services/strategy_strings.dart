import '../../model/strategy_map.dart';

abstract class StrategyStrings {
  String strategyKindLabel(StrategyKind kind);

  String strategyClearedMsg(String owner);

  String strategyDeletedItem(String owner, String kind);

  String strategyUpdatedItem(String owner, String kind);

  String strategySharedItem(String owner, String kind);
}
