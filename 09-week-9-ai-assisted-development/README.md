# Week 9 — AI-assisted Development

Laporan praktikum minggu 9: menambah satu fitur kecil (pencarian judul catatan) ke project mini notes menggunakan AI coding assistant, lengkap dengan siklus **prompt → generate → verify → test → refactor → explain**.

Sumber: [Codelab Minggu 9](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development/index.html)

## Fitur

Pencarian judul catatan (tidak case-sensitive) pada `NotesPage`:

- State (`query`, `notes`, `loading`) dikelola `NotesNotifier` (Riverpod `Notifier`).
- Logika filter dipisah ke use case murni `filterNotes` di domain layer — bisa diuji tanpa widget.
- UI: `TextField` pencarian, `ListView.builder` hasil, dan empty state saat tidak ada yang cocok.

```
lib/features/notes/
├── domain/
│   ├── note.dart                    # entitas Note
│   ├── note_repository.dart         # kontrak repository
│   └── filter_notes.dart            # use case filter (murni)
├── data/
│   └── in_memory_note_repository.dart
└── presentation/
    ├── providers/notes_providers.dart
    └── pages/notes_page.dart        # UI: search field, list, empty state
```

## Dokumentasi AI

Prompt 5 slot, output, tabel usulan-vs-keputusan, dan bukti verifikasi tersimpan di [`docs/ai-log.md`](./docs/ai-log.md). Ringkasan:

| # | Usulan AI | Keputusan | Alasan |
| --- | --- | --- | --- |
| 1 | Filter cocok persis (`==`) | **Tolak** | Pencarian judul wajar pakai substring tidak case-sensitive |
| 2 | Panggil filter langsung dari widget | **Terima + refactor** | Dipindah ke use case murni agar bisa diuji unit tanpa widget |
| 3 | Gunakan `SearchDelegate` Material | **Tolak** | Mengubah UI melebihi batasan satu fitur/satu halaman |

## Verifikasi

```bash
flutter analyze   # No issues found!
flutter test      # 00:01 +6: All tests passed!
```

- 4 unit test `filterNotes`: query kosong, case-insensitive, substring, hasil kosong.
- 2 widget test: menampilkan judul catatan setelah dimuat, dan menampilkan empty state saat query tidak cocok.

### Uji manual (5 menit)

| Langkah | Hasil diharapkan | Hasil aktual |
| --- | --- | --- |
| Ketik `flutter` di kolom pencarian | Dua judul yang mengandung "Flutter" tampil | Sesuai |
| Ketik `FLUTTER` (huruf besar) | Hasil sama dengan `flutter` | Sesuai |
| Ketik `zzz` | Empty state "Catatan tidak ditemukan" | Sesuai |
| Kosongkan kolom | Semua catatan tampil kembali | Sesuai |

### Debug dengan test merah (bukti siklus verifikasi)

Filter di-revert sengaja ke hasil mentah AI (pencocokan persis `==`) untuk membuktikan test mendeteksi bug:

- `flutter test` → `00:00 +4 -2: Some tests failed.` — 2 test gagal (case-insensitive, substring). Bukti: [`screenshots/flutter-test-week9-red.png`](screenshots/flutter-test-week9-red.png).
- Perbaikan kecil di use case (`toLowerCase().contains()`), lalu `flutter test` hijau.
- Akar masalah dan siklus lengkap dicatat di [`docs/ai-log.md`](docs/ai-log.md) (bagian "Debug dengan test merah").

### Refactoring Challenge (status 3 item)

| Item | Status |
| --- | --- |
| Fungsi hasil AI > 80 baris dipecah jadi use case kecil yang bisa diuji | ✅ — `filterNotes` 13 baris, murni di domain |
| Filter/search dipindah dari widget ke use case domain murni | ✅ — widget hanya memanggil `notifier.results()` |
| Import lintas layer dihapus, analyze tetap bersih | ✅ — `grep` domain steril, `flutter analyze` tanpa isu |

Bukti lengkap di [`docs/ai-log.md`](docs/ai-log.md) (bagian "Refactoring Challenge").

## Tangkapan Layar

### Test merah (bug: pencocokan persis `==`)

![Test merah](screenshots/flutter-test-week9-red.png)

`flutter test` gagal: `+4 -2` — dua test mendeteksi bug pencocokan persis pada versi hasil AI.

### Test hijau setelah perbaikan

![Test hijau](screenshots/flutter-test-week9.png)

Setelah perbaikan kecil di use case, seluruh test lulus.

### Ilustrasi UI pencarian

![UI pencarian catatan](screenshots/notes-search-ui.png)

### Hasil `flutter analyze`

![Hasil flutter analyze](screenshots/flutter-analyze-week9.png)

`flutter analyze` → `No issues found!` — analisis bersih.

## Checklist Verifikasi Mandiri (codelab)

- [x] Prompt 5 slot + konteks tersimpan di `docs/ai-log.md`.
- [x] `flutter analyze` bersih, `flutter test` hijau.
- [x] Temuan AI dibuktikan benar lalu diperbaiki (bug pencocokan persis → test merah → fix).
- [x] Temuan AI ditolak dengan alasan teknis tertulis (pencocokan `==`, `SearchDelegate`).
- [x] Keputusan per file: terima, terima + refactor, atau tolak + tulis manual — semua tercatat.
- [x] Mampu menjelaskan tiap keputusan tanpa membuka AI.

## Mini Project Checklist

- [x] Fitur kecil dibatasi: satu pencarian judul catatan.
- [x] Prompt 5 slot + konteks project terdokumentasi.
- [x] Output awal AI disimpan sebelum diperbaiki.
- [x] Satu bug AI direproduksi lewat test merah lalu diperbaiki.
- [x] Refactor ke use case domain murni dan bebas import Flutter.
- [x] 4 unit test + 2 widget test hijau.
- [x] README + screenshot asli + refleksi.
- [x] `docs/ai-log.md` memuat prompt, keputusan, dan bukti verifikasi.

## Refleksi

- **Halusinasi AI yang ditemukan:** usulan pencocokan persis (`==`) dan saran pemanggilan filter langsung dari widget tanpa melewati provider.
- **Prompt paling membantu:** prompt 5 slot dengan batasan eksplisit (maksimal 80 baris, domain bebas Flutter) membuat hasil langsung sesuai arsitektur.
- **Keputusan tersulit:** menolak `SearchDelegate` — manfaatnya nyata, tetapi melanggar batasan cakupan fitur yang sudah ditetapkan.
