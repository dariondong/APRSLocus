import 'package:aprslocus/data/sources/consent_store.dart';
import 'package:aprslocus/data/sources/min_version_store.dart';
import 'package:aprslocus/domain/repositories/gate_repository.dart';
import 'package:aprslocus/model/blacklist.dart';
import 'package:aprslocus/model/consent.dart';
import 'package:flutter/foundation.dart';

class FakeGateRepository extends ChangeNotifier implements GateRepository {
  int acceptDataNoticeCalls = 0;
  int declineDataNoticeCalls = 0;
  int acceptConsentCalls = 0;
  int declineConsentCalls = 0;
  int recheckBlacklistCalls = 0;
  bool recheckBlacklistForce = false;
  int recheckMinVersionCalls = 0;
  bool recheckMinVersionForce = false;
  int shutdownCalls = 0;
  int acceptAgentNoticeCalls = 0;
  int declineAgentNoticeCalls = 0;
  int submitAgentAuthCalls = 0;
  int dismissAgentAuthCalls = 0;
  int setAgentEnabledCalls = 0;
  bool submitAgentAuthResult = false;
  bool agentEnabled = false;
  Set<ConsentScope> acceptedScopes = {};

  @override
  bool pendingDataNotice = false;

  @override
  void acceptDataNotice() {
    acceptDataNoticeCalls++;
  }

  @override
  void declineDataNotice() {
    declineDataNoticeCalls++;
  }

  @override
  final ConsentStore consent = ConsentStore();

  @override
  Set<ConsentScope> pendingConsent = {};

  @override
  Future<void> acceptConsent(Set<ConsentScope> picked) async {
    acceptConsentCalls++;
    acceptedScopes = {...picked};
  }

  @override
  void declineConsent() {
    declineConsentCalls++;
  }

  @override
  BlacklistHit? blacklistHit;

  @override
  Future<void> recheckBlacklist({bool force = false}) async {
    recheckBlacklistCalls++;
    recheckBlacklistForce = force;
  }

  @override
  MinVersion? minVersionLimit;

  @override
  Future<void> recheckMinVersion({bool force = false}) async {
    recheckMinVersionCalls++;
    recheckMinVersionForce = force;
  }

  @override
  Future<void> shutdownForExit() async {
    shutdownCalls++;
  }

  @override
  bool pendingAgentNotice = false;

  @override
  void acceptAgentNotice() {
    acceptAgentNoticeCalls++;
  }

  @override
  void declineAgentNotice() {
    declineAgentNoticeCalls++;
  }

  @override
  String myFullCall = 'BG7LZQ-1';

  @override
  bool agentAllowed = false;

  @override
  void setAgentEnabled(bool v) {
    setAgentEnabledCalls++;
    agentEnabled = v;
  }

  @override
  bool agentAuthChecking = false;

  @override
  Future<bool> submitAgentAuthApplication() async {
    submitAgentAuthCalls++;
    return submitAgentAuthResult;
  }

  @override
  void dismissAgentAuth() {
    dismissAgentAuthCalls++;
  }
}
