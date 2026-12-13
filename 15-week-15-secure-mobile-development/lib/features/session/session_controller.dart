import 'package:flutter/foundation.dart';

import '../../security/token_store.dart';

class UnauthorizedException implements Exception {
  const UnauthorizedException();
}

class ForbiddenException implements Exception {
  const ForbiddenException();
}

/// Kontrak validasi sesi ke server. Pada produksi ini memanggil backend
/// dengan header Authorization; di demo diganti implementasi palsu.
abstract interface class SessionApi {
  Future<String> fetchUserName(String token);
}

enum SessionStatus { unknown, loggedIn, loggedOut, expired, denied }

/// Keputusan sesi mengikuti jawaban server:
/// - 401 ([UnauthorizedException]) -> token dihapus, status expired.
/// - 403 ([ForbiddenException]) -> akses ditolak, status denied.
class SessionController extends ChangeNotifier {
  SessionController({
    required TokenStore tokenStore,
    required SessionApi api,
  })  : _tokenStore = tokenStore,
        _api = api;

  final TokenStore _tokenStore;
  final SessionApi _api;

  SessionStatus status = SessionStatus.unknown;
  String? userName;

  Future<void> restore() async {
    final token = await _tokenStore.readToken();
    if (token == null || token.isEmpty) {
      _setStatus(SessionStatus.loggedOut);
      return;
    }
    await _validate(token);
  }

  Future<void> login(String token) async {
    await _tokenStore.writeToken(token);
    await _validate(token);
  }

  Future<void> logout() async {
    await _tokenStore.deleteToken();
    userName = null;
    _setStatus(SessionStatus.loggedOut);
  }

  Future<void> _validate(String token) async {
    try {
      userName = await _api.fetchUserName(token);
      _setStatus(SessionStatus.loggedIn);
    } on UnauthorizedException {
      await _tokenStore.deleteToken();
      userName = null;
      _setStatus(SessionStatus.expired);
    } on ForbiddenException {
      userName = null;
      _setStatus(SessionStatus.denied);
    }
  }

  void _setStatus(SessionStatus value) {
    status = value;
    notifyListeners();
  }
}
