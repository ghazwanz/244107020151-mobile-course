# Week 13 — CI/CD & Automation

Pipeline GitHub Actions tunggal di root repository (`.github/workflows/ci.yml`) diperluas: format check, analyze, test+coverage, build APK/AAB, upload artefak — menargetkan project minggu 10.

Sumber: [Codelab Minggu 13](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html)

## Ringkasan Workflow

| Aspek | Isi |
| --- | --- |
| Trigger | `push` + `pull_request` ke `main`, `workflow_dispatch` manual |
| Permission | Minimum: `contents: read` |
| Target | `10-week-10-ai-feature-integration` via `working-directory` (root tidak punya `pubspec.yaml`) |
| Urutan | `flutter pub get` → format check → `flutter analyze --fatal-infos` → `flutter test --coverage` → build APK + AAB → upload artefak `android-builds` (retensi 7 hari) |
| Satu workflow | Workflow minggu 8 diperluas di file yang sama, bukan file kedua |

Prasyarat build dipenuhi minggu ini: folder target ditambah platform `android/` (`chore(week13): tambah platform android project minggu 10`) dan dua file sumber di-format agar langkah format check hijau di CI, bukan hanya di lokal.

## Status Eksekusi: BELUM dieksekusi

Workflow **belum dijalankan** karena praktikum tidak push ke GitHub dan butuh GitHub runner. Bukti yang ada adalah pemeriksaan lokal yang persis sama di folder target:

```bash
cd 10-week-10-ai-feature-integration
dart format --output=none --set-exit-if-changed .   # exit 0, 0 changed
flutter analyze --fatal-infos                        # No issues found!
flutter test                                          # 00:01 +8: All tests passed!
```

Build APK/AAB juga tidak dijalankan lokal (praktikum tidak memakai build). Langkah build hanya terverifikasi sebagai bunyi workflow + prasyarat `android/`; klaim "pipeline hijau" di GitHub menunggu push pertama yang diizinkan.

## Tugas Checklist (codelab)

- [x] Workflow CI dengan format, analisis, dan test — ditulis dan terverifikasi lokal.
- [x] Build APK + AAB dan simpan sebagai artefak — langkah workflow + `upload-artifact`; eksekusi menunggu push.
- [ ] Jalankan via pull request/push — **belum dieksekusi**, alasan: push belum diizinkan pada praktikum. Tidak ada hasil Actions yang dikarang.
- [x] Versi berikutnya, pemeriksaan, dan risiko keamanan terdokumentasi — `docs/versioning.md`, `docs/secrets-konfigurasi.md`.

## Versi Berikutnya

`1.1.0+2` (kandidat beta minggu 14, tag `v1.1.0-beta.1`) dari baseline `1.0.0+1`. Detail di [`docs/versioning.md`](./docs/versioning.md).

## Risiko Keamanan yang Masih Perlu Ditangani

- Artefak CI dari build release tanpa signing produksi hanya cocok untuk uji internal; signing key produksi harus lewat Actions Secrets di tahap rilis (minggu 14).
- `--dart-define` bukan tempat secret; API key per pengguna tetap di secure storage perangkat.
- Artefak berisi binary aplikasi — jangan upload artefak yang mengandung keystore atau file `.env`.

## Tangkapan Layar

![Hasil dart format check](screenshots/flutter-format-week13.png)

![Hasil flutter analyze](screenshots/flutter-analyze-week13.png)

![Hasil flutter test](screenshots/flutter-test-week13.png)

### Ilustrasi pipeline

![Ilustrasi pipeline Actions](screenshots/actions-ilustrasi-week13.png)

Ilustrasi prosedur — bukan tangkapan tab Actions, karena workflow belum dieksekusi.

## Refleksi

- **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?** Langkah format check menemukan dua file minggu 10 yang belum ter-format (`ai_service.dart`, `chat_screen.dart`) — di workflow lama minggu 8 masalah ini tidak akan ketahuan karena format tidak diperiksa. Workflow baru juga akan menggagalkan PR yang analyze/test-nya merah sebelum review manusia membacanya.
- **Informasi apa yang dibutuhkan untuk menyelidiki build yang gagal?** Nama langkah yang gagal, baris log langkah itu (mis. file:baris dari analyze/test), commit yang membangunnya, dan versi Flutter (`channel: stable`, perlu dicatat bila perilaku berubah antar versi). Artefak hanya berguna setelah build lolos; untuk build yang gagal, log langkah yang gagal adalah bukti utamanya.
- **Bagian mana yang masih perlu persetujuan/pemeriksaan manual sebelum rilis?** Semua yang hijau di mesin tetap butuh mata manusia untuk: isi catatan rilis, daftar tester beta, keputusan signing produksi, dan triage crash dari lapangan. CI membuktikan kode konsisten, bukan membuktikan rilis layak.
