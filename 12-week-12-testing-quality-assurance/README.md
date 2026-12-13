# Week 12 — Testing & Quality Assurance

Mini app task list sebagai bahan praktikum testing: unit test, widget test, integration test (ditulis, tidak dijalankan), dan coverage sebagai bahan evaluasi.

Sumber: [Codelab Minggu 12](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html)

Catatan pilihan bahan uji: codelab meminta pengujian fitur utama project. Praktikum ini memakai mini app task list agar unit, widget, dan integration test punya bahan yang sama. Alternatif bila harus menguji project existing: `10-week-10-ai-feature-integration` dengan test untuk `ChatController`/`AiService` (sudah ada di minggu 10).

## Skenario yang Diuji

| # | Skenario | Jenis | Hasil |
| --- | --- | --- | --- |
| 1 | Judul berisi teks diterima | Unit (`validateTaskTitle`) | ✅ |
| 2 | Judul kosong / hanya spasi ditolak | Unit | ✅ |
| 3 | Kasus tepi: tepat 80 karakter diterima, 81 ditolak | Unit | ✅ |
| 4 | Service meneruskan data sukses dari repository | Unit + fake repo | ✅ |
| 5 | Judul tidak valid tidak menyentuh repository | Unit + fake repo | ✅ |
| 6 | Error load/save diteruskan, bukan jadi daftar kosong | Unit + fake repo | ✅ |
| 7 | Toggle selesai memperbarui status dan hitungan aktif | Widget + service | ✅ |
| 8 | Tambah tugas lewat field + tombol | Widget | ✅ |
| 9 | Loading, empty state, error tampil sesuai keadaan | Widget | ✅ |
| 10 | Repository in-memory: simpan baru vs perbarui id sama | Unit | ✅ |

Total **20 test** hijau tanpa jaringan dan tanpa `Future.delayed` untuk memuluskan test (loading dikendalikan `Completer`).

## Struktur

```text
lib/features/tasks/
├── domain/      task.dart, task_repository.dart, task_service.dart, validate_task_title.dart
├── data/        in_memory_task_repository.dart
└── presentation/ task_page.dart
test/            unit (validasi, service+fake, in-memory repo) + widget_test.dart
integration_test/app_test.dart   alur utama, ditulis tapi tidak dijalankan
```

## Coverage

`flutter test --coverage` → **91,7% baris (111/121)** pada file `lib/` yang dimuat test unit+widget:

| File | Baris ter-cover |
| --- | --- |
| `validate_task_title.dart` | 4/4 (100%) |
| `in_memory_task_repository.dart` | 8/8 (100%) |
| `task_page.dart` | 81/88 (92,0%) |
| `task_service.dart` | 13/15 (86,7%) |
| `task.dart` | 5/6 (83,3%) |

Coverage adalah petunjuk bagian yang dijalankan, bukan bukti semua perilaku benar. Sisa yang belum ter-cover:

- Cabang error saat menyimpan/perbarui dari UI (`task_page.dart`) — perlu fake yang gagal hanya pada `saveTask` saat widget terpasang.
- Generator id default berbasis timestamp (`task_service.dart`) — test menyuntikkan generator deterministik.
- Wiring `main.dart` — hanya integration test yang menyentuhnya, dan itu butuh emulator/perangkat.

## Integration Test (batas eksekusi)

`integration_test/app_test.dart` berisi alur "pengguna dapat menambahkan tugas" dan "judul kosong ditolak". File valid secara sintaks dan lolos `flutter analyze`, tetapi **tidak dijalankan** karena praktikum tidak memakai emulator/perangkat. Perintah menjalankan setelah punya perangkat:

```bash
flutter devices   # pilih id perangkat
flutter test integration_test/app_test.dart -d ID_PERANGKAT
```

## Cara Menjalankan

```bash
cd 12-week-12-testing-quality-assurance
flutter pub get
flutter analyze
flutter test
flutter test --coverage
```

## Hasil Verifikasi

```text
flutter analyze → No issues found!
flutter test    → 00:01 +20: All tests passed!
```

![Hasil flutter analyze](screenshots/flutter-analyze-week12.png)

![Hasil flutter test --coverage](screenshots/flutter-test-week12.png)

![Hasil unit test validasi](screenshots/flutter-test-unit-week12.png)

### Ilustrasi UI

![Ilustrasi UI daftar tugas](screenshots/task-ui-week12.png)

Render widget test (bukan screenshot perangkat). Satu tugas selesai (coret + tercentang), satu tugas aktif.

## Temuan Belum Terselesaikan

- Cabang gagal-simpan di `TaskPage` belum punya widget test khusus; logika error-nya sudah teruji di level service.
- Integration test belum pernah benar-benar jalan di perangkat pada praktikum ini.

## Refleksi

- **Bug apa yang paling mungkin terlewat tanpa pengujian yang ditulis?** Judul hanya spasi yang lolos sebagai "tidak kosong", dan error repository yang diam-diam berubah menjadi daftar kosong. Keduanya kini punya test khusus: validasi men-trim sebelum cek kosong, dan service meneruskan exception apa adanya.
- **Bagian mana yang perlu fake, dan bagaimana fake membuat pengujian lebih konsisten?** `TaskRepository` adalah batasnya. `FakeTaskRepository` bisa diatur sukses, gagal load, atau gagal simpan per test, sehingga skenario error tidak bergantung database sungguhan dan selalu deterministik.
- **Apa perbedaan nilai pengujian widget dan pengujian integrasi pada fitur ini?** Widget test membuktikan tampilan dan interaksi per halaman (empty/loading/error, ketik, centang) dengan cepat dan tanpa perangkat. Integration test membuktikan alur utuh app nyata termasuk `main()`, tetapi lambat dan butuh perangkat — nilainya sebagai jaring pengaman akhir, bukan pengganti unit/widget test.

## Bug yang Diperbaiki dengan Test (regresi)

Tidak ada bug produksi yang ditemukan terpisah pada minggu ini; nilai regresi ditunjukkan oleh test validasi tepi dan error-propagation: bila validasi kembali hanya mengecek `isEmpty` tanpa trim, test "hanya spasi" dan "81 karakter" langsung merah; bila service menelan exception menjadi `[]`, test error fake repository merah. Suite dijalankan penuh setiap perubahan, bukan hanya test baru.
