abstract interface class CredentialPort {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}
