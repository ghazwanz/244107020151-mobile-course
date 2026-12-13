/// Kontrak transport AI. Diganti fake di test supaya tidak ada jaringan nyata.
abstract interface class AiClient {
  Future<String> ask(String question);
}

/// Kontrak penyimpanan API key. Implementasi aslinya memakai secure storage.
abstract interface class ApiKeyStore {
  Future<String?> readKey();

  Future<void> writeKey(String key);
}
