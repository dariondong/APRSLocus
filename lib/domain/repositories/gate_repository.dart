import 'package:flutter/foundation.dart';

import '../../data/sources/consent_store.dart';
import '../../data/sources/min_version_store.dart';
import '../../model/blacklist.dart';
import '../../model/consent.dart';

abstract class GateRepository implements Listenable {
  bool get pendingDataNotice;
  void acceptDataNotice();
  void declineDataNotice();
  ConsentStore get consent;
  Set<ConsentScope> get pendingConsent;
  Future<void> acceptConsent(Set<ConsentScope> picked);
  void declineConsent();
  BlacklistHit? get blacklistHit;
  Future<void> recheckBlacklist({bool force = false});
  MinVersion? get minVersionLimit;
  Future<void> recheckMinVersion({bool force = false});
  Future<void> shutdownForExit();
  bool get pendingAgentNotice;
  void acceptAgentNotice();
  void declineAgentNotice();
  String get myFullCall;
  bool get agentAllowed;
  void setAgentEnabled(bool v);
  bool get agentAuthChecking;
  bool hasConsent(ConsentScope s);
  bool ensureConsent(Set<ConsentScope> want, {VoidCallback? then});
  Future<void> revokeConsent(ConsentScope s);
  Future<void> clearConsentLog();
  Future<bool> submitAgentAuthApplication();
  void dismissAgentAuth();
}
