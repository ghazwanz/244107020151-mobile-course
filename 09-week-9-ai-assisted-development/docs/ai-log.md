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

## AI Prompt Challenge — review kode search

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

