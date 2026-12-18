library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/sources/agent_service.dart';
import 'helpers/test_app_container.dart';
import 'support/fakes/fake_key_value_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const allowJson =
      '{"updated":"2026-10-03","entries":[{"call":"BG7LZQ","note":"作者"}]}';

  Future<AppContainer> newState([Map<String, Object?>? initial]) async {
    SharedPreferences.setMockInitialValues(
        initial?.cast<String, Object>() ?? const {});
    final st = TestAppContainer(store: FakeKeyValueStore(initial)).container;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return st;
  }

  test('默认未授权：点开关只弹授权页，不真正启用', () async {
    final st = await newState();
    st.identityRepository.myCall = 'BA1AAA';
    st.gateRepository.agentNoticeAccepted = true;

    st.gateRepository.setAgentEnabled(true);

    expect(st.gateRepository.agentAllowed, isFalse);
    expect(st.gateRepository.pendingAgentAuth, isTrue, reason: '应弹授权/申请页');
    expect(AgentService.instance.config.enabled, isFalse,
        reason: '未授权绝不能真的开');
  });

  test('先签告知再点开关：签完继续走到授权这道闸', () async {
    final st = await newState();
    st.identityRepository.myCall = 'BA1AAA';

    st.gateRepository.setAgentEnabled(true);
    expect(st.gateRepository.pendingAgentNotice, isTrue);
    expect(st.gateRepository.pendingAgentAuth, isFalse);

    st.gateRepository.acceptAgentNotice();
    expect(st.gateRepository.pendingAgentNotice, isFalse);
    expect(st.gateRepository.pendingAgentAuth, isTrue, reason: '授权这道闸要接得住');
    expect(AgentService.instance.config.enabled, isFalse);
  });

  test('名单拉不到（无缓存）→ 判为未授权，申请也返回 false', () async {
    final st = await newState();
    st.identityRepository.myCall = 'BG7LZQ';
    st.gateRepository.agentNoticeAccepted = true;

    final ok = await st.gateRepository.submitAgentAuthApplication();

    expect(ok, isFalse, reason: '锁没钥匙不该开');
    expect(st.gateRepository.agentAllowed, isFalse);
  });

  test('曾成功拉到过名单 → 离线按缓存判：授权者断网也能用', () async {
    final st = await newState({
      'agentAllowCacheJson': allowJson,
      'agentAllowCheckedAt': DateTime.now().millisecondsSinceEpoch,
    });
    st.identityRepository.myCall = 'BG7LZQ';
    st.gateRepository.agentNoticeAccepted = true;

    await st.gateRepository.recheckAgentAllow();

    expect(st.gateRepository.agentAllowed, isTrue);
    expect(AgentService.instance.config.enabled, isFalse,
        reason: '重查只判授权，不替你按下开关');
  });

  test('缓存里没有本机呼号 → 未授权', () async {
    final st = await newState({
      'agentAllowCacheJson': allowJson,
      'agentAllowCheckedAt': DateTime.now().millisecondsSinceEpoch,
    });
    st.identityRepository.myCall = 'BA1AAA';

    await st.gateRepository.recheckAgentAllow();

    expect(st.gateRepository.agentAllowed, isFalse);
  });

  test('兜底强制关闭：确认未授权时，把已开的智能体关掉', () async {
    final st = await newState({
      'agentAllowCacheJson': allowJson,
      'agentAllowCheckedAt': DateTime.now().millisecondsSinceEpoch,
    });
    st.identityRepository.myCall = 'BA1AAA';
    AgentService.instance.config.enabled = true;

    await st.gateRepository.recheckAgentAllow();

    expect(st.gateRepository.agentAllowed, isFalse);
    expect(AgentService.instance.config.enabled, isFalse,
        reason: '确认未授权后必须强制关闭，防绕过');
  });

  test('提交申请时已在名单里 → 关页并真正启用', () async {
    final st = await newState({
      'agentAllowCacheJson': allowJson,
      'agentAllowCheckedAt': DateTime.now().millisecondsSinceEpoch,
    });
    st.identityRepository.myCall = 'BG7LZQ';
    st.gateRepository.agentNoticeAccepted = true;
    st.gateRepository.pendingAgentAuth = true;

    final ok = await st.gateRepository.submitAgentAuthApplication();

    expect(ok, isTrue);
    expect(st.gateRepository.pendingAgentAuth, isFalse, reason: '已授权应关掉申请页');
    expect(AgentService.instance.config.enabled, isTrue, reason: '此刻才真正启用');
  });
}
