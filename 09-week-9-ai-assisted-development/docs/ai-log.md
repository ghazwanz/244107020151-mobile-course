# AI Log — Week 9

Dokumentasi penggunaan AI pada fitur pencarian judul catatan.

## Prompt yang digunakan (5 slot)

```
Peran: senior Flutter dev
Konteks: project feature-first, Riverpod untuk state,
  sumber data in-memory. Fitur: pencarian judul catatan
  dengan TextField + ListView hasil.
Batas: jangan ubah arsitektur (presentation -> domain <- data),
  domain bebas dari import Flutter, maksimal 80 baris per bagian.
Tugas: buat field pencarian di NotesPage, hasil filter
  judul yang tidak case-sensitive, sertakan empty state.
Output: kode + cara uji.
```

### Konteks yang ditempel ke prompt

```
lib/features/notes/
├── domain/note.dart              # id, title, body
├── domain/note_repository.dart   # Future<List<Note>> getNotes()
├── data/in_memory_note_repository.dart
└── presentation/pages/notes_page.dart
State: Riverpod Notifier (notes, loading)
Flutter 3.x, flutter_riverpod ^2.5.0, flutter_lints ^5.0.0
```

## Output awal AI (sebelum verifikasi)

```dart
// Usulan pertama di notes_page.dart
final keyword = query.trim();
final filtered = notes.where((note) => note.title == keyword).toList();
```

Kode di atas lolos compile, tetapi perilakunya salah: pencarian menjadi persis dan
case-sensitive. Output ini tidak langsung dipakai; lihat bagian halusinasi dan test merah.

## Hasil

Kode dihasilkan lalu diverifikasi manual per baris:
- `filter_notes` dipindah ke `lib/features/notes/domain/filter_notes.dart` (use case murni, tanpa import Flutter).
- State di `notes_providers.dart` memuat `query`, `notes`, dan `loading`; hasil filter dihitung di build method.
- Widget berikan `Key` eksplisit (`notes-search-field`, `notes-empty-state`) untuk widget test.

## Halusinasi / koreksi yang ditemukan

- AI mengusulkan `ListNote.title == keyword` untuk pencocokan persis; dikoreksi menjadi
  pencocokan substring tidak case-sensitive (`toLowerCase` di kedua sisi) agar perilaku
  pencarian masuk akal.
- AI menyarankan pemanggilan `filterNotes` langsung dari widget; dikoreksi menjadi
  pemanggilan lewat provider/notifier agar use case tetap di domain dan mudah diuji.

## Debug dengan test merah

Siklus: reproduksi → isolasi → test merah → perbaikan kecil → catat akar masalah.

1. **Reproduksi:** filter di-revert ke hasil AI mentah — pencocokan persis `==` dan case-sensitive.
2. **Isolasi:** bug berada di use case murni `filter_notes.dart`, bukan di widget/provider.
3. **Test merah:** `flutter test` → `00:00 +4 -2: Some tests failed.` Dua test gagal:
   - `filterNotes mengabaikan huruf besar/kecil pada judul` (Expected: 1, Actual: 0)
   - `filterNotes mencocokkan substring di tengah judul` (Expected: 1, Actual: 0)

   Bukti: `screenshots/flutter-test-week9-red.png`.
4. **Perbaikan kecil:** normalisasi `query.trim().toLowerCase()` dan pencocokan
   `note.title.toLowerCase().contains(keyword)` — satu fungsi, satu commit.
5. **Akar masalah:** prompt awal AI hanya menyebut "pencarian judul" tanpa spesifikasi
   perilaku pencocokan, sehingga AI memilih pencocokan persis yang paling sederhana.
   Pelajaran: spesifikasi perilaku (case-sensitivity, substring) harus eksplisit di prompt.
6. **Verifikasi:** `flutter analyze` bersih, `flutter test` → `00:00 +6: All tests passed!`

## Refactoring Challenge — status 3 item

| # | Item challenge | Status | Bukti |
| --- | --- | --- | --- |
| 1 | Perkecil hasil AI di atas 80 baris menjadi fungsi/use case kecil yang bisa diuji | ✅ Selesai | Fungsi terbesar: `NotesPage.build` (UI, terdekomposisi ke `_EmptyState`); use case `filterNotes` hanya 13 baris. `wc -l lib/features/notes/domain/*.dart` maks 13. |
| 2 | Pindahkan filter/search dari widget ke use case domain murni | ✅ Selesai | Logika filter ada di `domain/filter_notes.dart`; widget hanya memanggil `notifier.results()`. `grep -rn "filterNotes" lib/` tidak muncul di `presentation/`. |
| 3 | Hapus import lintas layer, pastikan analyze tetap bersih | ✅ Selesai | `grep -rn "import.*(flutter|dio|sqlite)" lib/features/notes/domain/` kosong; `flutter analyze` → `No issues found!` |

## AI Prompt Challenge — review kode pencarian

```
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data), Riverpod,
sumber data in-memory.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

| # | Usulan AI | Level | Keputusan | Alasan & bukti |
| --- | --- | --- | --- | --- |
| 1 | Filter cocok persis (`==`) dianggap bug karena hasil pencarian terlalu sempit | Blocker | **Terima** | Pencarian judul wajar pakai substring; dibuktikan dengan test kasus substring (lihat `test/search_filter_test.dart`). |
| 2 | `results()` dipanggil dari widget setiap build sehingga filter dihitung ulang | Saran | **Terima + refactor** | Untuk daftar kecil biaya rendah; tetap dipisah ke `results()` agar mudah diuji, optimasi `select` dicatat sebagai tindak lanjut minggu 11. |
| 3 | Pindahkan pencarian ke `SearchDelegate` bawaan Material | Saran | **Tolak** | Mengubah UI melebihi batasan prompt (satu fitur, satu halaman) dan memindahkan logika tampilan tanpa manfaat pengujian. |

**Bukti verifikasi:** `grep -rn "import" lib/features/notes/domain/` bebas Flutter/Dio/SQLite; `flutter analyze` tanpa masalah; `flutter test` hijau.

