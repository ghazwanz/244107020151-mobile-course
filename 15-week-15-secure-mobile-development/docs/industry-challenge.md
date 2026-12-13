# Industry Challenge — Security Review Aplikasi Kampus

Skenario: aplikasi kampus untuk mahasiswa (jadwal, presensi, nilai, notifikasi) dengan autentikasi JWT ke backend kampus. Keputusan dan justifikasi berikut adalah inti penilaian, bukan sekadar daftar rekomendasi.

## Tiga aset paling kritis dan ancaman

| Aset | Ancaman relevan | Dampak bila bocor |
| --- | --- | --- |
| 1. Token sesi mahasiswa | Dicuri dari perangkat hilang/di-root, dipakai membajak sesi tanpa password | Penyerang membaca nilai sendiri atas nama mahasiswa; kepercayaan pada sistem runtuh |
| 2. Data nilai dan presensi | Bocor lewat backup Android, log debug, atau screenshot yang disebar | Kerugian privasi langsung bagi mahasiswa; potensi sengketa akademik |
| 3. Kredensial API backend | Diekstrak dari binary release yang tidak diobfuscate, dipakai memanggil backend di luar aplikasi | Penyalahgunaan massal; biaya dan reputasi layanan |

## Dua kontrol wajib

1. **Secure storage + otorisasi server-side.** Token sesi hanya di Keystore/Keychain (`TokenStore`), dan server adalah penentu akhir: 401 menghapus sesi, 403 menolak akses. Cache lokal tidak pernah menimpa keputusan server.
2. **Minimisasi data di log dan artefak.** `SafeLogger` sebagai satu-satunya jalur log, redaksi token/header Authorization, tidak ada secret di kode atau `--dart-define`, dan artefak rilis diobfuscate dengan debug info disimpan internal.

## Dua risiko yang secara sadar diterima

| Risiko diterima | Justifikasi | Kontrol pengurang | Batas penerimaan |
| --- | --- | --- | --- |
| Tanpa certificate pinning pada fase beta | Backend dan rotasi sertifikat belum sepenuhnya dikendalikan tim; pinning yang salah memutus semua mahasiswa saat sertifikat berganti dan hanya bisa diperbaiki lewat rilis baru | HTTPS wajib, cleartext nonaktif, verifikasi sertifikat standar sistem | Wajib ditinjau sebelum rilis produksi; pinning hanya dengan pin cadangan dan prosedur rotasi tertulis |
| Log debug tetap aktif di build internal | Tanpa log, tim tidak bisa mendiagnosis crash beta; perangkat beta adalah milik penguji yang menyetujui | `kDebugMode` + redaksi; tidak ada token/payload pribadi di log; screenshot bukti disamarkan | Build publik tidak boleh membawa perilaku log yang sama tanpa redaksi |

## Rencana verifikasi satu sprint

1. **Uji negatif (otomatis):** token kosong, token kedaluwarsa (401), dan akses terlarang (403) selalu berakhir pada status yang benar dan token terhapus pada 401.
2. **Regresi (otomatis):** alur masuk, muat data, dan keluar tetap hijau dengan `flutter analyze` + `flutter test`; redaksi log punya test khusus per pola.
3. **Pemeriksaan konfigurasi (manual):** `grep` untuk `debugPrint` di luar `SafeLogger`, pola secret hardcoded, dan import SharedPreferences kosong; tinjau manifest (`allowBackup=false`, cleartext nonaktif) saat folder `android/` tersedia.
4. **Uji perangkat terbatas:** isi Keystore dan perilaku setelah logout diverifikasi pada emulator/perangkat uji milik tim — bukan lewat unit test.

## Trade-off

- **Keamanan vs kegunaan:** sesi yang terlalu cepat kedaluwarsa aman tetapi melelahkan; kebijakannya (umur token dan refresh) adalah keputusan produk yang harus eksplisit, bukan nilai default diam-diam.
- **Keamanan vs jadwal:** pinning dan deteksi root memberi rasa aman semu bila dikerjakan tanpa prosedur rotasi dan uji perangkat; sprint ini memprioritaskan kontrol yang terverifikasi (storage, otorisasi server, redaksi log) dan menunda yang operasionalnya belum siap.
- **Keamanan vs biaya operasional:** obfuscation menuntut penyimpanan debug info yang aman dan disiplin, tetapi tanpanya stack trace release tidak bisa ditriage — biaya kecil dibanding crash yang tidak bisa dijelaskan.
