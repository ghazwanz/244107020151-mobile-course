# Risk Register — Week 15

Risiko sisa yang diterima secara sadar setelah hardening minggu ini. "Diterima" bukan "diabaikan": masing-masing punya alasan dan kontrol pengurang.

| ID | Risiko sisa | Justifikasi penerimaan | Kontrol pengurang | Pemicu peninjauan ulang |
| --- | --- | --- | --- | --- |
| R-01 | Tanpa certificate pinning; MITM dengan sertifikat valid (CA kompromi) masih mungkin | Backend belum dikendalikan tim dan belum ada prosedur rotasi; pinning yang keliru memutus semua pengguna | HTTPS wajib, cleartext nonaktif (snippet), verifikasi standar sistem | Sebelum produksi dengan endpoint milik tim; siapkan pin + pin cadangan + rencana rotasi |
| R-02 | Log debug masih aktif di build debug/internal | Dibutuhkan untuk diagnosa pengembangan; perilaku release tidak mencetak log | `kDebugMode` + redaksi `SafeLogger`; aturan SEC-006 ditutup di Refactoring Challenge | Setiap temuan log baru; audit `grep debugPrint` |
| R-03 | `flutter_secure_storage` tertinggal major dan komponennya discontinued | Upgrade major digabung dengan pengujian perangkat; risiko dinilai lebih kecil daripada migrasi terburu-buru tanpa alat uji | Versi terkunci di `pubspec.lock`; audit tertulis di `docs/dependency-audit.md` | Peninjauan dependensi berikutnya / sebelum rilis |
| R-04 | Tidak ada deteksi root/jailbreak | Deteksi root rapuh (banyak false positive/negative) dan bukan kontrol utama | Otorisasi server-side (401/403 dipatuhi klien) + secure storage | Bila data sensitif tingkat tinggi masuk aplikasi |
| R-05 | Konfigurasi Android (SEC-004) masih berupa snippet | Proyek minggu ini tidak punya folder `android/`; build tidak dijalankan | Snippet teruji sebatas dibaca; diterapkan saat platform Android hadir | Saat folder `android/` ditambahkan (mis. target minggu 10) |
