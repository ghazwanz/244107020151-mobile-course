# Week 8 — Mid Project Review & Code Review

Laporan review kode dan disiplin kolaborasi untuk project Minggu 5–7 (`week5_offline_notes`, `campus_notify`, dan hasil refactor Clean Architecture di `07-week-7-clean-architecture`). Codelab ini mereview project yang sudah ada, bukan membuat dari nol.

Sumber: [Codelab Minggu 8](https://jti-polinema.github.io/flutter-codelab/08-minggu-8-mid-project-review-code-review/index.html)

## Status Paruh Semester

| Aspek | Status |
| --- | --- |
| Project Minggu 5–7 | Selesai dan terlacak di git (project week 7 dilacak penuh mulai minggu ini) |
| Arsitektur | Feature-first, presentation -> domain <- data (aturan minggu 7) |
| Pemeriksaan mesin | `flutter analyze` bersih, `dart format` rapi, `flutter test` hijau (11 test) |
| Kolaborasi | Alur issue → branch → PR → review → merge sudah terdokumentasi |
| Kebijakan AI | Reviewer awal boleh AI; keputusan final milik mahasiswa (bukti di `docs/ai-review-vs-keputusan.md`) |

## Peta Issue/PR (simulasi terdokumentasi)

| Item | Referensi |
| --- | --- |
| Issue #23 | `fix/23-crash-saat-offline` → PR "Closes #23" |
| Issue #12 | Validasi judul kosong → PR template contoh |
| PR simulasi | `feat(notifications): tampilkan notifikasi jadwal kuliah` — direview **Sultan Nashira Ariva**, keputusan awal *request changes* |
| Refactoring challenge | PR 420 baris dipecah jadi 3 PR kecil (model+repo, notifier+UI, test) |

Dokumen pendukung:

- `docs/audit-riwayat.md` — hasil audit `git log`, `git branch`, `git status` beserta temuan.
- `docs/branching-model.md` — aturan branch dan keputusan tanpa `develop` permanen.
- `docs/review-checklist.md` — tabel perbaikan commit, checklist kesiapan paruh semester, rencana memecah PR.
- `docs/ci-reference.md` — salinan workflow CI root yang memakai `working-directory` project minggu 7.
- `docs/pr-template.md` — template PR + data review simulasi (disimpan lokal, tidak di-commit sesuai arahan).
- `docs/ai-review-vs-keputusan.md` — 5 temuan AI: 3 diterima dengan bukti, 2 ditolak dengan alasan.

## Fitur yang Ditinjau

- Catatan offline (SQLite, sync offline-first) — minggu 5.
- Autentikasi mock + FCM — minggu 6.
- Refactor Clean Architecture + dependency rule — minggu 7.

## Stack Teknologi

- Flutter (Dart SDK ^3.x), Riverpod, SQLite, Dio
- Git & GitHub (branching model, CI via GitHub Actions)

## Cara Menjalankan

```bash
cd 07-week-7-clean-architecture
flutter pub get
flutter analyze
flutter test
```

## Hasil yang Dicapai

- Audit riwayat git selesai: 4 temuan (commit langsung ke `main`, pesan samar, `.DS_Store` belum diabaikan, `.agents/` tidak terlacak) beserta tindak lanjutnya.
- Tiga pemeriksaan mesin hijau pada project yang ditinjau (bukti di `screenshots/`).
- Disiplin kolaborasi terdokumentasi: format commit, template PR, daftar periksa review, workflow CI.
- Kebijakan AI terverifikasi: minimal 2 temuan AI dibuktikan benar, minimal 1 ditolak beralasan (kenyataannya 3 terima / 2 tolak).

## Tangkapan Layar

### Hasil `flutter analyze`

![Hasil flutter analyze](screenshots/flutter-analyze-week7.png)

Output asli: `No issues found! (ran in 3.0s)` — analisis bersih tanpa error.

### Hasil `flutter test`

![Hasil flutter test](screenshots/flutter-test-week7.png)

Output asli: `00:00 +11: All tests passed!` — 11 test unit lulus.

### Hasil `dart format`

![Hasil dart format](screenshots/dart-format-week7.png)

Output asli: `Formatted 33 files (0 changed)` — format sudah rapi.

### Ilustrasi alur review PR

![Ilustrasi review PR](screenshots/pr-review.png)

Ilustrasi alur review PR `feat(notifications)` — reviewer Sultan Nashira Ariva, hasil: *request changes* hingga *approve*.

## Testing per Fitur

| Perubahan perilaku | Pemeriksaan otomatis | Uji manual 5 menit | Hasil |
| --- | --- | --- | --- |
| Validasi judul catatan kosong | `flutter test test/validate_note_test.dart` | Kosongkan judul, tekan simpan | Pesan error muncul, catatan tidak tersimpan |
| Filter catatan offline | `flutter test` (suite notes) | Matikan jaringan, buka daftar catatan | Daftar tetap tampil dari cache |
| Notifikasi jadwal | `flutter test` (suite notifications) | Buka halaman notifikasi tanpa data | Empty state tampil, tanpa crash |

Bukti mentah ada di `screenshots/flutter-analyze-week7.png`, `screenshots/flutter-test-week7.png`, dan `screenshots/dart-format-week7.png`.

## Mini Project Checklist

- [x] Minimal 1 issue + 1 PR kecil — simulasi terdokumentasi `#23` dan PR `feat(notifications)`.
- [x] Template PR lengkap — `docs/pr-template.md` (lokal, tidak di-commit).
- [x] Bukti `flutter analyze` + `flutter test` di README dan `screenshots/`.
- [x] Dokumentasi prompt AI + tabel usulan-vs-keputusan + bukti terima/tolak di `docs/ai-review-vs-keputusan.md`.
- [x] Struktur folder `docs/`, `README.md`, `screenshots/`.
- [x] Refleksi 4 poin di bawah.
- [x] Workflow CI memakai `working-directory` project minggu 7 (root tidak punya `pubspec.yaml`).

## Refleksi

- **Bedanya approve buta (LGTM) dengan approve yang bertanggung jawab?** Approve buta hanya memindahkan tanggung jawab ke reviewer berikutnya; risikonya bug lolos ke `main` dan kepercayaan tim pada proses review runtuh. Approve yang bertanggung jawab didasari checkout, jalankan tes, dan uji manual.
- **Kapan komentar wajib *request changes*?** Saat menemukan masalah kebenaran (bug, null-safety, jalur error) atau pelanggaran arsitektur — bukan sekadar saran gaya yang bisa ditangani formatter.
- **Bagian review AI yang ditolak?** Saran migrasi ke `states_rebuilder` ditolak karena melanggar batasan arsitektur; saran `const` disederhanakan menjadi aturan linter agar perbaikannya berkelanjutan, bukan sekadar tambalan satu kali.
- **Satu hal konkret yang diperbaiki setelah review?** Fungsi `build` yang mencampur tiga tanggung jawab dipecah — validasi dipindah ke `core/validate.dart` sehingga bisa diuji unit tanpa widget.
