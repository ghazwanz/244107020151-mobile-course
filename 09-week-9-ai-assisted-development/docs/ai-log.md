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
