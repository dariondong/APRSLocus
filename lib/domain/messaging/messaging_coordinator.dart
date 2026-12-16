import 'dart:async';
import 'dart:convert';

import '../../data/contracts/key_value_store.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../model/ssid_remote.dart';
import '../../model/station.dart';
import '../../model/strategy_map.dart';
import '../../utils/aprs_format.dart';
import '../radio/rf_relay_controller.dart';
import 'group_protocol.dart';
import 'strategy_codec.dart';

class MsgResend {
  MsgResend(this.id, this.raw, this.to, this.dueAt);

  final String id;

  final String raw;

  final String to;

  DateTime dueAt;

  final DateTime startedAt = DateTime.now();

  int tries = 0;
}

class MessagingCoordinator {
  MessagingCoordinator({
    void Function()? onChanged,
    void Function()? onPersist,
    void Function(LogLevel, String, String)? onLog,
    String Function()? myCall,
    String Function()? myFullCall,
    String Function()? dataSourceMsg,
    String Function()? txPathMsg,
    bool Function()? msgLinkUp,
    bool Function()? usingRfMsg,
    int Function()? k10MessageByteLimit,
    int Function()? tncMaxMsgLen,
    String? Function(String raw, {void Function(bool)? onK10Result})?
        sendRawMsg,
    void Function()? markTx,
    void Function()? bumpPacketsTx,
    void Function(Packet)? pushPacket,
    void Function(String)? bumpAchievement,
    void Function(String src, String text, String? groupId)? emitNewMessage,
    List<Station> Function()? stations,
    void Function()? bumpStationsVersion,
    void Function()? saveStations,
    List<ChatGroup> Function()? chatGroups,
    void Function(String groupId, String src)? noteGroupSender,
    bool Function(String src, String? groupId, GroupMsg proto)?
        handleGroupProtocol,
    void Function(String src, String groupId, StrategyFrame frame)?
        ingestStrategy,
    void Function(String id, String src)? acknowledgeStrategy,
    int Function(String groupCall, String text, {String? groupId})?
        sendGroupMessage,
    bool Function()? acnConnected,
    void Function()? onSsidActivate,
    void Function()? onSsidBeacon,
    void Function()? onSsidStop,
    bool Function(String call)? isValidCallsign,
    String Function()? msgLocation,
    bool Function()? canSaveMessages,
    Future<KeyValueStore?> Function()? openStore,
  })  : _onChanged = onChanged ?? _noop,
        _onPersist = onPersist ?? _noop,
        _onLog = onLog ?? _noopLog,
        _myCall = myCall ?? _defaultString,
        _myFullCall = myFullCall ?? _defaultString,
        _dataSourceMsg = dataSourceMsg ?? _defaultString,
        _txPathMsg = txPathMsg ?? _defaultString,
        _msgLinkUp = msgLinkUp ?? _defaultFalse,
        _usingRfMsg = usingRfMsg ?? _defaultFalse,
        _k10MessageByteLimit = k10MessageByteLimit ?? _defaultLimit,
        _tncMaxMsgLen = tncMaxMsgLen ?? _defaultLimit,
        _sendRawMsg = sendRawMsg ?? _defaultSendRawMsg,
        _markTx = markTx ?? _noop,
        _bumpPacketsTx = bumpPacketsTx ?? _noop,
        _pushPacket = pushPacket ?? _noopPacket,
        _bumpAchievement = bumpAchievement ?? _noopString,
        _emitNewMessage = emitNewMessage ?? _noopEmit,
        _stations = stations ?? _defaultStations,
        _bumpStationsVersion = bumpStationsVersion ?? _noop,
        _saveStations = saveStations ?? _noop,
        _chatGroups = chatGroups ?? _defaultGroups,
        _noteGroupSender = noteGroupSender ?? _noopPair,
        _handleGroupProtocol = handleGroupProtocol ?? _defaultHandleProtocol,
        _ingestStrategy = ingestStrategy ?? _noopIngest,
        _acknowledgeStrategy = acknowledgeStrategy ?? _noopPair,
        _sendGroupMessage = sendGroupMessage ?? _defaultSendGroupMessage,
        _acnConnected = acnConnected ?? _defaultFalse,
        _onSsidActivate = onSsidActivate ?? _noop,
        _onSsidBeacon = onSsidBeacon ?? _noop,
        _onSsidStop = onSsidStop ?? _noop,
        _isValidCallsign = isValidCallsign ?? _defaultFalseString,
        _msgLocation = msgLocation ?? _defaultString,
        _canSaveMessages = canSaveMessages ?? _defaultTrue,
        _openStore = openStore ?? _defaultOpenStore;

  static void _noop() {}

  static void _noopLog(LogLevel level, String source, String message) {}

  static void _noopString(String value) {}

  static void _noopPair(String a, String b) {}

  static void _noopEmit(String src, String text, String? groupId) {}

  static void _noopIngest(String src, String groupId, StrategyFrame frame) {}

  static void _noopPacket(Packet p) {}

  static String _defaultString() => '';

  static bool _defaultFalse() => false;

  static bool _defaultTrue() => true;

  static bool _defaultFalseString(String call) => false;

  static int _defaultLimit() => 67;

  static int _defaultSendGroupMessage(
    String groupCall,
    String text, {
    String? groupId,
  }) =>
      0;

  static bool _defaultHandleProtocol(
    String src,
    String? groupId,
    GroupMsg proto,
  ) =>
      false;

  static List<Station> _defaultStations() => <Station>[];

  static List<ChatGroup> _defaultGroups() => <ChatGroup>[];

  static String? _defaultSendRawMsg(
    String raw, {
    void Function(bool)? onK10Result,
  }) =>
      null;

  static Future<KeyValueStore?> _defaultOpenStore() async => null;

  final void Function() _onChanged;
  final void Function() _onPersist;
  final void Function(LogLevel, String, String) _onLog;
  final String Function() _myCall;
  final String Function() _myFullCall;
  final String Function() _dataSourceMsg;
  final String Function() _txPathMsg;
  final bool Function() _msgLinkUp;
  final bool Function() _usingRfMsg;
  final int Function() _k10MessageByteLimit;
  final int Function() _tncMaxMsgLen;
  final String? Function(String raw, {void Function(bool)? onK10Result})
      _sendRawMsg;
  final void Function() _markTx;
  final void Function() _bumpPacketsTx;
  final void Function(Packet) _pushPacket;
  final void Function(String) _bumpAchievement;
  final void Function(String src, String text, String? groupId)
      _emitNewMessage;
  final List<Station> Function() _stations;
  final void Function() _bumpStationsVersion;
  final void Function() _saveStations;
  final List<ChatGroup> Function() _chatGroups;
  final void Function(String groupId, String src) _noteGroupSender;
  final bool Function(String src, String? groupId, GroupMsg proto)
      _handleGroupProtocol;
  final void Function(String src, String groupId, StrategyFrame frame)
      _ingestStrategy;
  final void Function(String id, String src) _acknowledgeStrategy;
  final int Function(String groupCall, String text, {String? groupId})
      _sendGroupMessage;
  final bool Function() _acnConnected;
  final void Function() _onSsidActivate;
  final void Function() _onSsidBeacon;
  final void Function() _onSsidStop;
  final bool Function(String call) _isValidCallsign;
  final String Function() _msgLocation;
  final bool Function() _canSaveMessages;
  final Future<KeyValueStore?> Function() _openStore;

  static const String _srcK10 = 'k10';
  static const int _maxMessages = 500;
  static final RegExp _baseSuffixRe = RegExp(r'-\w+$');
  static final RegExp _ackSuffixRe = RegExp(r'^([A-Za-z0-9]{1,5})(_?)$');

  static const msgResendGapChoices = [15, 30, 60, 120];
  static const msgResendTimesChoices = [1, 2, 3, 5];
  static const int kQuickTextMax = 12;
  static const int kQuickTextMaxLen = 67;

  final List<AprsMsg> messages = [];
  List<String> quickTexts = <String>['73'];

  final Map<String, DateTime> _readAt = {};
  final Map<String, DateTime> _groupReadAt = {};
  final Map<String, DateTime> _seenProtoMsgs = {};
  String? _activeConvKey;
  int unreadMessages = 0;

  bool acceptOtherSsidMsgs = true;

  String? msgSendAs;

  bool msgResend = true;

  int msgResendGapSec = 30;

  int msgResendTimes = 2;

  final Map<String, MsgResend> _msgResend = {};

  final Set<String> _msgResendStopped = {};

  final List<String> _pendingTx = [];
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _changed() {
    if (!_detached) _onChanged();
  }

  void _persist() {
    if (!_detached) _onPersist();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _onLog(level, source, message);
  }

  void _bump(String key) {
    if (!_detached) _bumpAchievement(key);
  }

  void _push(Packet p) {
    if (!_detached) _pushPacket(p);
  }

  void _emitMessage(String src, String text, String? groupId) {
    if (!_detached) _emitNewMessage(src, text, groupId);
  }

  bool get _isK10Msg => _dataSourceMsg() == _srcK10;

  String get msgSendCall =>
      _isK10Msg ? _myFullCall() : (msgSendAs ?? _myFullCall());

  static String normCall(String call) => call.trim().toUpperCase();

  static String convKeyOfMsg(AprsMsg m) => m.groupId != null
      ? 'g:${m.groupId}'
      : 'c:${normCall(m.from)}';

  static String baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  static List<String> partnersOf(
    List<AprsMsg> messages,
    List<ChatGroup> groups,
    List<Station> stations,
  ) {
    final s = <String>{};
    for (final m in messages) {
      if (m.groupId != null) continue;
      final isGroupCall = groups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroupCall) continue;
      s.add(m.sent ? m.to : m.from);
    }
    for (final st in stations) {
      if (st.favorite || st.manual) s.add(st.call);
    }
    return s.toList();
  }

  void load(KeyValueStore p) {
    loadSettings(p);
    loadQuickTexts(p);
    loadMessages(p);
  }

  void loadSettings(KeyValueStore p) {
    acceptOtherSsidMsgs =
        p.getBool('acceptOtherSsidMsgs') ?? acceptOtherSsidMsgs;
    msgResend = p.getBool('msgResend') ?? msgResend;
    msgResendGapSec = p.getInt('msgResendGapSec') ?? msgResendGapSec;
    if (!msgResendGapChoices.contains(msgResendGapSec)) msgResendGapSec = 30;
    msgResendTimes = p.getInt('msgResendTimes') ?? msgResendTimes;
    if (!msgResendTimesChoices.contains(msgResendTimes)) msgResendTimes = 2;
  }

  void loadQuickTexts(KeyValueStore p) {
    final quick = p.getStringList('quickTexts');
    if (quick != null) {
      final out = <String>[];
      for (final raw in quick) {
        final t = raw.trim();
        if (t.isEmpty) continue;
        final clipped =
            t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
        if (out.contains(clipped)) continue;
        out.add(clipped);
        if (out.length >= kQuickTextMax) break;
      }
      quickTexts = out;
    }
  }

  void loadMessages(KeyValueStore p) {
    final msgsJson = p.getString('messages');
    if (msgsJson != null && msgsJson.isNotEmpty) {
      try {
        final list = jsonDecode(msgsJson) as List;
        messages.clear();
        messages.addAll(
          list.map((j) => AprsMsg.fromJson(j as Map<String, dynamic>)),
        );
      } catch (_) {}
    }
    final readJson = p.getString('readAt');
    if (readJson != null && readJson.isNotEmpty) {
      try {
        final map = jsonDecode(readJson) as Map<String, dynamic>;
        _readAt.clear();
        map.forEach((k, v) {
          _readAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
        });
      } catch (_) {}
    }
    final groupReadJson = p.getString('groupReadAt');
    if (groupReadJson != null && groupReadJson.isNotEmpty) {
      try {
        final map = jsonDecode(groupReadJson) as Map<String, dynamic>;
        _groupReadAt.clear();
        map.forEach((k, v) {
          _groupReadAt[k] = DateTime.fromMillisecondsSinceEpoch(v as int);
        });
      } catch (_) {}
    }
  }

  Future<void> save(KeyValueStore p) async {
    await p.setBool('acceptOtherSsidMsgs', acceptOtherSsidMsgs);
    await p.setBool('msgResend', msgResend);
    await p.setInt('msgResendGapSec', msgResendGapSec);
    await p.setInt('msgResendTimes', msgResendTimes);
    await p.setStringList('quickTexts', quickTexts);
    final msgsJson = jsonEncode(messages.map((m) => m.toJson()).toList());
    await p.setString('messages', msgsJson);
  }

  void reset() {
    messages.clear();
    quickTexts = <String>['73'];
    acceptOtherSsidMsgs = true;
    msgResend = true;
    msgResendGapSec = 30;
    msgResendTimes = 2;
    _msgResend.clear();
    _msgResendStopped.clear();
    _seenProtoMsgs.clear();
    _readAt.clear();
    _groupReadAt.clear();
    unreadMessages = 0;
  }

  void clearLoadedContent() {
    messages.clear();
    _readAt.clear();
    _groupReadAt.clear();
  }

  void clearAllData() {
    messages.clear();
    _readAt.clear();
    _groupReadAt.clear();
    unreadMessages = 0;
  }

  void saveMessages() {
    unawaited(saveMessagesNow());
  }

  Future<void> saveMessagesNow() async {
    if (!_canSaveMessages()) return;
    try {
      final store = await _openStore();
      if (_detached || store == null) return;
      final json = jsonEncode(messages.map((m) => m.toJson()).toList());
      await store.setString('messages', json);
      if (_detached) return;
      final readJson = jsonEncode(
        _readAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await store.setString('readAt', readJson);
      if (_detached) return;
      final groupReadJson = jsonEncode(
        _groupReadAt.map((k, v) => MapEntry(k, v.millisecondsSinceEpoch)),
      );
      await store.setString('groupReadAt', groupReadJson);
    } catch (_) {}
  }

  bool addQuickText(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return false;
    final clipped =
        t.length > kQuickTextMaxLen ? t.substring(0, kQuickTextMaxLen) : t;
    if (quickTexts.contains(clipped)) return false;
    if (quickTexts.length >= kQuickTextMax) return false;
    quickTexts.add(clipped);
    _persist();
    return true;
  }

  bool removeQuickText(String t) {
    if (!quickTexts.remove(t)) return false;
    _persist();
    return true;
  }

  void clearMessages() {
    messages.clear();
    unreadMessages = 0;
    _readAt.clear();
    saveMessages();
    _changed();
  }

  void _clearContactFlags(Set<String> targets) {
    if (targets.isEmpty) return;
    var touched = false;
    for (final s in _stations()) {
      if (targets.contains(s.call.toUpperCase()) &&
          (s.favorite || s.manual)) {
        s.favorite = false;
        s.manual = false;
        touched = true;
      }
    }
    if (touched) {
      if (!_detached) _bumpStationsVersion();
      if (!_detached) _saveStations();
    }
  }

  void deleteConversation(String call) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return;
    messages.removeWhere(
      (m) => m.from.toUpperCase() == target || m.to.toUpperCase() == target,
    );
    _readAt.remove(call);
    _readAt.remove(target);
    _clearContactFlags({target});
    _recalcUnread();
    saveMessages();
    _changed();
    _log(LogLevel.info, '消息', '已删除与 $target 的聊天记录');
  }

  void clearGroupConversation(String groupId) {
    if (groupId.isEmpty) return;
    messages.removeWhere((m) => m.groupId == groupId);
    _groupReadAt.remove(groupId);
    _recalcUnread();
    saveMessages();
    _changed();
    _log(LogLevel.info, '消息', '已清空群聊聊天记录');
  }

  void deleteConversations(Iterable<String> calls, Iterable<String> groupIds) {
    final cs = calls
        .map((e) => e.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final gs = groupIds.where((e) => e.isNotEmpty).toSet();
    if (cs.isEmpty && gs.isEmpty) return;
    messages.removeWhere((m) {
      if (m.groupId != null) return gs.contains(m.groupId);
      return cs.contains(m.from.toUpperCase()) ||
          cs.contains(m.to.toUpperCase());
    });
    _readAt.removeWhere((k, _) => cs.contains(k.toUpperCase()));
    for (final g in gs) {
      _groupReadAt.remove(g);
    }
    _clearContactFlags(cs);
    _recalcUnread();
    saveMessages();
    _changed();
    _log(
      LogLevel.info,
      '消息',
      '已删除 ${cs.length} 个单聊、${gs.length} 个群聊的聊天记录',
    );
  }

  void setActiveConversation({String? call, String? groupId}) {
    final String? k;
    if (groupId != null) {
      k = 'g:$groupId';
    } else if (call != null && call.trim().isNotEmpty) {
      k = 'c:${normCall(call)}';
    } else {
      k = null;
    }
    if (k == _activeConvKey) return;
    _activeConvKey = k;
    _recalcUnread();
  }

  int conversationUnread(String call) {
    final key = normCall(call);
    final readAt = _readAt[key];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && m.groupId == null && normCall(m.from) == key) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markConversationRead(String call) {
    _readAt[normCall(call)] = DateTime.now();
    _recalcUnread();
    saveMessages();
  }

  int groupUnreadCount(String groupId) {
    final readAt = _groupReadAt[groupId];
    int n = 0;
    for (final m in messages) {
      if (!m.sent && !m.system && m.groupId == groupId) {
        if (readAt == null || m.time.isAfter(readAt)) n++;
      }
    }
    return n;
  }

  void markGroupRead(String groupId) {
    _groupReadAt[groupId] = DateTime.now();
    _recalcUnread();
    saveMessages();
  }

  void recalcUnreadForTest() => _recalcUnread();

  void recalcUnread() => _recalcUnread();

  void _recalcUnread() {
    int n = 0;
    for (final m in messages) {
      if (m.sent || m.system) continue;
      if (_activeConvKey != null && convKeyOfMsg(m) == _activeConvKey) {
        continue;
      }
      final readAt = m.groupId != null
          ? _groupReadAt[m.groupId]
          : _readAt[normCall(m.from)];
      if (readAt == null || m.time.isAfter(readAt)) n++;
    }
    if (n != unreadMessages) {
      unreadMessages = n;
      _changed();
    }
  }

  void clearUnread() {
    if (unreadMessages == 0) return;
    final now = DateTime.now();
    for (final m in messages) {
      if (!m.sent) {
        if (m.groupId != null) {
          _groupReadAt[m.groupId!] = now;
        } else {
          _readAt[normCall(m.from)] = now;
        }
      }
    }
    unreadMessages = 0;
    _recalcUnread();
    _changed();
  }

  void removeContact(String call) {
    _stations().removeWhere((s) => s.call == call);
    if (!_detached) _bumpStationsVersion();
    if (!_detached) _saveStations();
    _changed();
  }

  bool sendSsidCommand(String call, SsidCmd cmd) {
    final target = call.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!_msgLinkUp()) return false;
    sendMessage(target, ssidCmdText(cmd), fromCall: _myFullCall());
    _log(LogLevel.info, '远程', '已向 $target 发送指令 ${ssidCmdCode(cmd)}');
    return true;
  }

  void applySsidCommand(SsidCmd cmd) {
    switch (cmd) {
      case SsidCmd.activate:
        if (!_detached) _onSsidActivate();
        _log(LogLevel.info, '远程', '收到激活指令');
      case SsidCmd.beacon:
        if (!_detached) _onSsidBeacon();
        _log(LogLevel.info, '远程', '收到发信标指令');
      case SsidCmd.stop:
        if (!_detached) _onSsidStop();
        _log(LogLevel.info, '远程', '收到停止上报指令');
    }
    _changed();
  }

  bool _maybeSsidCommand(String src, String text) {
    final cmd = parseSsidCommand(text);
    if (cmd == null) return false;
    final me = _myFullCall().toUpperCase();
    final from = src.trim().toUpperCase();
    if (from == me) return false;
    if (baseCall(from) != baseCall(me)) {
      _log(LogLevel.warn, '远程', '忽略外人发来的指令：$from ${ssidCmdCode(cmd)}');
      return false;
    }
    applySsidCommand(cmd);
    return true;
  }

  void setAcceptOtherSsidMsgs(bool v) {
    if (acceptOtherSsidMsgs == v) return;
    acceptOtherSsidMsgs = v;
    _persist();
    _changed();
  }

  void setMsgSendAs(String? call) {
    final v = (call == null || call.trim().isEmpty)
        ? null
        : call.trim().toUpperCase();
    if (v == msgSendAs) return;
    msgSendAs = v;
    _changed();
  }

  void setMsgResend(bool v) {
    if (msgResend == v) return;
    msgResend = v;
    if (!v) {
      _msgResend.clear();
      _msgResendStopped.clear();
    }
    _persist();
    _changed();
  }

  void setMsgResendGap(int sec) {
    final v = msgResendGapChoices.contains(sec) ? sec : 30;
    if (msgResendGapSec == v) return;
    msgResendGapSec = v;
    _persist();
    _changed();
  }

  void setMsgResendTimes(int n) {
    final v = msgResendTimesChoices.contains(n) ? n : 2;
    if (msgResendTimes == v) return;
    msgResendTimes = v;
    _persist();
    _changed();
  }

  MsgResend? msgResendOf(String? id) => id == null ? null : _msgResend[id];

  int? msgResendInSec(String? id) {
    final t = msgResendOf(id);
    if (t == null) return null;
    final left = t.dueAt.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  bool msgResendCounting(AprsMsg m) => msgResendOf(m.id) != null;

  bool cancelMsgResend(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return false;
    final had = _msgResend.remove(id) != null;
    _msgResendStopped.add(id);
    if (had) {
      _log(LogLevel.info, '消息', '取消发给 ${m.to} 的重发（编号 $id）');
    }
    _changed();
    return had;
  }

  bool msgResendCancelled(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.id != null &&
      _msgResendStopped.contains(m.id) &&
      _msgResend[m.id] == null;

  void _armMsgResend(String id, String raw, String to) {
    if (_isK10Msg || !msgResend) return;
    _msgResendStopped.remove(id);
    _msgResend[id] = MsgResend(
      id,
      raw,
      to,
      DateTime.now().add(Duration(seconds: msgResendGapSec)),
    );
  }

  void _noteMsgTries(String id) {
    for (final m in messages) {
      if (m.id == id && m.sent) {
        m.tries += 1;
        break;
      }
    }
    saveMessages();
  }

  void tickMsgResend(DateTime now) {
    if (_msgResend.isEmpty) return;
    var changed = false;
    var counting = false;
    for (final t in _msgResend.values.toList()) {
      if (now.difference(t.startedAt) > const Duration(minutes: 15)) {
        _msgResend.remove(t.id);
        _log(
          LogLevel.warn,
          '消息',
          '等了 15 分钟没能重发 ${t.to} 这一条，放弃（编号 ${t.id}）',
        );
        changed = true;
        continue;
      }
      if (now.isBefore(t.dueAt)) {
        if (_msgLinkUp()) counting = true;
        continue;
      }
      if (t.tries >= msgResendTimes) {
        _msgResend.remove(t.id);
        _log(
          LogLevel.warn,
          '消息',
          '重发 ${t.tries} 次仍未收到 ${t.to} 的回执（编号 ${t.id}）',
        );
        changed = true;
        continue;
      }
      if (!_msgLinkUp()) {
        t.dueAt = now.add(const Duration(seconds: 2));
        continue;
      }
      _sendRawMsg(t.raw);
      t.tries += 1;
      t.dueAt = now.add(Duration(seconds: msgResendGapSec));
      _noteMsgTries(t.id);
      _log(
        LogLevel.info,
        '消息',
        '${t.to} 没有回执，第 ${t.tries} 次重发（编号 ${t.id}）',
      );
      changed = true;
      counting = true;
    }
    if (changed || counting) _changed();
  }

  bool msgResendGaveUp(AprsMsg m) =>
      m.sent &&
      !m.acked &&
      m.groupId == null &&
      m.tries > 0 &&
      _msgResend[m.id] == null;

  String? _frameFor(AprsMsg m) {
    final id = m.id;
    if (id == null || id.isEmpty) return null;
    var text = m.sentAs ?? m.text;
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      final station = (m.stationCall ?? '').trim().toUpperCase();
      text = StrategyProto.encodeLocation(
        StrategyProto.makeId(_myCall(), 0),
        m.lat!,
        m.lng!,
        label: station.isEmpty ? '' : 'S:$station',
      );
    }
    return AprsFmt.message(m.from, m.to, text, id, path: _txPathMsg());
  }

  bool resendMessage(AprsMsg m) {
    if (!m.sent || m.acked || m.groupId != null) return false;
    if (!_msgLinkUp()) return false;
    final raw = _frameFor(m);
    if (raw == null) return false;
    if (_isK10Msg) {
      if (_sendRawMsg(
            raw,
            onK10Result: (ok) => _noteK10MessageTx(m, ok),
          ) !=
          null) {
        return false;
      }
      m.k10Tx = K10MessageTx.queued;
      saveMessages();
      _changed();
      return true;
    }
    if (m.k10Tx != null) return false;
    _sendRawMsg(raw);
    m.tries = 0;
    _msgResendStopped.remove(m.id);
    if (msgResend && m.id != null) {
      _msgResend[m.id!] = MsgResend(
        m.id!,
        raw,
        m.to,
        DateTime.now().add(Duration(seconds: msgResendGapSec)),
      );
    }
    saveMessages();
    _log(LogLevel.info, '消息', '手动重发给 ${m.to}（编号 ${m.id}）');
    _changed();
    return true;
  }

  void _noteK10MessageTx(AprsMsg message, bool accepted) {
    message.k10Tx = accepted ? K10MessageTx.accepted : K10MessageTx.unconfirmed;
    saveMessages();
    _changed();
  }

  String? _k10MessageId() {
    const idSpace = 100000;
    final used = {
      for (final message in messages)
        if (message.sent && message.id != null) message.id!,
    };
    final start = DateTime.now().millisecondsSinceEpoch % idSpace;
    for (var offset = 0; offset < idSpace && offset <= used.length; offset++) {
      final id = ((start + offset) % idSpace).toString().padLeft(5, '0');
      if (!used.contains(id)) return id;
    }
    return null;
  }

  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    if (text.trim().isEmpty) return 'bad-format';
    for (final g in _chatGroups()) {
      if (g.groupCall.toUpperCase() == to.toUpperCase()) {
        _sendGroupMessage(g.groupCall, text, groupId: g.id);
        return null;
      }
    }
    final from = fromCall ?? msgSendCall;
    final wire = (sentAs ?? text).trim();
    final k10Queued = _isK10Msg;
    if (k10Queued) {
      to = to.trim().toUpperCase();
      if (!RfRelay.validCall(to) || wire.contains('{')) return 'bad-format';
      if (utf8.encode(wire).length > _k10MessageByteLimit()) return 'too-long';
    }
    if (_usingRfMsg() && wire.length > _tncMaxMsgLen()) {
      _log(
        LogLevel.warn,
        '消息',
        '射频模式下单条消息限 ${_tncMaxMsgLen()} 字符，已中止发送（${wire.length} 字符）',
      );
      _changed();
      return 'too-long';
    }
    final id = k10Queued ? _k10MessageId() : AprsFmt.randId();
    if (id == null) return 'busy';
    final raw = AprsFmt.message(from, to, wire, id, path: _txPathMsg());
    final message = AprsMsg(
      from,
      to,
      text.trim(),
      DateTime.now(),
      sent: true,
      id: id,
      sentAs: sentAs == null ? null : wire,
      k10Tx: k10Queued ? K10MessageTx.queued : null,
    );
    if (k10Queued) {
      final error = _sendRawMsg(
        raw,
        onK10Result: (accepted) {
          _noteK10MessageTx(message, accepted);
          if (accepted) _bump('sendMsg');
        },
      );
      if (error != null) return error;
    }
    messages.insert(0, message);
    saveMessages();
    if (k10Queued) {
      _changed();
      return null;
    }
    _bumpPacketsTx();
    _bump('sendMsg');
    if (_msgLinkUp()) {
      _sendRawMsg(raw);
      _markTx();
      _armMsgResend(id, raw, to);
    }
    _log(LogLevel.info, '消息', '发送给 $to：$text');
    _push(
      Packet(
        raw,
        from,
        'APRS',
        'message',
        DateTime.now(),
        source: _dataSourceMsg(),
        info: '发给 $to：$text',
      ),
    );
    _changed();
    return null;
  }

  bool sendLocation(String to, double lat, double lng, {String? asStation}) {
    final target = to.trim().toUpperCase();
    if (target.isEmpty) return false;
    if (!StrategyProto.validLocation(
      StrategyFrame(op: 'Q', lat: lat, lng: lng),
    )) {
      _log(LogLevel.warn, '消息', '位置点坐标非法（$lat,$lng），已中止');
      return false;
    }
    final station = (asStation ?? '').trim().toUpperCase();
    final label = station.isEmpty ? '' : 'S:$station';
    final frame = StrategyProto.encodeLocation(
      StrategyProto.makeId(_myCall(), 0),
      lat,
      lng,
      label: label,
    );
    final id = AprsFmt.randId();
    final raw =
        AprsFmt.message(_myFullCall(), target, frame, id, path: _txPathMsg());
    final k10Queued = _isK10Msg;
    if (k10Queued && _sendRawMsg(raw) != null) return false;
    messages.insert(
      0,
      AprsMsg(
        _myFullCall(),
        target,
        station.isEmpty ? _msgLocation() : station,
        DateTime.now(),
        sent: true,
        id: id,
        type: 'location',
        lat: lat,
        lng: lng,
        stationCall: station.isEmpty ? null : station,
      ),
    );
    if (messages.length > _maxMessages) messages.removeLast();
    saveMessages();
    if (!k10Queued) _bumpPacketsTx();
    _bump('sendMsg');
    if (!k10Queued && _msgLinkUp()) {
      _sendRawMsg(raw);
      _markTx();
      _armMsgResend(id, raw, target);
    }
    _log(LogLevel.info, '消息', '发送位置点给 $target：$frame');
    _push(
      Packet(
        raw,
        _myFullCall(),
        'APRS',
        'message',
        DateTime.now(),
        source: _dataSourceMsg(),
        info: '发给 $target 位置点：$frame',
      ),
    );
    _changed();
    return true;
  }

  void _ingestPrivateLocation(String src, StrategyFrame frame) {
    final st = _stationFromLabel(frame.label);
    final msg = _msgLocation();
    messages.insert(
      0,
      AprsMsg(
        src,
        _myFullCall(),
        st ?? msg,
        DateTime.now(),
        type: 'location',
        lat: frame.lat,
        lng: frame.lng,
        stationCall: st,
      ),
    );
    if (messages.length > _maxMessages) messages.removeLast();
    _recalcUnread();
    saveMessages();
    _bump('receiveMsg');
    _emitMessage(src, msg, null);
    _changed();
  }

  String? _stationFromLabel(String label) {
    final t = label.trim().toUpperCase();
    if (!t.startsWith('S:')) return null;
    final call = t.substring(2).trim();
    return _isValidCallsign(call) ? call : null;
  }

  (String, String?)? parseIncomingMessage(String src, String body) {
    final rest = body.substring(1);
    final colon = rest.indexOf(':');
    if (colon < 0) return null;
    final addressee = rest.substring(0, colon).trim();
    var text = rest.substring(colon + 1);
    String? groupId;
    bool isGroupMsg = false;
    if (addressee == _myFullCall()) {
      isGroupMsg = false;
    } else {
      for (final g in _chatGroups()) {
        if (g.groupCall.toUpperCase() == addressee.toUpperCase()) {
          groupId = g.id;
          isGroupMsg = true;
          _log(LogLevel.debug, '消息', '匹配群聊: $addressee → ${g.name}');
          break;
        }
      }
      if (!isGroupMsg) {
        if (addressee.isEmpty ||
            baseCall(addressee.toUpperCase()) !=
                baseCall(_myFullCall().toUpperCase())) {
          return null;
        }
        if (!acceptOtherSsidMsgs) return null;
      }
    }
    String? ackId;
    final brace = text.indexOf('{');
    if (brace >= 0) {
      final suffix = text.substring(brace + 1);
      text = text.substring(0, brace).trim();
      final match = _ackSuffixRe.firstMatch(suffix);
      if (match != null && match.group(2)!.isEmpty) ackId = match.group(1);
    }
    text = text.trim();
    if (text.isEmpty) return null;
    if (text.startsWith('ack')) {
      final ackedId = text.substring(3).trim();
      for (final m in messages) {
        if (m.sent &&
            m.id == ackedId &&
            (m.k10Tx == null ||
                (m.to.toUpperCase() == src.toUpperCase() &&
                    m.from.toUpperCase() == addressee.toUpperCase()))) {
          m.acked = true;
        }
      }
      _msgResend.remove(ackedId);
      _msgResendStopped.remove(ackedId);
      if (!_detached) _acknowledgeStrategy(ackedId, src);
      saveMessages();
      _changed();
      return null;
    }
    _maybeSsidCommand(src, text);
    final strat = StrategyProto.parse(text);
    if (strat != null) {
      final skey = 'S|${src.toUpperCase()}|${text.toUpperCase()}';
      final snow = DateTime.now();
      final sSeen = _seenProtoMsgs[skey];
      if (sSeen != null && snow.difference(sSeen).inSeconds < 120) return null;
      _seenProtoMsgs[skey] = snow;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      if (isGroupMsg && groupId != null) {
        if (strat.op != 'Q') {
          if (!_detached) _ingestStrategy(src, groupId, strat);
        }
        return null;
      }
      if (strat.op == 'Q') _ingestPrivateLocation(src, strat);
      return null;
    }
    final proto = GroupProto.parse(text);
    if (proto != null) {
      final key = '${src.toUpperCase()}|${text.toUpperCase()}';
      final now = DateTime.now();
      final seen = _seenProtoMsgs[key];
      if (seen != null && now.difference(seen).inSeconds < 120) {
        return null;
      }
      _seenProtoMsgs[key] = now;
      if (_seenProtoMsgs.length > 200) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
      final handled =
          !_detached && _handleGroupProtocol(src, groupId, proto);
      if (handled) return null;
    }
    final msg = AprsMsg(
      src,
      isGroupMsg ? addressee : (addressee.isEmpty ? _myFullCall() : addressee),
      text,
      DateTime.now(),
      groupId: groupId,
    );
    if (_acnConnected()) {
      final mk = 'MSG|${src.toUpperCase()}|${text.toUpperCase()}';
      final mn = DateTime.now();
      final ms = _seenProtoMsgs[mk];
      if (ms != null && mn.difference(ms).inSeconds < 20) return null;
      _seenProtoMsgs[mk] = mn;
      if (_seenProtoMsgs.length > 400) {
        _seenProtoMsgs.remove(_seenProtoMsgs.keys.first);
      }
    }
    messages.insert(0, msg);
    if (messages.length > _maxMessages) messages.removeLast();
    if (isGroupMsg && groupId != null) {
      if (!_detached) _noteGroupSender(groupId, src);
    }
    _recalcUnread();
    saveMessages();
    _bump('receiveMsg');
    _emitMessage(src, text, groupId);
    return (text, ackId);
  }

  void trySend(String raw) {
    if (_isK10Msg) {
      _sendRawMsg(raw);
      return;
    }
    if (_msgLinkUp()) {
      _sendRawMsg(raw);
      _markTx();
      _bumpPacketsTx();
    } else {
      _pendingTx.add(raw);
      _log(LogLevel.debug, '消息', '未连接，加入待发队列');
    }
  }

  void flushPendingTx() {
    if (_pendingTx.isEmpty || _isK10Msg) return;
    final list = List<String>.from(_pendingTx);
    _pendingTx.clear();
    for (final raw in list) {
      _sendRawMsg(raw);
      _markTx();
      _bumpPacketsTx();
    }
    _log(LogLevel.info, '消息', '补发 ${list.length} 条待发消息');
    _changed();
  }

  void clearPendingTx() {
    _pendingTx.clear();
  }

  void stopAllMsgResend() {
    _msgResendStopped.addAll(_msgResend.keys);
    _msgResend.clear();
  }

  void clearMsgResendState() {
    _msgResend.clear();
    _msgResendStopped.clear();
  }
}
