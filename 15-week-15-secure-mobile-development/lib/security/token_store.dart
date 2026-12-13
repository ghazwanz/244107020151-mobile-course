/// Kontrak penyimpanan token sesi.
///
/// Implementasi produksi memakai keystore OS. Token dilarang disimpan di
/// SharedPreferences atau file JSON biasa.
abstract interface class TokenStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
