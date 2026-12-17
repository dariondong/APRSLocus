import 'dart:async';

import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/domain/system/update_service.dart';
import 'package:aprslocus/model/blacklist.dart';
import 'package:aprslocus/model/consent.dart';
import 'package:aprslocus/model/strong_notice.dart';
import 'package:aprslocus/ui/scenes/agent/agent_auth_view_model.dart';
import 'package:aprslocus/ui/scenes/agent/agent_notice_view_model.dart';
import 'package:aprslocus/ui/scenes/system/blacklist_view_model.dart';
import 'package:aprslocus/ui/scenes/system/consent_view_model.dart';
import 'package:aprslocus/ui/scenes/system/data_notice_view_model.dart';
import 'package:aprslocus/ui/scenes/system/strong_notice_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_gate_repository.dart';

class _DelayedGateRepository extends FakeGateRepository {
  Completer<bool>? submitCompleter;
  Completer<void>? blacklistCompleter;
  Completer<void>? consentCompleter;

  @override
  Future<bool> submitAgentAuthApplication() async {
    submitAgentAuthCalls++;
    final c = submitCompleter;
    if (c != null) return c.future;
    return submitAgentAuthResult;
  }

  @override
  Future<void> recheckBlacklist({bool force = false}) async {
    recheckBlacklistCalls++;
    recheckBlacklistForce = force;
    final c = blacklistCompleter;
    if (c != null) return c.future;
  }

  @override
  Future<void> acceptConsent(Set<ConsentScope> picked) async {
    acceptConsentCalls++;
    acceptedScopes = {...picked};
    final c = consentCompleter;
    if (c != null) return c.future;
  }
}

void main() {
  group('AgentAuthViewModel', () {
    test('syncs callsign and checking state from GateRepository', () {
      final repo = FakeGateRepository()
        ..myFullCall = 'BG7LZQ-9'
        ..agentAuthChecking = false;
      final vm = AgentAuthViewModel(gate: repo);

      expect(vm.state.myFullCall, 'BG7LZQ-9');
      expect(vm.state.checking, isFalse);

      repo.myFullCall = 'BG7LZQ-2';
      repo.agentAuthChecking = true;
      repo.notifyListeners();

      expect(vm.state.myFullCall, 'BG7LZQ-2');
      expect(vm.state.checking, isTrue);

      vm.dismiss();
      expect(repo.dismissAgentAuthCalls, 1);

      vm.dispose();
      repo.myFullCall = 'BG7LZQ-3';
      repo.notifyListeners();
      expect(vm.state.myFullCall, 'BG7LZQ-2');
      repo.dispose();
    });

    test('recheckCommand tracks busy state and returns result', () async {
      final completer = Completer<bool>();
      final repo = _DelayedGateRepository()..submitCompleter = completer;
      final vm = AgentAuthViewModel(gate: repo);

      final future = vm.recheckCommand.execute();
      expect(vm.state.checking, isTrue);
      expect(repo.submitAgentAuthCalls, 1);

      completer.complete(true);
      await future;

      expect(vm.state.checking, isFalse);
      final res = vm.recheckCommand.result;
      expect(res, isA<Ok<bool>>());
      expect((res as Ok<bool>).value, isTrue);

      vm.dispose();
      repo.dispose();
    });
  });

  group('AgentNoticeViewModel', () {
    test('syncs pending flag and delegates accept/decline', () {
      final repo = FakeGateRepository()..pendingAgentNotice = true;
      final vm = AgentNoticeViewModel(gate: repo);

      expect(vm.state.pending, isTrue);

      repo.pendingAgentNotice = false;
      repo.notifyListeners();
      expect(vm.state.pending, isFalse);

      vm.accept();
      vm.decline();
      expect(repo.acceptAgentNoticeCalls, 1);
      expect(repo.declineAgentNoticeCalls, 1);

      vm.dispose();
      vm.accept();
      expect(repo.acceptAgentNoticeCalls, 1);
      repo.dispose();
    });
  });

  group('BlacklistViewModel', () {
    test('loads deviceId, executes retry, and handles soft/hard exempt', () async {
      final completer = Completer<void>();
      final repo = _DelayedGateRepository()..blacklistCompleter = completer;
      var exemptValue = false;
      final softVm = BlacklistViewModel(
        gate: repo,
        hit: const BlacklistHit('soft reason', 'BG7LZQ', hard: false),
        loadDeviceId: () async => 'abcdef0123456789',
        setLocalExempt: (v) async => exemptValue = v,
      );

      await Future<void>.delayed(Duration.zero);
      expect(softVm.state.deviceId, 'abcdef0123456789');
      expect(softVm.state.hasDeviceId, isTrue);
      expect(softVm.state.hasReason, isTrue);

      final retryFuture = softVm.retryCommand.execute();
      expect(softVm.state.busy, isTrue);
      completer.complete();
      await retryFuture;
      expect(softVm.state.busy, isFalse);
      expect(repo.recheckBlacklistCalls, 1);
      expect(repo.recheckBlacklistForce, isTrue);

      repo.blacklistCompleter = null;
      await softVm.exemptLocallyCommand.execute();
      expect(exemptValue, isTrue);
      expect(repo.recheckBlacklistCalls, 2);
      softVm.dispose();

      var hardExemptCalled = false;
      final hardVm = BlacklistViewModel(
        gate: repo,
        hit: const BlacklistHit('', 'device123', hard: true),
        setLocalExempt: (_) async => hardExemptCalled = true,
      );
      expect(hardVm.state.hasReason, isFalse);
      await hardVm.exemptLocallyCommand.execute();
      expect(hardExemptCalled, isFalse);
      expect(repo.recheckBlacklistCalls, 2);
      hardVm.dispose();

      final idCompleter = Completer<String>();
      final disposedVm = BlacklistViewModel(
        gate: repo,
        hit: const BlacklistHit('r', 'm'),
        loadDeviceId: () => idCompleter.future,
      );
      disposedVm.dispose();
      idCompleter.complete('late-id');
      await Future<void>.delayed(Duration.zero);
      expect(disposedVm.state.deviceId, '');

      repo.dispose();
    });
  });

  group('ConsentViewModel', () {
    test('validates agree and scope selection, then submits or declines', () async {
      final repo = FakeGateRepository();
      repo.consent.debugGrant({ConsentScope.internet});
      final vm = ConsentViewModel(gate: repo);

      expect(vm.state.isScopeLocked(ConsentScope.internet), isTrue);
      expect(vm.state.isScopeSelected(ConsentScope.internet), isTrue);
      expect(vm.state.isScopeSelected(ConsentScope.rf), isFalse);

      vm.toggleScope(ConsentScope.internet, false);
      expect(vm.state.isScopeSelected(ConsentScope.internet), isTrue);

      await vm.submitCommand.execute();
      expect(vm.state.error, ConsentSubmitError.mustAgree);
      expect((vm.submitCommand.result as Ok<bool>).value, isFalse);

      vm.setAgree(true);
      expect(vm.state.error, ConsentSubmitError.none);
      await vm.submitCommand.execute();
      expect(vm.state.error, ConsentSubmitError.mustPickScope);
      expect((vm.submitCommand.result as Ok<bool>).value, isFalse);

      vm.toggleScope(ConsentScope.rf, true);
      expect(vm.state.isScopeSelected(ConsentScope.rf), isTrue);

      await vm.submitCommand.execute();
      expect((vm.submitCommand.result as Ok<bool>).value, isTrue);
      expect(repo.acceptConsentCalls, 1);
      expect(repo.acceptedScopes, {ConsentScope.rf});

      vm.decline();
      expect(repo.declineConsentCalls, 1);

      vm.dispose();
      repo.dispose();
    });
  });

  group('DataNoticeViewModel', () {
    test('syncs pending flag and delegates accept/decline', () {
      final repo = FakeGateRepository()..pendingDataNotice = true;
      final vm = DataNoticeViewModel(gate: repo);

      expect(vm.state.pending, isTrue);

      repo.pendingDataNotice = false;
      repo.notifyListeners();
      expect(vm.state.pending, isFalse);

      vm.accept();
      vm.decline();
      expect(repo.acceptDataNoticeCalls, 1);
      expect(repo.declineDataNoticeCalls, 1);

      vm.dispose();
      vm.decline();
      expect(repo.declineDataNoticeCalls, 1);
      repo.dispose();
    });
  });

  group('StrongNoticeViewModel', () {
    test('parses notice blocks and dismisses via UpdateService', () {
      var changed = 0;
      var persisted = 0;
      final service = UpdateService(
        onChanged: () => changed++,
        onPersist: () => persisted++,
      );
      const notice = StrongNotice(
        id: 'n1',
        level: 'warn',
        title: 'Maintenance',
        subtitle: '2026-12-18',
        body: '【Title】\n- Item 1\n`code`\nParagraph',
        hard: false,
        actions: [StrongNoticeAction(label: 'More', url: 'https://example.com')],
      );
      final vm = StrongNoticeViewModel(
        updateService: service,
        notice: notice,
      );

      expect(vm.state.canPop, isTrue);
      expect(vm.state.hasSubtitle, isTrue);
      expect(vm.state.level, 'warn');
      expect(vm.state.actions.length, 1);
      expect(vm.state.blocks.length, 4);
      expect(vm.state.blocks[0].kind, NoticeBlockKind.heading);
      expect(vm.state.blocks[1].kind, NoticeBlockKind.bullet);
      expect(vm.state.blocks[2].kind, NoticeBlockKind.mono);
      expect(vm.state.blocks[3].kind, NoticeBlockKind.paragraph);

      vm.dismiss();
      expect(service.strongNoticeSeen, contains(notice.key));
      expect(service.strongNoticeNow, isNull);
      expect(changed, 1);
      expect(persisted, 1);

      vm.dispose();
    });
  });
}
