import 'package:aprslocus/data/sources/pref_write_cache.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/domain/radio/input_history.dart';
import 'package:aprslocus/domain/radio/link/services/input_history_store.dart';
import 'package:aprslocus/domain/radio/link/ports/link_environment.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_link_environment.dart';

void main() {
  late FakeLinkEnvironment env;
  late InputHistoryStore store;

  setUp(() {
    env = FakeLinkEnvironment();
    store = InputHistoryStore(
      env: LinkEnvironment(
        l10n: env.l10n,
        log: env.log,
        persist: env.persist,
        notify: env.notify,
        notifyRx: env.notifyRx,
        reloadUi: env.reloadUi,
      ),
    );
  });

  test('prefKeys 只拥有两条历史键，单一 owner', () {
    expect(store.prefKeys, {'packetSearchHistory', 'serverHistory'});
  });

  test('rememberInput 去重、置顶、8 条上限，并触发 persist + notify', () {
    store.rememberInput(InputHistory.packetSearch, ' first ');
    store.rememberInput(InputHistory.packetSearch, 'second');
    store.rememberInput(InputHistory.packetSearch, 'first');
    expect(store.packetSearchHistory, ['first', 'second']);

    for (var i = 0; i < 10; i++) {
      store.rememberInput(InputHistory.packetSearch, 'q$i');
    }
    expect(store.packetSearchHistory.length, 8);
    expect(store.packetSearchHistory.first, 'q9');
    expect(env.persistCalls, greaterThan(0));
    expect(env.notifyCalls, greaterThan(0));
  });

  test('两个输入框历史互不串，forget/clear 正确触发更新', () {
    store.rememberInput(InputHistory.server, 'srv');
    store.rememberInput(InputHistory.packetSearch, 'pkt');
    expect(store.historyOf(InputHistory.server), ['srv']);
    expect(store.historyOf(InputHistory.packetSearch), ['pkt']);

    env.persistCalls = 0;
    store.forgetInput(InputHistory.server, 'missing');
    expect(env.persistCalls, 0);

    store.forgetInput(InputHistory.server, 'srv');
    expect(store.serverHistory, isEmpty);
    expect(env.persistCalls, 1);

    store.rememberInput(InputHistory.server, 'srv');
    env.persistCalls = 0;
    store.clearInputHistory(InputHistory.server);
    expect(store.serverHistory, isEmpty);
    expect(env.persistCalls, 1);
  });

  test('load/save/reset round-trip 与容错', () async {
    final kv = FakeKeyValueStore({
      'packetSearchHistory': ['a', 'b'],
      'serverHistory': ['s'],
    });
    await store.load(PreferencesDao(kv));
    expect(store.packetSearchHistory, ['a', 'b']);
    expect(store.serverHistory, ['s']);

    final kv2 = FakeKeyValueStore();
    await store.save(PrefWriteCache(kv2));
    expect(kv2.getStringList('packetSearchHistory'), ['a', 'b']);
    expect(kv2.getStringList('serverHistory'), ['s']);

    await store.resetToDefaults();
    expect(store.packetSearchHistory, isEmpty);
    expect(store.serverHistory, isEmpty);
  });
}

