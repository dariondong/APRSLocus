import 'package:aprslocus/data/sources/credential_store.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'support/fakes/fake_secure_key_value_store.dart';

class _RecordingStore extends FakeKeyValueStore {
  _RecordingStore([super.initial]);

  final List<String> stringWrites = [];

  @override
  Future<void> setString(String key, String value) async {
    stringWrites.add(key);
    await super.setString(key, value);
  }
}

void main() {
  test('read returns value already held by secure store', () async {
    final secure = FakeSecureKeyValueStore({'passcode': '12345'});
    final prefs = PreferencesDao(_RecordingStore());
    final credentials = CredentialStore(secure: secure, prefs: prefs);
    expect(await credentials.read(CredentialKeys.passcode), '12345');
  });

  test('read falls back to legacy plaintext, migrates and removes it',
      () async {
    final store = _RecordingStore({'acnPassword': 'legacy-pw'});
    final secure = FakeSecureKeyValueStore();
    final credentials = CredentialStore(
      secure: secure,
      prefs: PreferencesDao(store),
    );
    expect(await credentials.read(CredentialKeys.acnPassword), 'legacy-pw');
    expect(secure.data[CredentialKeys.acnPassword], 'legacy-pw');
    expect(store.containsKey(CredentialKeys.acnPassword), isFalse);
    expect(store.stringWrites, isEmpty);
  });

  test('read prefers secure and removes stray plaintext copy', () async {
    final store = _RecordingStore({'syncToken': 'old'});
    final secure = FakeSecureKeyValueStore({'syncToken': 'new'});
    final credentials = CredentialStore(
      secure: secure,
      prefs: PreferencesDao(store),
    );
    expect(await credentials.read(CredentialKeys.syncToken), 'new');
    expect(secure.data[CredentialKeys.syncToken], 'new');
    expect(store.containsKey(CredentialKeys.syncToken), isFalse);
  });

  test('write stores secure only and removes legacy plaintext', () async {
    final store = _RecordingStore({'syncPassword': 'legacy'});
    final secure = FakeSecureKeyValueStore();
    final credentials = CredentialStore(
      secure: secure,
      prefs: PreferencesDao(store),
    );
    await credentials.write(CredentialKeys.syncPassword, 'secret');
    expect(secure.data[CredentialKeys.syncPassword], 'secret');
    expect(store.containsKey(CredentialKeys.syncPassword), isFalse);
    expect(store.stringWrites, isNot(contains(CredentialKeys.syncPassword)));
  });

  test('read returns null when both stores are missing the key', () async {
    final credentials = CredentialStore(
      secure: FakeSecureKeyValueStore(),
      prefs: PreferencesDao(FakeKeyValueStore()),
    );
    expect(await credentials.read(CredentialKeys.passcode), isNull);
    expect(await credentials.read(CredentialKeys.acnPasscode), isNull);
  });

  test('multiple credential keys stay independent', () async {
    final store = _RecordingStore({
      CredentialKeys.passcode: '111',
      CredentialKeys.aprsPassword: 'aprs-pw',
      CredentialKeys.acnPassword: 'acn-pw',
    });
    final secure = FakeSecureKeyValueStore();
    final credentials = CredentialStore(
      secure: secure,
      prefs: PreferencesDao(store),
    );
    expect(await credentials.read(CredentialKeys.passcode), '111');
    expect(await credentials.read(CredentialKeys.aprsPassword), 'aprs-pw');
    expect(await credentials.read(CredentialKeys.acnPasscode), isNull);
    expect(await credentials.read(CredentialKeys.acnPassword), 'acn-pw');
    await credentials.write(CredentialKeys.acnPasscode, '222');
    await credentials.write(CredentialKeys.syncToken, 'tok');
    await credentials.write(CredentialKeys.syncPassword, 'sync-pw');
    expect(secure.data[CredentialKeys.passcode], '111');
    expect(secure.data[CredentialKeys.acnPasscode], '222');
    expect(secure.data[CredentialKeys.syncToken], 'tok');
    expect(secure.data[CredentialKeys.syncPassword], 'sync-pw');
    for (final key in CredentialKeys.all) {
      expect(store.containsKey(key), isFalse);
    }
    expect(store.stringWrites, isEmpty);
  });

  test('remove and clearAll delete secure and plaintext copies', () async {
    final store = _RecordingStore({
      CredentialKeys.passcode: 'legacy',
      CredentialKeys.syncToken: 'legacy-tok',
    });
    final secure = FakeSecureKeyValueStore({
      CredentialKeys.acnPassword: 'pw',
      CredentialKeys.syncPassword: 'sp',
    });
    final credentials = CredentialStore(
      secure: secure,
      prefs: PreferencesDao(store),
    );
    await credentials.remove(CredentialKeys.acnPassword);
    expect(secure.data.containsKey(CredentialKeys.acnPassword), isFalse);
    await credentials.clearAll();
    expect(secure.data, isEmpty);
    for (final key in CredentialKeys.all) {
      expect(store.containsKey(key), isFalse);
    }
  });
}
