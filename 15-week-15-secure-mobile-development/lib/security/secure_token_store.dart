import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

/// Token di Keystore Android / Keychain iOS lewat flutter_secure_storage.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'access_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _key);
}
