import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/messaging/subscription_matcher.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../../domain/services/subscription_host.dart';
import '../../model/packet.dart';
import '../../model/subscriptions.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class SubscriptionRepositoryImpl extends ChangeNotifier
    implements SubscriptionRepository, PersistableSection {
  SubscriptionRepositoryImpl({required SubscriptionHost host}) : _host = host;

  final SubscriptionHost _host;

  @override
  final List<SubRule> subscriptions = [];

  @override
  final List<SubHit> subHits = [];

  @override
  int subUnread = 0;

  static const int subHitMax = 200;

  Timer? _subSaveTimer;

  String? _subJson;

  @override
  bool subsNotify = true;

  static const Duration subNotifyGap = Duration(seconds: 30);

  final Map<String, DateTime> _subNotifiedAt = {};

  final Map<String, int> _subMutedCount = {};

  bool _disposed = false;

  void _emit() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void setSubsNotify(bool v) {
    if (subsNotify == v) return;
    subsNotify = v;
    if (!v) {
      _subNotifiedAt.clear();
      _subMutedCount.clear();
    }
    _host.persist();
    _emit();
    _host.notifyChanged();
  }

  @override
  int get subHitCount => subHits.length;

  @override
  bool isSubscribedStation(String call) => subscriptions.any((r) =>
      (r.kind == SubKind.station || r.kind == SubKind.digi) &&
      r.asSource &&
      subBaseCall(r.value.replaceAll('*', '')) == subBaseCall(call));

  @override
  bool addSubscription(
    SubKind kind,
    String value, {
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final v = value.trim();
    if (v.isEmpty) return false;
    final exists = subscriptions.any((r) =>
        r.kind == kind && r.value.toLowerCase() == v.toLowerCase());
    if (exists) return false;
    subscriptions.insert(
      0,
      SubRule(
        id: 's${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        value: v,
        asSource: asSource,
        asPath: asPath,
        packet: packet,
      ),
    );
    _saveSubscriptions();
    _host.persist();
    _emit();
    _host.notifyChanged();
    return true;
  }

  @override
  bool updateSubscription(
    String id, {
    SubKind? kind,
    String? value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  }) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0) return false;
    final r = subscriptions[i];
    final v = (value ?? r.value).trim();
    if (v.isEmpty) return false;
    final k = kind ?? r.kind;
    var src = asSource ?? (k == r.kind ? r.asSource : k != SubKind.digi);
    var path = asPath ?? (k == r.kind ? r.asPath : k == SubKind.digi);
    if (k == SubKind.keyword) {
      src = true;
      path = false;
    }
    if (!src && !path) src = true;
    subscriptions[i] = SubRule(
      id: r.id,
      kind: k,
      value: v,
      asSource: src,
      asPath: path,
      packet: packet ?? r.packet,
      enabled: r.enabled,
      hits: r.hits,
      createdAt: r.createdAt,
    );
    _saveSubscriptions();
    _host.persist();
    _emit();
    _host.notifyChanged();
    return true;
  }

  @override
  void removeSubscription(String id) {
    subscriptions.removeWhere((r) => r.id == id);
    subHits.removeWhere((h) => h.ruleId == id);
    _subNotifiedAt.remove(id);
    _subMutedCount.remove(id);
    _saveSubscriptions();
    _host.persist();
    _emit();
    _host.notifyChanged();
  }

  @override
  void setSubscriptionEnabled(String id, bool on) {
    final i = subscriptions.indexWhere((r) => r.id == id);
    if (i < 0 || subscriptions[i].enabled == on) return;
    subscriptions[i].enabled = on;
    _saveSubscriptions();
    _host.persist();
    _emit();
    _host.notifyChanged();
  }

  @override
  bool toggleStationSubscription(String call) {
    final base = subBaseCall(call);
    final i = subscriptions.indexWhere((r) =>
        r.kind == SubKind.station && subBaseCall(r.value) == base);
    if (i >= 0) {
      removeSubscription(subscriptions[i].id);
      return false;
    }
    addSubscription(SubKind.station, base);
    return true;
  }

  @override
  void clearSubHits() {
    subHits.clear();
    for (final r in subscriptions) {
      r.hits = 0;
    }
    subUnread = 0;
    _saveSubscriptions();
    _host.persist();
    _emit();
    _host.notifyChanged();
  }

  @override
  void markSubscriptionsRead() {
    if (subUnread == 0) return;
    subUnread = 0;
    _emit();
    _host.notifyChanged();
  }

  void _saveSubscriptions() {
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
    _subJson = encodeSubscriptions(subscriptions, subHits);
  }

  @override
  void notePacket(Packet p) {
    if (_disposed || _host.disposed || _host.resetting || subscriptions.isEmpty) {
      return;
    }
    final mine = _host.myFullCall.toUpperCase();
    if (p.src.toUpperCase() == mine) return;
    var hit = false;
    final matched = <SubRule>[];
    final pk = subPacketKindOf(p);
    for (final r in subscriptions) {
      final role = subMatch(r, p);
      if (role == null) continue;
      r.hits++;
      matched.add(r);
      subHits.insert(
        0,
        SubHit(
          ruleId: r.id,
          call: p.src,
          raw: p.raw,
          info: p.info,
          time: p.time,
          role: role,
          packet: pk,
        ),
      );
      hit = true;
    }
    if (!hit) return;
    if (subHits.length > subHitMax) {
      subHits.removeRange(subHitMax, subHits.length);
    }
    subUnread++;
    _subJson = null;
    _subSaveTimer?.cancel();
    _subSaveTimer = Timer(const Duration(seconds: 8), () {
      _subSaveTimer = null;
      _subJson ??= encodeSubscriptions(subscriptions, subHits);
      _host.persist();
    });
    _emit();
    _notifySubscriptions(matched, p);
    _host.notifyRx();
  }

  void _notifySubscriptions(List<SubRule> matched, Packet p) {
    if (!subsNotify || matched.isEmpty) return;
    final now = DateTime.now();
    final body = _subNotifyBody(p);
    for (final r in matched) {
      final last = _subNotifiedAt[r.id];
      if (last != null && now.difference(last) < subNotifyGap) {
        _subMutedCount[r.id] = (_subMutedCount[r.id] ?? 0) + 1;
        continue;
      }
      _subNotifiedAt[r.id] = now;
      final muted = _subMutedCount.remove(r.id) ?? 0;
      final text =
          muted > 0 ? '${_host.notifyMore('$muted')} · $body' : body;
      unawaited(_host.showSubscriptionNotification(
          _host.notifyTitle(r.value), text, r.id));
    }
  }

  String _subNotifyBody(Packet p) {
    final info = (p.info ?? '').trim();
    final line = info.isEmpty ? p.raw.trim() : '${p.src} $info';
    return line.length > 140 ? '${line.substring(0, 140)}…' : line;
  }

  @override
  Set<String> get prefKeys => const {'subsNotify', 'subscriptions'};

  @override
  Future<void> load(PrefReader p) async {
    subsNotify = p.getBool('subsNotify') ?? subsNotify;
    final subRaw = p.getString('subscriptions');
    if (subRaw != null && subRaw.isNotEmpty) {
      final d = decodeSubscriptions(subRaw);
      subscriptions
        ..clear()
        ..addAll(d.rules);
      subHits
        ..clear()
        ..addAll(d.hits);
      _subJson = subRaw;
    }
  }

  @override
  Future<void> save(PrefWriter w) async {
    await w.setBool('subsNotify', subsNotify);
    await w.setString(
        'subscriptions',
        _subJson ??= encodeSubscriptions(subscriptions, subHits));
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  @override
  void reset() {
    subsNotify = true;
    subscriptions.clear();
    subHits.clear();
    subUnread = 0;
    _subNotifiedAt.clear();
    _subMutedCount.clear();
    _subJson = null;
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
  }

  @override
  void debugAgeSubNotify(String ruleId, Duration ago) {
    if (!_subNotifiedAt.containsKey(ruleId)) return;
    _subNotifiedAt[ruleId] = DateTime.now().subtract(ago);
  }

  @override
  void detach() {
    _subSaveTimer?.cancel();
    _subSaveTimer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    detach();
    super.dispose();
  }
}
