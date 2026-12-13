import 'package:flutter/foundation.dart';

/// Log debug dengan redaksi. Hanya aktif pada build debug.
///
/// `redact` mengganti nilai pasangan `kunci=nilai` yang sensitif.
/// Token, password, dan API key tidak pernah boleh masuk log apa pun.
class SafeLogger {
  const SafeLogger();

  static final RegExp _sensitivePair = RegExp(
    r'\b(token|password|api[_-]?key|secret)=[^\s&,"]+',
    caseSensitive: false,
  );

  static String redact(String input) {
    return input.replaceAllMapped(
      _sensitivePair,
      (match) => '${match.group(1)}=[DIREDAKSI]',
    );
  }

  void debug(String message) {
    if (kDebugMode) {
      debugPrint(redact(message));
    }
  }
}
