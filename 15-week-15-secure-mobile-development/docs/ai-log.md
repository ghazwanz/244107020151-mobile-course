# AI Log — Week 15

AI Prompt Challenge: review keamanan atas potongan kode yang **sudah disamarkan**. Output AI adalah hipotesis untuk diverifikasi, bukan jawaban final. Tidak ada token, kredensial, data pribadi, URL privat, atau nama pengguna yang dikirim; hanya pola kode generik.

## Prompt yang digunakan

```
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, autentikasi JWT, Dio, penyimpanan lokal.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan, berikan: kategori, alasan, dampak, bukti yang perlu diperiksa,
dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (sudah disamarkan):
class SafeLogger {
  static String redact(String input) {
    return input.replaceAllMapped(
      RegExp(r'\b(token|password|api[_-]?key|secret)=[^\s&,"]+', caseSensitive: false),
      (m) => '${m.group(1)}=[DIREDAKSI]',
    );
  }
  void debug(String message) { if (kDebugMode) debugPrint(redact(message)); }
}
```

## Temuan AI dan verifikasi

| # | Usulan AI | Keputusan | Verifikasi (bukti) |
| --- | --- | --- | --- |
| 1 | Header `Authorization: Bearer ...` tidak tertutup regex `kunci=nilai`; token sesi bisa masuk log saat debug request (OWASP M10: insecure logging) | **Terima** — menjadi prioritas Refactoring Challenge | Inspeksi `SafeLogger` saat itu: hanya pola pasangan `=`. Reproduksi lewat test baru harus merah sebelum perbaikan (langkah 8). |
| 2 | “Simpan API key lewat `--dart-define`, praktis per environment” | **Tolak** | `AppConfig.fromEnvironment()` hanya memuat URL publik. Nilai dart-define terkompilasi ke binary dan dapat diekstrak, jadi bukan tempat secret (konsisten dengan minggu 13). |
| 3 | “Cache token di SharedPreferences agar sinkron dan cepat” | **Tolak** | Melanggar SEC-001: token sesi wajib Keystore/Keychain. `grep shared_preferences lib/` kosong adalah bukti pola ini tidak dipakai. |
| 4 | “Wajib pinning sekarang, tanpa kecuali” | **Terima sebagian** sebagai syarat produksi, **tunda** implementasi | Backend belum dikendalikan tim dan rotasi sertifikat belum ada prosedur; risiko diterima tercatat di `risk-register.md` R-01 dengan pemicu peninjauan ulang sebelum produksi. |
| 5 | “flutter_secure_storage sudah discontinued, hapus saja” | **Tolak dan koreksi** | `flutter pub outdated` menunjukkan paket utama masih resolvable ke 11.2.0; yang discontinued adalah komponen transitif (`flutter_secure_storage_macos`, `js`). Tindak lanjut yang benar adalah upgrade major terencana, bukan menghapus secure storage. Lihat `docs/dependency-audit.md`. |

## Daftar Periksa Verifikasi AI

- [x] Apakah temuan merujuk kode yang benar-benar ada pada versi saat ini? Ya — hanya `SafeLogger` yang dikirim, dan temuan yang diterima (SEC-006) menunjuk baris regex-nya.
- [x] Apakah ada false positive akibat konteks yang tidak lengkap? Ada: klaim discontinued pada temuan 5 terlalu luas; dikoreksi dengan `flutter pub outdated`.
- [x] Apakah ada false negative yang tidak disebutkan AI? AI tidak memeriksa folder `android/` (memang tidak ada); celah konfigurasi platform dicatat sendiri sebagai SEC-004 di `security-review.md`.
- [x] Apakah rekomendasi masih berlaku untuk versi paket yang digunakan? Diperiksa untuk temuan 5 (versi terpasang 9.2.4, resolvable 11.2.0); saran 2 dan 3 ditolak karena bertentangan dengan batas keamanan yang sudah ditetapkan.
- [x] Apakah perbaikan berpotensi menimbulkan risiko baru? Redaksi Bearer pada `SafeLogger` hanya mengubah teks log; tidak menyentuh alur autentikasi. Test regresi penuh dijalankan sesudahnya.
- [x] Apakah tersedia test, bukti reproduksi, atau dokumentasi resmi yang mendukung? Test redact dan sesi (langkah 4 dan 8), output `flutter pub outdated`, dan konfigurasi pada dokumen minggu 13/15.

## Refactoring Challenge

Temuan terverifikasi berprioritas tertinggi adalah **#1 / SEC-006** (severity tinggi di `security-review.md`).

- **Prompt:** prompt review di atas, dengan konteks `SafeLogger` yang sudah disamarkan (tanpa token asli).
- **Konteks yang dikirim:** potongan `redact()` generik saja; tidak ada header/token asli.
- **Temuan AI:** regex hanya menangani `kunci=nilai`, sehingga `Authorization: Bearer ...` lolos.
- **Koreksi dan bukti:** ditambahkan dua test SEC-006 yang **merah dulu** (`+3 -2: Some tests failed`), lalu `SafeLogger.redact` diperluas menangani `Authorization: Bearer ...` dan `Bearer ...` lepas. Sesudah perbaikan: `flutter analyze` bersih dan `flutter test` → `00:01 +17: All tests passed!`
- **Keputusan akhir:** terima temuan; perbaikan terbatas pada redaksi log sehingga tidak menimbulkan risiko baru pada alur autentikasi. Status SEC-006 di `security-review.md` diubah menjadi diperbaiki.
