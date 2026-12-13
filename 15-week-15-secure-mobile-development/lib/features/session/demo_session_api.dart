import 'session_controller.dart';

/// API sesi palsu untuk demo tanpa jaringan.
///
/// Perilaku mengikuti kontrak server: token demo biasa diterima,
/// `token-expired` ditolak 401, `token-denied` ditolak 403.
class DemoSessionApi implements SessionApi {
  const DemoSessionApi();

  static const String validToken = 'token-demo';
  static const String expiredToken = 'token-expired';
  static const String deniedToken = 'token-denied';

  @override
  Future<String> fetchUserName(String token) async {
    switch (token) {
      case validToken:
        return 'Mahasiswa Demo';
      case expiredToken:
        throw const UnauthorizedException();
      case deniedToken:
        throw const ForbiddenException();
      default:
        throw const UnauthorizedException();
    }
  }
}
