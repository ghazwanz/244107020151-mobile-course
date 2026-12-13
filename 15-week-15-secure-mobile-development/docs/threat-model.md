# Threat Model — Week 15

Kerangka: OWASP Mobile Top 10 (2024) sebagai peta risiko, bukan daftar centang. Etika: analisis hanya untuk aplikasi portofolio milik sendiri.

## Empat pertanyaan

- **Apa yang dilindungi?** Sesi pengguna, data akademik, dan kredensial layanan (tabel aset di bawah).
- **Siapa yang berpotensi menyalahgunakan?** Pengguna perangkat yang hilang/diroot, aplikasi jahat lain di perangkat sama, penyerang jaringan (MITM), orang yang membaca log/screenshot, dan siapa pun yang mengekstrak binary release.
- **Bagaimana jalur serangannya?** Storage (SharedPreferences/file biasa/backup), jaringan (HTTP cleartext, sertifikat tidak diverifikasi), log dan clipboard, serta build (secret tertanam, binary tanpa obfuscation).
- **Kontrol apa yang tersedia?** Secure storage (Keystore/Keychain), TLS + keputusan pinning eksplisit, otorisasi server-side (401/403), minimisasi data di log, dan secret di luar kode.

## Aset dan ancaman

| # | Aset | Ancaman utama | Jalur | Likelihood | Impact | Kontrol |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | Access token sesi | Dicuri dari storage biasa, dipakai membajak sesi | SharedPreferences/file JSON/backup | Sedang | Tinggi | `flutter_secure_storage` (Keystore/Keychain), hapus saat logout/401 |
| A2 | Refresh token / kredensial API | Diekstrak dari binary, disalahgunakan memanggil backend | Secret hardcoded, `--dart-define` | Sedang | Tinggi | Tidak ada secret di kode; `--dart-define` hanya konfigurasi publik |
| A3 | Data akademik (nilai, kehadiran) | Bocor lewat backup/log/screenshot | `allowBackup`, log debug, clipboard | Sedang | Tinggi | Backup nonaktif untuk data sensitif, minimisasi log, redaksi |
| A4 | Log debug | Token/URL bertanda tangan ikut tercetak dan tersebar | `debugPrint` tanpa redaksi, build release ikut log | Tinggi | Sedang | Log hanya `kDebugMode`, redaksi pola token/password |
| A5 | Komunikasi jaringan | Disadap/dimodifikasi di tengah (MITM) | Cleartext HTTP, sertifikat tidak diverifikasi | Rendah | Tinggi | HTTPS saja (`usesCleartextTraffic: false`), pinning dievaluasi eksplisit |
| A6 | Integritas binary release | Reverse engineering mempermudah ekstraksi endpoint/logika | Release tanpa obfuscation | Sedang | Sedang | Obfuscation untuk artefak rilis (prosedur) |

## Tiga aset paling kritis

1. **A1 — access token sesi.** Sekali bocor, penyerang tidak perlu password lagi.
2. **A3 — data akademik.** Dampaknya ke privasi mahasiswa langsung, bukan hanya teknis.
3. **A2 — kredensial API.** Bocornya mengancam backend untuk semua pengguna, bukan satu sesi.

## Kontrol wajib (2)

1. **Secure storage untuk token** — bukan SharedPreferences/file biasa; token dihapus saat logout dan saat server menjawab 401.
2. **Otorisasi server-side sebagai penentu akhir** — respons 401/403 dari server selalu dipatuhi klien (sesi kedaluwarsa/ditolak), tidak ditimpa cache lokal.

## Risiko yang secara sadar diterima (2)

1. **Tanpa certificate pinning pada fase ini.** Backend belum dimiliki tim; pinning tanpa kendali rotasi sertifikat berisiko memutus semua pengguna saat sertifikat berganti. Dicatat sebagai risiko, ditinjau sebelum produksi dengan endpoint yang tim kendalikan.
2. **Log debug tetap ada di build debug/internal.** Diterima karena kebutuhan diagnosa; dimitigasi redaksi dan aturan tidak pernah mencetak token/payload pribadi.
