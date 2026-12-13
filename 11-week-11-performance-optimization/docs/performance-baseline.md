# Baseline Performa — Week 11

Baseline diambil dari commit `feat(week11): baseline feed kampus dengan bottleneck` tanpa menjalankan aplikasi (praktikum hanya memakai `flutter analyze` + `flutter test`).

## Kondisi awal

| Aspek | Baseline | Dampak |
| --- | --- | --- |
| Daftar feed | `ListView(children: ...)` untuk 30 item | Semua 30 kartu + gambar dibangun sekaligus, bukan lazy |
| Gambar | `Image.network` tanpa `cacheWidth`/`cacheHeight` | Bitmap 900x500 didekode penuh untuk layar kecil |
| Rebuild | Seluruh `build()` halaman berubah saat tombol refresh ditekan | Semua kartu ikut rebuild |
| Widget | Kartu dibuat lewat closure di dalam `build()` | Tidak ada `const`, sulit dipisah dan diuji |
| Data | `buildItems()` dipanggil setiap build | List baru dibuat berulang |
| Pagination | Tidak ada | Semua data masuk ke memori sejak awal |

Kode baseline: `lib/main.dart` (107 baris).

## Prosedur profiling (dijalankan manual saat aplikasi tersedia)

1. Jalankan `flutter run --profile` pada perangkat/emulator.
2. Buka DevTools → **Performance**, rekam 10 detik saat scroll dari atas ke bawah.
3. Catat `Frame Rendering Time`, jumlah frame > 16 ms, dan jank.
4. Buka **Memory**, ambil snapshot sebelum dan sesudah scroll 30 item.
5. Catat `Dart Heap`, `Image Cache`, dan jumlah objek `FeedItem` yang hidup.
6. Ulangi setelah optimasi dengan durasi dan perangkat yang sama.

## Baseline metrik statis

| Metrik | Nilai |
| --- | --- |
| Item dibangun saat halaman dibuka | 30 |
| Gambar yang diminta | 30 |
| Ukuran gambar sumber | 900x500 px |
| `ListView` lazy | Tidak |
| `dispose` controller | Tidak ada controller |

## Hipotesis

1. `ListView.builder` + pagination menurunkan jumlah widget dan gambar yang dibangun.
2. `cacheWidth`/`cacheHeight` menurunkan memori bitmap.
3. `const` + widget terpisah + method tear-off menurunkan luas rebuild.
4. Cache repository mengurangi request data berulang saat halaman dibuka lagi.
