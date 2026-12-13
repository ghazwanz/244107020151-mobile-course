# Laporan Rilis Beta — Week 14

> **Batas eksekusi.** Dokumen ini adalah prosedur rilis berbasis bukti lokal. AAB **tidak** di-build dan **tidak** diunggah pada praktikum ini (praktikum tidak memakai `flutter build`), dan tidak ada dashboard yang benar-benar dibuka. Semua langkah unggah/distribusi tertulis sebagai prosedur untuk dijalankan saat build dan push diizinkan.

## Kandidat Rilis

| Item | Nilai |
| --- | --- |
| Aplikasi | Portofolio minggu 5–10, target build: `10-week-10-ai-feature-integration` |
| Versi / build number | `1.1.0+2` (dari `1.0.0+1`; naik MINOR karena ada fitur chat AI, build number naik untuk unggahan ini) |
| Commit sumber | `a3f7c59` (merge week 13 ke `main`) |
| Tag rencana | `v1.1.0-beta.1`, dibuat pada commit di atas setelah pemeriksaan hijau |
| Artefak rencana | `build/app/outputs/bundle/release/app-release.aab` (prosedur, belum dibuat) |

## Pemeriksaan yang Harus Lulus Sebelum Kandidat Dinyatakan Siap

Jalankan di folder target, semua harus hijau:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release   # prosedur — tidak dijalankan pada praktikum
```

Bukti lokal terakhir (minggu 13, folder yang sama): format check exit 0, `flutter analyze --fatal-infos` → `No issues found!`, `flutter test` → `00:00 +8: All tests passed!` (8 test). Build AAB adalah satu-satunya langkah yang belum ada buktinya.

## Track Pengujian (prosedur)

### Play Console — Internal testing

1. Buat aplikasi di Play Console (nama, bahasa, jenis aplikasi; MIME pernyataan yang diminta formulir).
2. Produksi aplikasi belum dibuka. Tambah tester lewat tab Pengujian → Internal testing → kelola daftar penguji (email/grup yang **sudah menyetujui** ikut beta). Jangan meminta tester mengirim kredensial atau data pribadi apa pun.
3. Buat rilis baru, unggah AAB `1.1.0+2`, isi catatan rilis: fitur chat AI (mock), cara memberi feedback, known issue.
4. Simpan, tinjau rilis, mulai distribusi ke track internal.
5. Bagikan tautan opt-in internal testing hanya kepada tester terdaftar.

### Alternatif privat — Firebase App Distribution

Bila Play Console belum tersedia (akun/developer fee), jalur yang sama bisa lewat Firebase App Distribution: unggah AAB/APK yang sama, undang penguji via email grup, catatan rilis sama. Keuntungannya tanpa proses review Play; keterbatasannya: distribusi hanya lewat undangan Firebase dan tidak menguji jalur Play sama sekali. Crashlytics pada alternatif ini menyatu dengan proyek Firebase yang sama (lihat `crashlytics-analytics.md`).

Keduanya tetap rilis aplikasi sungguhan: tester terdaftar saja yang bisa mengunduh, dan signing key dilindungi (di luar repository, per minggu 13).

## Pemantauan Setelah Rilis (prosedur)

1. **Crashlytics → Crash-free users/sessions**: bandingkan antar versi/build. Penurunan tajam pada build baru = sinyal tahan distribusi.
2. **Issue baru**: buka issue dengan pengguna terdampak terbanyak lebih dulu; catat perangkat, OS, versi app, dan langkah reproduksi dari stack trace.
3. **Analytics**: event `beta_feedback_sent` (minggu ini) sebagai sinyal kuantitatif; angka agregat bukan bukti akar masalah.
4. **Triage wajib laku**: reproduksi lokal dulu, cocokkan stack trace dengan kode pada commit kandidat — jangan menyimpulkan penyebab hanya dari judul issue atau ringkasan AI.

## Keputusan Tahan / Lanjut / Rollback

| Kondisi | Keputusan | Bukti yang dicatat | Penanggung jawab |
| --- | --- | --- | --- |
| Crash-free turun > ambang tim pada build baru / crash fatal baru dari alur utama | **Tahan** perluasan track; tetap di internal | Grafik crash-free per build, issue dominan | Pengelola rilis |
| Crash fatal tidak bisa direproduksi dan tanpa fix | **Rollback track** ke build sebelumnya (halt distribusi build buruk di Play Console) | Daftar issue + versi terdampak | Pengelola rilis |
| Crash-free stabil, tidak ada issue blocker baru | **Lanjut** ke track tertutup bertahap | Ringkasan mingguan crash-free + feedback beta | Pengelola rilis |
| Fix selesai dan test baru hijau | Rilis patch `1.1.1+3`, build number baru, tag baru | Test regresi untuk crash tersebut | Pengelola rilis |

Keputusan selalu dicatat dengan alasan, bukti (commit/grafik/issue), penanggung jawab, dan versi perbaikan — bukan hanya "sudah diupload".
