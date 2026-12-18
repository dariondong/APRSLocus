import '../../domain/services/strategy_strings.dart';
import '../../l10n/app_localizations.dart';
import '../../model/strategy_map.dart';

class StrategyStringsAdapter implements StrategyStrings {
  StrategyStringsAdapter({required this.l10n});

  final AppLocalizations Function() l10n;

  @override
  String strategyKindLabel(StrategyKind kind) => switch (kind) {
    StrategyKind.point => l10n().strategyAddPoint,
    StrategyKind.line => l10n().strategyAddLine,
    StrategyKind.circle => l10n().strategyAddCircle,
    StrategyKind.rally => l10n().strategyAddRally,
  };

  @override
  String strategyClearedMsg(String owner) => l10n().strategyClearedMsg(owner);

  @override
  String strategyDeletedItem(String owner, String kind) =>
      l10n().strategyDeletedItem(owner, kind);

  @override
  String strategyUpdatedItem(String owner, String kind) =>
      l10n().strategyUpdatedItem(owner, kind);

  @override
  String strategySharedItem(String owner, String kind) =>
      l10n().strategySharedItem(owner, kind);
}
