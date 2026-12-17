import '../../../domain/repositories/subscription_repository.dart';
import '../../../model/subscriptions.dart';
import '../../view_models/view_model.dart';

bool _rulesEqual(List<SubRule> a, List<SubRule> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.id != y.id ||
        x.kind != y.kind ||
        x.value != y.value ||
        x.asSource != y.asSource ||
        x.asPath != y.asPath ||
        x.packet != y.packet ||
        x.enabled != y.enabled ||
        x.hits != y.hits) {
      return false;
    }
  }
  return true;
}

int _rulesHash(List<SubRule> rules) => Object.hashAll(
      rules.map(
        (r) => Object.hash(
          r.id,
          r.kind,
          r.value,
          r.asSource,
          r.asPath,
          r.packet,
          r.enabled,
          r.hits,
        ),
      ),
    );

bool _hitsEqual(List<SubHit> a, List<SubHit> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.ruleId != y.ruleId ||
        x.call != y.call ||
        x.raw != y.raw ||
        x.info != y.info ||
        x.time != y.time ||
        x.role != y.role ||
        x.packet != y.packet) {
      return false;
    }
  }
  return true;
}

int _hitsHash(List<SubHit> hits) => Object.hashAll(
      hits.map(
        (h) => Object.hash(
          h.ruleId,
          h.call,
          h.raw,
          h.info,
          h.time,
          h.role,
          h.packet,
        ),
      ),
    );

class SubscriptionsState {
  final List<SubRule> rules;
  final List<SubHit> hits;
  final bool subsNotify;

  const SubscriptionsState({
    this.rules = const <SubRule>[],
    this.hits = const <SubHit>[],
    this.subsNotify = false,
  });

  bool get hasRules => rules.isNotEmpty;

  bool get hasHits => hits.isNotEmpty;

  SubRule? ruleForHit(SubHit hit) {
    for (final r in rules) {
      if (r.id == hit.ruleId) return r;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionsState &&
          _rulesEqual(other.rules, rules) &&
          _hitsEqual(other.hits, hits) &&
          other.subsNotify == subsNotify;

  @override
  int get hashCode => Object.hash(
        _rulesHash(rules),
        _hitsHash(hits),
        subsNotify,
      );
}

class SubscriptionsViewModel extends ViewModel<SubscriptionsState> {
  SubscriptionsViewModel({
    required this._repo,
  }) : super(const SubscriptionsState()) {
    _repo.addListener(_sync);
    _sync();
  }

  final SubscriptionRepository _repo;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final rules = _repo.subscriptions
        .map(
          (r) => SubRule(
            id: r.id,
            kind: r.kind,
            value: r.value,
            asSource: r.asSource,
            asPath: r.asPath,
            packet: r.packet,
            enabled: r.enabled,
            hits: r.hits,
            createdAt: r.createdAt,
          ),
        )
        .toList();
    final next = SubscriptionsState(
      rules: List<SubRule>.unmodifiable(rules),
      hits: List<SubHit>.unmodifiable(_repo.subHits),
      subsNotify: _repo.subsNotify,
    );
    if (next == state) return;
    state = next;
  }

  void markRead() {
    if (_disposed) return;
    _repo.markSubscriptionsRead();
  }

  void setSubsNotify(bool value) {
    if (_disposed) return;
    _repo.setSubsNotify(value);
  }

  void setRuleEnabled(String id, bool enabled) {
    if (_disposed) return;
    _repo.setSubscriptionEnabled(id, enabled);
  }

  void removeRule(String id) {
    if (_disposed) return;
    _repo.removeSubscription(id);
  }

  void clearHits() {
    if (_disposed) return;
    _repo.clearSubHits();
  }

  bool addRule(
    SubKind kind,
    String value, {
    required bool asSource,
    required bool asPath,
    required SubPacket packet,
  }) {
    if (_disposed) return false;
    return _repo.addSubscription(
      kind,
      value,
      asSource: asSource,
      asPath: asPath,
      packet: packet,
    );
  }

  bool updateRule(
    String id, {
    required SubKind kind,
    required String value,
    required bool asSource,
    required bool asPath,
    required SubPacket packet,
  }) {
    if (_disposed) return false;
    return _repo.updateSubscription(
      id,
      kind: kind,
      value: value,
      asSource: asSource,
      asPath: asPath,
      packet: packet,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
