# Review Checklist & Perbaikan Commit — Week 8

## 1. Tabel perbaikan pesan commit (before/after)

Contoh pesan commit lama dari riwayat portofolio (lihat `audit-riwayat.md`) yang ditulis ulang ke format konvensional:

| Sebelum | Sesudah | Alasan |
| --- | --- | --- |
| `fix bug` | `fix(notes): cegah simpan judul kosong + test` | Menyebutkan apa yang diperbaiki, di mana (scope notes), dan buktinya (test). Bisa di-revert per perubahan. |
| `update` | `feat(notifications): tampilkan jadwal kuliah di halaman utama` | Kata `update` tidak bermakna; versi baru menyebut fitur eksplisit sehingga bisa dilacak lewat `git log --grep`. |
| `final fix beneran` | `fix(auth): refresh token sebelum retry 1x` | Menyebut sifat perbaikan (refresh token) dan batasannya (1x retry), bukan klaim samar "sudah selesai". |

## 2. Checklist kesiapan paruh semester

- [x] Struktur feature-first terbukti (folder per minggu, aturan dependensi minggu 7).
- [x] `flutter analyze` bersih, `dart format` rapi.
- [x] `flutter test` hijau (bukti di `screenshots/`).
- [x] Commit kecil dengan pesan konvensional; satu commit satu perubahan logis (`git add -p`).
- [x] README + screenshot + cara menjalankan lengkap.
- [x] Semua komentar review ditindaklanjuti.
- [ ] Branch `develop` permanen — sengaja belum dibuat, lihat `branching-model.md`.

## 3. Kriteria mid review (dari codelab)

Mid review lolos bila: aplikasi berjalan identik dengan akhir minggu sebelumnya, pemeriksaan mesin hijau, minimal 1 PR kecil per pasangan sudah di-merge via review, dan README memuat status paruh semester + peta issue/PR.

## 4. Simulasi pecah PR besar (Refactoring Challenge item 3)

PR besar simulasi `feat(notifications)` berukuran 420 baris dipecah menjadi 3 PR kecil berurutan, masing-masing bisa di-review di bawah 15 menit:

| PR | Isi | Ukuran | Target review |
| --- | --- | --- | --- |
| PR 1 | Model + repository notifikasi | ± 140 baris | < 15 menit |
| PR 2 | Notifier + UI halaman notifikasi | ± 160 baris | < 15 menit |
| PR 3 | Test unit dan widget | ± 120 baris | < 15 menit |

Aturan codelab: PR siap review < 300 baris perubahan dan < 3 hari kerja; PR yang berstatus *request changes* tidak di-merge sebelum disetujui kembali.
