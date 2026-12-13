# Security Review — Week 15

Review atas kode hardening minggu ini sendiri. Bukti sudah disamarkan; tidak ada token/kredensial/data pribadi di dokumen ini.

## Temuan

| ID | Temuan | Bukti | Dampak (likelihood) | Severity | Mitigasi | Status |
| --- | --- | --- | --- | --- | --- | --- |
| SEC-001 | Token sesi berisiko tersimpan di storage biasa (antipola SharedPreferences/file JSON) | Kontrak `lib/security/token_store.dart`; implementasi `lib/security/secure_token_store.dart`; `grep shared_preferences lib/` kosong | Sedang — perangkat terkompromi membaca token | Tinggi | `flutter_secure_storage` (Keystore/Keychain); token dihapus saat logout dan 401 | Diperbaiki |
| SEC-002 | Log debug dapat mencetak token/password apa adanya | Awalnya tidak ada logger bersama; kini satu-satunya `debugPrint` di `lib/` ada di `lib/security/safe_logger.dart` dan melewati `redact()` + `kDebugMode` | Tinggi — log mudah tersebar | Tinggi | `SafeLogger` sebagai satu-satunya jalur log; pola `kunci=nilai` sensitif diredaksi | Diperbaiki (lihat SEC-006) |
| SEC-003 | Secret disalahartikan aman bila lewat `--dart-define` | `lib/security/app_config.dart` hanya memuat URL dasar publik | Sedang — key diekstrak dari binary | Sedang | Dokumentasi eksplisit: dart-define hanya konfigurasi publik; tidak ada key asli di kode (`grep` pola `api_key = "..."` kosong) | Diperbaiki |
| SEC-004 | Konfigurasi platform: backup & cleartext | Tidak ada folder `android/` di proyek minggu ini; snippet di `docs/android-config.md` | Rendah–sedang | Sedang | `allowBackup=false`, `usesCleartextTraffic=false`, network security config (prosedur, diterapkan saat ada folder android nyata) | Direncanakan (prosedur) |
| SEC-005 | Dependensi usang, termasuk komponen discontinued | `docs/dependency-audit.md` dari `flutter pub outdated` | Sedang | Sedang | Upgrade major `flutter_secure_storage` sebagai pekerjaan terpisah + jalankan ulang test minggu 10 & 15 | Diterima (jangka pendek) |
| SEC-006 | Header `Authorization: Bearer ...` pada log tidak ter-redaksi pola `kunci=nilai` | Inspeksi `SafeLogger._sensitivePair` di `lib/security/safe_logger.dart`: tidak ada cabang Bearer/header | Sedang — header mudah terlanjur masuk log saat debug request | Tinggi | Tambahkan redaksi Bearer/Authorization + test regresi | Terbuka — target Refactoring Challenge |

## Pemeriksaan awal yang dijalankan

```bash
grep -rn "shared_preferences" lib/          # kosong
grep -rnE "(api[_-]?key|password|secret)\s*=\s*['\"][^'\"]+['\"]" lib/   # kosong
grep -rn "debugPrint\|print(" lib/          # hanya SafeLogger.debug
flutter pub outdated                        # lihat docs/dependency-audit.md
```

## Klasifikasi data

| Kelas | Contoh | Aturan |
| --- | --- | --- |
| Publik | URL API, nama environment, teks UI | Boleh di `--dart-define`, dokumen, screenshot |
| Internal | Stack trace, nama file, versi | Boleh di log internal; samarkan sebelum dibagikan |
| Sensitif | Token, password, API key, data pribadi pengguna | Tidak pernah di kode, log, screenshot, clipboard yang dibagikan, atau dokumen; hanya di secure storage / secret manager |

Aturan log/screenshot/clipboard: data sensitif tidak masuk ketiganya. Screenshot bukti harus disamarkan (nilai token diganti placeholder) sebelum masuk repository.
