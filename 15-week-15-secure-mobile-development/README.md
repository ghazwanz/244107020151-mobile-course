# Week 15 — Secure Mobile Development

Review keamanan sistematis (kerangka OWASP Mobile Top 10 2024) pada project portofolio, hardening nyata pada kode, dan risk register. Semua pengujian **hanya** pada aplikasi milik sendiri; tidak ada token, kredensial, atau data pribadi asli di kode, test, dokumen, maupun screenshot.

Sumber: [Codelab Minggu 15](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html)

## Ruang Lingkup

- Demo sesi terpisah di folder ini: `TokenStore` (secure storage), `SafeLogger` (redaksi log), `AppConfig` (`--dart-define` hanya konfigurasi publik), dan `SessionController` yang mematuhi 401/403 server.
- Konfigurasi Android (backup/cleartext), keputusan pinning, obfuscation, dan demo storage perangkat ditulis sebagai **prosedur** di `docs/android-config.md` karena folder ini tidak punya `android/` dan praktikum tidak menjalankan build/perangkat.
- Dokumen: `docs/threat-model.md`, `docs/security-review.md`, `docs/risk-register.md`, `docs/dependency-audit.md`, `docs/ai-log.md`, `docs/industry-challenge.md`.

## Ringkasan Hasil

| ID | Temuan | Severity | Status |
| --- | --- | --- | --- |
| SEC-001 | Token di storage biasa | Tinggi | Diperbaiki — `flutter_secure_storage` via `TokenStore` |
| SEC-002 | Log mencetak data sensitif | Tinggi | Diperbaiki — `SafeLogger` (`kDebugMode` + redaksi) |
| SEC-003 | `--dart-define` disangka tempat secret | Sedang | Diperbaiki — hanya URL publik; tidak ada key asli di kode |
| SEC-004 | Backup/cleartext platform | Sedang | Prosedur — snippet `docs/android-config.md` |
| SEC-005 | Dependensi usang/discontinued | Sedang | Diterima jangka pendek — audit di `docs/dependency-audit.md` |
| SEC-006 | Header `Authorization: Bearer` lolos redaksi awal | Tinggi | Ditutup pada Refactoring Challenge (langkah 8) |

Risiko sisa yang diterima tercatat di `docs/risk-register.md`: tanpa certificate pinning (R-01), log debug build internal (R-02), dependensi tertinggal major (R-03), tanpa deteksi root (R-04), dan konfigurasi Android yang masih snippet (R-05).

## Hardening yang Diterapkan

1. **Secure storage** — `lib/security/secure_token_store.dart` menyimpan `access_token` di Keystore/Keychain. Antipola (SharedPreferences/file JSON) tidak dipakai; `grep shared_preferences lib/` kosong.
2. **Redaksi log** — satu-satunya `debugPrint` di `lib/` melewati `SafeLogger.redact()` dan hanya aktif di `kDebugMode`.
3. **Manajemen secret** — tidak ada API key/password/secret hardcoded; `AppConfig` hanya membaca URL dasar publik lewat `--dart-define` (terkompilasi ke binary, bukan tempat rahasia).
4. **Respons server dipatuhi** — 401 menghapus token dan menandai sesi kedaluwarsa; 403 menandai akses ditolak.

## Cara Menjalankan

```bash
cd 15-week-15-secure-mobile-development
flutter pub get
flutter analyze
flutter test
```

Aplikasi tidak di-run pada praktikum. Unit/widget test memakai `InMemoryTokenStore` dan `DemoSessionApi`, jadi **tidak membuktikan** isi Keystore/Keychain perangkat nyata; verifikasi perangkat nyata adalah prosedur di `docs/android-config.md`.

## Hasil Verifikasi

```text
flutter analyze → No issues found!
flutter test    → 00:01 +17: All tests passed!
```

![Hasil flutter analyze](screenshots/flutter-analyze-week15.png)

![Hasil flutter test](screenshots/flutter-test-week15.png)

### Ilustrasi UI

![Ilustrasi UI sesi](screenshots/session-ui-week15.png)

Render widget test keadaan sudah masuk. Ini ilustrasi UI, bukan tangkapan perangkat; tidak ada token sungguhan di dalamnya.

## Batasan

- Demo storage Keystore vs SharedPreferences, pinning di perangkat, dan obfuscation **prosedur** — tidak dieksekusi (tanpa perangkat/build).
- `flutter_secure_storage` terpasang 9.2.4; major terbaru 11.2.0 dan sebagian komponennya discontinued. Upgrade major adalah pekerjaan terpisah dengan pengujian ulang (lihat `docs/dependency-audit.md`).

## Refleksi

- **Risiko keamanan apa yang paling berdampak pada aplikasi dan mengapa?** Kebocoran access token (SEC-001). Token adalah kunci sesi: siapa pun yang mendapatkannya tidak perlu password lagi, jadi penyimpanan token adalah titik dengan dampak tertinggi dibanding temuan lain.
- **Kontrol mana yang gagal atau belum ada, dan bagaimana memprioritaskan perbaikannya?** Redaksi awal gagal menutup header `Authorization: Bearer` (SEC-006) karena regex hanya menangani pola `kunci=nilai`. Prioritas perbaikan mengikuti dampak: tutup kebocoran kredensial di log dulu, lalu konfigurasi platform, terakhir utang dependensi.
- **Bagian mana dari hasil review AI yang ditolak setelah verifikasi, dan alasannya?** Saran menyimpan API key lewat `--dart-define` dan token lewat SharedPreferences ditolak: keduanya menempatkan rahasia di tempat yang bisa diekstrak dari binary atau storage biasa. Detail dan checklist verifikasi ada di `docs/ai-log.md`.
- **Risiko sisa apa yang diterima, dan dengan justifikasi apa?** Tidak memakai certificate pinning untuk sekarang, karena backend dan rotasi sertifikat belum dikendalikan tim; pinning yang salah justru dapat memutus seluruh pengguna. Risiko ini diterima dengan mitigasi HTTPS wajib dan wajib ditinjau sebelum produksi.
