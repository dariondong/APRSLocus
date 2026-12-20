import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../contracts/persistable_section.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../utils/aprs_format.dart';
import '../repositories/identity_repository.dart';
import '../repositories/strategy_repository.dart';
import '../services/coordinator_store.dart';
import '../services/group_chat_port.dart';
import '../services/message_tx_port.dart';
import '../services/station_directory.dart';
import '../services/strategy_event_sink.dart';
import '../services/strategy_port.dart';
import '../services/strategy_strings.dart';
import '../services/transport_service.dart';
import 'strategy_codec.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

class StrategyCoordinator
    with ChangeNotifier
    implements StrategyPort, StrategyRepository, PersistableSection {
  StrategyCoordinator({
    required IdentityRepository identity,
    required TransportService transport,
    required MessageTxPort messageTx,
    required GroupChatPort groupChat,
    required StationDirectory stationDirectory,
    required StrategyEventSink events,
    required StrategyStrings strings,
    required CoordinatorStore store,
  }) : _identity = identity,
       _transport = transport,
       _messageTx = messageTx,
       _groupChat = groupChat,
       _stationDirectory = stationDirectory,
       _events = events,
       _strings = strings,
       _store = store;

  final IdentityRepository _identity;
  final TransportService _transport;
  final MessageTxPort _messageTx;
  final GroupChatPort _groupChat;
  final StationDirectory _stationDirectory;
  final StrategyEventSink _events;
  final StrategyStrings _strings;
  final CoordinatorStore _store;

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
    if (_detached) return;
    notifyListeners();
    _events.onChanged();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _events.onLog(level, source, message);
  }

  void _emitSystem(String groupId, String text, {String? type}) {
    if (!_detached) {
      _groupChat.addGroupSystemMessage(groupId, text, type: type);
    }
  }

  @override
  Set<String> get prefKeys => const {'strategyItems'};

  @override
  Future<void> load(PrefReader p) async {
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

  @override
  Future<void> save(PrefWriter p) async {
    final stratJson = jsonEncode(
      strategyItems.values.map((e) => e.toJson()).toList(),
    );
    await p.setString('strategyItems', stratJson);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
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

  @override
  void acknowledgeStrategy(String id, String src) => acknowledge(id, src);

  List<StrategyItem> strategyOf(String groupCall) =>
      strategyItems.values
          .where((e) => e.groupCall == groupCall.toUpperCase())
          .toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  List<StrategyItem> get allStrategy =>
      strategyItems.values.toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

  String _strategyKindText(StrategyKind k) => _strings.strategyKindLabel(k);

  void _strategyNotice(
    String groupId,
    String owner,
    StrategyKind? kind, {
    String action = 'add',
  }) {
    final String text;
    if (action == 'clear') {
      text = _strings.strategyClearedMsg(owner);
    } else {
      final k = _strategyKindText(kind ?? StrategyKind.point);
      text = switch (action) {
        'delete' => _strings.strategyDeletedItem(owner, k),
        'update' => _strings.strategyUpdatedItem(owner, k),
        _ => _strings.strategySharedItem(owner, k),
      };
    }
    _emitSystem(groupId, text, type: 'strategy');
  }

  List<Station> strategyTeammates(ChatGroup g) {
    final out = <Station>[];
    final seen = <String>{};
    final me = _baseCall(_identity.myCall);
    for (final member in {...g.allMemberCalls, ...g.activeMembers}) {
      final mb = _baseCall(member);
      if (mb == me) continue;
      for (final s in _stationDirectory.stations) {
        if (s.baseCall.toUpperCase() != mb) continue;
        if (s.lat == 0 && s.lng == 0) continue;
        if (!seen.add(s.call)) continue;
        out.add(s);
      }
    }
    return out;
  }

  ChatGroup? _groupByCall(String groupCall) => _groupChat.chatGroups
      .where((g) => g.groupCall.toUpperCase() == groupCall.toUpperCase())
      .firstOrNull;

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  String _nextStrategyId(String groupCall) {
    final gc = groupCall.toUpperCase();
    var seq = (_strategySeq[gc] ?? 0) + 1;
    while (strategyItems.containsKey(
      '$gc|${StrategyProto.makeId(_identity.myCall, seq)}',
    )) {
      seq++;
    }
    _strategySeq[gc] = seq;
    return StrategyProto.makeId(_identity.myCall, seq);
  }

  bool _sendStrategyFrame(String groupCall, String frame) {
    if (frame.isEmpty || groupCall.isEmpty) return false;
    final gc = groupCall.toUpperCase();
    if (frame.length > StrategyProto.maxFrameLen) {
      _log(LogLevel.warn, '策略地图', '单帧超长（${frame.length}），已中止');
      return false;
    }
    final id = AprsFmt.randId();
    final raw = _transport.usingRfMsg
        ? AprsFmt.message(
            _identity.myFullCall,
            gc,
            frame,
            id,
            path: _transport.txPathMsg,
          )
        : AprsFmt.messageNoAck(
            _identity.myFullCall,
            gc,
            frame,
            id,
            path: _transport.txPathMsg,
          );
    if (!_messageTx.trySend(raw)) return false;
    if (_transport.usingRfMsg) {
      _strategyAckWait[id] = (DateTime.now(), frame, gc);
      _pruneStrategyAckWait();
    }
    _log(
      LogLevel.info,
      '策略地图',
      '发送到 $groupCall（${_transport.usingRfMsg ? '射频' : '网络'}）：$frame',
    );
    _transport.pushPacket(
      Packet(
        raw,
        _identity.myFullCall,
        'APRS',
        'message',
        DateTime.now(),
        source: _transport.dataSourceMsg,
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
      owner: _baseCall(_identity.myCall),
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
        _baseCall(_identity.myCall),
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
        _baseCall(_identity.myCall),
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
      _strategyNotice(g.id, _baseCall(_identity.myCall), null, action: 'clear');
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
      if (it.owner != _baseCall(_identity.myCall)) continue;
      for (final f in StrategyProto.encode(it)) {
        _sendStrategyFrame(gc, f);
      }
    }
  }

  void ingestStrategy(String src, String groupId, StrategyFrame frame) {
    final g = _groupChat.chatGroups.where((g) => g.id == groupId).firstOrNull;
    if (g == null) return;
    final gc = g.groupCall.toUpperCase();
    final key = '$gc|${frame.id}';
    final now = DateTime.now().millisecondsSinceEpoch;

    switch (frame.op) {
      case 'X':
        if (strategyItems.values.any((v) => v.groupCall == gc)) {
          strategyItems.removeWhere((k, v) => v.groupCall == gc);
          _lineParts.removeWhere((k, _) => k.startsWith('$gc|'));
          _log(LogLevel.info, '策略地图', '$gc 图层被 ${src.toUpperCase()} 清空');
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
          _strategyNotice(g.id, _baseCall(src), removed.kind, action: 'delete');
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
      final oldest = strategyItems.values.reduce(
        (a, b) => a.updatedAt <= b.updatedAt ? a : b,
      );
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
      final store = await _store.openStore();
      if (_detached || store == null) return;
      final json = jsonEncode(
        strategyItems.values.map((e) => e.toJson()).toList(),
      );
      await store.setString('strategyItems', json);
    } catch (_) {}
  }
}
