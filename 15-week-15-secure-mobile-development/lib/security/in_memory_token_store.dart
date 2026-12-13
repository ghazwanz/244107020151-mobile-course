import 'token_store.dart';

/// Implementasi memori untuk demo dan test. Bukan penyimpanan produksi:
/// token hilang saat aplikasi ditutup dan tidak membuktikan keamanan perangkat.
class InMemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}
