import 'package:flutter/foundation.dart';

/// Log debug dengan redaksi. Hanya aktif pada build debug.
///
/// `redact` mengganti nilai pasangan `kunci=nilai` yang sensitif dan token
/// pada header `Authorization: Bearer ...` maupun `Bearer ...` lepas.
/// Token, password, dan API key tidak pernah boleh masuk log apa pun.
class SafeLogger {
  const SafeLogger();

  static final RegExp _sensitivePair = RegExp(
    r'\b(token|password|api[_-]?key|secret)=[^\s&,"]+',
    caseSensitive: false,
  );

  static final RegExp _authorizationBearer = RegExp(
    r'Authorization\s*:\s*Bearer\s+\S+',
    caseSensitive: false,
  );

  static final RegExp _bearerToken = RegExp(
    r'Bearer\s+\S+',
    caseSensitive: false,
  );

  static String redact(String input) {
    var result = input.replaceAllMapped(
      _sensitivePair,
      (match) => '${match.group(1)}=[DIREDAKSI]',
    );
    result = result.replaceAll(
      _authorizationBearer,
      'Authorization: Bearer [DIREDAKSI]',
    );
    result = result.replaceAll(_bearerToken, 'Bearer [DIREDAKSI]');
    return result;
  }

  void debug(String message) {
    if (kDebugMode) {
      debugPrint(redact(message));
    }
  }
}
