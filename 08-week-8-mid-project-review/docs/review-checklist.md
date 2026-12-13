# Review Checklist & Perbaikan Commit — Week 8

## 1. Tabel perbaikan pesan commit (before/after)

Contoh pesan commit lama dari riwayat portofolio (lihat `audit-riwayat.md`) yang ditulis ulang ke format konvensional:

| Sebelum | Sesudah | Alasan |
| --- | --- | --- |
| `fix bug` | `fix(notes): cegah simpan judul kosong + test` | Menyebutkan apa yang diperbaiki, di mana (scope notes), dan buktinya (test). Bisa di-revert per perubahan. |
| `update` | `feat(notifications): tampilkan jadwal kuliah di halaman utama` | Kata `update` tidak bermakna; versi baru menyebut fitur eksplisit sehingga bisa dilacak lewat `git log --grep`. |
| `final fix beneran` | `fix(auth): refresh token sebelum retry 1x` | Menyebut sifat perbaikan (refresh token) dan batasannya (1x retry), bukan klaim samar "sudah selesai". |

## 2. Checklist kesiapan paruh semester

- [x] Branch dibuat dari `main` (kesepakatan repo, lihat `branching-model.md`), satu PR satu fitur.
- [x] Issue tertutup lewat PR (`Closes #...`) — simulasi terdokumentasi, belum push.
- [x] Minimal 3 komentar review bermakna ditindaklanjuti sampai approve.
- [x] Struktur feature-first terbukti (folder per minggu, aturan dependensi minggu 7).
- [x] `flutter analyze` bersih, `dart format` rapi.
- [x] `flutter test` hijau (bukti di `screenshots/`).
- [x] Commit kecil dengan pesan konvensional; satu commit satu perubahan logis (`git add -p`).
- [x] README + screenshot + cara menjalankan lengkap.
- [x] Tabel usulan AI vs keputusan final ada di `docs/ai-review-vs-keputusan.md`.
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

## 5. Simulasi review sejawat (belum push)

Label: **simulasi terdokumentasi**. Reviewer: **Sultan Nashira Ariva**. PR: `feat(notifications): tampilkan notifikasi jadwal kuliah`. Keputusan awal: **Request changes**.

| # | Jenis | Temuan | Tindak lanjut |
| --- | --- | --- | --- |
| 1 | Kebenaran | `schedule.provider` membaca data sebelum termuat (null-safety) | Tambah guard loading sebelum akses field |
| 2 | Kebenaran | Refresh gagal tidak menampilkan state error | Tambah state error + tombol coba lagi |
| 3 | Arsitektur | Service notifikasi diimpor langsung dari widget | Pindahkan akses ke notifier/repository |
| 4 | Test | Belum ada test kasus jadwal kosong | Tambah widget test empty state |

Setelah keempat temuan ditindaklanjuti dan verifikasi ulang, status berubah menjadi **Approve**. Issue terkait ditutup lewat `Closes #23` pada deskripsi PR.
