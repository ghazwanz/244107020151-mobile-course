import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/security/safe_logger.dart';

void main() {
  group('SafeLogger.redact', () {
    test('meredaksi token=nilai', () {
      expect(
        SafeLogger.redact('login token=abc123 berhasil'),
        'login token=[DIREDAKSI] berhasil',
      );
    });

    test('meredaksi password dan api_key (case-insensitive)', () {
      expect(
        SafeLogger.redact('PASSWORD=hunter2 API_KEY=xyz'),
        'PASSWORD=[DIREDAKSI] API_KEY=[DIREDAKSI]',
      );
    });

    test('teks biasa tidak berubah', () {
      expect(
        SafeLogger.redact('memuat daftar tugas 3 item'),
        'memuat daftar tugas 3 item',
      );
    });

    test('meredaksi header Authorization Bearer (SEC-006)', () {
      expect(
        SafeLogger.redact('GET /me Authorization: Bearer abc.def.ghi'),
        'GET /me Authorization: Bearer [DIREDAKSI]',
      );
    });

    test('meredaksi Bearer tanpa label header (SEC-006)', () {
      expect(
        SafeLogger.redact('header Bearer eyJhbGciOiJIUzI1NiJ9 habis'),
        'header Bearer [DIREDAKSI] habis',
      );
    });
  });
}
