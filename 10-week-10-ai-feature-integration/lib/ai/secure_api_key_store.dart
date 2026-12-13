import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'ai_client.dart';

/// API key disimpan di keystore OS, bukan di source code atau file biasa.
class SecureApiKeyStore implements ApiKeyStore {
  SecureApiKeyStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const keyName = 'ai_api_key';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readKey() => _storage.read(key: keyName);

  @override
  Future<void> writeKey(String key) => _storage.write(key: keyName, value: key);
}
