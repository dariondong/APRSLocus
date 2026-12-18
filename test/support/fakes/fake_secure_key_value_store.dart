import 'package:aprslocus/data/contracts/secure_key_value_store.dart';
import 'package:aprslocus/data/sources/credential_store.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';

import 'fake_key_value_store.dart';

class FakeSecureKeyValueStore implements SecureKeyValueStore {
  FakeSecureKeyValueStore([Map<String, String>? initial]) {
    if (initial != null) data.addAll(initial);
  }

  final Map<String, String> data = {};

  @override
  Future<String?> getString(String key) async => data[key];

  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    data.remove(key);
  }
}

CredentialStore inMemoryCredentialStore({
  SecureKeyValueStore? secure,
  PreferencesDao? prefs,
}) =>
    CredentialStore(
      secure: secure ?? FakeSecureKeyValueStore(),
      prefs: prefs ?? PreferencesDao(FakeKeyValueStore()),
    );
