# Week 14 — Deployment & Monitoring

Kandidat rilis beta terbatas disiapkan sebagai prosedur berbasis bukti: laporan rilis, konfigurasi Crashlytics + Analytics (snippet), aturan event/privasi log, dan AI log terdisamarkan. Eksekusi nyata tidak dilakukan pada praktikum.

Sumber: [Codelab Minggu 14](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html)

## Ringkasan Prosedur

1. Kandidat `1.1.0+2` pada commit `a3f7c59` (tag rencana `v1.1.0-beta.1`) hanya dinyatakan siap setelah format, analyze, dan test hijau — build AAB adalah prosedur, belum dibuat.
2. Distribusi lewat Play Console Internal testing; alternatif privat Firebase App Distribution bila Play Console tidak tersedia. Keduanya hanya untuk tester terdaftar, signing key di luar repository.
3. Crashlytics menangkap error fatal framework/async; Analytics mencatat event non-sensitif `beta_feedback_sent` (`screen_name` saja).
4. Keputusan tahan/lanjut/rollback rilis memakai crash-free per build + issue baru + reproduksi lokal, dicatat dengan alasan dan penanggung jawab.

Detail: [`docs/release-report.md`](./docs/release-report.md), [`docs/crashlytics-analytics.md`](./docs/crashlytics-analytics.md), [`docs/event-privasi.md`](./docs/event-privasi.md), [`docs/ai-log.md`](./docs/ai-log.md).

## Tugas Checklist (codelab)

- [x] Kandidat beta: versi/build number, commit, AAB (prosedur), hasil pemeriksaan lokal.
- [x] Distribusi Internal testing/Firebase App Distribution — sebagai prosedur + keterbatasan alternatif.
- [x] Crashlytics + satu event Analytics non-sensitif — snippet + prosedur verifikasi.
- [x] `docs/release-report.md` berisi bukti, temuan, dampak, keputusan, langkah berikutnya.
- [x] `docs/ai-log.md` berisi prompt AI, log yang sudah disamarkan, dan verifikasi saran.
- [ ] Unggah AAB dan buka dashboard — **tidak dieksekusi** (praktikum tanpa build/push); tidak dibuat bukti palsunya.

## Kendala dan Alternatif

| Kendala | Alternatif yang dipakai | Keterbatasan |
| --- | --- | --- |
| Tidak ada build AAB pada praktikum | Kandidat + perintah build didokumentasikan sebagai prosedur | Build pertama di mesin nyata bisa gagal karena hal lingkungan; baru ketahuan saat eksekusi |
| Firebase tidak diinisialisasi (`flutterfire configure` tidak dijalankan) | Snippet disimpan di docs, terikat syarat configure | Snippet tidak tercompile sampai langkah itu benar-benar dilakukan |
| Play Console mungkin tidak tersedia | Firebase App Distribution sebagai jalur privat | Tidak menguji jalur review/distribusi Play sama sekali |

## Bukti Pemeriksaan Kode yang Relevan

Pemeriksaan yang sama dengan syarat kandidat rilis, dijalankan di folder target minggu 10:

![Hasil flutter analyze](screenshots/flutter-analyze-week14.png)

![Hasil flutter test](screenshots/flutter-test-week14.png)

### Ilustrasi alur monitoring

![Ilustrasi alur rilis dan monitoring](screenshots/monitoring-ilustrasi-week14.png)

Ilustrasi prosedur — bukan tangkapan dashboard Crashlytics/Analytics atau Play Console, karena ketiganya tidak dibuka pada praktikum.

## Hasil yang Dicapai

- Kandidat beta terdefinisi lengkap: versi, commit, tag rencana, syarat pemeriksaan, dan artefak yang direncanakan.
- Konfigurasi Crashlytics/Analytics siap tempel dengan batasan eksekusi yang tertulis, bukan klaim "sudah terpasang".
- Aturan privasi event/log dan alur AI triage dengan log disamarkan terdokumentasi.

## Refleksi

- **Bukti apa yang harus ada sebelum memperluas beta?** Crash-free users/sessions yang stabil pada build kandidat, tidak ada issue fatal baru dari alur utama, dan feedback tester yang bisa direproduksi — bukan sekadar "tidak ada yang melapor" pada hari pertama.
- **Bagaimana memutuskan menahan atau melanjutkan rilis?** Tahan perluasan ketika crash-free turun tajam pada build baru atau muncul crash fatal baru; lanjut bertahap ketika metrik stabil dan issue yang ada sudah punya pemilik dan rencana fix. Rollback track adalah keputusan saat build buruk sudah terdistribusi — dicatat dengan bukti grafik, issue dominan, dan penanggung jawab.
- **Data apa yang tidak perlu dikirim ke monitoring?** Isi pesan/formulir pengguna, email, nomor telepon, token, ID pengguna mentah, dan URL privat. Monitoring perlu mengetahui aksi (event) dan konteks crash (stack trace, versi, perangkat), bukan identitas atau isi komunikasi pengguna.
