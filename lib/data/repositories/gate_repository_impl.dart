import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/gate_repository.dart';
import '../../domain/repositories/identity_repository.dart';
import '../../domain/repositories/oobe_repository.dart';
import '../../model/blacklist.dart';
import '../../model/consent.dart';
import '../../model/log_entry.dart';
import '../../model/min_version.dart';
import '../../model/terms_version.dart';
import '../../domain/contracts/persistable_section.dart';
import '../sources/agent_allow_store.dart';
import '../sources/agent_service.dart';
import '../sources/blacklist_store.dart';
import '../sources/consent_store.dart';
import '../sources/min_version_store.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class GateRepositoryImpl
    with ChangeNotifier
    implements GateRepository, OobeRepository, PersistableSection {
  GateRepositoryImpl({
    required IdentityRepository identity,
    required String appVersion,
    required Future<void> Function() onToggleConnect,
    required Future<void> Function() onShutdownForExit,
    required void Function(LogLevel level, String source, String message) onLog,
    VoidCallback? onPersist,
    VoidCallback? onChanged,
    VoidCallback? onUpdateNotification,
    VoidCallback? onOobeCompleted,
    void Function(ConsentScope scope)? onConsentRevoked,
    Set<ConsentScope> Function()? beaconConsentScopes,
  })  : _identity = identity,
        _appVersion = appVersion,
        _onToggleConnect = onToggleConnect,
        _onShutdownForExit = onShutdownForExit,
        _onLog = onLog,
        _onPersist = onPersist,
        _onChanged = onChanged,
        _onUpdateNotification = onUpdateNotification,
        _onOobeCompleted = onOobeCompleted,
        _onConsentRevoked = onConsentRevoked,
        _beaconConsentScopes = beaconConsentScopes;

  final IdentityRepository _identity;
  final String _appVersion;
  final Future<void> Function() _onToggleConnect;
  final Future<void> Function() _onShutdownForExit;
  final void Function(LogLevel level, String source, String message) _onLog;
  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;
  final VoidCallback? _onUpdateNotification;
  final VoidCallback? _onOobeCompleted;
  final void Function(ConsentScope scope)? _onConsentRevoked;
  final Set<ConsentScope> Function()? _beaconConsentScopes;

  Set<ConsentScope> get beaconConsentScopes =>
      _beaconConsentScopes?.call() ?? const {};

  bool get consentSatisfied => consent.hasAll(beaconConsentScopes);

  bool ensureIgateConsent([VoidCallback? then]) => ensureConsent(
        {ConsentScope.igate, ConsentScope.rf},
        then: then,
      );

  bool initialized = false;

  @override
  bool oobeDone = false;

  @override
  BlacklistHit? blacklistHit;

  @override
  MinVersion? minVersionLimit;

  bool _minVersionFetched = false;
  bool _blacklistFetched = false;
  bool _agentAllowFetched = false;

  bool dataNoticeAccepted = false;

  @override
  bool pendingDataNotice = false;
  VoidCallback? _dataNoticeThen;

  final ConsentStore consent = ConsentStore();

  @override
  List<ConsentEvent> get consentEvents => consent.events;

  @override
  Set<ConsentScope> get grantedConsentScopes => consent.granted;

  @override
  Set<ConsentScope> pendingConsent = {};

  VoidCallback? _consentThen;

  bool agentNoticeAccepted = false;

  @override
  bool pendingAgentNotice = false;

  bool? agentAllow;

  @override
  bool agentAllowed = false;

  @override
  bool agentAuthChecking = false;

  bool pendingAgentAuth = false;

  Timer? _recheckTimer;
  bool _disposed = false;

  void _emitChanged({bool persist = false}) {
    if (_disposed) return;
    if (persist) _onPersist?.call();
    notifyListeners();
    _onChanged?.call();
  }

  void markInitialized() {
    if (initialized) return;
    initialized = true;
    _emitChanged();
  }

  void startPeriodicRecheck() {
    _recheckTimer?.cancel();
    _recheckTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      if (_disposed) return;
      unawaited(recheckBlacklist());
      unawaited(recheckMinVersion());
      unawaited(recheckAgentAllow());
    });
  }

  @override
  String get myFullCall => _identity.myFullCall;

  bool get versionBlocked => minVersionLimit?.blocks(_appVersion) ?? false;

  String get minVersionRequired =>
      versionBlocked ? (minVersionLimit?.minVersion ?? '') : '';

  @override
  void completeOobe() {
    oobeDone = true;
    _emitChanged(persist: true);
    _onOobeCompleted?.call();
  }

  @override
  void acceptDataNotice() {
    dataNoticeAccepted = true;
    pendingDataNotice = false;
    final then = _dataNoticeThen;
    _dataNoticeThen = null;
    _emitChanged(persist: true);
    if (then == null) {
      unawaited(_onToggleConnect());
    } else {
      then();
    }
  }

  @override
  void declineDataNotice() {
    pendingDataNotice = false;
    _dataNoticeThen = null;
    _emitChanged();
  }

  void requestDataNotice({VoidCallback? then}) {
    pendingDataNotice = true;
    _dataNoticeThen = then;
    _emitChanged();
  }

  @override
  bool hasConsent(ConsentScope s) => consent.has(s);

  @override
  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then}) {
    final miss = want.where((s) => !consent.has(s)).toSet();
    if (miss.isEmpty) return true;
    pendingConsent = miss;
    _consentThen = then;
    _emitChanged();
    return false;
  }

  @override
  Future<void> acceptConsent(Set<ConsentScope> picked) async {
    final want = pendingConsent;
    await consent.grant(picked, kTermsVersion);
    pendingConsent = {};
    final then = _consentThen;
    _consentThen = null;
    _onLog(LogLevel.info, '同意', '已签署上传/发射单独同意（$kTermsVersion）');
    _emitChanged();
    if (consent.hasAll(want)) then?.call();
  }

  @override
  void declineConsent() {
    pendingConsent = {};
    _consentThen = null;
    _emitChanged();
  }

  @override
  Future<void> revokeConsent(ConsentScope s) async {
    await consent.revoke(s, kTermsVersion);
    _onConsentRevoked?.call(s);
    pendingConsent = {};
    _consentThen = null;
    _onLog(LogLevel.info, '同意', '已撤回单独同意（${s.id}）');
    _emitChanged();
    _onUpdateNotification?.call();
  }

  @override
  Future<void> clearConsentLog() async {
    await consent.clearLog();
    _emitChanged();
  }

  void debugGrantConsent([Iterable<ConsentScope>? scopes]) {
    consent.debugGrant(scopes ?? ConsentScope.values);
    _emitChanged();
  }

  void clearPendingGates() {
    pendingDataNotice = false;
    _dataNoticeThen = null;
    pendingConsent = {};
    _consentThen = null;
    pendingAgentNotice = false;
    pendingAgentAuth = false;
  }

  @override
  void acceptAgentNotice() {
    agentNoticeAccepted = true;
    pendingAgentNotice = false;
    _emitChanged(persist: true);
    setAgentEnabled(true);
  }

  @override
  void declineAgentNotice() {
    pendingAgentNotice = false;
    _emitChanged();
  }

  @override
  Future<bool> submitAgentAuthApplication() async {
    agentAuthChecking = true;
    _emitChanged();
    await recheckAgentAllow(force: true);
    agentAuthChecking = false;
    final ok = agentAllowed;
    if (ok) {
      pendingAgentAuth = false;
      setAgentEnabled(true);
    }
    _emitChanged();
    return ok;
  }

  @override
  void dismissAgentAuth() {
    pendingAgentAuth = false;
    _emitChanged();
  }

  @override
  void setAgentEnabled(bool v) {
    if (v && !agentNoticeAccepted) {
      pendingAgentNotice = true;
      _emitChanged();
      return;
    }
    if (v && !agentAllowed) {
      pendingAgentAuth = true;
      _emitChanged();
      unawaited(recheckAgentAllow(force: true).then((_) {
        if (!_disposed && agentAllowed && pendingAgentAuth) {
          pendingAgentAuth = false;
          setAgentEnabled(true);
        }
      }));
      return;
    }
    AgentService.instance.config.enabled = v;
    unawaited(AgentService.instance.saveConfig());
    _emitChanged();
  }

  Future<void> recheckAgentAllow({bool force = false}) async {
    try {
      final cached = await AgentAllow.cached();
      var al = cached;
      final last = await AgentAllow.lastChecked();
      final due = force ||
          !_agentAllowFetched ||
          last == null ||
          DateTime.now().difference(last) > AgentAllow.kRefresh;
      if (due) {
        final fresh = await AgentAllow.fetch();
        if (fresh != null) {
          al = fresh;
          _agentAllowFetched = true;
        }
      }
      final ok = al?.allows(myFullCall) ?? false;
      agentAllow = al == null ? null : ok;
      final changed = ok != agentAllowed;
      agentAllowed = ok;
      if (changed) {
        _onLog(
          LogLevel.info,
          '智能体',
          ok ? '本机已获智能体授权' : '本机未获智能体授权（呼号不在白名单）',
        );
        _emitChanged();
      }
      if (!ok && AgentService.instance.config.enabled) {
        AgentService.instance.config.enabled = false;
        unawaited(AgentService.instance.saveConfig());
        _emitChanged();
      }
    } catch (_) {}
  }

  @override
  Future<void> recheckBlacklist({bool force = false}) async {
    try {
      final cached = await Blacklist.cached();
      final id = await Blacklist.deviceId();
      final exempt = await Blacklist.localExempt();
      var bl = cached;
      final last = await Blacklist.lastChecked();
      final due = force ||
          !_blacklistFetched ||
          last == null ||
          DateTime.now().difference(last) > Blacklist.kRefresh;
      if (due) {
        final fresh = await Blacklist.fetch();
        if (fresh != null) {
          bl = fresh;
          _blacklistFetched = true;
        }
      }
      final hit = bl?.match(myFullCall, id, exemptSoft: exempt);
      final changed = (hit == null) != (blacklistHit == null) ||
          hit?.matched != blacklistHit?.matched;
      blacklistHit = hit;
      if (hit != null && changed) {
        _onLog(LogLevel.warn, '限制', '本机被远程限制名单命中（${hit.matched}）');
      }
      if (changed) _emitChanged();
    } catch (_) {}
  }

  @override
  Future<void> recheckMinVersion({bool force = false}) async {
    try {
      final cached = await MinVersionStore.cached();
      var mv = cached;
      final last = await MinVersionStore.lastChecked();
      final due = force ||
          !_minVersionFetched ||
          last == null ||
          DateTime.now().difference(last) > MinVersionStore.kRefresh;
      if (due) {
        final fresh = await MinVersionStore.fetch();
        if (fresh != null) {
          mv = fresh;
          _minVersionFetched = true;
        }
      }
      final before = versionBlocked;
      final beforeMin = minVersionRequired;
      minVersionLimit = mv;
      if (versionBlocked != before || minVersionRequired != beforeMin) {
        if (versionBlocked) {
          _onLog(
            LogLevel.warn,
            '版本',
            '本机版本 $_appVersion 低于官网最低版本 $minVersionRequired',
          );
        }
        _emitChanged();
      }
    } catch (_) {}
  }

  @override
  Future<void> shutdownForExit() => _onShutdownForExit();

  @override
  Set<String> get prefKeys =>
      const {'dataNoticeAccepted', 'agentNoticeAccepted', 'oobeDone'};

  @override
  Future<void> load(PrefReader prefs) async {
    dataNoticeAccepted = prefs.getBool('dataNoticeAccepted') ?? false;
    await consent.load();
    agentNoticeAccepted = prefs.getBool('agentNoticeAccepted') ?? false;
    oobeDone = prefs.getBool('oobeDone') ?? oobeDone;
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('dataNoticeAccepted', dataNoticeAccepted);
    await writer.setBool('agentNoticeAccepted', agentNoticeAccepted);
    await writer.setBool('oobeDone', oobeDone);
  }

  @override
  Future<void> resetToDefaults() async {
    oobeDone = false;
    dataNoticeAccepted = false;
    pendingDataNotice = false;
    _dataNoticeThen = null;
    consent.reset();
    pendingConsent = {};
    _consentThen = null;
    agentNoticeAccepted = false;
    pendingAgentNotice = false;
    pendingAgentAuth = false;
    agentAuthChecking = false;
    agentAllowed = false;
    agentAllow = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _recheckTimer?.cancel();
    _recheckTimer = null;
    super.dispose();
  }
}
