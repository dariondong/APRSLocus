import 'dart:async';
import 'dart:convert';

import '../../data/contracts/key_value_store.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../utils/aprs_format.dart';
import 'strategy_codec.dart';

class StrategyCoordinator {
  StrategyCoordinator({
    void Function()? onChanged,
    void Function(LogLevel, String, String)? onLog,
    List<ChatGroup> Function()? chatGroups,
    List<Station> Function()? stations,
    String Function()? myCall,
    String Function()? myFullCall,
    String Function()? txPathMsg,
    String Function()? dataSourceMsg,
    bool Function()? usingRfMsg,
    void Function(String raw)? trySend,
    void Function(Packet)? pushPacket,
    void Function(String groupId, String text, {String? type})?
        addGroupSystemMessage,
    Future<KeyValueStore?> Function()? openStore,
    String Function(StrategyKind kind)? strategyKindLabel,
    String Function(String owner)? strategyClearedMsg,
    String Function(String owner, String kind)? strategyDeletedItem,
    String Function(String owner, String kind)? strategyUpdatedItem,
    String Function(String owner, String kind)? strategySharedItem,
  })  : _onChanged = onChanged ?? _noop,
        _onLog = onLog ?? _noopLog,
        _chatGroups = chatGroups ?? _defaultGroups,
        _stations = stations ?? _defaultStations,
        _myCall = myCall ?? _defaultEmpty,
        _myFullCall = myFullCall ?? _defaultEmpty,
        _txPathMsg = txPathMsg ?? _defaultEmpty,
        _dataSourceMsg = dataSourceMsg ?? _defaultEmpty,
        _usingRfMsg = usingRfMsg ?? _defaultFalse,
        _trySend = trySend ?? _noopString,
        _pushPacket = pushPacket ?? _noopPacket,
        _addGroupSystemMessage = addGroupSystemMessage ?? _noopAddSystem,
        _openStore = openStore ?? _defaultOpenStore,
        _strategyKindLabel = strategyKindLabel ?? _defaultKindLabel,
        _strategyClearedMsg = strategyClearedMsg ?? _defaultString,
        _strategyDeletedItem = strategyDeletedItem ?? _defaultPair,
        _strategyUpdatedItem = strategyUpdatedItem ?? _defaultPair,
        _strategySharedItem = strategySharedItem ?? _defaultPair;

  static void _noop() {}

  static void _noopLog(LogLevel level, String source, String message) {}

  static void _noopString(String value) {}

  static void _noopPacket(Packet p) {}

  static void _noopAddSystem(String groupId, String text, {String? type}) {}

  static String _defaultEmpty() => '';

  static String _defaultString(String value) => '';

  static String _defaultPair(String a, String b) => '';

  static String _defaultKindLabel(StrategyKind kind) => '';

  static bool _defaultFalse() => false;

  static List<ChatGroup> _defaultGroups() => <ChatGroup>[];

  static List<Station> _defaultStations() => <Station>[];

  static Future<KeyValueStore?> _defaultOpenStore() async => null;

  final void Function() _onChanged;
  final void Function(LogLevel, String, String) _onLog;
  final List<ChatGroup> Function() _chatGroups;
  final List<Station> Function() _stations;
  final String Function() _myCall;
  final String Function() _myFullCall;
  final String Function() _txPathMsg;
  final String Function() _dataSourceMsg;
  final bool Function() _usingRfMsg;
  final void Function(String) _trySend;
  final void Function(Packet) _pushPacket;
  final void Function(String groupId, String text, {String? type})
      _addGroupSystemMessage;
  final Future<KeyValueStore?> Function() _openStore;
  final String Function(StrategyKind kind) _strategyKindLabel;
  final String Function(String owner) _strategyClearedMsg;
  final String Function(String owner, String kind) _strategyDeletedItem;
  final String Function(String owner, String kind) _strategyUpdatedItem;
  final String Function(String owner, String kind) _strategySharedItem;

  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static const Duration _ackWindow = Duration(seconds: 90);

  final Map<String, StrategyItem> strategyItems = {};
  final Map<String, Map<int, List<(double, double)>>> _lineParts = {};
  final Map<String, int> _linePartsColor = {};
  final Map<String, int> _strategySeq = {};
  final Map<String, (DateTime, String, String)> _strategyAckWait = {};
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _changed() {
    if (!_detached) _onChanged();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _onLog(level, source, message);
  }

  void _emitSystem(String groupId, String text, {String? type}) {
    if (!_detached) {
      _addGroupSystemMessage(groupId, text, type: type);
    }
  }

  void load(KeyValueStore p) {
    final stratJson = p.getString('strategyItems');
    if (stratJson != null && stratJson.isNotEmpty) {
      try {
        final list = jsonDecode(stratJson) as List;
        strategyItems.clear();
        for (final j in list) {
          final it = StrategyItem.fromJson(j as Map<String, dynamic>);
          strategyItems[it.key] = it;
        }
      } catch (_) {}
    }
  }

  Future<void> save(KeyValueStore p) async {
    final stratJson = jsonEncode(
      strategyItems.values.map((e) => e.toJson()).toList(),
    );
    await p.setString('strategyItems', stratJson);
  }

  void reset() {
    strategyItems.clear();
    _lineParts.clear();
    _linePartsColor.clear();
    _strategySeq.clear();
    _strategyAckWait.clear();
  }

  int strategyAckPending(String groupCall) {
    _pruneStrategyAckWait();
    final gc = groupCall.toUpperCase();
    return _strategyAckWait.values.where((v) => v.$3 == gc).length;
  }

  void acknowledge(String ackedId, String src) {
    final sf = _strategyAckWait.remove(ackedId);
    if (sf != null) {
      _log(LogLevel.info, '策略地图', '$src 已确认收到：${sf.$2}');
    }
  }

  List<StrategyItem> strategyOf(String groupCall) => strategyItems.values
      .where((e) => e.groupCall == groupCall.toUpperCase())
      .toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  List<StrategyItem> get allStrategy => strategyItems.values.toList()
    ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  String _strategyKindText(StrategyKind k) => _strategyKindLabel(k);

  void _strategyNotice(
    String groupId,
    String owner,
    StrategyKind? kind, {
    String action = 'add',
  }) {
    final String text;
    if (action == 'clear') {
      text = _strategyClearedMsg(owner);
    } else {
      final k = _strategyKindText(kind ?? StrategyKind.point);
      text = switch (action) {
        'delete' => _strategyDeletedItem(owner, k),
        'update' => _strategyUpdatedItem(owner, k),
        _ => _strategySharedItem(owner, k),
      };
    }
    _emitSystem(groupId, text, type: 'strategy');
  }

  List<Station> strategyTeammates(ChatGroup g) {
    final out = <Station>[];
    final seen = <String>{};
    final me = _baseCall(_myCall());
    for (final member in {...g.allMemberCalls, ...g.activeMembers}) {
      final mb = _baseCall(member);
      if (mb == me) continue;
      for (final s in _stations()) {
        if (s.baseCall.toUpperCase() != mb) continue;
        if (s.lat == 0 && s.lng == 0) continue;
        if (!seen.add(s.call)) continue;
        out.add(s);
      }
    }
    return out;
  }

  ChatGroup? _groupByCall(String groupCall) => _chatGroups()
      .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
      .firstOrNull;

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  String _nextStrategyId(String groupCall) {
    final gc = groupCall.toUpperCase();
    var seq = (_strategySeq[gc] ?? 0) + 1;
    while (strategyItems
        .containsKey('$gc|${StrategyProto.makeId(_myCall(), seq)}')) {
      seq++;
    }
    _strategySeq[gc] = seq;
    return StrategyProto.makeId(_myCall(), seq);
  }

  bool _sendStrategyFrame(String groupCall, String frame) {
    if (frame.isEmpty || groupCall.isEmpty) return false;
    final gc = groupCall.toUpperCase();
    if (frame.length > StrategyProto.maxFrameLen) {
      _log(LogLevel.warn, '策略地图', '单帧超长（${frame.length}），已中止');
      return false;
    }
    final id = AprsFmt.randId();
    final raw = _usingRfMsg()
        ? AprsFmt.message(
            _myFullCall(),
            gc,
            frame,
            id,
            path: _txPathMsg(),
          )
        : AprsFmt.messageNoAck(
            _myFullCall(),
            gc,
            frame,
            id,
            path: _txPathMsg(),
          );
    _trySend(raw);
    if (_usingRfMsg()) {
      _strategyAckWait[id] = (DateTime.now(), frame, gc);
      _pruneStrategyAckWait();
    }
    _log(
      LogLevel.info,
      '策略地图',
      '发送到 $groupCall（${_usingRfMsg() ? '射频' : '网络'}）：$frame',
    );
    _pushPacket(
      Packet(
        raw,
        _myFullCall(),
        'APRS',
        'message',
        DateTime.now(),
        source: _dataSourceMsg(),
        info: '策略地图 → $groupCall：$frame',
      ),
    );
    return true;
  }

  void _pruneStrategyAckWait() {
    final cut = DateTime.now().subtract(_ackWindow);
    _strategyAckWait.removeWhere((_, v) => v.$1.isBefore(cut));
  }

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
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return false;
    final eid = id.isEmpty ? _nextStrategyId(gc) : id;
    final prev = strategyItems['$gc|$eid'];
    final item = StrategyItem(
      id: eid,
      kind: kind,
      owner: _baseCall(_myCall()),
      groupCall: gc,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      lat: lat,
      lng: lng,
      radiusM: radiusM,
      path: path,
      label: label,
      colorIndex: colorIndex >= 0 ? colorIndex : (prev?.colorIndex ?? -1),
    );
    strategyItems[item.key] = item;
    unawaited(saveStrategyNow());
    final frames = StrategyProto.encode(item);
    if (frames.isEmpty) {
      _log(LogLevel.warn, '策略地图', '元素过长，未发送（$eid）');
      _changed();
      return false;
    }
    var ok = true;
    for (final f in frames) {
      ok = _sendStrategyFrame(gc, f) && ok;
    }
    final g = _groupByCall(gc);
    if (g != null && (id.isEmpty || !_sameStrategyContent(prev, item))) {
      _strategyNotice(
        g.id,
        _baseCall(_myCall()),
        kind,
        action: id.isEmpty ? 'add' : 'update',
      );
    }
    _changed();
    return ok;
  }

  void deleteStrategy(String groupCall, String id) {
    final gc = groupCall.toUpperCase();
    final key = '$gc|$id';
    final it = strategyItems[key];
    if (it == null) return;
    strategyItems.remove(key);
    unawaited(saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} D $id');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(
        g.id,
        _baseCall(_myCall()),
        it.kind,
        action: 'delete',
      );
    }
    _changed();
  }

  void requestStrategySnapshot(String groupCall) {
    _sendStrategyFrame(
      groupCall.toUpperCase(),
      '\$M${StrategyProto.version} S',
    );
  }

  void clearStrategy(String groupCall) {
    final gc = groupCall.toUpperCase();
    strategyItems.removeWhere((k, v) => v.groupCall == gc);
    _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
    unawaited(saveStrategyNow());
    _sendStrategyFrame(gc, '\$M${StrategyProto.version} X');
    final g = _groupByCall(gc);
    if (g != null) {
      _strategyNotice(g.id, _baseCall(_myCall()), null, action: 'clear');
    }
    _changed();
  }

  int retryStrategy(String groupCall, {bool all = false}) {
    final gc = groupCall.toUpperCase();
    if (_groupByCall(gc) == null) return 0;
    final frames = <String>[];
    if (all) {
      for (final it in strategyOf(gc)) {
        frames.addAll(StrategyProto.encode(it));
      }
      frames.add('\$M${StrategyProto.version} S');
    } else {
      for (final v in _strategyAckWait.values) {
        if (v.$3 == gc) frames.add(v.$2);
      }
    }
    var n = 0;
    for (final f in frames) {
      if (_sendStrategyFrame(gc, f)) n++;
    }
    _log(LogLevel.info, '策略地图', '重发 $n 帧到 $gc');
    _changed();
    return n;
  }

  void _replySnapshot(String groupCall) {
    final gc = groupCall.toUpperCase();
    for (final it in strategyOf(gc)) {
      if (it.owner != _baseCall(_myCall())) continue;
      for (final f in StrategyProto.encode(it)) {
        _sendStrategyFrame(gc, f);
      }
    }
  }

  void ingestStrategy(String src, String groupId, StrategyFrame frame) {
    final g = _chatGroups().where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final gc = g.groupCall.toUpperCase();
    final key = '$gc|${frame.id}';
    final now = DateTime.now().millisecondsSinceEpoch;

    switch (frame.op) {
      case 'X':
        if (strategyItems.values.any((v) => v.groupCall == gc)) {
          strategyItems.removeWhere((k, v) => v.groupCall == gc);
          _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
          _log(
            LogLevel.info,
            '策略地图',
            '$gc 图层被 ${src.toUpperCase()} 清空',
          );
          unawaited(saveStrategyNow());
          _strategyNotice(g.id, _baseCall(src), null, action: 'clear');
        }
        _changed();
        return;
      case 'S':
        _replySnapshot(gc);
        _log(LogLevel.info, '策略地图', '${src.toUpperCase()} 请求快照，已重播本群元素');
        return;
      case 'D':
        final removed = strategyItems.remove(key);
        if (removed != null) {
          _lineParts.remove(key);
          unawaited(saveStrategyNow());
          _strategyNotice(
            g.id,
            _baseCall(src),
            removed.kind,
            action: 'delete',
          );
          _changed();
        }
        return;
      case 'P':
      case 'R':
      case 'C':
        final kind = frame.kind!;
        final radius = kind == StrategyKind.circle ? frame.radiusM : 0;
        _upsertStrategy(
          StrategyItem(
            id: frame.id,
            kind: kind,
            owner: _baseCall(src),
            groupCall: gc,
            updatedAt: now,
            lat: frame.lat,
            lng: frame.lng,
            radiusM: radius,
            label: frame.label,
            colorIndex: frame.colorIndex,
          ),
          notifyChat: true,
        );
        return;
      case 'L':
        _ingestLine(src, gc, frame, now);
        return;
    }
  }

  void _ingestLine(String src, String gc, StrategyFrame frame, int now) {
    final key = '$gc|${frame.id}';
    if (frame.partTotal <= 1) {
      _upsertStrategy(
        StrategyItem(
          id: frame.id,
          kind: StrategyKind.line,
          owner: _baseCall(src),
          groupCall: gc,
          updatedAt: now,
          lat: frame.path.first.$1,
          lng: frame.path.first.$2,
          path: frame.path,
          label: frame.label,
          colorIndex: frame.colorIndex,
        ),
        notifyChat: true,
      );
      return;
    }
    final parts = _lineParts.putIfAbsent(key, () => {});
    parts[frame.partIndex] = frame.path;
    if (frame.colorIndex >= 0) _linePartsColor[key] = frame.colorIndex;
    if (parts.length < frame.partTotal) return;
    final merged = <(double, double)>[];
    for (var i = 1; i <= frame.partTotal; i++) {
      final seg = parts[i];
      if (seg == null) return;
      merged.addAll(seg);
    }
    _lineParts.remove(key);
    final ci = _linePartsColor.remove(key) ?? -1;
    _upsertStrategy(
      StrategyItem(
        id: frame.id,
        kind: StrategyKind.line,
        owner: _baseCall(src),
        groupCall: gc,
        updatedAt: now,
        lat: merged.first.$1,
        lng: merged.first.$2,
        path: merged,
        colorIndex: ci,
      ),
      notifyChat: true,
    );
  }

  void _upsertStrategy(StrategyItem it, {bool notifyChat = false}) {
    final prev = strategyItems[it.key];
    final isNew = prev == null;
    strategyItems[it.key] = it;
    if (strategyItems.length > 500) {
      final oldest = strategyItems.values
          .reduce((a, b) => a.updatedAt <= b.updatedAt ? a : b);
      strategyItems.remove(oldest.key);
    }
    unawaited(saveStrategyNow());
    if (notifyChat && (isNew || !_sameStrategyContent(prev, it))) {
      final g = _groupByCall(it.groupCall);
      if (g != null) {
        _strategyNotice(
          g.id,
          it.owner,
          it.kind,
          action: isNew ? 'add' : 'update',
        );
      }
    }
    _changed();
  }

  bool _sameStrategyContent(StrategyItem? a, StrategyItem b) {
    if (a == null) return false;
    if (a.kind != b.kind ||
        a.lat != b.lat ||
        a.lng != b.lng ||
        a.radiusM != b.radiusM ||
        a.label != b.label ||
        a.colorIndex != b.colorIndex ||
        a.path.length != b.path.length) {
      return false;
    }
    for (var i = 0; i < a.path.length; i++) {
      if (a.path[i].$1 != b.path[i].$1 || a.path[i].$2 != b.path[i].$2) {
        return false;
      }
    }
    return true;
  }

  Future<void> saveStrategyNow() async {
    if (_detached) return;
    try {
      final store = await _openStore();
      if (_detached || store == null) return;
      final json = jsonEncode(
        strategyItems.values.map((e) => e.toJson()).toList(),
      );
      await store.setString('strategyItems', json);
    } catch (_) {}
  }
}
