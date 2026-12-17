import 'package:aprslocus/domain/repositories/strategy_repository.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/model/strategy_map.dart';
import 'package:flutter/foundation.dart';

class FakeStrategyRepository extends ChangeNotifier
    implements StrategyRepository {
  void publish() => notifyListeners();

  final Map<String, List<StrategyItem>> itemsByGroup = {};
  List<Station> teammates = const [];
  final Map<String, int> ackPending = {};

  bool putResult = true;
  int putCalls = 0;
  String? lastGroupCall;
  StrategyKind? lastKind;
  double? lastLat;
  double? lastLng;
  String? lastId;
  int? lastRadiusM;
  List<(double, double)>? lastPath;
  String? lastLabel;
  int? lastColorIndex;

  int deleteCalls = 0;
  String? lastDeleteGroup;
  String? lastDeleteId;
  int clearCalls = 0;
  int requestSnapshotCalls = 0;
  String? lastSnapshotGroup;
  int retryCalls = 0;
  String? lastRetryGroup;
  bool? lastRetryAll;
  int retryResult = 0;

  @override
  List<StrategyItem> strategyOf(String groupCall) =>
      itemsByGroup[groupCall] ?? const <StrategyItem>[];

  @override
  List<Station> strategyTeammates(ChatGroup g) => teammates;

  @override
  int strategyAckPending(String groupCall) => ackPending[groupCall] ?? 0;

  @override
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
  }) {
    putCalls++;
    lastGroupCall = groupCall;
    lastKind = kind;
    lastLat = lat;
    lastLng = lng;
    lastId = id;
    lastRadiusM = radiusM;
    lastPath = path;
    lastLabel = label;
    lastColorIndex = colorIndex;
    return putResult;
  }

  @override
  void deleteStrategy(String groupCall, String id) {
    deleteCalls++;
    lastDeleteGroup = groupCall;
    lastDeleteId = id;
  }

  @override
  void requestStrategySnapshot(String groupCall) {
    requestSnapshotCalls++;
    lastSnapshotGroup = groupCall;
  }

  @override
  void clearStrategy(String groupCall) {
    clearCalls++;
  }

  @override
  int retryStrategy(String groupCall, {bool all = false}) {
    retryCalls++;
    lastRetryGroup = groupCall;
    lastRetryAll = all;
    return retryResult;
  }
}
