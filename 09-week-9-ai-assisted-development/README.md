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

## Tangkapan Layar

| Ilustrasi | |
| --- | --- |
| Pencarian dan empty state | ![UI pencarian catatan](screenshots/notes-search-ui.png) |

## Refleksi

- **Halusinasi AI yang ditemukan:** usulan pencocokan persis (`==`) dan saran pemanggilan filter langsung dari widget tanpa melewati provider.
- **Prompt paling membantu:** prompt 5 slot dengan batasan eksplisit (maksimal 80 baris, domain bebas Flutter) membuat hasil langsung sesuai arsitektur.
- **Keputusan tersulit:** menolak `SearchDelegate` — manfaatnya nyata, tetapi melanggar batasan cakupan fitur yang sudah ditetapkan.
