import '../contracts/secure_key_value_store.dart';
import 'preferences_dao.dart';

class CredentialKeys {
  static const String passcode = 'passcode';
  static const String aprsPassword = 'aprsPassword';
  static const String acnPasscode = 'acnPasscode';
  static const String acnPassword = 'acnPassword';
  static const String syncPassword = 'syncPassword';
  static const String syncToken = 'syncToken';

  static const Set<String> all = {
    passcode,
    aprsPassword,
    acnPasscode,
    acnPassword,
    syncPassword,
    syncToken,
  };
}

class CredentialStore {
  CredentialStore({required this.secure, required this.prefs});

  final SecureKeyValueStore secure;
  final PreferencesDao prefs;

  Future<String?> read(String key) async {
    await prefs.ensureReady();
    final secured = await secure.getString(key);
    if (secured != null) {
      if (prefs.containsKey(key)) await prefs.remove(key);
      return secured;
    }
    final legacy = prefs.get(key);
    if (legacy is! String) return null;
    await secure.setString(key, legacy);
    await prefs.remove(key);
    return legacy;
  }

  Future<void> write(String key, String value) async {
    await secure.setString(key, value);
    await prefs.ensureReady();
    if (prefs.containsKey(key)) await prefs.remove(key);
  }

  Future<void> remove(String key) async {
    await secure.remove(key);
    await prefs.ensureReady();
    if (prefs.containsKey(key)) await prefs.remove(key);
  }

  Future<void> clearAll() async {
    for (final key in CredentialKeys.all) {
      await remove(key);
    }
  }
}
