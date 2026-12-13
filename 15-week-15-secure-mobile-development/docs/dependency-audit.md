# Audit Dependensi — Week 15

Hasil `flutter pub outdated` pada proyek minggu 15 (dijalankan tanpa upgrade, sesuai rencana). `pubspec.lock` ter-commit agar versi yang diuji sama dengan versi yang direview.

## Ringkasan output

| Paket | Terpasang | Resolvable | Latest | Catatan |
| --- | --- | --- | --- | --- |
| `flutter_secure_storage` (langsung) | 9.2.4 | 11.2.0 | 11.2.0 | Naik major butuh cek perubahan API/migrasi plugin platform |
| `flutter_lints` (dev) | 5.0.0 | 6.0.0 | 6.0.0 | Hanya alat lint dev |
| `flutter_secure_storage_macos` (transitif) | 3.1.3 | - | 4.0.0 | Ditandai **discontinued** pada output outdated |
| `js` (transitif) | 0.6.7 | - | 0.7.2 | Ditandai **discontinued** pada output outdated |
| `test_api`, `material_color_utilities`, dll | versi resolvable saat ini | - | sedikit lebih baru | Patch/minor rutin |

Output mentah diakhiri: "8 dependencies are constrained to versions that are older than a resolvable version."

## Penilaian

- Paket yang paling relevan untuk keamanan adalah `flutter_secure_storage`. Versi 9.x yang terpasang berfungsi untuk abstraksi `TokenStore` minggu ini, tetapi tertinggal dua major dan komponen macOS-nya discontinued. **Risiko diterima jangka pendek** dengan alasan: upgrade major dilakukan terpisah dengan menjalankan ulang seluruh test minggu 10 dan 15 di perangkat, bukan ditengah pengerjaan hardening.
- Paket discontinued (`flutter_secure_storage_macos`, `js`) adalah utang yang tercatat: keduanya transitif melalui versi plugin yang sama, sehingga ikut teratasi saat upgrade major plugin dilakukan.
- Tidak ditemukan dependensi langsung lain di luar `flutter_secure_storage`, sehingga permukaan rantai pasok proyek ini kecil.
